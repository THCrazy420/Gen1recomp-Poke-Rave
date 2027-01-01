-- Phrase treatments for the existing professional installation. No extra
-- timers, movement owners, textures or map objects. In light-only operation
-- a beam fixture presents its luminous face or pools, never a ray.
local M={}
local abs,sin,cos,sqrt,max,min,floor=math.abs,math.sin,math.cos,math.sqrt,math.max,math.min,math.floor
local tau=math.pi*2
local function unit(x)return min(1,max(0,x)) end
local function ease(x)x=unit(x);return x*x*(3-2*x) end
local function window(x)return ease(1-abs(x)) end
local function valid(x)return type(x)=='number' and x==x and abs(x)<1e7 end
local function wave(x)return .5-.5*cos(tau*x) end
local function ring(x,y,u)return window((sqrt(x*x+y*y)-u)*2.35) end

-- These names denote independent spatial / temporal functions. Coordinates are
-- local to a bank's fixed footprint. Every mask only attenuates the current
-- cue and leaves the owning dimmer, palette and alpha cap downstream.
local looks={
 {'Wash bloom',function(x,y,u,o)return 1-ease((abs(x)+.18*abs(y)-.12-o)*1.6) end},
 {'Turning petals',function(x,y,u)
   local r=x*x+y*y
   if r<.001 then return .48 end
   local q=(x*x-y*y)*cos(tau*u)+2*x*y*sin(tau*u)
   return q*q/(r*r)
 end},
 {'Missing beat',function(x,y,u)
   if x>.18 and x<.55 then return window((u-.815)*7) end
   return window((x+1.48-4.48*min(.66,u))*1.95)
 end},
 {'Spotlight duet',function(x,y,u)
   local a=ease(u*2.5);local b=ease((u-.47)*2.5)
   return max(window((x+.83-a)*1.94)*(1-ease((u-.4)*7)),window((x-.83+b)*1.94)*ease((u-.43)*6))
 end},
 {'Shadow sweep',function(x,y,u)return 1-window((x+1.35-2.70*wave(u))*1.55) end},
 {'Rising curtain',function(x,y,u)return window((y+1.6-3.2*u+.28*cos(3*x))*1.18) end},
 {'Prism split',function(x,y,u)return window((abs(x)-.91*wave(u)) *2.4) end},
 {'Mirror flecks',function(x,y,u)
   local a=wave(.46*x+.29*y-u)
   local b=wave(.81*y-.52*x+.75*u)
   return max(a*a*a*b,b*b*b*(1-a))
 end},
 {'Ribbon cascade',function(x,y,u)return wave(y*.46+abs(x)*.28+u) end},
 {'Tunnel echo',function(x,y,u)return max(ring(x,y,1.75*u),.56*ring(x,y,1.75*u-.62)) end},
 {'Bass recoil',function(x,y,u,o)return window((abs(x)+abs(y)*.42-o*1.20)*1.92) end},
 {'Reverse ripple',function(x,y,u)return ring(x,y,1.48*(1-u)) end},
 {'Cross dissolve',function(x,y,u)
   local a=window((x+y)*1.16);local b=window((x-y)*1.16)
   return a+(b-a)*wave(u)
 end},
 {'Folded wings',function(x,y,u)return wave(abs(x)*.48+y*y*.26-u) end},
 {'Venetian fade',function(x,y,u)return wave(x*.86+u+.14*y) end},
 {'Pendulum',function(x,y,u)return window((x-.84*sin(tau*u)) *1.42) end},
 {'Diamond iris',function(x,y,u)return window((abs(x)+abs(y)-1.55*wave(u))*1.41) end},
 {'Counterpoint',function(x,y,u)return wave(x*.39+y*.39+(x<0 and u or -u)) end},
 {'Moving horizon',function(x,y,u)return ease((.53*cos(tau*u)+.42-y)*1.09) end},
 {'Scatter and collect',function(x,y,u)return wave((x*x+y*y)*(.8-.6*wave(u))+.2*x+.27*y-u) end},
 {'Tilted wash',function(x,y,u)return ease(.5+.70*(x*cos(tau*u)+y*sin(tau*u))) end},
 {'Spiral aperture',function(x,y,u)
   local r=sqrt(x*x+y*y)
   if r<.001 then return .55 end
   local a=tau*(r*.52-u)
   return .5+.5*(x*cos(a)+y*sin(a))/r
 end},
 {'Chasing shadows',function(x,y,u)return 1-window((x-.88*sin(tau*u)-.25*y)*2) end},
 {'Amber afterimage',function(x,y,u)
   local p=x+1.3-3.22*u
   return max(window(p*2.25),.52*window((p+.68)*2.12))
 end}
}
M.looks=looks
-- Each row ranks a different interpretation of the same musical function.
-- Ordering is Headliner, Architect, Cinematic, Bass, Dream, Underground, Chaos.
local intent={
 gentle={1,17,19,11,2,21,14},release={14,17,1,11,10,7,20},
 solo={4,2,4,16,4,16,18},['break']={5,13,19,5,12,5,23},
 groove={3,15,16,3,9,3,18},open={6,7,21,10,6,15,20},
 pressure={7,17,12,11,14,23,13},dialogue={4,13,24,18,16,4,18},
 recall={24,10,19,11,22,15,8},answer={9,18,6,24,14,23,13},
 space={19,12,5,21,22,5,8},flow={9,22,21,20,2,24,8}
}
local fallback={intro='open',verse='groove',build='pressure',pre_drop='pressure',
 breakdown='break',fake_drop='space',drop='answer',finale='recall',transition='flow'}
