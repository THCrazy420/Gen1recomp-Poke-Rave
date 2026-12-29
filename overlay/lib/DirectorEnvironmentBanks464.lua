-- Poké Rave 2.0.54-dev.74 / Pass464 INTERNAL experimental.
-- Four conservative, WORLD-fixed supporting light banks for existing
-- festival FX, atmospheric fog, floor pools and diffuse world receivers.
-- Cloud *illumination only* has a slow section envelope: no edits to clouds,
-- their pigment, geometry, song clock, settings or established cue owners.
-- All multipliers <=1; the underlying effect must ALREADY be selected/on.
local V=...
local Craft=type(V)=='table' and V.require and V.require('DirectorSceneCraft489')
local B={VERSION='2.0.54-dev.74',REVISION=1,BANKS=4}
local abs,min,max,floor,cos,pi=math.abs,math.min,math.max,math.floor,math.cos,math.pi
local function finite(v,default)
 local x=tonumber(v)
 if not x or x~=x or x==math.huge or x==-math.huge or abs(x)>1e7 then return default end
 return x
end
local function clamp(v,a,b) return max(a,min(b,finite(v,a))) end
local function low(x)return tostring(x or ''):lower()end
local names={'A','B','C','D'}
B.BANK_NAMES=names
-- Personality profiles are art direction, not random independent effect cues.
-- Rates below are slow enough that fog/clouds cannot become a strobe.
local personalities={
 headliner={order={1,3,2,4},speed=1,contrast=.16,phase=.03},
 laser_architect={order={4,2,1,3},speed=.86,contrast=.14,phase=.25},
 cinematic={order={1,2,4,3},speed=.61,contrast=.10,phase=.12},
 bass_destroyer={order={2,4,1,3},speed=1.20,contrast=.20,phase=.17},
 trance_dream={order={3,1,4,2},speed=.67,contrast=.10,phase=.31},
 underground={order={4,3,2,1},speed=.76,contrast=.16,phase=.09},
 chaos={order={3,4,1,2},speed=1.12,contrast=.21,phase=.43},
}
B.PERSONALITIES=personalities
local perDomain={fog={depth=.15,rate=.13},floor={depth=.25,rate=.36},environment={depth=.16,rate=.19},fx={depth=.23,rate=.25},cloud={depth=.12,rate=.105}}
B.DOMAINS=perDomain
local function established(s)
 return s.directorSharedConductor==true or
   (type(s.executionFoundationVersion)=='string' and s.executionFoundationVersion~='')
end
local function manualIntensity(s)
 return s.authoredOwnsIntensity==true or s.livingAuthoredProfile==true or
  low(s.executionOwnerIntensity)=='authored'
end
-- Bank identity depends on a fixture's ORIGINAL world cell. Never on eye,
-- camera rotation, map entry, render index or a newly generated frame timer.
function B.siteBank(x,z)
 local ix=floor(finite(x,0)/8+.5);local iz=floor(finite(z,0)/8+.5)
 local h=abs(ix*131+iz*61+ix*iz*17+floor(ix*iz/3)+464)%65521
 return 1+h%4
end
function B.bank(s,x,z,index)
 if index~=nil then return floor(clamp(index,1,4)) end
 return B.siteBank(x,z)
