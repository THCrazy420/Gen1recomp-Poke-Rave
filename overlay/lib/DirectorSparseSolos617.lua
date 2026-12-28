-- Poké Rave private dev.158 / Pass617. Authored-feeling 1/2/3-head
-- negative-space gestures before the release, or early in a breakdown.
-- This nominates EXISTING map-fixed emitters only. No camera-relative beam,
-- new light, optic bypass, strobe, map placement or forced blackout.
local M={VERSION='617.1-physical-solo-beats'}
local floor,max,min,abs=math.floor,math.max,math.min,math.abs
local cachedKey,cachedCandidates,cachedPlan=nil,nil,nil
local BUILD_SCRIPTS={{1,1,2,2,3,3},{1,2,2,3,3,3},{1,1,1,2,2,3}}
local BREAK_SCRIPTS={{2,1,1,2},{1,1,2,2},{3,2,1,1}}
local function finite(v,f)
 local n=tonumber(v)
 if not n or n~=n or n==math.huge or n==-math.huge or abs(n)>1e8 then return f end
 return n
end
local function hash(x)
 local h=98317;x=tostring(x or '')
 for i=1,#x do h=(h*131+x:byte(i)*17)%2147483647 end
 return h
end
local function laneFor(ix,iz,hasher)
 return floor(hasher(ix,iz,881)*4)%4
end
-- Return nil for anything without a trustworthy, finite original song
-- section. Inferred every-four-bars fallback cannot create sparse solos.
function M.plan(f,t,bix,biz,hasher,levels)
 if type(f)=='table' and t and f.importMove612==t then return nil end
 if type(f)~='table' or f.directorSharedConductor~=true
  or f.livingAuthoredPriority==true or f.fakeDrop==true
  or type(hasher)~='function' or type(levels)~='table' then return nil end
 t=finite(t,nil);local first=finite(f.directorSharedSectionStart,nil)
 local last=finite(f.directorSharedSectionFinish,nil)
 if not t or not first or not last or last<=first or t<first or t>=last then return nil end
 local stage=tostring(f.directorSharedStage or ''):lower()
 if stage~='build' and stage~='pre_drop' and stage~='breakdown'
   and stage~='ambient_breakdown' then return nil end
 if (finite(f.blackout,0)>=.68 or finite(f.lightingPreDropBlackout,0)>=.82
     or finite(f.laserBusGate,1)<=.001 or f.livingHardOff==true) then return nil end
 local bpm=max(60,min(220,finite(f.bpm or f.tempo,120)))
 local beat=60/bpm
 local t0
 if stage=='build' or stage=='pre_drop' then
  t0=max(first,last-6*beat)
  if t<t0 then return nil end
 else
  t0=first
  if t>first+4*beat then return nil end
 end
 local identity=tostring(f.songId or f.trackId or f.signatureName or f.serial or '')
 local director=tostring(f.owningDirector or f.directorPersonality or 'headliner')
 local k=table.concat({identity,director,stage,string.format('%.3f',first),string.format('%.3f',last),bix,biz},':')
 local flavor=hash(k)
 -- Two out of three eligible short scenes get the deliberate sparse gesture.
 -- Repeats of a given song section keep the SAME authored choice.
 if flavor%3==0 then return nil end
 local beatIndex=max(0,floor((t-t0)/beat+.00001))
 if beatIndex>5 then beatIndex=5 end
 local step
 if stage=='build' or stage=='pre_drop' then
  step=BUILD_SCRIPTS[flavor%3+1][beatIndex+1]
 else
  step=BREAK_SCRIPTS[flavor%3+1][min(4,beatIndex+1)]
 end
 if cachedKey~=k then
  local candidate={}
  for dz=-1,1 do for dx=-1,1 do
   local ix,iz=bix+dx,biz+dz
   local lane=laneFor(ix,iz,hasher)
   if (finite(levels[lane+1],0)>.065) then
    candidate[#candidate+1]={ix=ix,iz=iz,rank=hash(k..':'..ix..':'..iz)}
   end
  end end
  table.sort(candidate,function(a,b)
   if a.rank==b.rank then return a.ix<b.ix or(a.ix==b.ix and a.iz<b.iz) end
   return a.rank<b.rank
  end)
  cachedKey,cachedCandidates=k,candidate
  cachedPlan={active=true,count=0,candidates=candidate,
   section=stage,script=flavor%3+1,beat=0,identity=k}
 end
 cachedPlan.count=min(step,#cachedCandidates);cachedPlan.beat=beatIndex
 return cachedPlan.count>0 and cachedPlan or nil
end
function M.selected(plan,ix,iz)
 if not plan then return false end
 for i=1,plan.count do
  local p=plan.candidates[i]
  if p.ix==ix and p.iz==iz then return true end
 end
 return false
end
return M
