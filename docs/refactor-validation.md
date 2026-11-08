# Refactor validation — 2026-11-08

## Baseline

The working tree was clean before implementation. The original four NixOS systems, Darwin system/home, and three x86_64 desktop homes evaluated. These existing output problems were reproduced:

- `desktop@mac`: Bun override lacked an `aarch64-linux` hash.
- `desktop@utm`: referenced an absent NixOS host.
- `droid` home: accessed `osConfig.nix.package` on an empty attrset.
- Droid system: upstream's prebuilt proot store reference required impure evaluation.

The installed `5560` home matched the original home derivation. Closure comparisons below use the installed system and home as the before baseline, not a claim that the installed system was identical to every original repository setting.

## Completed checks

- All four NixOS toplevel derivations evaluate.
- All six retained Home Manager activation derivations evaluate, including the previously broken ARM Linux desktop and Droid homes.
- Darwin system evaluation passes.
- `nix flake check --offline --no-write-lock-file --no-build path:.` passes. Its unknown-output warning for `nixOnDroidConfigurations` is expected; the native validation script handles Droid explicitly.
- The `5560` system and standalone home generation build successfully without activation.
- x86_64 evaluation/policy, shell-helper, and helper-test checks build successfully.
- Eleven mocked helper tests pass: connection with spaces, isolated disconnection, missing profile/dependency/container, failed startup, bounded timeout, service argument preservation, missing command, generation retention, and rejecting delete-all cleanup.
- Alejandra, Deadnix, Nil, ShellCheck, and Statix pre-commit checks pass.
- `git diff --check` passes. Generated hardware configurations are unchanged.
- Retained lockfile input nodes are byte-for-byte equivalent as JSON values. Only the PHP input and its root reference were removed.

Configuration assertions cover the NixOS firewall, sudo authentication, root/password SSH restrictions, absent initial password, restricted Nix trust, PHP removal, UWSM ownership, Waybar's session target, and PRIME-only Blender wrapping.

## Closure sizes

Measured with `nix path-info --json --closure-size` after successful builds:

| Closure | Installed baseline (bytes) | Refactored (bytes) | Reduction |
|---|---:|---:|---:|
| 5560 system | 9,668,382,048 | 9,533,249,192 | 128.9 MiB |
| desktop@5560 home | 14,078,599,264 | 13,869,290,872 | 199.6 MiB |

These closures overlap; reductions must not be added as a disk-space reclamation estimate. Existing generations remain intact, and no garbage collection was run.

Built system: `/nix/store/rgrl187042cygrrkf051c9vcdkhrnbzq-nixos-system-5560-26.11.20261103.1d06008`.

Built home: `/nix/store/51d1r3qy18y65j4cz01zxdn0i26vrxsn-home-manager-generation`.

The system build emitted initrd dependency warnings for optional/version-specific libraries (including libcrypto, libbpf, and libcrypt). The build succeeded; boot behavior has not been tested. Keep a known-good boot generation until the new system is verified locally.

## Platform limits and rollout

This machine is x86_64 Linux. ARM Linux and Darwin configurations/homes were evaluated, not built or activated locally. Native CI jobs are configured but have not been run in GitHub from this session.

Droid's signed upstream cache successfully supplied its pinned proot binary. Subsequent impure system evaluation reached upstream's `ids.nix` derivation, which requires an ARM Linux builder and discovers UID/GID. Local verification stops there; the native ARM CI job tests packaging, and actual activation must be rebuilt on the Android device. The original proot activation workaround is retained pending device testing. This is a documented upstream/platform limitation, not a successful local Droid system build.

No new system or home generation was activated. No filesystem layout, bootloader selection, state version, SSH key for duc, or existing password was changed at runtime.

Before activation, verify local login and authenticated sudo, then test the system generation. After standalone Home Manager activation, log out and back in so UWSM owns a fresh session. Check:

- Boot, local login, authenticated sudo, and key-only SSH as duc.
- Hyprland startup/logout, Waybar, notifications, clipboard, and lock behavior.
- Suspend/resume, laptop lid, external displays, screenshots, audio, and Bluetooth.
- Blender on Intel and NVIDIA offload separately; do not infer CUDA or driver health from a successful build.
- `systemctl --failed` and `systemctl --user --failed`.

Retain the previous system and home generations until these checks pass. See the README for independent system/home rollback commands.
