"""Build the clean SSJ100 EFB installation archive."""
from pathlib import Path
import os
import zipfile

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / 'SSJ100_EFB_XP12.zip'
PREFIX = 'SSJ100_EFB_XP12'
PLUGIN_BINARY = Path(os.environ['SSJ_PLUGIN_BINARY']) if os.environ.get('SSJ_PLUGIN_BINARY') else ROOT / 'plugins/SSJ100-95/64/win.xpl'
FILES = [
    'avionics.lua',
    'install_efb.py',
    'docs/EFB.md',
    'docs/efb-preview/home-native.png',
    'docs/efb-preview/load-native.png',
    'docs/efb-preview/perf-native.png',
    'docs/efb-preview/perf-native-1024.png',
    'docs/efb-preview/perf-light-native.png',
    'docs/efb-preview/perf-landing-native.png',
    'docs/efb-preview/checklist-native.png',
    'docs/efb-preview/checklist-light-native.png',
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
    'plugins/SSJ100-95/ui/logic.test.js',
    'plugins/SSJ100-95/ui/checklists.test.js',
    'plugins/SSJ100-95/ui/dev-server.js',
    'plugins/SSJ100-95/ui/package.json',
    'tools/build_menu_plugin.py',
    'Custom Avionics/font_2.fnt',
    'Custom Avionics/font_2.png',
    'tools/efb_data.py',
    'tools/render_efb.py',
    'tools/test_efb.py',
    'tools/test_install.py',
    'backups/2026-12-15_before-efb-integration/avionics.lua',
    'backups/2026-12-18_11-06-17_before-efb-window-wb-perf/Custom Avionics/FW.lua',
]

paths = [ROOT / name for name in FILES]
paths.extend(p for p in (ROOT / 'Custom Avionics/efb_data').rglob('*') if p.is_file())
with zipfile.ZipFile(OUTPUT, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6, allowZip64=True) as archive:
    for path in paths:
        relative = path.relative_to(ROOT).as_posix()
        source = PLUGIN_BINARY if relative == 'plugins/SSJ100-95/64/win.xpl' else path
        archive.write(source, f"{PREFIX}/{relative}")
print(f'{OUTPUT}: {len(paths)} files, {OUTPUT.stat().st_size / 1048576:.2f} MiB')
