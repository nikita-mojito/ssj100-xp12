from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASELINE = ROOT / 'backups/2026-12-15_before-efb-integration/avionics.lua'
FW_BASELINE = ROOT / 'backups/2026-12-18_11-06-17_before-efb-window-wb-perf/Custom Avionics/FW.lua'


class InstallerTests(unittest.TestCase):
    def target(self, folder):
        target = Path(folder) / 'aircraft'
        (target / 'Custom Avionics').mkdir(parents=True)
        (target / 'ssj-100.acf').write_bytes(b'mock acf')
        (target / 'Custom Avionics/FW.lua').write_bytes(FW_BASELINE.read_bytes())
        (target / 'Custom Avionics/FBW.lua').write_bytes(b'original FBW')
        (target / 'avionics.lua').write_bytes(BASELINE.read_bytes())
        return target

    def install(self, target):
        return subprocess.run(
            [sys.executable, str(ROOT / 'install_efb.py'), '--skip-map-cache', str(target)],
            cwd=ROOT, text=True, capture_output=True, timeout=60,
        )

    def test_install_preserves_aircraft_systems_and_backs_up_avionics(self):
        with tempfile.TemporaryDirectory(dir=ROOT) as folder:
            target = self.target(folder)
            result = self.install(target)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual((target / 'avionics.lua').read_bytes(), (ROOT / 'avionics.lua').read_bytes())
            self.assertEqual((target / 'Custom Avionics/FBW.lua').read_bytes(), b'original FBW')
            self.assertEqual((target / 'ssj-100.acf').read_bytes(), b'mock acf')
            self.assertTrue((target / 'Custom Avionics/efb.lua').is_file())
            self.assertTrue((target / 'Custom Avionics/efb_balance.lua').is_file())
            self.assertTrue((target / 'Custom Avionics/efb_perf.lua').is_file())
            self.assertEqual((target / 'Custom Avionics/FW.lua').read_bytes(), (ROOT / 'Custom Avionics/FW.lua').read_bytes())
            self.assertTrue((target / 'Custom Avionics/font_2.png').is_file())
            self.assertTrue((target / 'plugins/SSJ100-95/64/win.xpl').is_file())
            for asset in ['index.html', 'styles.css', 'afm_data.js', 'logic.js', 'checklists.js', 'app.js']:
                installed = target / 'plugins/SSJ100-95/ui' / asset
                self.assertEqual(installed.read_bytes(), (ROOT / 'plugins/SSJ100-95/ui' / asset).read_bytes())
            backups = list((target / 'backups').glob('*_before-efb-install/avionics.lua'))
            self.assertEqual(len(backups), 1)
            self.assertEqual(backups[0].read_bytes(), BASELINE.read_bytes())
            self.assertFalse((target / 'Custom Avionics/efb_data').exists())

    def test_unknown_avionics_baseline_aborts_before_any_copy(self):
        with tempfile.TemporaryDirectory(dir=ROOT) as folder:
            target = self.target(folder)
            (target / 'avionics.lua').write_text('locally changed', encoding='utf-8')
            result = self.install(target)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('No files were changed', result.stderr)
            self.assertFalse((target / 'Custom Avionics/efb.lua').exists())
            self.assertEqual((target / 'avionics.lua').read_text(), 'locally changed')

    def test_unknown_fw_baseline_aborts_before_any_copy(self):
        with tempfile.TemporaryDirectory(dir=ROOT) as folder:
            target = self.target(folder)
            (target / 'Custom Avionics/FW.lua').write_text('locally changed FW', encoding='utf-8')
            result = self.install(target)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('No files were changed', result.stderr)
            self.assertFalse((target / 'Custom Avionics/efb.lua').exists())
            self.assertEqual((target / 'Custom Avionics/FW.lua').read_text(), 'locally changed FW')


if __name__ == '__main__':
    unittest.main()
