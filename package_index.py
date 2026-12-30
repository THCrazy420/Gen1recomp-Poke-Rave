"""Repackage the verified public archive without touching the runtime or its manifest."""
import hashlib
import json
from pathlib import Path
import zipfile

SOURCE = Path('source.zip')
OUTPUT = Path('rave_fx-4.1.0.zip')
SOURCE_HASH = '497054fda966ab82e728c16e2dd0f929faab5210a20080563b971d37cb82529e'

def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()

def omit(name):
    return name.startswith('tests/')

if sha(SOURCE) != SOURCE_HASH:
    raise SystemExit('Original installer has changed')
with zipfile.ZipFile(SOURCE) as original:
    manifest = json.loads(original.read('manifest.json'))
    assert (manifest['id'], manifest['version'], manifest['api'], manifest['games']) == ('rave_fx', '4.1.0', 2, ['red','blue','yellow','gold','silver','crystal'])
    files = [info for info in original.infolist() if not info.is_dir() and not omit(info.filename)]
    with zipfile.ZipFile(OUTPUT, 'x') as out:
        for entry in files:
            info = zipfile.ZipInfo(entry.filename, entry.date_time)
            info.external_attr = entry.external_attr
            out.writestr(info, original.read(entry), zipfile.ZIP_DEFLATED, 9)
    with zipfile.ZipFile(OUTPUT) as packed:
        assert len(files) == 2662 and packed.namelist() == [i.filename for i in files]
        for entry in files:
            if packed.read(entry.filename) != original.read(entry):
                raise SystemExit(f'Unexpected change in {entry.filename}')
print(sha(OUTPUT), OUTPUT)
