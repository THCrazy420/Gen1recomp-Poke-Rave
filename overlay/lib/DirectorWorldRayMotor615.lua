-- Pass650: persistent world-ray trajectory with acceleration and speed
-- bounds. Preserve physical light source and cue identity; only the aim end
-- moves. No camera parenting, per-frame allocations or extra fixtures.
local M={VERSION='520.1-station-relative-source-leases'}
local abs,min,max,sqrt=math.abs,math.min,math.max,math.sqrt
local serial,states,nextReap=nil,{},0
local SPEED,ACCEL=92,335
local function valid(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function norm(x,y,z)return sqrt(x*x+y*y+z*z)end
function M.target(song,id,t,x,y,z,lease520)
 if not(valid(x)and valid(y)and valid(z))then return x,y,z end
 song=tostring(song or 'live');t=valid(t)and max(0,t)or 0
 if serial~=song then serial=song;states={};nextReap=0 end
 if t>=nextReap then
  nextReap=t+8
  for k,s in pairs(states)do if t-(s.seen or t)>25 then states[k]=nil end end
 end
 local s=states[id]
 -- A proven physical mount does not teleport after a seek or missed
 -- update. Invalidate the musical lease, keep the reached pose, and let
 -- the next real sample resume under the original cap. Unknown legacy
 -- IDs retain their prior behavior; serial/identity changes still reset.
 if s and lease520 and (t<s.t-.03 or t-s.t>3) then
  s.t=t;s.seen=t;s.vx,s.vy,s.vz=0,0,0;s.lease520=nil;s.base520=nil
  return s.x,s.y,s.z
 end
 if not s or t<s.t-.03 or t-s.t>3 then
  states[id]={x=x,y=y,z=z,vx=0,vy=0,vz=0,t=t,seen=t}
  s=states[id]
  if lease520 and lease520.key then
   s.lease520=lease520.key;s.base520={x=x,y=y,z=z}
  end
  return x,y,z
 end
 local elapsed=t-s.t
 if elapsed<=0 then return s.x,s.y,s.z end
 s.t=t;s.seen=t
 -- This is the original endpoint motor, not a second motion owner. World
 -- stations supply emitter-relative vectors, so root rebasing is not travel.
 -- A score owns only its verified ordinary selected cast and exact arc.
 if lease520 then
  if lease520.hold then
   s.lease520=nil;s.base520=nil;s.vx,s.vy,s.vz=0,0,0
   return s.x,s.y,s.z
  end
  if lease520.key then
   if s.lease520~=lease520.key or not s.base520 then
    s.lease520=lease520.key;s.base520={x=s.x,y=s.y,z=s.z}
   end
   local a,b,c=lease520.compose(lease520.score,s.base520,lease520.station,lease520.ground)
   if valid(a) and valid(b) and valid(c) then x,y,z=a,b,c end
  else s.lease520=nil;s.base520=nil end
 end
 -- Up to 180 ms motion per displayed update: a heavily missed rendering
 -- interval may not snap a ray several hundred map units on recovery.
 local remaining=min(.18,elapsed)
 while remaining>1e-8 do
  local dt=min(.03,remaining);remaining=remaining-dt
  local dx,dy,dz=x-s.x,y-s.y,z-s.z
  local dist=norm(dx,dy,dz)
  -- Close-target damping uses the same acceleration budget as travel.
  -- Never snap velocity to zero when a ray arrives, which would produce a
  -- discontinuity in the rendered endpoint at a phrase transition.
  local speed=dist<1e-6 and 0 or min(SPEED,sqrt(2*ACCEL*dist))
  local vx,vy,vz=0,0,0
  if dist>=1e-6 then vx,vy,vz=dx/dist*speed,dy/dist*speed,dz/dist*speed end
  local ax,ay,az=vx-s.vx,vy-s.vy,vz-s.vz
  local dv=norm(ax,ay,az)
  local cap=ACCEL*dt
  if dv>cap and dv>1e-8 then
   local f=cap/dv;ax,ay,az=ax*f,ay*f,az*f
  end
  s.vx=s.vx+ax;s.vy=s.vy+ay;s.vz=s.vz+az
  s.x=s.x+s.vx*dt;s.y=s.y+s.vy*dt;s.z=s.z+s.vz*dt
 end
 return s.x,s.y,s.z
end
function M.debug(id)
 local s=states[id]
 return s and {x=s.x,y=s.y,z=s.z,vx=s.vx,vy=s.vy,vz=s.vz,t=s.t,lease520=s.lease520,base520=s.base520 and {x=s.base520.x,y=s.base520.y,z=s.base520.z}}or nil
end
-- Exercise the same acceleration/velocity limits on disposable
-- Studio states. Never leave an audition entry in the world motor.
function M.rehearse1177(s,fn,...)
 local a,b,c=serial,states,nextReap
 serial,states,nextReap=s.serial,s.states or {},s.nextReap or 0
 local ok,v,why=pcall(fn,...)
 s.serial,s.states,s.nextReap=serial,states,nextReap
 serial,states,nextReap=a,b,c
 if not ok then error(v) end
 return v,why
end
return M
