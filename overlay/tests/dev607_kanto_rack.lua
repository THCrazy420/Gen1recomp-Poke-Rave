-- Source-only Light FX gesture, history, persistence and rehearsal cue identity.
local root=assert(arg[1]);local modules,cache,screens={},{},{}
local mod={path=root,cache={},content={screens={register=function(_,id,s)screens[id]=s;return true end}}}
function mod:read(n)local f=io.open(root..'/'..n,'rb');if not f then return end;local raw=f:read('*a');f:close();return raw end
function mod.cache:read(k)return cache[k]end
function mod.cache:write(k,v)cache[k]=v;return true end
function mod.cache:delete(k)cache[k]=nil;return true end
local V={mod=mod}
function V.require(n)
 if not modules[n] then modules[n]=assert(loadfile(((arg[2] and (n=="LightFxCueFinder1173" or n=="ShowProgrammingDesk482")) and arg[2].."/" or root.."/lib/")..n..'.lua'))(V) end
 return modules[n]
end
local W,H=1200,675
local noop=function()end;local G={}
for _,id in ipairs({'setColor','rectangle','circle','line','polygon','print','push','pop','origin','setScissor','setShader','setBlendMode','setFont','setLineWidth'}) do G[id]=noop end
function G.newFont(n)return{getWidth=function(_,str)return #tostring(str or'')*n*.54 end,getHeight=function()return n end,setFilter=noop}end
function G.getDimensions()return W,H end
function G.getScissor()return nil end
love={graphics=G,timer={getTime=function()return 3 end},keyboard={isDown=function()return false end},audio={newSource=function()end},filesystem={}}
local M,U,S=V.require('MusicMaker'),V.require('BeatMakerApprovedUI'),V.require('MusicMakerStudio')
assert(S.install())
local total,errors=0,0
local function check(ok,name) total=total+1;if not ok then errors=errors+1;print("FAIL",W,H,name) end end
local function test()
local p=M.newProject{title='Stacked show',template='Empty Project',bpm=120,meter='4/4'}
local tr=M.addTrack(p,'Lead','synth');local pat=M.addPattern(p,tr.id,'Test',16)
local scene=M.addScene(p,'Set',4);scene.patterns[tr.id]=pat.id
M.addNote(p,tr.id,pat.id,{start=0,length=1,pitch=60,velocity=.7});M.placeScene(p,scene.id,0,4)
p.mode='advanced';p.lightshow.cues={}
local game={input={wasPressed=function()return false end},stack={pop=noop}}
local sc=screens[S.SCREEN_ID].new(game);function game.stack:top()return sc end
sc.project=p;sc.transport=M.newTransport(p,{fastPreview=true});sc.tab=11;sc.lightStudioMode='TIMELINE'
for i,kind in ipairs({'laser_burst','color','fog_hit','wash','strobe','blackout'}) do
 assert(M.addLightCue(p,{type=kind,bar=.25,duration=.8,amount=.55,layer=i}))
end
local function draw()assert(S.drawApprovedHostOverlay(game,{width=W,height=H}),U.lastError)end
local function hit(id)
 for _,q in ipairs(sc._approvedOverlay.hits)do if q.id==id then return q end end
end
local function tap(id)
 local o=sc._approvedOverlay
 local q=assert(hit(id),id..' missing at '..W..'x'..H)
 local x=o.ox+(q.x+q.w/2)*o.scale
 local y=o.oy+(q.y+q.h/2)*o.scale
 check(q.x>=0 and q.y>=0 and q.x+q.w<=o.virtualW+1 and q.y+q.h<=o.virtualH+1,'painted bounds '..id)
 check(U.pointer(sc,x,y,o.w,o.h,o.phone)==id,'centre hit '..id)
 if o.phone then sc:touchpressed(5,x,y,0,0,1);sc:touchreleased(5,x,y,0,0,0)
 else sc:mousepressed(x,y,1);sc:mousereleased(x,y,1)end
 draw()
end
draw()
local revision=p._changeSerial
local function press(id)
 function game.input:wasPressed(k) return id==k end
 sc:update(1/60)
 function game.input:wasPressed(k) return false end
 draw()
end
local function currentArea()
 local o=sc._approvedOverlay
 for _,q in ipairs(o.hits)do
  check(q.x>=0 and q.y>=0 and q.x+q.w<=o.virtualW+1 and q.y+q.h<=o.virtualH+1,'inside '..q.id)
 end
end
press('select')
check(sc.lightStudioMode=='PROGRAM'and sc.programPage482==5,'select finder')
currentArea()
press('right')
check(sc._rackFocus=='lightprogram:findAhead','focus finder')
press('a')
press('b')
check(sc.lightStudioMode=='TIMELINE','back finder')
tap('lightfinder1173')
check(sc.lightStudioMode=='PROGRAM'and sc.programPage482==5,'shortcut finder')
press('b')
sc.tab=9;draw()
press('select')
check(sc.fxRackPage1173==1 and sc._rackFocus=='fxrack:track:'..tr.id,'select map')
currentArea()
press('right');press('a')
check(not sc.fxRackPage1173 and sc.fxTargetType=='bus','choose bus')
tap('fxrack:toggle')
tap('fxrack:track:'..tr.id)
check(sc.fxTargetType=='track'and sc.fxTrackIndex==1 and not sc.fxRackPage1173,'choose track')
check(p._changeSerial==revision,'navigation changed song')
tap('fxrack:toggle')
check(not S.approvedAction(sc,'fxrack:track:missing'),'missing id selected')
press('b')
check(not sc.fxRackPage1173,'close map')
for j=1,13 do assert(M.addTrack(p,'Lead '..j,'synth'))end
draw();tap('fxrack:toggle');tap('fxrack:next')
check(sc.fxRackPage1173==2,'paging')
currentArea();tap('fxrack:prev');tap('fxrack:toggle')
print('RACK UI',W,H,total,errors)
end
for _,wh in ipairs({{1200,675},{1024,768},{640,480},{844,390},{390,844},{320,640}})do W,H=unpack(wh);local ok,why=xpcall(test,debug.traceback);if not ok then print('FAILED',W,H,tostring(why));errors=errors+1 end end
assert(errors==0,'Rack Map UI regressions')