local column={headliner=1,laser_architect=2,cinematic=3,bass_destroyer=4,trance_dream=5,underground=6,chaos=7}
local family={
 floor_led_grids=true,star_curtains=true,meteor_lights=true,prism_heads=true,searchlights=true,
 followspots=true,silhouette_lighting=true,architectural_uplight=true,spatial_pixel_tubes=true}
M.family=family
function M.usable(id,opts,noFloor,noWall)
 if not family[id] then return false end
 if (id=='followspots' or id=='floor_led_grids') and (noFloor or (opts.physicalContext552 and not opts.surface)) then return false end
 if id=='architectural_uplight' and (noWall or (opts.physicalContext552 and not opts.facade)) then return false end
 if id=='silhouette_lighting' and (noWall or (opts.physicalContext552 and not opts.landmark)) then return false end
 return true
end
-- One foreground nomination and one high counterline inside the old
-- slot cap. Elevation is world-fixed and independent of camera movement.
local curtain,prism,sky='star_curtains','prism_heads','searchlights'
local floorLED,spot,wall='floor_led_grids','followspots','architectural_uplight'
local silhouette,meteor='silhouette_lighting','meteor_lights'
local lead={
 gentle={curtain,prism,silhouette,floorLED,curtain,wall,meteor},
 release={sky,prism,curtain,floorLED,sky,floorLED,meteor},
 solo={spot,prism,spot,spot,spot,silhouette,prism},
 ['break']={curtain,prism,silhouette,wall,curtain,wall,spot},
 groove={floorLED,prism,spot,floorLED,curtain,wall,meteor},
 open={sky,prism,silhouette,floorLED,curtain,wall,meteor},
 pressure={sky,prism,spot,floorLED,curtain,silhouette,prism},
 dialogue={spot,prism,spot,floorLED,spot,wall,meteor},
 recall={curtain,floorLED,silhouette,floorLED,curtain,spot,meteor},
 answer={meteor,prism,curtain,floorLED,sky,wall,meteor},
 space={sky,prism,silhouette,spot,curtain,wall,meteor},
 flow={curtain,prism,spot,floorLED,curtain,silhouette,meteor}
}
local upper={sky,prism,curtain,prism,curtain,sky,prism}
local elevated={[prism]=true,[curtain]=true,[sky]=true}
function M.priority(id,d,lead,solo)
 local top=upper[column[d]]
 if not lead then return 0 end
 if solo and not elevated[lead] then lead=top end
 if id==lead then return 3.1 end
 if not elevated[lead] and id==top then return 2.65 end
 return 0
end
local veto={manual=true,authored=true,safety=true,user=true}
function M.protected(f)
 return f.raveBlackout==true or f.raveBlackout=='on' or (tonumber(f.raveBlackout) or 0)>=.2 or
  f.livingAuthoredPriority or f.livingAuthoredProfile or f.userEventOverride or f.authoredOwnsFixture or
  f.authoredOwnsMovement or f.authoredOwnsIntensity or f.authoredOwnsBrightness or f.authoredOwnsBlackout or
  f.manualFixtureLock or f.manualMovementLock or f.manualDimmerLock or f.manualFixtureDimmerLock or
  f.manualFixtureMovementLock or f.lightingManualMovementLock or f.manualBridgeDark504 or
  (tonumber(f.authoredCuePulse) or 0)>.001 or f.executionPrepositionState=='dark_move' or
  veto[f.executionOwnerIntensity] or veto[f.executionOwnerFixture] or veto[f.executionOwnerMovement] or
  (tonumber(f.executionSafetyPriority) or 0)>=100
