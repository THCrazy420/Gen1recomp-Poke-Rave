-- Controlled LuaJIT checks. Use LuaJIT player_guard.lua MOD_ROOT.
-- File sizes and decoder methods are simulated. No device or disk I/O.
local root = assert(arg[1])
local passed,failed=0,0
local function ck(cond,label)
 if cond then passed=passed+1 else failed=failed+1;print('FAIL '..label) end
end
local function module(name,V) return assert(loadfile(root..'/lib/'..name..'.lua'))(V) end
local pickSize,stage,calls,reads,removes=nil,nil,0,0,0
local fs={
 getInfo=function(k)
  if k=='picked_mod.zip' and pickSize then return {size=pickSize,type='file'} end
 end,
 read=function(k)reads=reads+1;return stage end,
 remove=function(k)removes=removes+1;stage=nil;pickSize=nil end,
 getDirectoryItems=function()return{}end
}
local isMobile=true
package.loaded['src.core.Platform']={detect=function() return {os=isMobile and 'Android' or 'Linux',mobile=isMobile,hasNativePicker=true} end}
package.loaded['src.core.SaveData']={persistenceFs=function()return fs end}
package.loaded['src.import.RomImporter']={chooseMod=function(self)calls=calls+1;self.pickPending=true;return true end}
local store,forgot={},{}
local cache={read=function(_,k)return store[k]end,write=function(_,k,v)store[k]=v;return true end,delete=function(_,k)store[k]=nil;return true end}
local M={forget=function(_,t)forgot[#forgot+1]=t end,choose=function()return {token='empty',items={}} end}
local function custom()return module('CustomMusic',{mod={cache=cache,mediaFolders=M}})end
for _,size in ipairs({64*1024*1024+1,32*1024*1024,0})do
 local C=custom()
 pickSize,stage,calls,reads,removes=size,size==0 and '' or 'partial bytes',0,0,0
 C.importFile()
 ck(calls==0 and not C._pendingImport,'pending shared file protected '..size)
 C.update()
 ck(pickSize==size and reads==0 and removes==0,'pending file not read or removed '..size)
end
do
 local C=custom()
 pickSize,stage,calls,reads,removes=nil,nil,0,0,0
 C.importFile();C.importFile()
 ck(calls==2 and C._pendingImport,'reopen after cancellation')
 pickSize,stage=C.MAX_FILE_BYTES+1,'oversize'
 C.importFile()
 ck(calls==2 and C._pendingImport,'result owned by pending picker')
 ck(not C.update() and not C._pendingImport and removes==1,'oversize result discarded only by owner')
 C.importFile()
 stage='ID3'..string.rep('x',2000);pickSize=#stage
 ck(C.update() and C.importedCount()==1 and removes==2,'normal return')
 isMobile=false;C.linkFolder();C.unlinkFolder()
 ck(#forgot==1 and forgot[1]=='empty','empty folder access released')
 ck(C.importedCount()==1,'locally saved track retained')
end
love={audio={newSource=function()error('unexpected built-in') end}}
local function source()
 local s={playing=true,stops=0,plays=0,position=9,gain=.5}
 function s:isPlaying()return self.playing end
 function s:tell()return self.position end
 function s:play()self.playing=true;self.plays=self.plays+1 end
 function s:stop()self.playing=false;self.stops=self.stops+1 end
 function s:pause()self.playing=false end
 function s:setVolume(x)self.gain=x end
 function s:getVolume()return self.gain end
 function s:getDuration()return 120 end
 return s
end
local function row(t)
 return {title=t,custom=true,folderToken='bank',relativePath=t..'/same.ogg',file='same.ogg',bpm=123,energy=3,family='house',showSeed=100}
end
local function setup(future)
 local n,opened,released=0,0,0
 local prior={row('a'),row('b'),row('c')}
 local C={tracks=function()return n==0 and prior or future end,
  reload=function()n=n+1;return future end,
  newSource=function()opened=opened+1;return source(),{} end,
  releaseLease=function()released=released+1 end}
 local R=module('RaveMusic',{mod={},require=function(k) if k=='CustomMusic'then return C end end})
 R._desired=true;R._lastMaster=1;R._catalogSet='player';R._catalog=prior;R._coldBootPrepared=true
 R._setMode='random';R._level=1;R._serial=4;R._playAge=9;R._syncTime=9
 R._src,R._track,R._index=source(),prior[1],1
 R._nextSrc,R._nextTrack,R._nextIndex=source(),prior[2],2
 R._nextSrc.gain=.7;R._src.gain=.2
 R._sourceLeases[R._nextSrc]={};R._sourceLeases[R._src]={}
 R._nextAge=4;R._nextSync=4;R._transitionMix=.75;R._transitionPlan={span=7}
 return R,R._src,R._nextSrc,function()return n,opened,released end
end
do
 local R,a,b,counts=setup({row('c'),row('a')})
 local vis,_,serial=R.showVisualSync()
 ck(vis.title=='b','audible incoming owns picture')
 R.reloadCustomMusic()
 ck(a.playing and R._src==a and R._index==2 and R._lastIndex==2,'outgoing retained and remapped')
 ck(not b.playing and b.stops==1 and not R._nextSrc and not R._nextTrack,'removed incoming retired')
 ck(R._nextAge==0 and R._nextSync==0 and R._transitionMix==0 and not R._transitionPlan,'timing cleared')
 local t,_,s=R.showVisualSync()
 ck(t.title=='a' and s>serial,'withdrawn visual owner gets a distinct epoch')
 local n,o,r=counts();ck(n==1 and o==0 and r==1,'no new source or leaked lease')
end
do
 local R,a,b=setup({row('b'),row('c'),row('a')})
 R.reloadCustomMusic()
 ck(R._src==a and R._nextSrc==b and R._index==3 and R._nextIndex==1 and R._transitionMix==.75,'both held after reorder')
 ck(#R._bag==1 and R._bag[1]==2,'incoming already in use not queued twice')
 ck(R._setPosition==2 and R._setTotal==3,'set position accounts for both decks')
 ck(#R._activeCatalogForTest('mixed_shuffle')==3,'player-only collection deduplicated')
end
do
 local R,a,b,counts=setup({row('c')})
 R.togglePause()
 R.reloadCustomMusic()
 R.update(.1,'RAVE',1,true,'shuffle',{catalogSet='player',setBuilder='random'})
 local n,o,r=counts()
 ck(R.isPaused() and a.stops==1 and b.stops==1 and not R._src and o==0 and r==2,'rescan cannot auto-start while paused')
 R.togglePause()
 ck(R._src and R._src.playing and not R.isPaused() and R._track.title=='c','explicit Play starts surviving entry')
end
do
 local R,a,b,counts=setup({})
 R.setMenuPause529(true);R.setBeatMakerOpen(true)
 R.reloadCustomMusic();R.reloadCustomMusic()
 R.setMenuPause529(false)
 ck(counts()==0 and not a.playing and not b.playing,'nested hold prevents refresh')
 R.setBeatMakerOpen(false)
 local n,o,r=counts()
 ck(n==1 and o==0 and r==2 and not R._src and not R._nextSrc,'last release reconciles once')
 ck(a.plays==0 and b.plays==0,'removed sources never resume')
end
print('Player Music ownership',passed,'pass',failed,'fail')
assert(failed==0)
