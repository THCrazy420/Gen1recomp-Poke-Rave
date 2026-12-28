-- Source-owned ensemble geometry. The sole motor and world collision stay final.
-- A small set of spatial voices is rehearsed in canonical world coordinates,
-- not selected against the current camera. No new heads or optical authority.
local V=...
local M={VERSION='491-ensemble-formation-1'}
local Spatial=V.require('DirectorSpatialScore490')
local abs,min,max,floor,sin,cos,sqrt,pi=math.abs,math.min,math.max,math.floor,math.sin,math.cos,math.sqrt,math.pi
local tau=2*pi
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function n(x,d)return finite(x) and x or d end
local function clamp(x,a,b)return max(a,min(b,n(x,a)))end
local function smooth(x)x=clamp(x,0,1);return x*x*(3-2*x)end
local function wrap(x)return (x+pi)%tau-pi end
local function hash(s)local h=7163;for i=1,#s do h=(h*131+s:byte(i))%2147483647 end;return h end
local styles={
 headliner={yaw=.85,lift=43,reach=.30,voices=3,rise=.23,span=1.05},
 laser_architect={yaw=1.05,lift=44,reach=.34,voices=3,rise=.23,span=.84},
 cinematic={yaw=.66,lift=51,reach=.30,voices=2,rise=.32,span=.68},
 bass_destroyer={yaw=.73,lift=28,reach=.24,voices=2,rise=.20,span=1.28},
 trance_dream={yaw=.90,lift=47,reach=.31,voices=3,rise=.26,span=1.10},
 underground={yaw=.43,lift=22,reach=.18,voices=1,rise=.34,span=.72},
 chaos={yaw=1.05,lift=46,reach=.35,voices=3,rise=.21,span=1.42}}
local function profile(g,rank,u,axis,span)
 -- Shared directions and altitude tier are deliberately coherent between
 -- fixtures; no per-frame hash, camera or player position enters the path.
 local f=smooth(u);local o=(rank-1.5)/1.5;local side=rank%2==0 and -1 or 1
 local heading=axis+o*span;local lift=.48+.16*(rank%2);local reach=.80
 if g=='fan' then heading=axis+o*span*(.28+.72*f);lift=.70-.12*abs(o);reach=.88
 elseif g=='arch' then heading=axis+o*.75*span;lift=.95-.28*abs(o);reach=.78
 elseif g=='braid' then heading=axis+(rank%2)*pi+side*.47*span*cos(pi*u);lift=.58+.21*side*sin(pi*u);reach=.94
 elseif g=='cascade' then heading=axis+o*span+.46*sin(pi*(u-.5));lift=.42+.50*f;reach=.84
 elseif g=='answer' then heading=axis+(rank%2)*pi+o*.54*span;lift=.56+.28*side*cos(pi*u);reach=.86
 elseif g=='rake' then heading=axis+o*.60*span+.60*(2*f-1);lift=.38+.12*abs(o);reach=1
 else heading=axis+o*span*.56;lift=.38;reach=.58 end
 return heading,lift,reach
end
-- Choose an axis for the phrase, once. Keep root axis on motif return. The
-- rehearsal uses four canonical headings, evaluates separation at 3 points,
-- and avoids a repeated axis on adjacent unrelated scenes. This is a plan
-- constraint, not a measured in-game optical score or a camera visibility claim.
function M.decorate(plan)
 local rule=styles[plan.director];if not rule then return plan end
 local last=nil
 for _,s in ipairs(plan.scenes)do
  local g=s.spatial490
  if g and s.confidence>=.65 and (s.action=='develop' or s.action=='open' or s.action=='reprise') and s.finish-s.start>=4 and s.energy>=.29 then
   local root=s.recursFrom and plan.scenes[s.recursFrom];local old=root and root.formation491
   local axis,best,choices=nil,-1e9,0
   if g.recalled and old then axis=old.axis;best=old.score;choices=old.choices
   else
    local seed=hash(plan.identity..'|'..plan.director..'|'..s.motif)
    for k=0,7 do
     local a=(k+seed%8)*pi/4%tau;local score=0
     for _,u in ipairs({.30,.50,.70})do
      local seen={}
      for r=0,3 do local h=profile(g.name,r,u,a,rule.span);seen[r+1]=h end
      for i=1,4 do for j=i+1,4 do score=score+min(.9,abs(wrap(seen[i]-seen[j])))*.12 end end
      -- Favor headings not all pointing along one of the cardinal corridor
      -- axes; diagonal crossings and the paired opposite banks retain depth.
      for i=1,4 do score=score+.035*abs(sin(2*seen[i])) end
     end
     if last then score=score-.10*max(0,1-abs(wrap(a-last))/(pi/2)) end
     score=score+((seed+k*71)%113)*.00013
     if score>best then best=score;axis=a end;choices=choices+1
    end
   end
   s.formation491={axis=axis,score=best,choices=choices,name=g.name,recalled=g.recalled and old~=nil,style=plan.director,root=g.root}
   last=axis
  end
 end
 return plan