end
-- Player/user setting controls, original director selection and built-in
-- event gates remain upstream. This is a bounded, nonamplifying *optical*
-- accent, never a new trigger, a color change or a structure move.
local function baseLevel464(s,kind,x,z,index)
 s=type(s)=='table' and s or {}
 local domain=perDomain[kind]
 local bank=B.bank(s,x,z,index)
 if not domain or not established(s) or manualIntensity(s) then
  return 1,bank,'existing-owner'
 end
 local stage=low(s.directorSharedStage or s.musicSection or s.worldTourSection or s.phase)
 local personality=personalities[low(s.directorPersonality)] or personalities.headliner
 local rank=4
 for j,v in ipairs(personality.order)do if v==bank then rank=j;break end end
 local t=clamp(s.worldTourTime or s.time,0,1e7)
 local section=finite(s.directorSharedSectionStart,0)
 local elapsed=max(0,t-section)
 local speed=clamp(s['executionGroupSpeed'..names[bank]] or 1,.65,1.4)
 -- A slow musical-pressure sway in the EXISTING song timeline, combined with
 -- stable fixture emphasis. The sine squared stays continuous on audio seeks.
 local rate=domain.rate*personality.speed*speed
 local phase=personality.phase+(bank-1)*.23+clamp(s['executionGroupPhase'..names[bank]],0,1)*.18
 local wave=(1+cos(elapsed*rate*2*pi+phase*2*pi))*.5
 local role=.30+.70*(4-rank)/3
 local depth=domain.depth*personality.contrast/.20
 if stage=='breakdown' or stage=='intro' or stage=='outro' then depth=depth*.75 end
 if stage=='drop' or stage=='finale' or stage=='climax' then depth=depth*1.07 end
 local gain=clamp(1-depth*(.45+.55*(1-wave))*(.6+.4*(1-role)),.72,1)
 -- Safety hard shutters are authoritative for impact FX. Existing fog, floor
 -- and world wash may remain faint when the song requests negative space.
 if kind=='fx' and (s.fakeDrop==true or stage=='blackout' or
    (finite(s.blackout,0)>=.82) or low(s.executionPrepositionState)=='dark_move') then
  gain=0
 end
 if Craft and kind~='fx' then gain=gain*Craft.gain(s,kind) end
 return gain,bank,'shared-director-support'
end
function B.level(s,kind,x,z,index)
 local gain,bank,owner=baseLevel464(s,kind,x,z,index)
 local plot=type(s)=='table' and s.bankScore12
 if plot and owner=='shared-director-support' then gain=plot.sample(s,kind,x,z,bank,gain) end
 return gain,bank,owner
end
-- Pass1102: scoped immutable festival-snapshot sampler. baseLevel464 only
-- depends on the snapshot, domain and the bank; the original world hash and
-- gain arithmetic stay authoritative. Never retain a sampler beyond the
-- synchronous geometry loop that created it.
function B.sampler554(s,kind)
 local gains={}
 local plot=type(s)=='table' and s.bankScore12
 if plot and (not established(s) or manualIntensity(s)) then plot=nil end
 return function(x,z,index)
  local bank=B.bank(s,x,z,index)
  local gain=gains[bank]
  if gain==nil then gain=baseLevel464(s,kind,x,z,index);gains[bank]=gain end
  -- Reuse the immutable four gains. A travelling light front is evaluated
  -- at each world contact so sites sharing a bank can still answer in turn.
  if plot then return plot.sample(s,kind,x,z,bank,gain) end
  return gain
 end
end
-- private.18: the floor and environment builders clear their own fixed
-- scratch at the beginning of every synchronous build. Same base gains
-- as sampler554, without allocating a table and closure per domain.
-- Neither a festival nor a score reference is retained. Recompute the
-- travelling front for every different site, including within one bank.
function B.receiverLevel618(s,kind,x,z,scratch)
 if scratch.last~=nil and x==scratch.x and z==scratch.z then return scratch.last end
 local bank=B.bank(s,x,z)
 local gain=scratch[bank]
 if gain==nil then
  local owner
  gain,bank,owner=baseLevel464(s,kind,x,z)
  scratch[bank],scratch.shared=gain,owner=='shared-director-support'
 end
 local plot=scratch.shared and s.bankScore12
 if plot then gain=plot.sample(s,kind,x,z,bank,gain) end
 scratch.x,scratch.z,scratch.last=x,z,gain
 return gain
end
function B.cloudLight(s)
 -- Approved individual-cloud pigment, color governor and EQ shape untouched.
 -- Only the existing cloud-light response receives a small optical envelope.
 local gain,bank,owner=B.level(s,'cloud',0,0,1)
 return gain,bank,owner
end
return B
