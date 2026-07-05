#!/usr/bin/env python3
'''Compile PauseGuard.sol with solc and keep the ABI next to the source.'''
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'PauseGuard.sol'
OUT_DIR = ROOT / 'build'

def main() -> int:
    OUT_DIR.mkdir(exist_ok=True)
    command = ['solc', '--bin', '--abi', '--overwrite', '-o', str(OUT_DIR), str(SOURCE)]
    result = subprocess.run(command, check=False)
    if result.returncode != 0:
        print('solc failed; install solc >= 0.8.20 and retry.', file=sys.stderr)
        return result.returncode
    print(f'compiled {SOURCE.name} into {OUT_DIR}')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
