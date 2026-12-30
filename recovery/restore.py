"""Rebuild an exact ZIP for the selected pair using verified local byte ranges.

Run in the unpacked Pass1179 recovery directory. No extra dependencies, unpacking of
the donor or processing of the user's music. Requires Python 3.11 or newer.
"""
from pathlib import Path
import hashlib
import json
import sys

HERE = Path(__file__).resolve().parent
CHUNK = 1024 * 1024

def check(ok, message):
    if not ok:
        raise ValueError(message)

def hashfile(src):
    with src.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def restore(src, out):
    if out.exists():
        raise FileExistsError('Use a new output path')
    spec = json.loads((HERE/'recipe.json').read_text())
    file = hashfile(src)
    plan = next((p for p in spec if p['source']==file), None)
    check(plan is not None,'Requires a complete original ZIP for this pair of versions')
    aux = [HERE/key for key in plan['files']]
    check(len(aux) == 2 and all(x.parent==HERE for x in aux), 'Invalid kit layout')
    for item, digest in zip(aux, plan['sha256'], strict=True):
        check(hashfile(item)==digest, 'Damaged recovery file '+item.name)
    hasher = hashlib.sha256()
    # Never overwrite another file, including a file created in a race.
    with src.open('rb') as source, aux[0].open('rb') as patch, aux[1].open('rb') as tail:
        files = (source, patch, tail)
        with out.open('xb') as output:
            for index, start, end in plan['parts']:
                check(0<=index<=2 and 0<=start<end, 'Bad range')
                reader = files[index]
                reader.seek(start)
                while start<end:
                    data = reader.read(min(CHUNK, end-start))
                    check(len(data)>0, 'Truncated file')
                    output.write(data)
                    hasher.update(data)
                    start += len(data)
    check(hasher.hexdigest()==plan['target'] and hashfile(out)==plan['target'],
          'Reconstruction mismatch. Do not use this output.')
    print('Exact recovery',plan['version'],plan['target'])

if __name__ == '__main__':
    if len(sys.argv)!=3:
        sys.exit("Usage: python restore.py ORIGINAL.zip NEW.zip")
    restore(*map(Path,sys.argv[1:]))