end
function M.select(f,d,stage,automatic)
 if not automatic or M.protected(f) or f.transitionChoreography or f.djTransition or
    f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true or
    not valid(f.time) or f.time<0 or f.worldTourSongSerial576 and f.worldTourSongSerial576~=f.serial or
    f.worldTourTime and (not valid(f.worldTourTime) or abs(f.worldTourTime-f.time)>.08) then return end
 local role=f.bankIntent1180
 if f.fakeDrop or stage=='fake_drop' then role='space' end
 if not intent[role] then role=fallback[stage] or 'flow' end
 local t=f.time
 local a,b=f.bankStart1180,f.bankFinish1180
 local scored=valid(a) and valid(b) and t>=a and t<b and intent[f.bankIntent1180]~=nil
 if not scored then a,b=f.directorSharedSectionStart,f.directorSharedSectionFinish end
 local start=valid(a) and valid(b) and t>=a and t<b and a or 0
 local bar=tonumber(f.directorSharedBarSeconds or f.barSeconds)
 if not valid(bar) or bar<.8 or bar>8 then bar=240/max(45,min(260,tonumber(f.bpm or f.tempo) or 120)) end
 local col=column[d] or 1
 -- A recognizable Director figure first, then borrow a related response
 -- on alternate phrases. Recalled material keeps the original phrase seed.
 local prod=f.directorProduction488
 local scene=prod and prod.scene
 local plan=scored and f.bankOnly1180 and f.bankScore12 and f.lightPlan1181
 if plan and (role~=plan.role or f.fakeDrop or stage=='fake_drop' or
    not f.track or f.track.file~=f.bankPath12 or not valid(f.bankTime12) or
    abs(f.bankTime12-t)>.08 or not prod or not prod.eventScore499 or
    prod.eventScore499.director~=d) then plan=nil end
 if not plan and scored and scene and role~='gentle' and role~='release' then
  local index=scene.recursFrom or scene.index
  if role=='solo' or role=='break' then index=floor(start*10) end
  local book=prod.eventScore499
  local sha=book and book.sha
  if valid(index) and type(sha)=='string' and #sha>=9 then
   local visit=(index*5+sha:byte(9))%13
   if visit>6 then col=1+(col-1+visit-6)%7 end
  end
 end
 local k=plan and plan.look or intent[role][col]
 local u=((t-start)/max(5,bar*4))%1
 if scored then
  -- One sweep over a short phrase. Integer cycles across long passages
  -- keep the same look across every section inside a solo or long break.
  local turns=max(1,floor((b-a)/max(5,bar*4)+.5))
  -- Leave a sustained line uncut. A second movement on a long dance
  -- phrase is allowed, but never restart a question or a withdrawal.
  if plan and role~='groove' then turns=1 end
  u=((t-a)*turns/(b-a))%1
 end
 local o=wave(u)
 local weight=ease(min(u,1-u)/.12)
 if (role=='gentle' or role=='release') and valid(f.bankArrival1180) then
  -- No estimated beats. Withhold the expansion until the recorded arrival.
  local elapsed=t-f.bankArrival1180
  if elapsed<0 then o=.86*ease(-elapsed/(bar*3))
  else o=ease(elapsed/(bar*(role=='gentle' and .92 or .34))) end
  u=.5*o
  weight=scored and ease(min(t-a,b-t)/.62) or 1
 end
 local first=lead[role][column[d]]
 if plan then
  -- Foreground phrases leave a lane for the solo. A curtain is expensive
  -- and visually dense. Never introduce a new one in place of a small rig.
  if role=='solo' and plan.column==3 and first~=prism then first=spot
  elseif role=='dialogue' and plan.column==3 then first=spot
  elseif role=='pressure' and plan.column==2 then first=prism
  elseif role=='groove' and plan.column==4 then first=floorLED
  end
  -- The first available voice leads. The second eases in behind it,
  -- and in dialogue takes over the foreground without changing fixtures.
  -- Both rejoin the base wash at the cue boundary. A single-slot profile
  -- keeps the complete figure. Nothing here can raise a permitted dimmer.
  local left,right=1,1
  if role=='release' or role=='gentle' then
   right=1-weight*(role=='gentle' and .35 or .44)*(1-o)
  elseif role=='dialogue' or role=='recall' then
   local pass=ease((u-.27)/.46)
   left=1-weight*.32*pass
   right=1-weight*.38*(1-pass)
  elseif role=='solo' then
   right=1-weight*.43
  elseif role=='space' or role=='break' or role=='answer' then
   right=1-weight*(.21+.29*ease(u))
  elseif role=='pressure' then
   right=1-weight*.42*ease(u)
  else
   right=1-weight*.25*(1-ease(u))
  end
  return looks[k],u,o,first,role,weight,left,right
 end
 return looks[k],u,o,first,role,weight
end
function M.gain(g,x,y)
 local value=g.look1180[2](x,y,g.phase1180,g.open1180)
 if g.intent1180=='gentle' and g.look1180~=looks[1] then
  -- Open the available footprint without a white hit. Preserve the
  -- individual picture inside it even at the widest point.
  value=.61*value+.39*looks[1][2](x,y,g.phase1180,g.open1180)
 end
 -- Fade to a common wash at cycle boundaries and compress contrast in
 -- reduced-flash mode. The bank never exceeds its permitted intensity.
 return .7+(.24+.76*unit(value)-.7)*g.weight1180
end
return M
