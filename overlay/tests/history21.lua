-- Poke DAW. Exercise the shipped model against an isolated memory cache.
-- usage: lua tests/history21.lua /mod/root [control]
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
local p=M.newProject{title='Live state',template='Festival House'}
p=assert(M._guardedProjectMigration(p)) -- normalize legacy defaults before comparing round trips
p.undo={};p.redo={}
local rawKey=M.PROJECT_ROOT..p.id..'.lua'
local function state(q)
 return assert(M._guardedSerialize({q.title,q.tracks,q.bpm,q.arrangement,q.scenes,q.lightshow,q.master,q.buses,q.tempoAutomation,q.audioClips}))
end
local function measure(label,fn)
 collectgarbage('collect')
 collectgarbage('stop')
 local before=collectgarbage('count')
 local start=os.clock()
 local ok,msg=pcall(fn)
 local dt=(os.clock()-start)*1000
 local growth=collectgarbage('count')-before
 collectgarbage('restart')
 assert(ok,msg)
 print(('%s\t%.2f KiB allocated\t%.3f CPU ms'):format(label,growth,dt))
end
for n=1,64 do
 M.beginEdit(p,'edit '..n)
 p.title='Edit '..n;p.tracks[1].volume=n/100
end
local before=state(p)
local first=p.undo[1]
measure('65th edit',function()M.beginEdit(p,'another')end)
p.title='Another title';p.tracks[1].volume=.99
local after=state(p)
measure('Undo',function()assert(M.undo(p)) end)
check(state(p)==before,'undo restores song')
measure('Redo',function()assert(M.redo(p)) end)
check(state(p)==after,'redo restores song')
measure('Primary save',function()assert(M.save(p,true))end)
local saved=disk[rawKey]
print('save bytes',#saved)
local loadOK,q=pcall(M.load,p.id)
check(loadOK and q and state(q)==after and #q.undo==0 and #q.redo==0,'cold reload current song')
check(not saved:find('edit 37',1,true),'stale edit names absent from primary')
check(#p.undo==64 and p.undo[1]~=first,'64-entry in-memory history retained')
local signature=assert(M.exportMidiData(p))
local undo=p.undo[1]
assert(M.beginGesture(p,'cancel on full stack'))
p.bpm=88
assert(M.cancelGesture(p))
check(#p.undo==64 and p.undo[1]==undo,'full undo ring restored')
check(#p.redo==0,'cancelled changes never appear in redo')
check(not p.dirty,'cancel does not dirty saved content')
check(after==state(p) and M.exportMidiData(p)==signature,'cancel exact content and MIDI')
assert(M.undo(p))
local redo=p.redo[1]
local owner={}
assert(M.beginGesture(p,'cancel after undo',owner));p.title='accidental edit'
check(not M.endGesture(p,{}),'owner mismatch')
assert(M.cancelGesture(p))
check(#p.redo==1 and p.redo[1]==redo,'cancel preserves earlier redo')
check(M.redo(p) and state(p)==after,'redo follows surviving branch')
local previous=state(p)
check(not M.cancelGesture(p) and state(p)==previous,'duplicate cancel cannot undo committed edit')
local g=M.newProject{title='Before drag',template='Empty Project'}
assert(M.save(g,true))
assert(M.beginGesture(g,'Drag fader'))
g.title='Temporary'
check(not M.autosave(g,M.AUTOSAVE_SECONDS+1) and M.load(g.id).title=='Before drag','autosave never commits a partial drag')
assert(M.cancelGesture(g))
check(M.load(g.id).title=='Before drag' and g.title=='Before drag','cancel leaves disk and editor in agreement')
local g2=M.newProject{title='Open grid',template='Empty Project'}
M.beginEdit(g2,'earlier edit');g2.title='Second'
assert(M.undo(g2))
local existing=g2.redo[1]
assert(M.applyGridEdit(g2,'Grid stroke',function() M.beginEdit(g2,'field');g2.title='Third';return true end,true))
assert(M.cancelGesture(g2))
check(g2.redo[1]==existing and g2.title=='Open grid' and M.redo(g2) and g2.title=='Second','open grid cancel preserves previous redo')
local x=M.newProject{title='Cycle test',template='Empty Project'}
x.loop.nested={undo='valid nested data',redo='preserved'}
M.beginEdit(x,'nested')
x.loop.nested.undo='changed'
check(M.undo(x) and x.loop.nested.undo=='valid nested data','only root history excluded')
x.nested=x
check(not M.save(x,true),'cyclic song rejected')
x.nested=nil
local current=M.newProject{title='Identity',template='Empty Project'}
M.beginEdit(current,'First');current.title='Finished';assert(M.save(current,true))
local advanced=current._saveRevision
assert(M.undo(current))
check(current._saveRevision==advanced,'undo never rewinds saved revision')
local live=M.newProject{title='Auto',template='Empty Project'}
M.beginEdit(live,'One');live.title='Auto 2';assert(M.autosave(live,M.AUTOSAVE_SECONDS+1))
check(M.load(live.id).title=='Auto 2' and M.recover(live.id).title=='Auto 2','autosave and recovery keep changes')
print('checks',checks,'failures',errors)
if not control then assert(errors==0) end
