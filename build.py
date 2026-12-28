"""Rebuild the dev.607 Pass1167 mod from the owner's local GitHub 4.0.1 ZIP."""
import argparse
import copy
import hashlib
import json
from pathlib import Path
import sys
import zipfile

HERE = Path(__file__).resolve().parent
BASE = 'ce42f77cbbd930990dda2b246512aebe04b44f5d67bbc9046c9f6483b56788f6'
TARGET = 'fdc8bee5066591b3559ef6849032b49a48faff49eb2adb94abc5830aa5bea9ee'


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def copy_record(source, output, entry, limit):
    # Preserve original compressed bytes, including audio and legacy metadata.
    # This archive uses ordinary ZIP32 records in directory order.
    info = copy.copy(entry)
    info.header_offset = output.fp.tell()
    source.seek(entry.header_offset)
    remaining = limit - entry.header_offset
    if remaining <= 0:
        raise ValueError('Unexpected ordering in the base ZIP')
    while remaining:
        chunk = source.read(min(remaining, 1024 * 1024))
        if not chunk:
            raise ValueError('Short read from the base ZIP')
        output.fp.write(chunk)
        remaining -= len(chunk)
    output.filelist.append(info)
    output.NameToInfo[info.filename] = info
    output.start_dir = output.fp.tell()


def assemble(base, stream, edited=False):
    recipe = json.loads((HERE / 'layout.json').read_text())
    overlay = {}
    for name, sha in recipe['overlay'].items():
        path = (HERE / 'overlay' / name).resolve()
        if not path.is_relative_to(HERE / 'overlay'):
            raise ValueError('Invalid overlay path')
        data = path.read_bytes()
        if not edited and hashlib.sha256(data).hexdigest() != sha:
            raise ValueError('Changed source file ' + name)
        overlay[name] = data
    with zipfile.ZipFile(base) as old, base.open('rb') as raw, zipfile.ZipFile(stream, 'w') as out:
        entries = old.infolist()
        for index, entry in enumerate(entries):
            if entry.filename in overlay:
                out.writestr(copy.copy(entry), overlay.pop(entry.filename), compresslevel=9)
            else:
                end = entries[index + 1].header_offset if index + 1 < len(entries) else old.start_dir
                copy_record(raw, out, entry, end)
        banks = {}
        for name, size, day in recipe['append']:
            info = zipfile.ZipInfo(name, (2026, 12, day, 0, 0, 0))
            info.external_attr = 0o100644 << 16
            info.create_system = 3
            if name in overlay:
                out.writestr(info, overlay.pop(name), zipfile.ZIP_DEFLATED, compresslevel=9)
            else:
                # Page the existing numeric analysis without decoding music.
                bank = Path(name).parent.name
                if bank not in ('instrument', 'spectrum'):
                    raise ValueError('Unknown data bank')
                if bank not in banks:
                    banks[bank] = old.read(f'assets/data/rave_{bank}_analysis.bin')
                offset = int(Path(name).stem)
                page = banks[bank][offset:offset + size]
                if len(page) != size:
                    raise ValueError('Incomplete analysis page ' + name)
                out.writestr(info, page, zipfile.ZIP_STORED)
        if overlay or len(out.filelist) != 4236:
            raise ValueError('Unexpected file layout')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('base', type=Path, help='original release 4.0.1 mod ZIP')
    parser.add_argument('output', type=Path, help='new destination ZIP')
    parser.add_argument('--edited', action='store_true', help='allow local source edits and produce an unverified development build')
    args = parser.parse_args()
    if digest(args.base) != BASE:
        sys.exit('Wrong base. Select the unmodified mod asset from GitHub release 4.0.1.')
    with args.output.open('xb') as output:
        try:
            assemble(args.base, output, args.edited)
            output.flush()
            sha = digest(args.output)
            if not args.edited and sha != TARGET:
                raise ValueError('Output hash mismatch. Check the Python and zlib versions.')
            with zipfile.ZipFile(args.output) as archive:
                if archive.testzip() is not None:
                    raise ValueError('ZIP integrity failure')
        except BaseException:
            output.close()
            args.output.unlink(missing_ok=True)
            raise
    print('Local development build' if args.edited else 'Verified dev.607 private.15', sha)


if __name__ == '__main__':
    main()
