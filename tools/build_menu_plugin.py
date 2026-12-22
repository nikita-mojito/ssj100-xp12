"""Build the Windows SSJ100-95 menu bridge with local LLVM-MinGW and X-Plane SDK."""
from pathlib import Path
import os
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def one(pattern, description):
    matches = sorted(ROOT.glob(pattern))
    if not matches:
        raise SystemExit(f'{description} not found: {pattern}')
    return matches[-1]


def main():
    compiler = Path(os.environ['LLVM_MINGW_CLANG']) if os.environ.get('LLVM_MINGW_CLANG') else one(
        '.tmp/llvm-mingw-*-ucrt-x86_64/bin/x86_64-w64-mingw32-clang.exe', 'LLVM-MinGW clang')
    sdk = Path(os.environ['XPLANE_SDK']) if os.environ.get('XPLANE_SDK') else one(
        '.tmp/xpsdk/xpsdk-*', 'X-Plane SDK')
    source = ROOT / 'plugins/SSJ100-95/src/main.c'
    output = Path(os.environ['SSJ_PLUGIN_OUTPUT']) if os.environ.get('SSJ_PLUGIN_OUTPUT') else ROOT / 'plugins/SSJ100-95/64/win.xpl'
    output.parent.mkdir(parents=True, exist_ok=True)
    command = [
        str(compiler), '-std=c11', '-O2', '-Wall', '-Wextra', '-Werror',
        '-DIBM=1', '-DXPLM200', '-DXPLM210', '-DXPLM300', '-DXPLM301',
        '-DXPLM400', '-DXPLM410', '-DXPLM420', '-DXPLM430', '-DXPLM440',
        f'-I{sdk / "CHeaders/XPLM"}', '-shared', str(source),
        str(sdk / 'Libraries/Win/XPLM_64.lib'), '-o', str(output),
    ]
    subprocess.run(command, cwd=ROOT, check=True)
    print(f'Built: {output} ({output.stat().st_size} bytes)')


if __name__ == '__main__':
    main()
