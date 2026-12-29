-- Poke DAW. Exercise the shipped model against an isolated memory cache.
-- usage: lua tests/freeze21.lua /mod/root [control]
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
local function song()
 local p=M.newProject{title='Freeze and takes',template='Festival House'}
 local tr=p.tracks[1];local pat=tr.patterns[1]
 p.arrangement={};p.scenes={}
 local scene=assert(M.addScene(p,'Loop',1));scene.patterns[tr.id]=pat.id
 assert(M.placeScene(p,scene.id,0,1))
 local lane=pat.lanes[1]
 lane.steps[1]={on=true,velocity=.8,nudge=0,pitch=0,retrigger=1,length=1,probability=1}
 return p,tr,pat,lane
end
local wav=assert(mod:read('assets/sounds/music_maker/drums/kicks/kick_festival_01.wav'))
local ref=assert(M.importUserSample('Test asset.wav',wav))
local p,tr,pat,lane=song()
lane.sample=ref
local take=assert(M.captureTake(p,tr.id,pat.id,'PADS','Alternate'))
lane.sample='drums/kicks/kick_festival_01.wav'
check(M.projectUserSamples(p)[1]==ref,'take-only sample belongs to project')
local pkg=assert(M.exportProjectPackage(p))
check(M.inspectProjectData(pkg).embeddedAssets==1,'export includes take-only sample')
local oldDisk=disk;disk={}
local cold,why,report=M.importProjectData(pkg,{copy=true})
check(cold and report.restoredAssets==1,'fresh-store take import restores PCM')
if cold then assert(M.applyTake(cold,take.id));check(#M.missingAssets(cold)==0,'apply restored take finds its audio')end
-- A destination can have different bytes at exactly the same path.
disk={}
local alternate=assert(mod:read('assets/sounds/music_maker/drums/snares/snare_01.wav'))
assert(M.importUserSample('Test asset.wav',alternate)==ref)
local aliased,why,receipt=M.importProjectData(pkg,{copy=true})
check(aliased and receipt.remappedAssets==1 and aliased.takes[1].state.lanes[1].sample~=ref,'take collision remaps stored lane')
if aliased then
 assert(M.applyTake(aliased,take.id))
 check(#M.missingAssets(aliased)==0 and aliased.tracks[1].patterns[1].lanes[1].sample~=ref,'alternate stays linked after applying')
end
disk=oldDisk
local legacy=assert(M._guardedSerialize({kind='POKE_RAVE_PRBEAT',packageVersion=3,embedsMasterReferenceAndZones=true,project=p,embeddedAssets={}}))
check(M.importProjectData(legacy,{copy=true}),'older v3 package with no take audio still opens')
local broken=assert(M._guardedSerialize({kind='POKE_RAVE_PRBEAT',packageVersion=3,embedsMasterReferenceAndZones=true,embedsTakeSources=true,project=p,embeddedAssets={}}))
check(not M.importProjectData(broken,{copy=true}),'new package must embed claimed take audio')
local deleted,reason=M.deleteUserSample(ref,p)
check(not deleted and reason:match('used'),'take-only audio protected from accidental deletion')
if deleted then ref=assert(M.importUserSample('Test asset.wav',wav)) end
p,tr,pat,lane=song();lane.sample=ref
local pid=pat.id
local ok,key=M.freezeTrack(p,tr.id)
assert(ok,key)
local valid,why=M.validate(p)
check(valid,'freeze preserves scene pattern links / '..tostring(why))
check(M.projectUserSamples(p)[1]==ref,'freeze source remains a project dependency')
local saved,msg=M.save(p,true)
check(saved,'frozen save / '..tostring(msg))
if saved then
 local q,e=M.load(p.id)
 check(q and q.tracks[1].frozen and q.tracks[1].freezeSource.patterns[1].id==pid,'cold load frozen song / '..tostring(e))
 if q then
  local out,errorText=M.render(q,{path='music_maker/test/frozen.wav',cacheKey='music_maker/test/frozen.wav',cacheOnly=true,noAttach=true})
  check(out and out.frames>0 and out.peak>0,'cold frozen render / '..tostring(errorText))
 end
 local songPackage,err=M.exportProjectPackage(p)
 check(songPackage and M.inspectProjectData(songPackage).embeddedAssets==1,'frozen transport embeds editable audio / '..tostring(err))
 if songPackage then
  local old=disk;disk={}
  local imported,err,report=M.importProjectData(songPackage,{copy=true})
  check(imported and report.restoredAssets==1 and report.missingAssets==0,'portable project no donor cache required / '..tostring(err))
  check(imported and not imported.tracks[1].frozen and imported.tracks[1].patterns[1].id==pid,'portable version has exact editable source')
  disk=old
 end
 local export=assert(M.newProjectExportJob(p,{}))
 for i=1,1000 do local s=export:update(4);if s=='done' or s=='error' then break end end
 local path=export.result and export.result.path
 local bytes=path and disk[path:gsub('^mod_cache/rave_fx/','')]
 local fresh=disk;disk={}
 local restored,why,receipt=M.importProjectData(bytes,{copy=true})
 check(restored and receipt.restoredAssets==1 and receipt.missingAssets==0 and not restored.tracks[1].frozen,'async portable copy transfers full frozen source / '..tostring(why))
 disk=fresh
 local remembered=tr.freezeSource.patterns[1].id
 tr.freezeSource.patterns[1].id='unrelated'
 check(not M.validate(p),'nonexistent frozen pattern still rejected')
 tr.freezeSource.patterns[1].id=remembered
 check(tr.frozen and #tr.patterns==0 and tr.freezeCache==key,'export does not mutate live frozen state')
end
assert(M.unfreezeTrack(p,tr.id))
local ok2,key2=M.freezeTrack(p,tr.id)
check(ok2 and key~=key2,'refreeze does not overwrite earlier undo audio')
p,tr,pat,lane=song()
local oldUndo=#p.undo;local oldSerial=p._changeSerial
local original=M.render;M.render=function()return nil,'forced render failure' end
local rendered,why=M.freezeTrack(p,tr.id)
M.render=original
check(not rendered and #p.undo==oldUndo and oldSerial==p._changeSerial and not tr.frozen,'failed freeze does not consume undo or mutate project')
p,tr,pat,lane=song()
p.tracks[2].solo=true
local job=assert(M.newFreezeTrackJob(p,tr.id))
for i=1,512 do local s=job:update(8);if s=='done' or s=='error' then break end end
check(job.state=='done' and p.tracks[2].solo and M.validate(p),'async freeze isolates other solos / '..tostring(job.error))
print('checks',checks,'failures',errors)
if not control then assert(errors==0) end
