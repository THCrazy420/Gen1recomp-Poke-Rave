"""Rebuild from a verified full 4.1.0 release, using only local files."""
from pathlib import Path
import argparse, hashlib, json, zipfile
from recovery.restore import hashfile, restore

ROOT=Path(__file__).resolve().parent
BASE='497054fda966ab82e728c16e2dd0f929faab5210a20080563b971d37cb82529e'
TARGET='3a663817d0c466734ddf3db115df28400f37c0f21a7cd6180325510b30771413'

def check(flag, explanation):
    if not flag:
        raise ValueError(explanation)

def build(donor, output, edited=False):
    check(hashfile(donor)==BASE, 'Use the original rave_fx-4.1.0.zip')
    files=ROOT/'overlay'
    rec=ROOT/'recovery'
    with zipfile.ZipFile(rec/'Update-from-410.zip') as changes:
        names=changes.namelist()
        check(len(names)==len(set(names))==40,'Unexpected changed file list')
        for name in names:
            f=files/name
            check(files in f.resolve().parents and f.is_file(), 'Invalid source file '+name)
            if not edited:
                check(f.read_bytes()==changes.read(name),'Edited source requires --edited for a local build')
    if edited:
        with zipfile.ZipFile(donor) as source, zipfile.ZipFile(output,'x',zipfile.ZIP_DEFLATED,compresslevel=4) as out:
            for item in source.infolist():
                if item.filename not in names:
                    out.writestr(item,source.read(item))
            for name in names:
                out.write(files/name,name)
        with zipfile.ZipFile(output) as result:
            check(not result.testzip(),'Local archive error')
        print('Local build with edited files',hashfile(output))
        return
    restore(donor,output)
    check(hashfile(output)==TARGET,'Unexpected build digest')

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('donor',type=Path)
    parser.add_argument('output',type=Path)
    parser.add_argument('--edited',action='store_true',help='Repack modified overlay files for local testing')
    args=parser.parse_args()
    build(args.donor,args.output,args.edited)
