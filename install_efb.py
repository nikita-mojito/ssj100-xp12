"""Install the native SSJ-100 browser-window EFB with verified aircraft baselines."""
from pathlib import Path
from datetime import datetime
import argparse
import hashlib
import shutil

SOURCE = Path(__file__).resolve().parent
BASELINE = SOURCE / 'backups/2026-12-15_before-efb-integration/avionics.lua'
FW_BASELINE = SOURCE / 'backups/2026-12-18_11-06-17_before-efb-window-wb-perf/Custom Avionics/FW.lua'
FILES = [
    'avionics.lua',
    'Custom Avionics/FW.lua',
    'Custom Avionics/efb.lua',
    'Custom Avionics/efb_balance.lua',
    'Custom Avionics/efb_perf.lua',
    'Custom Avionics/efb_bezel.lua',
    'Custom Avionics/efb_map.lua',
    'Custom Avionics/efb_window_logic.lua',
    'plugins/SSJ100-95/64/win.xpl',
    'plugins/SSJ100-95/src/main.c',
    'plugins/SSJ100-95/ui/index.html',
    'plugins/SSJ100-95/ui/styles.css',
    'plugins/SSJ100-95/ui/afm_data.js',
    'plugins/SSJ100-95/ui/logic.js',
    'plugins/SSJ100-95/ui/checklists.js',
    'plugins/SSJ100-95/ui/app.js',
    'tools/build_menu_plugin.py',
    'tools/efb_data.py',
    'tools/render_efb.py',
    'tools/test_efb.py',
    'docs/EFB.md',
]
OPTIONAL_EXISTING = ['Custom Avionics/font_2.fnt', 'Custom Avionics/font_2.png']


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def is_aircraft(path):
    return (path / 'ssj-100.acf').is_file() and (path / 'Custom Avionics/FW.lua').is_file()


def default_target():
    for candidate in (SOURCE.parent, SOURCE.parent.parent):
        if is_aircraft(candidate):
            return candidate
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('target', nargs='?', type=Path, default=default_target(),
                        help='SSJ aircraft folder containing ssj-100.acf')
    parser.add_argument('--skip-map-cache', action='store_true',
                        help='install code only; build the airport cache later with tools/efb_data.py')
    args = parser.parse_args()
    if args.target is None:
        parser.error('specify the SSJ aircraft folder explicitly')
    target = args.target.resolve()
    if not is_aircraft(target):
        parser.error(f'not an SSJ aircraft folder: {target}')
    if target == SOURCE or SOURCE in target.parents:
        # SOURCE may be inside the aircraft; only the target itself is forbidden.
        if target == SOURCE:
            parser.error('target must be the aircraft root, not the EFB package folder')

    integrated = digest(SOURCE / 'avionics.lua')
    original = digest(BASELINE)
    current = digest(target / 'avionics.lua')
    if current not in (original, integrated):
        raise SystemExit(
            'ABORT: target avionics.lua differs from both the verified baseline and the '
            'integrated EFB version. No files were changed. Merge the marked EFB blocks manually.'
        )
    current_fw = digest(target / 'Custom Avionics/FW.lua')
    if current_fw not in (digest(FW_BASELINE), digest(SOURCE / 'Custom Avionics/FW.lua')):
        raise SystemExit(
            'ABORT: target Custom Avionics/FW.lua differs from the verified balance-loader '
            'baseline and the integrated EFB version. No files were changed. Merge the '
            'WF/targetCG and efb_balance.lua changes manually.'
        )

    files = list(FILES)
    for name in OPTIONAL_EXISTING:
        if not (target / name).exists():
            files.append(name)
    data_root = SOURCE / 'Custom Avionics/efb_data'
    if data_root.is_dir() and not args.skip_map_cache:
        files.extend(str(p.relative_to(SOURCE)) for p in data_root.rglob('*') if p.is_file())
    if current == integrated:
        files.remove('avionics.lua')

    for name in files:
        src = SOURCE / name
        if not src.is_file():
            raise SystemExit(f'ABORT: package file is missing: {src}. No files were changed.')

    stamp = datetime.now().strftime('%Y-%m-%d_%H-%M-%S')
    backup = target / 'backups' / f'{stamp}_before-efb-install'
    for name in files:
        src = SOURCE / name
        dst = target / name
        if dst.exists():
            backup_file = backup / name
            backup_file.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dst, backup_file)
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dst)
        print(f'Installed: {name}')

    if backup.exists():
        print(f'Backup: {backup}')
    print(f'Installed {len(files)} files into {target}')
    if not data_root.is_dir() or args.skip_map_cache:
        print('MAP cache was not installed; run: python tools/efb_data.py')
    print('Reload the aircraft in X-Plane. Open Plugins > SSJ100-95 or bind SSJ100_EFB_TOGGLE.')


if __name__ == '__main__':
    main()