end
function M.sample(scene,u,amount)
 local q=scene.formation491;if not q then return nil end
 local r=styles[q.style];if not r or not finite(u) or not finite(amount) or amount<=0 then return nil end
 local out={axis=q.axis,name=q.name,banks={},scene=scene.index}
 local strength=clamp(amount,0,1)*clamp(scene.spatial490.strength,0,1)
 -- A single phrase-long gain, with a quiet neutral entry and exit. The
 -- lift is much larger than 490 but the actual motor still slews it.
 for bank=0,3 do
  local rank=(bank+1-scene.lead+4)%4;if scene.spatial490.reverse then rank=(4-rank)%4 end
  local delay=rank*.035;local phase=clamp((u-delay)/(1-delay),0,1)
  local env=smooth(phase/r.rise)*smooth((1-phase)/.25)
  local gain=rank<r.voices and strength*env or 0
  if q.name=='answer' then gain=gain*(rank%2==0 and (1-.55*smooth((phase-.35)/.30)) or (.45+.55*smooth((phase-.35)/.30)))end
  local yaw,lift,reach=profile(q.name,rank,phase,q.axis,r.span)
  out.banks[bank+1]={angle=yaw,gain=gain,yawCap=r.yaw,lift=lift*r.lift,reach=reach*r.reach,rank=rank}
 end
 return out
end
function M.target(s,t,lane,ix,iz,sx,sy,sz,ground,tx,ty,tz,ownerKind)
 if not Spatial.admit(s,t,ownerKind) or not finite(ix) or not finite(iz) or not finite(lane) or not finite(sx) or not finite(sy) or not finite(sz) or not finite(ground) or not finite(tx) or not finite(ty) or not finite(tz) then return tx,ty,tz,false end
 local f=s.directorProduction488;local shape=f.formation491
 local b=shape and shape.banks[floor(lane)%4+1];if not b or b.gain<1e-6 then return tx,ty,tz,false end
 -- Existing floor-contact cohort is authoritative, including raised roofs.
 -- Only the other moving heads may move into a wider aerial composition.
 if ((ix*17+iz*13+lane*7)%4)<2 or ty<=ground+.5 or sy-ground<35 then return tx,ty,tz,false end
 local dx,dz=tx-sx,tz-sz;local r=sqrt(dx*dx+dz*dz);if r<1 or r>4000 then return tx,ty,tz,false end
 local current=math.atan2(dz,dx)
 -- On alternate world cells the paired fan is opposed. Stable world-lattice
 -- identity, not random per-frame geometry; helps avoid a one-sided wall.
 local axis=b.angle+((floor(ix/5)+floor(iz/5))%2)*pi
 local shift=clamp(wrap(axis-current),-b.yawCap,b.yawCap)*b.gain
 local horizontal=r*(1+b.reach*b.gain)
 local aerial=min(sy-12,max(ty,ground+12+b.lift))
 local y=ty+max(0,min(48,aerial-ty))*b.gain
 return sx+cos(current+shift)*horizontal,y,sz+sin(current+shift)*horizontal,true
