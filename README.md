# gorgeos

Flake-based NixOS, nix-darwin, Nix-on-Droid, and **standalone Home Manager** configurations for duc. Nixpkgs tracks unstable; `flake.lock` pins the actual revisions. Lix is the configured Nix implementation on NixOS and Darwin.

## Outputs and ownership

| Platform | System output | Home output |
|---|---|---|
| Dell Precision 5560, x86_64 Linux | `nixosConfigurations.5560` | `homeConfigurations."desktop@5560"` |
| ThinkPad E14 Gen 2, x86_64 Linux | `nixosConfigurations.e14g2` | `homeConfigurations."desktop@e14g2"` |
| RTX 2070 desktop, x86_64 Linux | `nixosConfigurations.rtx2070` | `homeConfigurations."desktop@rtx2070"` |
| Parallels VM, ARM Linux | `nixosConfigurations.mac` | `homeConfigurations."desktop@mac"` |
| Apple Silicon, macOS | `darwinConfigurations.silicon` | `homeConfigurations.mac` |
| Nix-on-Droid, ARM Linux | `nixOnDroidConfigurations.default` | `homeConfigurations.droid` |

`desktop@utm` and the obsolete RPi workflow were removed because neither had a corresponding host. System rebuilds do **not** activate Home Manager. Each home shares its system's package set; only desktop homes need NixOS settings such as displays.

- `hosts/inventory.nix`: real NixOS host names and architectures.
- `hosts/profiles`: explicit base, desktop, and development composition plus machine hardware/storage.
- `hosts/modules`: reusable NixOS capabilities. `gorgeos.displays` defines ordered connectors, modes, positions, scale, and internal-panel status.
- `home/modules`: reusable user capabilities; development toolkits default to disabled.
- `home/profiles`: desktop, Darwin, and Droid policy. The desktop and Darwin profiles select the shared development toolkit.
- `tests`: output evaluation, security assertions, and safe mocked script tests.
- `scripts/validate.sh`: native-platform validation/build entry point.

PHP tooling is intentionally removed. Bun comes from pinned Nixpkgs. NVIDIA PRIME wrapping is enabled only for hosts that configure offload. UWSM owns the Hyprland session; Home Manager supplies its configuration and user services.

## Work on the configuration

```sh
nix develop
nix fmt
nix flake check --no-write-lock-file --no-build
bash scripts/validate.sh
```

Add newly created files to Git before evaluating a Git-backed flake. During development, `bash scripts/validate.sh path:.` includes untracked files too. Avoid keeping secrets in the repository: flake sources and generated configurations enter the Nix store.

