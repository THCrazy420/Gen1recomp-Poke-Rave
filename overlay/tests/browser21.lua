-- Poke DAW. Exercise the shipped model against an isolated memory cache.
-- usage: lua tests/browser21.lua /mod/root [control]
local root=assert(arg[1])
local control=arg[2]=='control'
local disk,cache,mod,mods={},{},{},{}
function cache:read(k)return disk[k]end
function cache:write(k,v)disk[k]=v;return true end
function cache:delete(k)disk[k]=nil;return true end
mod.path=root;mod.cache=cache
function mod:read(name)
 local f=io.open(root..'/'..name,'rb');if f then local r=f:read('*a');f:close();return r end
end
local V={mod=mod}
function V.require(n)
 if not mods[n] then mods[n]=assert(loadfile(root..'/lib/'..n..'.lua'))(V) end
 return mods[n]
end
local M=V.require('MusicMaker')
local checks,errors=0,0
local function check(ok,why)
 checks=checks+1
 if not ok then errors=errors+1;print('FAIL '..why) end
end
local p=M.newProject{title='Bundled',template='Festival House'}
local first=assert(M.exportProjectPackage(p))
local midi=assert(M.exportMidiData(p))
p.title='Overlay'
local second=assert(M.exportProjectPackage(p))
local dir=M.PROJECT_IMPORT_DIR
local bundled=dir..'/Song.PRBEAT'
local files={[bundled]=first,[dir..'/Track.MIDI']=midi}
local touched={}
mod.assets={list=function(self,d)assert(d==dir);return {'Song.PRBEAT',false,'Track.MIDI','Song.PRBEAT',{},'../evil.mid','sub/bad.mid','a\\b.mid','/absolute.mid','tmp.mid.part0001','x\ty.mid','other.txt','C:read.mid'}end}
function mod:read(path)touched[path]=true;return files[path] end
check(#M.listProjectFiles()==2,'only two valid bundled assets')
check((M.inspectProjectFile(bundled)or{}).title=='Bundled','bundled package')
check((M.inspectProjectFile(dir..'/Track.MIDI')or{}).kind=='midi','bundled MIDI')
check(M.importProjectFile(dir..'/Track.MIDI')~=nil,'real MIDI import')
local export='exports/PokeRaveProjects/Copy.PRBEAT'
local overlay={[bundled]=second,[dir..'/Take.mid']=midi,[export]=second}
love={filesystem={read=function(path)touched[path]=true;return overlay[path]end,getDirectoryItems=function(path)if path==dir then return {false,'Song.PRBEAT','Take.mid',14}end return {'Copy.PRBEAT','Copy.PRBEAT'}end}}
disk[M.PROJECT_EXPORT_INDEX_KEY]=export..'\tExport\n../unsafe.prbeat\tbad\n'
check(#M.listProjectFiles()==4,'merged overlay, packaged content and indexed exports')
check((M.inspectProjectFile(bundled)or{}).title=='Overlay','overlay wins')
check((M.inspectProjectFile(export)or{}).title=='Overlay','export reopens')
check((M.inspectProjectFile(dir..'/Take.mid')or{}).kind=='midi','overlay MIDI')
disk[export]=first
check((M.inspectProjectFile('mod_cache/rave_fx/'..export)or{}).title=='Bundled','explicit cache wins')
for _,path in ipairs({dir..'/sub/Name.PRBEAT',dir..'/../Name.PRBEAT',dir..'/secret.txt',dir..'/C:Name.mid'})do
 check(not M.inspectProjectFile(path) and not touched[path],'unsafe read blocked '..path)
end
mod.assets=nil;mod.list=function()return {'Track.MIDI'}end
check(#M.listProjectFiles()==4,'legacy list alias')
print('checks',checks,'failures',errors)
if not control then assert(errors==0)end
