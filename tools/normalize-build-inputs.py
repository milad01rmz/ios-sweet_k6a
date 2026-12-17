"""Normalize snapshot patch and staging-script newlines before Linux/Mac builds."""

import argparse
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('directory', type=Path)
args = parser.parse_args()
if not args.directory.is_dir():
    parser.error('Build input directory does not exist')
for path in args.directory.iterdir():
    if path.is_file() and path.suffix in ('.patch', '.sh'):
        content = path.read_bytes()
        normalized = content.replace(b'\r\n', b'\n')
        if normalized != content:
            path.write_bytes(normalized)
