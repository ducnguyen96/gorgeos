"""Exercise helper failure modes without touching Docker, sessions, or generations."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASH = shutil.which("bash")


class Helpers(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.log = self.root / "calls"
        self.env = dict(os.environ, PATH=str(self.bin), HOME=str(self.root),
                        XDG_DATA_HOME=str(self.root / "data"), LOG=str(self.log))
        self.profile = self.root / "data/remmina/my win10.remmina"
        self.profile.parent.mkdir(parents=True)
        self.profile.write_text("server=localhost:3390\n")
        for name in ["docker", "remmina", "notify-send", "nc", "sleep", "nix-collect-garbage", "systemd-run"]:
            stub = self.bin / name
            stub.write_text(f"#!{sys.executable}\n" + '''import sys, os, json
name = os.path.basename(sys.argv[0])
with open(os.environ['LOG'], 'a') as f: f.write(json.dumps([name, *sys.argv[1:]]) + '\\n')
if name == 'docker':
 if sys.argv[1] == 'inspect':
  if os.environ.get('NO_CONTAINER'): sys.exit(1)
  print(os.environ.get('RUNNING', 'false'))
 if sys.argv[1] == 'start' and os.environ.get('FAIL_START'): sys.exit(1)
if name == 'nc' and os.environ.get('TIMEOUT'): sys.exit(1)
''')
            stub.chmod(0o755)
        for name in ["sed", "head"]:
            (self.bin / name).symlink_to(shutil.which(name))

    def run_script(self, name, *args):
        return subprocess.run([BASH, "-euo", "pipefail", str(ROOT / "home/modules/shell/scripts" / name), *args],
                              env=self.env, capture_output=True, text=True)

    def calls(self):
        return [json.loads(line) for line in self.log.read_text().splitlines()] if self.log.exists() else []

    def test_connect_with_spaces(self):
        result = self.run_script("winrdp.sh")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn(["remmina", "-c", str(self.profile)], self.calls())
        self.assertIn(["nc", "-z", "-w", "1", "localhost", "3390"], self.calls())

    def test_disconnect_preserves_other_sessions(self):
        self.env['RUNNING'] = 'true'
        self.assertEqual(self.run_script("winrdp.sh").returncode, 0)
        self.assertIn(["docker", "stop", "windows"], self.calls())
        self.assertFalse(any(c[0] in ['remmina', 'pkill', 'kill'] for c in self.calls()))

    def test_missing_profile_does_not_start_container(self):
        self.profile.unlink()
        self.assertNotEqual(self.run_script("winrdp.sh").returncode, 0)
        self.assertNotIn(["docker", "start", "windows"], self.calls())

    def test_missing_dependency(self):
        (self.bin / 'nc').unlink()
        result = self.run_script("winrdp.sh")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('missing command: nc', result.stderr)

    def test_missing_container(self):
        self.env['NO_CONTAINER'] = '1'
        self.assertNotEqual(self.run_script("winrdp.sh").returncode, 0)
        self.assertNotIn(["docker", "start", "windows"], self.calls())

    def test_failed_start(self):
        self.env['FAIL_START'] = '1'
        self.assertNotEqual(self.run_script("winrdp.sh").returncode, 0)
        self.assertFalse(any(c[0] == 'remmina' for c in self.calls()))

    def test_timeout_is_bounded(self):
        self.env['TIMEOUT'] = '1'
        result = self.run_script("winrdp.sh")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('Timed out', result.stderr)
        self.assertEqual(sum(c[0] == 'nc' for c in self.calls()), 30)

    def test_service_preserves_arguments_without_evaluation(self):
        self.env['home_environment'] = '/mock/home-environment'
        args = ['printf', '%s', 'two words', '$(touch injected)', 'quote"test']
        result = self.run_script('run-as-service.sh', *args)
        self.assertEqual(result.returncode, 0, result.stderr)
        call = self.calls()[0]
        self.assertEqual(call[call.index('--') + 1:], ['/mock/home-environment', *args])
        self.assertFalse((self.root / 'injected').exists())

    def test_service_requires_command(self):
        self.assertNotEqual(self.run_script('run-as-service.sh').returncode, 0)
        self.assertEqual(self.calls(), [])

    def test_cleanup_retains_generations(self):
        self.assertEqual(self.run_script("clean.sh").returncode, 0)
        self.assertEqual(self.calls(), [["nix-collect-garbage", "--delete-older-than", "30d"]])

    def test_cleanup_rejects_delete_all(self):
        self.assertNotEqual(self.run_script("clean.sh", "-d").returncode, 0)
        self.assertEqual(self.calls(), [])


if __name__ == '__main__':
    unittest.main()
