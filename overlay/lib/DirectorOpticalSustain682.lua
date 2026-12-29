-- Poké Rave private Pass682: source-owned head brightness slew limiter.
-- A physical lease answers WHO plays. This filter smooths only HOW BRIGHT
-- that same head looks, so instantaneous FFT peaks cannot imitate a strobe.
-- No new fixture, beat detector, independent selection or user-mode override.
local M={VERSION='PASS682-SOURCE-OWNED-OPTICAL-SUSTAIN',SCHEMA=1}
local abs,min,max=math.abs,math.min,math.max
local serial=nil
local heads={}
local banks={}
local nextPrune=0
local function number(x,d)
 x=tonumber(x)
 if not x or x~=x or x==math.huge or x==-math.huge or abs(x)>1e8 then return d end
 return x
end
local function clamp(x,a,b)return max(a,min(b,number(x,a)))end
local function reset(song)
 song=tostring(song or 'live')
 if serial~=song then serial=song;heads={};banks={};nextPrune=0 end
end
local function prune(t)
 if t<nextPrune then return end
 nextPrune=t+8
 for role,banks in pairs(heads) do
  local kept=false
  for bank,st in pairs(banks) do
   if t-st.seen>24 or st.seen>t+.20 then banks[bank]=nil else kept=true end
  end
  if not kept then heads[role]=nil end
 end
end
-- Only the motor actually commanding this frame can qualify.
-- Keep the baseline filter independent for immediate veto or transfer.
local function visible618(st,dt,role,bank,wanted,q,rig,lane,previous)
 if not q or not q.sight618 or not lane or wanted<=.001 or not rig then
  st.line618=nil
  return st.value
 end
 local col=rig[role]
 local mount=col and col[bank]
 if not mount or mount.t~=q.t or mount.aimOwner803~='story556' then
  st.line618=nil
  return st.value
 end
 local lead=(q.gentle607 or q.motionScore or q.score).lead
 local cap=q.scale618*(q.gentle607 and .39 or .35)
 local mix=q.sight618
 if lead~=lane then mix=mix*(q.solo607 and .32 or q.gentle607 and .72 or .81) end
 local target=wanted
 if wanted<cap then target=wanted+mix*(cap-wanted)*wanted/(wanted+.016*q.scale618) end
 local last=st.line618 or previous
 local step=dt*(target>last and .48 or .38)
 local lit=max(st.value,last+min(step,max(-step,target-last)))
 st.line618=lit
 return lit
end
function M.apply(t,role,bank,song,requested,q,rig,lane)
 t=max(0,number(t,0));reset(song)
 if t>=nextPrune then prune(t) end
 local wanted=clamp(requested,0,1)
 role=number(role,0);bank=number(bank,0)
 local col=heads[role]
 local st=col and col[bank] or nil
 if not st then
  if wanted<=.001 then return 0 end
  if not col then col={};heads[role]=col end
  st={value=0,time=t,seen=t}
  col[bank]=st
 end
 local dt=t-st.time
 -- Seeks and unseen/off-screen continuation may not carry an old value into
 -- an unrelated source moment. The physical head motor is owned elsewhere.
 if dt<-.05 then st.value=0;st.line618=nil;dt=0
 elseif dt>2.5 then st.value=wanted;st.line618=nil;dt=0 end
 dt=clamp(dt,0,.20)
 st.time=t;st.seen=t
 -- Normal rhythm dynamics can breathe at normal speed, but a single 20ms
 -- detector peak cannot change the beam by tens of percent on the final pixel.
 local previous=st.value
 local limit=dt*((wanted>st.value) and .48 or .38)
 st.value=clamp(st.value+clamp(wanted-st.value,-limit,limit),0,1)
 if (q and q.sight618) or st.line618 then return visible618(st,dt,role,bank,wanted,q,rig,lane,previous) end
 return st.value
end
-- Filter the underlying Director's audio-responsive bank emphasis, then
-- apply authored source-phrase orchestration. A snare peak can colour or move
-- a retained bank but cannot snap its entire dimmer from dark to full white.
function M.bank(t,lane,song,requested)
 t=max(0,number(t,0));reset(song)
 lane=math.floor(number(lane,0))%4
 local wanted=clamp(requested,0,1.2)
 local st=banks[lane]
 if not st then st={value=wanted,time=t};banks[lane]=st end
 local dt=t-st.time
 if dt<-.05 or dt>2.5 then st.value=wanted;dt=0 end
 dt=clamp(dt,0,.20)
 st.value=clamp(st.value+clamp(wanted-st.value,-dt*.34,dt*.42),0,1.2)
 st.time=t
 return st.value
end
function M.dark(t,song)
 t=max(0,number(t,0));reset(song)
 for _,col in pairs(heads) do
  for _,st in pairs(col) do st.value=0;st.line618=nil;st.time=t;st.seen=t end
 end
 for _,st in pairs(banks) do st.value=0;st.time=t end
end
function M.debugCounts()
 local n=0
 for _,col in pairs(heads) do for _ in pairs(col) do n=n+1 end end
 return n
end
function M.clear()serial=nil;heads={};banks={};nextPrune=0 end
return M
