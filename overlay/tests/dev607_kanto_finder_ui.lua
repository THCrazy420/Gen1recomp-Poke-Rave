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
local function enter()
 if hit('lightworktab1015:PROGRAM') then tap('lightworktab1015:PROGRAM')
 else
  for _=1,8 do if sc.lightStudioMode=='PROGRAM' then break end;tap('lightstudiomode') end
 end
 assert(sc.lightStudioMode=='PROGRAM')
end
local undo,revision=#p.undo,p._changeSerial
enter()
for i=1,4 do tap('lightprogram:page') end
assert(sc.programPage482==5)
for _,action in ipairs(sc._showProgramming482.actions[5]) do
 local id='lightprogram:'..action[1]
 local o=sc._approvedOverlay
 local q=assert(hit(id),id)
 local x=o.ox+(q.x+q.w/2)*o.scale
 local y=o.oy+(q.y+q.h/2)*o.scale
 check(q.x>=0 and q.y>=0 and q.x+q.w<=o.virtualW+1 and q.y+q.h<=o.virtualH+1,'inside '..id)
 check(U.pointer(sc,x,y,o.w,o.h,o.phone)==id,'owns '..id)
end
tap('lightprogram:findAhead')
tap('lightprogram:findFilter')
tap('lightprogram:findAll')
local a=sc.lightCueIndex
tap('lightprogram:cue')
check(sc.lightCueIndex~=a,'next cue')
tap('lightprogram:findPrev')
check(sc.lightCueIndex==a,'previous cue')
tap('lightprogram:findFrame')
check(sc.lightStudioMode=='TIMELINE','frame')
enter()
tap('lightprogram:findInspect')
check(sc.lightStudioMode=='INSPECT','inspect')
check(p._changeSerial==revision and #p.undo==undo,'no mutation')
local wanted=p.lightshow.cues[sc.lightCueIndex]
tap('lightstudio:mute')
check(wanted.muted==true and #p.undo==undo+1,'actual inspector edit')
assert(S.approvedAction(sc,'gridundo'));draw()
check(not M.lightCueById(p,wanted.id).muted,'actual undo')
print('FINDER UI',W,H,total,errors)
end
for _,wh in ipairs({{1200,675},{1024,768},{640,480},{844,390},{390,844},{320,640}})do W,H=unpack(wh);local ok,why=xpcall(test,debug.traceback);if not ok then print('FAILED',W,H,tostring(why));errors=errors+1 end end
assert(errors==0,'Cue Finder UI regressions')