end
function M.review(plan)
 local r={scenes=0,recalls=0,choices=0,errors={},samples=0}
 for _,s in ipairs(plan.scenes)do if s.formation491 then
  local f=s.formation491;r.scenes=r.scenes+1;r.choices=r.choices+f.choices
  if f.recalled then r.recalls=r.recalls+1;local prev=plan.scenes[s.recursFrom];if not prev or not prev.formation491 or prev.formation491.axis~=f.axis then r.errors[#r.errors+1]='axis recall' end end
  for k=0,32 do local x=M.sample(s,k/32,1);for _,b in ipairs(x.banks)do
   r.samples=r.samples+1
   if not finite(b.angle) or b.gain<0 or b.gain>1 or b.yawCap>1.05 or b.lift<0 or b.lift>51 or b.reach<0 or b.reach>.35 or ((k==0 or k==32) and b.gain~=0)then r.errors[#r.errors+1]='formation bounds' end
  end end
 end end
 return r
end

-- Dev507: rehearsal-time eight-world-bank formation leases. The previous
-- four-lane sampler remains only for historical review; the live consumer
-- uses this source-authenticated score, as a base before musical articulation.
local ordinary507={groove=true,texture_reduce=true,texture_exchange=true,texture_open=true,
 theme_entry=true,theme_return=true,development=true,establish=true,resolution=true}
local late507={'manualLaserColorLock','manualDimmerLock','manualFixtureDimmerLock',
 'authoredOwnsLaserBrightness','authoredOwnsColor','authoredOwnsPalette','authoredOwnsLaserColor',
 'battleShowSuppressLasers','userEventOverride','directorPublishedCueOwns485',
 'manualBridgeDark504','manualBridgeTransition504','transitionChoreography','djTransition'}
local function authentic(book)
 return type(book)=='table' and type(book.sha)=='string' and
  ((book.source=='recording_spectral_events_499' and #book.sha==64) or
   (book.source=='measured_import_events_612' and book.import612 and book.import612.sha==book.sha and book.import612.file==book.path))
  and styles[book.director] and
  book.allowFlash==false and book.allowHit==false and type(book.roles)=='table' and
  type(book.parts)=='table' and type(book.ranks500)=='table' and finite(book.duration)
end
local function subtract(windows,a,b)
 local out={}
 for _,w in ipairs(windows)do
  if a>=w.finish or b<=w.start then out[#out+1]=w
  else
   if a>w.start then out[#out+1]={start=w.start,finish=a} end
   if b<w.finish then out[#out+1]={start=b,finish=w.finish} end
  end
 end
 return out
end
function M.prepare507(plan,book)
 if not authentic(book) or type(plan)~='table' or plan.identity~=book.sha or plan.director~=book.director or plan.duration~=book.duration then return nil end
 -- All selected musical leases, including their dynamic borrowed banks,
 -- have first claim. Commit an entire formation cohort only if at least two
 -- supporting (not leading or reserved) banks are idle for the window.
 local result={sha=book.sha,director=book.director,scenes={},windows=0,banks=0}
 for _,sc in ipairs(plan.scenes)do
  local f=sc.formation491
  if f and finite(sc.start) and finite(sc.finish) and sc.finish-sc.start>=4 and not sc.payoff then
   local rule=styles[f.style];local candidates={}
   for bank=1,8 do
    local role=book.roles[bank]
    if role and role>0 and (book.ranks500[bank] or 0)>=2 then candidates[#candidates+1]=bank end
   end
   -- Whole scene ownership (including a settling margin). Never steal even
   -- a brief gesture from its existing leader/partner, or fill a musical rest
   -- inside a leased voice. Keep genuine inactivity for intentionally idle roles.
   local windows={{start=sc.start,finish=sc.finish}}
   for _,h in ipairs(plan.recordedHits489 or {})do
    if h[1]>sc.finish+2.5 then break end
    local pre=(h[3]>=.65 and (h[2]=='hit' or h[2]=='lift')) and 2.5 or .40
    windows=subtract(windows,h[1]-pre,h[1]+.50)
   end
   local leases={}
   for _,w in ipairs(windows)do
    if w.finish-w.start>=3.2 then
     local banks={}
     for _,bank in ipairs(candidates)do
      local role=book.roles[bank];local conflict=false
      for r=1,3 do
       for _,q in ipairs(book.parts[r])do
        if q.start>=w.finish+.5 then break end
        if q.finish>w.start-.5 and (r==role or (q.borrow505 and q.borrow505.bank==bank) or (q.borrow506 and q.borrow506.bank==bank)) then conflict=true;break end
       end
       if conflict then break end
      end
      if not conflict then banks[#banks+1]=bank end
     end
     -- Never manufacture a solo formation or grant more participants than
     -- the style's existing ensemble budget. Stable world order, not camera.
     local cap=rule.voices*2
     if #banks>=2 and rule.voices>=2 then
      while #banks>cap do table.remove(banks)end
      w.banks=banks;leases[#leases+1]=w;result.windows=result.windows+1;result.banks=result.banks+#banks
     end
    end
   end
   if #leases>0 then result.scenes[sc.index]=leases end
  end
 end
 book.formation507=result
 return result
end
local function profile507(g,rank,count,u,axis,span)
 local o=2*rank/(count-1)-1;local side=rank%2==0 and -1 or 1;local f=smooth(u)
 if g=='fan' then return axis+o*span*(.35+.65*f),.70-.12*abs(o),.88
 elseif g=='arch' then return axis+o*.75*span,.95-.28*abs(o),.78
 elseif g=='braid' then return axis+(rank%2)*pi+side*.47*span*cos(pi*u),.58+.21*side*sin(pi*u),.94
 elseif g=='cascade' then return axis+o*span+.46*sin(pi*(u-.5)),.42+.50*f,.84
 elseif g=='answer' then return axis+(rank%2)*pi+o*.54*span,.56+.28*side*cos(pi*u),.86
 elseif g=='rake' then return axis+o*.60*span+.60*(2*f-1),.38+.12*abs(o),1
 elseif g=='fold' then return axis+o*span*(1-.65*f),.48,.80
 elseif g=='resolve' then return axis+o*span*(1-.50*f),.42,.65 end
 return axis+o*span*.56,.38,.58
end
function M.sample507(scene,book,t,amount)
 if not authentic(book) or not finite(t) or not finite(amount) or amount<=0 then return nil end
 local compiled=book.formation507;local f=scene and scene.formation491
 if not compiled or compiled.sha~=book.sha or compiled.director~=book.director or not f then return nil end
 local leases=compiled.scenes[scene.index];if not leases then return nil end
 for _,w in ipairs(leases)do if t>w.start and t<w.finish then
  local duration=w.finish-w.start;local u=(t-w.start)/duration
  local r=styles[f.style];-- Dev508: return to the existing target before the lease ends. Reserve
  -- physical settling time, not a new gesture or a competing motor owner.
  local settling=.35
  local gain=smooth((t-w.start)/1.2)*smooth((w.finish-t-settling)/1.2)*clamp(amount,0,1)*clamp(scene.spatial490.strength,0,1)
  local shape={source='formation507',sha=book.sha,director=book.director,time=t,scene=scene.index,axis=f.axis,name=f.name,banks={},start=w.start,finish=w.finish}
  for i,bank in ipairs(w.banks)do
   local rank=i-1;if scene.spatial490.reverse then rank=#w.banks-i end
   local angle,lift,reach=profile507(f.name,rank,#w.banks,u,f.axis,r.span)
   shape.banks[bank]={angle=angle,gain=gain,yawCap=r.yaw*.65,lift=lift*r.lift*.65,reach=reach*r.reach*.65,rank=rank}
  end
  return shape
 end end
end
function M.target507(s,t,lane,ix,iz,sx,sy,sz,ground,tx,ty,tz,ownerKind)
 -- Fast default-OFF path; no geometry, bank or permission work without a lease.
 local frame=type(s)=='table' and s.directorProduction488
 if not frame or not frame.formation491 then return tx,ty,tz,false end
 if not Spatial.admit(s,t,ownerKind) or not finite(ix) or not finite(iz) or not finite(lane) or not finite(sx) or not finite(sy) or not finite(sz) or not finite(ground) or not finite(tx) or not finite(ty) or not finite(tz) then return tx,ty,tz,false end
 local f=s.directorProduction488;local book=f.eventScore499;local shape=f.formation491
 if not authentic(book) or type(shape)~='table' or shape.source~='formation507' or shape.sha~=book.sha or shape.director~=book.director or f.sourceClock~='original_song_seconds' or f.planId~=book.sha..':'..book.director or not finite(shape.time) or abs(t-shape.time)>=.08 or not finite(shape.start) or not finite(shape.finish) or t<=shape.start or t>=shape.finish or not f.scene or f.scene.index~=shape.scene or type(shape.banks)~='table' or not ordinary507[s.directorSharedStage] then return tx,ty,tz,false end
 if s.raveEnabled=='off' or s.raveBlackout=='on' or s.lightingIntent=='blackout' or s.lightingIntent=='finale_blackout' or s.lightingIntent=='pre_drop' or s.lightingIntent=='fake_drop' or s.lightingIntent=='transition' or s.finaleStage=='blackout' then return tx,ty,tz,false end
 for _,k in ipairs(late507)do if s[k] then return tx,ty,tz,false end end
 if s.executionPrepositionState=='fade_out' or s.executionPrepositionState=='reveal' or s.executionPrepositionState=='authored' or s.executionPrepositionState=='safety' or n(s.authoredCuePulse,0)>.001 or (s.directorEventImpact804 and s.directorEventImpact804~=0) or (s.directorEventPrepare804 and s.directorEventPrepare804~=0) then return tx,ty,tz,false end
 local bank=((floor(ix)*17+floor(iz)*31+floor(lane)*7)%8+8)%8+1
 local b=shape.banks[bank];local e=f.laser499 and f.laser499.banks[bank]
 if not b or b.gain<1e-6 or not book.roles[bank] or book.roles[bank]<=0 or (book.ranks500[bank] or 0)<2 or (e and (e.weight>0 or e.loan505 or e.loan506)) then return tx,ty,tz,false end
 -- Preserve pre-existing floor/contact cohort and actual world anchoring.
 if ((ix*17+iz*13+lane*7)%4)<2 or ty<=ground+.5 or sy-ground<35 then return tx,ty,tz,false end
 local dx,dz=tx-sx,tz-sz;local r=sqrt(dx*dx+dz*dz);if r<1 or r>4000 then return tx,ty,tz,false end
 local current=math.atan2(dz,dx);local axis=b.angle+((floor(ix/5)+floor(iz/5))%2)*pi
 local shift=clamp(wrap(axis-current),-b.yawCap,b.yawCap)*b.gain
 local horizontal=r*(1+b.reach*b.gain)
 local aerial=min(sy-12,max(ty,ground+12+b.lift));local y=ty+max(0,min(32,aerial-ty))*b.gain
 return sx+cos(current+shift)*horizontal,y,sz+sin(current+shift)*horizontal,true
end

return M