CI uses [native GitHub runner architectures](https://docs.github.com/en/actions/how-tos/write-workflows/choose-where-workflows-run/choose-the-runner-for-a-job) and evaluates native system/home outputs and builds checks on x86_64 Linux, ARM Linux, and ARM macOS. It builds the `5560` system and home on x86_64, the VM and Droid outputs on ARM Linux, and Darwin on ARM macOS. Evaluation of a derivation is not proof of a successful build or working hardware.

Nix-on-Droid's pinned upstream module needs `--impure` for its prebuilt proot store reference and discovers UID/GID through an evaluation-time build. CI's Droid system build tests packaging only: **build the activation generation on the Android device**, so its UID/GID are correct. Do not deploy a generation built using a CI runner's identity. The existing device-specific proot compatibility activation remains pending on-device testing.

The script packages use `writeShellApplication`, declared runtime dependencies, and build-time ShellCheck. Generated hardware files are excluded from cosmetic linting. The Neovim LazyVim setup still manages plugins at runtime; the flake does not pin those downloads.

## Build, inspect, then activate

On 5560:

```sh
nix build --no-write-lock-file .#nixosConfigurations.5560.config.system.build.toplevel -o result-system
nix build --no-write-lock-file '.#homeConfigurations.desktop@5560.activationPackage' -o result-home
nix store diff-closures /run/current-system ./result-system
```

After reviewing and testing the change locally:

```sh
sudo nixos-rebuild test --flake .#5560
sudo nixos-rebuild switch --flake .#5560
home-manager switch --flake '.#desktop@5560'
```

On Darwin use `darwin-rebuild switch --flake .#silicon`, followed separately by `home-manager switch --flake .#mac`. On Android use `nix-on-droid switch --flake .#default --impure` and separately `home-manager switch --flake .#droid`.

### iSH (iPhone/iPad)

Nix does not run on iSH (emulated 32-bit x86 Alpine), so `scripts/ish/install-zsh.sh` reproduces the zsh and Starship setup with `apk` and antidote instead. Run it inside iSH as root (the iSH default):

```sh
apk add curl
curl -fsSL https://raw.githubusercontent.com/ducnguyen96/gorgeos/main/scripts/ish/install-zsh.sh | sh
```

Use `--lite` to skip the slowest plugins and `--no-chsh` to keep the current login shell. iSH has no `/proc/self/fd`, so zsh process substitution (`<(...)`) fails there: the setup loads plugins without antidote, uses zsh's built-in vi mode instead of zsh-vi-mode, runs autosuggestions synchronously, and loads fzf's key bindings but not its `**<Tab>` completion. Tools missing from the device's Alpine release are skipped and listed at the end. Local additions belong in `~/.config/zsh/local.zsh`, which re-running the installer leaves alone.

The `mac` Home Manager profile installs and starts both `skhd` and `yabai` as user LaunchAgents. Grant both binaries Accessibility access in System Settings. This profile runs yabai with SIP enabled, so commands that require its scripting addition are unavailable.

Do not change `system.stateVersion` or `home.stateVersion` as part of dependency updates. They describe compatibility with existing state, not the current package release.

### Binary caches and local builds

Desktop cursors use `pkgs.catppuccin-cursors` (the selected flavor/accent output),
so they can be downloaded from the NixOS cache instead of building all variants
through the Catppuccin port. The Catppuccin cache and signing key are configured
in the NixOS daemon settings for the other ports. Apply the system configuration
once before switching Home Manager; standalone Home Manager cannot authorize a
new cache for the system daemon.

Inspect the actual work after an update with:

```sh
nix build '.#homeConfigurations.desktop@5560.activationPackage' --dry-run --no-link
nix build .#nixosConfigurations.5560.config.system.build.toplevel --dry-run --no-link
```

Generated configuration files, wrappers, and activation scripts normally build
locally. The custom LazySQL fork is intentional (writable config drop-ins and
custom key bindings); updates to it may require compiling Go locally. A cache
hit depends on the exact derivation, so future updates can still need builds
until upstream caches publish the corresponding outputs.

Host cache audit (2026-11-14, current lock): the `5560` kernel, NVIDIA open
kernel module, Intel media/compute drivers, VPL runtime, and NVIDIA VAAPI driver
were verified on `cache.nixos.org`. The proprietary NVIDIA userspace output was
absent from both configured general caches; its Nixpkgs builder repackages the
vendor binaries rather than compiling the graphics driver from source. Keep it
matched to the kernel module instead of changing driver branches for a cache hit.
Dry runs for `5560`, `e14g2`, and `rtx2070` required no application or kernel
compilation; other pending derivations assembled host-specific configuration,
driver links, module trees, and initrds. These host-specific outputs normally
build locally and are not supplied by the general upstream caches.

## Access policy and fresh installs

The NixOS firewall is enabled; SSH allows keys for `duc`, not root, and sudo requires authentication. Services own their additional firewall openings. Only root is a trusted Nix user. The selected development profile grants `duc` Docker membership, which is root-equivalent access.

Existing account passwords remain mutable and are not reset by the configuration. Before switching the hardened configuration, verify a local login, the authorized SSH key, and authenticated sudo. For a fresh installation, set a strong password from the installer with `nixos-enter --root /mnt -c 'passwd duc'` before rebooting; there is no default password. Do not commit passwords or hashes.

The XRDP helper uses PolicyKit authentication so desktop launches can request privileges without a terminal. Darwin configures key-only SSH without root login; macOS remains responsible for its native account credentials and sudo policy.

## Updates and recovery

Update only intended inputs, review `flake.lock`, and rerun validation:

```sh
nix flake update nixpkgs home-manager
bash scripts/validate.sh
```

Update tightly coupled inputs together. `follows` shares a revision; it does not guarantee downstream compatibility. Keep dependency updates separate from structural changes.

`clean` removes only user generations older than 30 days and then runs garbage collection. System cleanup is explicit: `sudo "$(command -v clean-system)"`. Neither command accepts a delete-all flag. Keep a known-good generation until runtime checks pass.

For system recovery, select the previous generation in GRUB or run `sudo nixos-rebuild switch --rollback`. Home Manager is independent: inspect `home-manager generations` and run the chosen generation's `activate` script. After rollback, restore the corresponding configuration revision before rebuilding.

For GRUB recovery from installation media, mount root and boot under `/mnt`, enter with `nixos-enter --root /mnt`, then run:

```sh
NIXOS_INSTALL_BOOTLOADER=1 /nix/var/nix/profiles/system/bin/switch-to-configuration boot
```

## Refactor validation

See [the validation record](docs/refactor-validation.md) for measured results and remaining runtime checks. No automatic activation or disk-layout changes are part of this refactor.
