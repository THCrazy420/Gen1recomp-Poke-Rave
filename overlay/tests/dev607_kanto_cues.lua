-- Usage: luajit tests/dev607_kanto_cues.lua <extracted root> [overlay directory]
-- Exercises actual desk dispatch, project/undo, meter changes and source clock.
local root,overlay=assert(arg[1]),arg[2]
local loaded,cache={},{}
local V={mod={path=root,cache={}}}
function V.mod.cache:read(k) return cache[k] end
function V.mod.cache:write(k,v) cache[k]=v;return true end
function V.mod.cache:delete(k) cache[k]=nil;return true end
function V.require(n)
 if not loaded[n] then
  local path=(overlay and (n=='ShowProgrammingDesk482' or n=='LightFxCueFinder1173')) and overlay or (root..'/lib')
  loaded[n]=assert(loadfile(path..'/'..n..'.lua'))(V)
 end
 return loaded[n]
end
local M=V.require('MusicMaker')
local D=V.require('ShowProgrammingDesk482')
local clock=V.require('LightFxSourceClock971')
local p=M.newProject{title='Finder long show',template='Empty Project',bpm=120,meter='4/4'}
local build=M.addScene(p,'Lift',4)
local drop=M.addScene(p,'Arrival',4)
M.placeScene(p,build.id,0,4)
M.placeScene(p,drop.id,4,4)
M.placeScene(p,drop.id,124,4)
p.tempoAutomation={{bar=3,bpm=60},{bar=8,bpm=120}}
p.meterAutomation={{bar=3,meter='3/4'},{bar=8,meter='4/4'}}
local start=M.secondsAtBar(p,4)
assert(start==9 and M.secondsAtBar(p,3)==6)
local function add(id,bar,dur,kind)
 local c=assert(M.addLightCue(p,{id=id,bar=bar,duration=dur,type=kind or 'color',amount=.4}))
 return c
end
local miss=add('boundary',3,3)
local tail=add('tail',3.5,1.6,'fog')
local active=add('active',4,1.5,'blackout')
local muted=add('muted',4.1,1,'wash')
assert(M.setLightCueMuted(p,'muted',true))
assert(M.setLightCueLock(p,'active',true))
local flash=add('flash',5,.15,'strobe')
local nextSection=add('exclude',8,1)
local last=add('closing',127,1,'cloud')
local calls=0
local function never() calls=calls+1;error('Playback or project state modified') end
local t={project=p,state='playing',tell=function()return start end,seek=never,pause=never,play=never}
local sc={approvedTab='LIGHTSHOW',lightStudioMode='PROGRAM',transport=t,project=p,lightCueIndex=1}
local function doIt(key)
 return D.action(sc,key,M,{},clock,{},never)
end
local function act(key) assert(doIt(key),key..' '..tostring(sc.status)) end
local function shown(n,str)
 local rows=D.describe(sc,M,clock)
 assert(rows[n]:find(str,1,true),rows[n]..' / expected '..str)
end
local function is(id) assert(p.lightshow.cues[sc.lightCueIndex].id==id,id) end
local revision=p._changeSerial
local undo=#p.undo
for i=1,4 do act('page') end
assert(sc.programPage482==5)
shown(1,'Whole song');shown(2,'1 / 7')
act('findAhead');shown(1,'Lift');shown(2,'1 / 2')
act('findAhead');shown(1,'Arrival');shown(2,'1 / 4');is('tail')
act('findFilter');shown(2,'Tails');shown(2,'1 / 1');is('tail')
act('findFilter');shown(2,'Locked');is('active')
act('findFilter');shown(2,'Muted');is('muted')
act('findFilter');shown(2,'Flash');is('flash')
act('findFilter');shown(2,'Orphaned');shown(2,'0 / 0')
assert(not doIt('findInspect') and not doIt('findFrame'))
act('findFilter');shown(2,'All')
act('findNow');shown(1,'9.000');shown(2,'1 / 2');is('tail')
act('cue');is('active')
act('findPrev');is('tail');act('findPrev');is('active')
act('findFrame');assert(sc.lightCanvasPage==2 and sc.lightStudioMode=='TIMELINE')
sc.lightStudioMode='PROGRAM'
act('findAll');act('findBack');shown(1,'B125');is('closing')
act('findFrame');assert(sc.lightCanvasPage==2 and sc.lightScroll<=127 and sc.lightScroll+16>127)
sc.lightStudioMode='PROGRAM';act('findInspect');assert(sc.lightStudioMode=='INSPECT')
assert(#p.undo==undo and p._changeSerial==revision and calls==0)
sc.lightStudioMode='PROGRAM'
assert(M.editLightCue(p,'closing',{bar=2}))
assert(not doIt('findInspect'));shown(1,'Show changed')
assert(M.undo(p));assert(not doIt('findInspect'));act('findRefresh')
act('findBack');is('closing');act('findAhead');is('boundary')
act('findFrame');assert(sc.lightCanvasPage==1 and sc.lightScroll>=0)
sc.lightStudioMode='PROGRAM'
assert(M.save(p,true));local p2=assert(M.load(p.id));sc.project=p2
assert(not doIt('findInspect'));act('findRefresh')
sc.project=p;act('findRefresh');act('page');assert(sc.programPage482==1)
local original=p.lightshow.cues
p.lightshow.cues={{id='dup',type='wash',duration=.5,bar=0},{id='dup',type='wash',duration=.5,bar=1},{id='',type='fog',duration=2,bar=1},{id='valid',type='fog',duration=.5,bar=1}}
sc.programPage482=4;act('page');shown(2,'3 skipped');is('valid');act('findInspect')
assert(sc.lightStudioMode=='INSPECT');sc.lightStudioMode='PROGRAM'
p.lightshow.cues={};act('findRefresh');shown(2,'0 / 0');assert(not doIt('findInspect'))
p.lightshow.cues=original
-- Missing audio clock must not be interpreted as bar one.
t.tell=function()return nil end
act('findRefresh');assert(not doIt('findNow'));shown(1,'Whole song')
sc.programPage482=4
assert(not doIt('owner') and not doIt('background') and not doIt('beam'));shown(2,'CLOCK UNAVAILABLE')
sc.programPage482=3
assert(not doIt('newmark'))
local marker=M.addMarker(p,2,'Ad lib','timing_VOCALS')
local saved=p._changeSerial
local before=#p.undo
local H={beginKeyboard=function(_,label,initial,cb)cb('nan')end}
assert(D.action(sc,'movemark',M,H,clock,{},never));assert(marker.bar==2)
sc.programPage482=1;sc.lightCueIndex=1
assert(D.action(sc,'stretch',M,H,clock,{},never))
assert(before==#p.undo and p._changeSerial==saved and calls==0)
-- Maximum supported density. Describing an already-open page must never
-- reconstruct timings or repeatedly rescan all 2,048 cues.
local cues={}
for i=1,2048 do cues[i]={id='q'..i,type='fog',bar=(i-1)/16,duration=.25} end
p.lightshow.cues=cues;sc.programPage482=4;act('page');shown(2,'1 / 2048')
local seconds=M.secondsAtBar
M.secondsAtBar=never
for i=1,120 do D.describe(sc,M,clock) end
M.secondsAtBar=seconds
act('findPrev');is('q2048');act('cue');is('q1')
assert(calls==0)
print('PASS · Cue Finder · 128 bars / tempo and meter / 2048 cues / stale IDs / no transport or mutation')
