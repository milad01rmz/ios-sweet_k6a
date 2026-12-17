"""Normalize snapshot patch and staging-script newlines before Linux/Mac builds."""

import argparse
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('directories', nargs='+', type=Path)
args = parser.parse_args()
for directory in args.directories:
    if not directory.is_dir():
        parser.error('Build input directory does not exist')
    for path in directory.rglob('*'):
        if path.is_file() and path.suffix in ('.patch', '.sh', '.c', '.h', '.cpp', '.inc', '.m', '.mm'):
            content = path.read_bytes()
            normalized = content.replace(b'\r\n', b'\n')
            if normalized != content:
                path.write_bytes(normalized)
