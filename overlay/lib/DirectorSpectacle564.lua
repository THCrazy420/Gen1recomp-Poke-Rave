-- Pass1114: opt-in major-arrival FX catalog. All motion uses source age;
-- no autonomous beat triggers, new laser targets, screen flashes or gameplay.
local V=...
local Designs=V.require('DirectorSpectaclePalette616')
local Payoff=V.require('DirectorMajorPayoff562')
local Steam=V.require('DirectorMajorSteam561')
local M={VERSION='574-certified-directional-payoff-1',MAX_PARTICLES=192,MAX_VOLUMES=18,MAX_DURATION=2.25}
local sin,cos,sqrt,pi,min,max,abs,floor=math.sin,math.cos,math.sqrt,math.pi,math.min,math.max,math.abs,math.floor
local tau=2*pi
local function clamp(t,a,b)return min(b,max(a,t))end
local function smooth(t)t=clamp(t,0,1);return t*t*(3-2*t)end
local function hash(s)local h=1237;for i=1,#s do h=(h*131+s:byte(i))%2147483647 end;return h end
local function rand(seed,i,j)
 -- Two nonlinear small-prime mixes, exact in both LuaJIT doubles and Lua 5.4.
 -- No frame/random state; different particle attributes no longer form parallel bands.
 local x=(seed%65521+i*1597+j*7919)%65521
 x=(x*x+31*x+17)%65521;x=(x*25173+13849)%65521
 return ((x*x+67*x+101)%65521)/65521
end
local function finite(n)return type(n)=='number' and n==n and abs(n)<1e7 end
local function color(r,g,b)return {r,g,b}end
local gold=color(1,.72,.32);local silver=color(.78,.87,1);local fire=color(1,.30,.06)
local entries={
 {'flame','FIRE COLUMNS','concert','ground','Volumetric turbulent flame columns and rising embers.'},
 {'fireworks','AERIAL FIREWORKS','concert','sky','Ascending shells bloom into spherical ballistic particle bouquets.'},
 {'sparks','SPARK FOUNTAINS','concert','ground','Individual upward golden sparks with gravity and cooling.'},
 {'waterfall','SPARK WATERFALLS','concert','sky','Descending sheets of falling silver-gold sparks.'},
 {'comets','COMET BARRAGES','concert','sky','Fast aerial comets with fading, curved trails.'},
 {'terrain','TERRAIN ENERGY','concert','ground','Expanding, terrain-probed colored surface wave.'},
 {'confetti','CONFETTI CANNONS','concert','sky','Fluttering individual colored paper-like pieces.'},
 {'streamers','STREAMER CANNONS','concert','sky','Unfurling twisted ribbons with ballistic movement.'},
 {'water','WATER FOUNTAINS','concert','ground','Illuminated ballistic water arcs and fine droplet spray.'},
 {'curtain','WATER CURTAINS','concert','sky','Translucent falling water sheets with procedural projection-like patterns.'},
 {'sphere','ENERGY SPHERES','fantasy','sky','Expanding spherical shells of luminous particles and diffuse cores.'},
 {'gravity','GRAVITY REVERSAL','fantasy','ground','Rising illuminated motes pulled upward in an inverted fall.'},
 {'fracture','SKY FRACTURES','fantasy','sky','Growing branching ribbons and glowing fragments in the sky.'},
 {'plasma','PLASMA STORMS','fantasy','sky','Twisting colored volume ribbons with moving charged motes.'},
 {'swarm','AERIAL SWARMS','fantasy','sky','Independent lights transform from a torus into a sphere.'},
 {'vortex','ENERGY VORTICES','fantasy','ground','Spiraling rising particles around a widening volumetric core.'},
 {'aurora','AURORA ERUPTIONS','fantasy','sky','Elevated flowing curtain of broad colored volumetric ribbons.'},
 {'crystal','CRYSTAL FIELDS','fantasy','sky','Rotating faceted luminous crystal-like fragments; no scene refraction.'},
 {'portal','VOLUMETRIC PORTALS','fantasy','sky','Rotating annular volume packets with a layered spiral interior.'},
 {'celestial','CELESTIAL BLOOMS','fantasy','sky','Large expanding multi-shell cosmic particle bursts.'},
}
M.entries={};M.byId={}
for i,v in ipairs(entries)do
 local e={id=v[1],key='raveSpectacle564_'..v[1],label=v[2],category=v[3],layer=v[4],help=v[5]..' Reserved for selected confirmed drops and climaxes; no ordinary beat trigger. Outdoor only. Visual approval pending.',index=i}
 M.entries[i]=e;M.byId[e.id]=e
end
M.sequenceKey='raveSpectacleSequence564'
local preferences={
 headliner={'fireworks','confetti','flame','streamers','sparks','celestial','sphere','water','terrain'},
 laser_architect={'sphere','swarm','portal','streamers','crystal','fracture','vortex','terrain'},
 cinematic={'waterfall','curtain','celestial','aurora','comets','water','crystal','portal'},
 bass_destroyer={'flame','terrain','plasma','vortex','sparks','fracture','gravity','sphere'},
 trance_dream={'aurora','water','gravity','swarm','portal','celestial','curtain','crystal'},
 underground={'sparks','waterfall','terrain','gravity','streamers','comets'},
 chaos={'comets','fracture','fireworks','plasma','confetti','vortex','celestial','crystal','streamers'},
}
function M.options(get)
 local on={};local count=0
 for _,e in ipairs(M.entries)do if get(e.key)=='on' then on[e.id]=true;count=count+1 end end
 return on,count,get(M.sequenceKey)=='on'
end
function M.permitted(q,f)
 if not Steam.eligible(q) or type(f)~='table' then return false end
 if f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true or f.laserDirectorAuthority~=true or f.raveEnabled==false then return false end
 for _,k in ipairs({'manualLaserOff','manualDimmerLock','manualLaserPatternLock','livingHardOff','playerMusicSilence','fakeDrop','raveBlackout','livingAuthoredBlackout','livingAuthoredPriority','livingAuthoredProfile','authoredOwnsIntensity','authoredOwnsLaserBrightness','authoredOwnsBlackout','directorPublishedCueOwns485','userEventOverride','djTransition','transitionChoreography','battleShowSuppressLasers','directorSparseSolo617'})do if f[k]==true then return false end end
 -- Pre-drop protected dark moves are not a birth; explicit blackout denies the new effect.
 local gate=tonumber(f.laserBusGate)or 0
 local owner=f.executionOwnerIntensity
 if owner=='manual' or owner=='user' or owner=='authored' or owner=='safety' or f.executionPrepositionState=='dark_move' then return false end
 return gate>.001 and (tonumber(f.blackout)or 0)<.20 and (tonumber(f.lightingPreDropBlackout)or 0)<.20 and (tonumber(f.executionSafetyPriority)or 0)<100 and (tonumber(f.authoredCuePulse)or 0)<=.001
end
local airborne565={fireworks=true,comets=true,sphere=true,fracture=true,plasma=true,swarm=true,aurora=true,crystal=true,portal=true,celestial=true}
local function airAnchor565(q,view)
 if not(view and view.valid and finite(q.stage.y)) then return nil end
 for _,k in ipairs({'ex','ey','ez','fx','fy','fz','rx','ry','rz','ux','uy','uz','halfX','halfY'})do if not finite(view[k])then return nil end end
 if view.halfX<=0 or view.halfY<=0 or view.halfX>=pi*.5 or view.halfY>=pi*.5 then return nil end
 local x,y,z=0,0,0
 for _,p in ipairs(q.focuses)do x=x+p.x;y=y+p.y;z=z+p.z end
 local n=#q.focuses;x,y,z=x/n,y/n,z/n
 if x<12 or z<12 or x>q.stage.maxX-4 or z>q.stage.maxZ-4 then return nil end
 local dx,dy,dz=x-view.ex,y-view.ey,z-view.ez
 local depth=dx*view.fx+dy*view.fy+dz*view.fz
 if depth<=1 or abs(dx*view.rx+dy*view.ry+dz*view.rz)>depth*math.tan(view.halfX) or abs(dx*view.ux+dy*view.uy+dz*view.uz)>depth*math.tan(view.halfY) then return nil end
 -- No ground launcher is fabricated. This is an already visible world-air
 -- anchor. Subsequent view changes do not alter the event's coordinates.
 return {x=x,y=max(q.stage.y,y-25),z=z,airY=max(q.stage.y+12,y)}
end
local function centre(sites)
 local x,y,z=0,0,0;for _,p in ipairs(sites)do x=x+p.x;y=y+p.y;z=z+p.z end
 if #sites==0 then return nil end;return {x=x/#sites,y=y/#sites,z=z/#sites}
end
-- One shared composition and one admission decision. The original steam/wave
-- planner is bit-for-bit retained when all new settings are off. New options
-- participate in the same slot budget, not a parallel always-on generator.
function M.plan(q,sites,surface,enabled,sequence,steamOn,waveOn,history,palette,view)
 if not Steam.eligible(q) or type(q.stage)~='table' or not finite(q.stage.maxX) or not finite(q.stage.maxZ) then return nil end
 local c=q.cue;local grand=c.dramaticRole=='climax' or c.dramaticRole=='finale'
 local dur=min(M.MAX_DURATION,c.finish-c.arrival);local seed=hash(q.book.sha..':'..q.book.director..':'..c.id)
 local origin=centre(sites);local air=not origin and airAnchor565(q,view) or nil;local candidates={};local pref={}
 for i,id in ipairs(preferences[q.book.director] or {})do pref[id]=max(0,1-i*.09)end
 local function add(id,layer,score,extra)
  local last=history and history[id] or nil
  local recency=last and max(0,1-(c.arrival-last)/90)*2.2 or 0
  candidates[#candidates+1]={id=id,layer=layer,score=score-recency+rand(seed,#candidates+1,9)*.85,extra=extra}
 end
 if steamOn and #sites>0 then add('steam','ground',.55) end
 local wave,diagnostic
 if waveOn or enabled.terrain then wave,diagnostic=Payoff.wave(q,surface,sites) end
 if waveOn and wave then add('wave','ground',.54,wave) end
 for _,e in ipairs(M.entries)do
  if enabled[e.id] and ((e.id=='terrain' and wave) or (e.id~='terrain' and (origin or (air and airborne565[e.id])))) then
   add(e.id,e.layer,(pref[e.id] or .18),e.id=='terrain' and wave or nil)
  end
 end
 if #candidates==0 then return nil,diagnostic end
 table.sort(candidates,function(a,b)if a.score==b.score then return a.id<b.id end;return a.score>b.score end)
 -- One lead on ordinary drops; at most two complementary layers at selected
 -- large moments. No extra combined slot when Multi-stage is OFF.
 local selected={candidates[1]}
 if sequence and grand and q.book.director~='underground' and dur>=1.15 then
  for i=2,#candidates do if candidates[i].layer~=selected[1].layer then selected[2]=candidates[i];break end end
 end
 if #selected==2 and selected[1].layer=='sky' then selected[1],selected[2]=selected[2],selected[1] end
 local p={sites={},steam=false,wave=nil,extras={},maxDuration=dur,composition='catalog564',historyIds={},origin=origin or air}
 local rr,rz=1,0
 if view and finite(view.rx) and finite(view.rz) then local n=sqrt(view.rx^2+view.rz^2);if n>.01 then rr,rz=view.rx/n,view.rz/n end end
 local bar=finite(c.bar) and clamp(c.bar,.6,4) or 1.8
 for i,v in ipairs(selected)do
  p.historyIds[#p.historyIds+1]=v.id
  if v.id=='steam' then p.steam=true;p.sites=sites
  elseif v.id=='wave' then p.wave=v.extra
  else
   local delay=i==2 and min(bar*.25,dur*.24,.48) or 0
   -- Delay is a source-grid beat fraction; only admission-time choices.
   p.extras[#p.extras+1]={id=v.id,origin=v.id=='terrain' and {x=v.extra.x,y=v.extra.y,z=v.extra.z} or origin or air,airOnly565=v.id~='terrain' and not origin and air~=nil,sites=sites,terrain=v.extra,seed=seed+M.byId[v.id].index*137,delay=delay,duration=dur-delay,stage={maxX=q.stage.maxX,maxZ=q.stage.maxZ},rx=rr,rz=rz,palette=palette or {{.40,.75,1},{.90,.40,.85}}}
   if Designs and Designs.design then Designs.design(p.extras[#p.extras],q) end
  end
 end
 -- Existing vapor duration remains 1.3 s even when a longer particle tail is allowed.
 if #p.extras==0 then p.maxDuration=min(dur,Steam.MAX_DURATION) end
 return p,diagnostic
end
function M.cancel(event,enabled,sequence)
 if not event or not event.extras then return end
 for _,e in ipairs(event.extras)do if not enabled[e.id] or (e.delay>0 and not sequence) then e.cancelled=true end end
end
local function spherical(i,n)
 local yy=1-2*(i-.5)/n;local r=sqrt(max(0,1-yy*yy));local a=i*2.3999632297;return r*cos(a),yy,r*sin(a)
end
local function envelope(t,d,attack,tail)
 return smooth(t/max(.025,attack))*(1-smooth((t-(d-tail))/max(.025,tail)))
end
-- Particles are analytic independent world-space trajectories, not laser rays.
-- A single mesh is used for all types. Volume descriptors have separate bounded
-- ray-integrated density. Geometry is regenerated at exact source time; camera
-- direction is used only to rasterize round sprites, never to move an emitter.
function M.sample(event,age,quality,out,vol)
 out=out or {};vol=vol or {};local n,m=0,0
 local limit=min(quality=='low' and 72 or M.MAX_PARTICLES,event and event.particleLimit564 or M.MAX_PARTICLES)
 local vlimit=min(quality=='low' and 8 or M.MAX_VOLUMES,event and event.volumeLimit564 or M.MAX_VOLUMES)
 local function row(e,x,y,z,w,h,a,col,kind,yaw,tilt,dx,dy,dz)
  if n>=limit or a<=.002 or not(finite(x) and finite(y) and finite(z)) or x<4 or z<4 or x>e.stage.maxX or z>e.stage.maxZ or y<e.origin.y+.05 then return end
  n=n+1;local p=out[n]or {};out[n]=p
  p.x,p.y,p.z,p.w,p.h,p.a,p.color,p.kind=x,y,z,w,h,clamp(a,0,.72),col,kind or 0
  p.yaw,p.tilt,p.dx,p.dy,p.dz=yaw or 0,tilt or 0,dx or 0,dy or 0,dz or 0;p.id=e.id
 end
 local function volume(e,x,y,z,w,h,a,col,mode,phase)
  if m>=vlimit or a<=.002 or x-w<4 or z-w<4 or x+w>e.stage.maxX or z+w>e.stage.maxZ or y<e.origin.y+.05 then return end
  m=m+1;local p=vol[m]or {};vol[m]=p;p.x,p.y,p.z,p.w,p.h,p.a,p.color,p.mode,p.phase,p.id=x,y,z,w,h,clamp(a,0,.82),col,mode,phase,e.id
 end
 if event and finite(age) and age>=0 and age<event.duration then
  local count=#(event.extras or {})
  local per=floor(limit/max(1,count));local pv=floor(vlimit/max(1,count))
  for _,e in ipairs(event.extras or {})do
   local t=age-e.delay;local d=e.duration
   if not e.cancelled and t>=0 and t<d then
    local o=e.origin;local x,y,z=o.x,o.y,o.z;local grand=event.role=='climax' or event.role=='finale';local scale=grand and 1.15 or 1
    local a=envelope(t,d,.10,min(.42,d*.38));local u=t/d;local seed=e.seed;local id=e.id;local cast=e.cast616
    local function r(i,j)return rand(seed,i,j)end
    local function col(i)return e.palette[i%2+1] end
    local function put(i,px,py,pz,w,h,alpha,c,k,yaw,tilt,dx,dy,dz)row(e,px,py,pz,w,h,alpha,c,k,yaw,tilt,dx,dy,dz)end
    local startN,startM=n,m
    if id=='flame' or id=='sparks' or id=='water' then
     local sites=e.sites;local particles=min(per,quality=='low' and 60 or 144)
     if id=='flame' then
      local packets=min(pv,quality=='low' and 8 or 14)
      -- Reserve one attached flame body per qualified emitter. Advected tips
      -- are subordinate; they cannot leave a floating plume while the valve
      -- is still open. The original packet and geometry budgets remain.
      local burn=min(d,grand and 1.20 or 1.05)
      local feed=envelope(t,burn,.13,min(.42,burn*.38))
      local cores=min(#sites,packets)
      for i=1,cores do local s=sites[i];local grow=smooth(t/.28);local h=3.5+(grand and 19 or 15)*grow
       volume(e,s.x,s.y+h,s.z,3.0+1.5*grow,h,feed*.80,fire,1,.13+i*.271)
      end
      for i=1,packets-cores do local s=sites[(i-1)%#sites+1];local q=t-floor((i-1)/#sites)*.065
       if q>0 and q<.94 then local k=q/.94;local h=5+6*k;local fade=envelope(q,.94,.10,.36)*a
        volume(e,s.x+sin(i*2.4+q*8)*k*1.8,s.y+h+62*q-19*q*q,s.z+cos(i*2.4+q*7)*k*1.8,2.7+3.3*k,h,fade*.66,fire,1,r(i,1))end
      end
      particles=min(particles,40)
     end
     for i=1,particles do local s=sites[(i-1)%#sites+1];local life=.65+r(i,1)*.85;local q=t-r(i,2)*min(.5,d*.34)
      if q>=0 and q<life then
       local az=r(i,3)*tau;local speed=(id=='water' and 14 or 6)+r(i,4)*(id=='water' and 30 or 14);local vy=(id=='water' and 42 or 44)+r(i,5)*32
       if id=='flame' then vy=32+r(i,5)*28;speed=speed*.6 end
       if cast then
        local lane=(i-.5)/particles
        if id=='water' then
         if cast==1 then az=(i%2)*pi+.18*sin(7*lane);speed=15+16*lane;vy=53+8*lane
         else az=lane*tau;speed=11+23*lane;vy=40+27*(1-lane) end
        elseif cast==1 then az=(i%2)*pi;speed=18*lane;vy=45+19*lane
        else az=pi*(i%2)+.40*(r(i,3)-.5);speed=13+7*lane;vy=54+12*r(i,5) end
       end
       local h=s.y+.6+vy*q-(id=='water' and 45 or 38)*q*q
       if h>s.y+.2 then local aa=envelope(q,life,.04,.28)*a
        local heat=1-smooth(q/life);local c=id=='water' and col(i) or id=='flame' and color(1,.22+.61*heat,.04+.29*heat) or (i%3==0 and color(.72+.28*heat,.78+.22*heat,.83+.17*heat) or color(1,.28+.61*heat,.055+.33*heat))
        local vx,vz=cos(az)*speed,sin(az)*speed;local w=id=='water' and .43 or .30+r(i,6)*.3
        local dv=vy-2*(id=='water' and 45 or 38)*q
        if cast then vx,vz=vx*e.rx-vz*e.rz,vx*e.rz+vz*e.rx end
        local tail=min(2.6,.55+sqrt(vx*vx+dv*dv+vz*vz)*.030)
        put(i,s.x+vx*q,h,s.z+vz*q,w,id=='water' and min(1.35,tail) or tail,aa*.66,c,id=='water' and 9 or 8,0,0,vx,dv,vz)
       end
      end
     end
    elseif id=='fireworks' then
     -- A genuine ground launch where available; otherwise a direct aerial
     -- shell at the certified air anchor, never a fictitious ground cannon.
     local burst=e.airOnly565 and .045 or min(.40,d*.23)
     local groups=grand and 3 or 2;local each=floor(per/groups)
     for g=1,groups do
      local site=e.airOnly565 and o or e.sites[(g-1)%#e.sites+1]
      local lag=(g-1)*min(.11,d*.055);local q=t-lag
      local spacing=(g-(groups+1)/2)*(e.airOnly565 and 13 or 9)
      local bx=site.x+spacing*e.rx;local bz=site.z+spacing*e.rz
      local by=e.airOnly565 and o.airY+5+(g%2)*5 or site.y+40+g*5
      if q>=0 and q<burst and not e.airOnly565 then
       local f=q/burst;local f2=f*(2-f)
       put(g,bx,site.y+2+(by-site.y-2)*f2,bz,.58,2.7,a*.72,silver,8,0,0,0,1,0)
      elseif q>=burst then
       local v=q-burst;local turn=r(g,8)*tau;local ct,st=cos(turn),sin(turn)
       for j=1,each do
        local dx,dy,dz=spherical(j,each);dx,dz=dx*ct-dz*st,dx*st+dz*ct
        if cast==1 and j%3~=0 then
         local k=j*tau/each;dx,dy,dz=cos(k),sin(k)*.85,sin(k)*.42
        elseif cast==2 then
         local k=(j%7)*tau/7+turn;local spread=.42+.53*j/each
         dx,dy,dz=cos(k)*spread,1.05-.69*spread,sin(k)*spread
        end
        if cast then dx,dz=dx*e.rx-dz*e.rz,dx*e.rz+dz*e.rx end
        -- The outer shell and inner peony remain recognisable, with different
        -- velocities and radial drag, instead of identical glowing ellipses.
        local inner=(j%5==0);local speed=(47+r(j,g)*13)*scale*(inner and .52 or 1)
        local drag=inner and 1.35 or 1.05;local radius=speed*(1-math.exp(-drag*v))/drag
        local vel=speed*math.exp(-drag*v);local gx,gy,gz=dx*vel,dy*vel-13*v,dz*vel
        local heat=1-smooth(v/max(.20,d-burst-lag));local cc=col(j+g)
        local spark=color(cc[1]*(.68+.32*heat)+.20*heat*(1-cc[1]),cc[2]*(.68+.32*heat)+.20*heat*(1-cc[2]),cc[3]*(.68+.32*heat)+.20*heat*(1-cc[3]))
        local aa=envelope(v,d-burst-lag,.065,.38)*a
        -- A larger compact head and independently tapering tail distinguish
        -- a fireworks peony from ordinary spark fountains. Keep trajectories,
        -- count, cue age and palette; no additive particle pass or pulse.
        put(j,bx+dx*radius,by+dy*radius-6.5*v*v,bz+dz*radius,.63+r(j,1)*.43,min(4.5,.76+sqrt(gx*gx+gy*gy+gz*gz)*.060),aa*.80,spark,10,0,0,gx,gy,gz)
       end
      end
     end
    elseif id=='waterfall' or id=='curtain' then
     local drops=min(per,id=='curtain' and 64 or 132);local half=min(34,max(10,#e.sites*14));local base=y+38
     local function curtain(side)
      if not cast then return base,0 end
      local f=side/half
      if id=='curtain' and cast==1 then return base,8*sin(f*5)
      elseif id=='waterfall' and cast==2 then return base+(f>0 and 5 or -5),9*f
      else return base+10*(1-f*f),id=='waterfall' and 4*sin(f*pi) or 0 end
     end
     if id=='curtain' then for i=1,8 do local side=(i-4.5)*half/4;local h=15*smooth(t/.32);if h>.1 then
      local roof,offset=curtain(side)
      put(i,x+e.rx*side-e.rz*offset,roof-h,z+e.rz*side+e.rx*offset,half/8+.08,h,a*.30,col(i),4,math.atan2 and math.atan2(e.rz,e.rx) or math.atan(e.rz,e.rx),0)
     end end;drops=min(drops,per-8)end
     for i=1,drops do local q=t-r(i,1)*min(.56,d*.38);local side=(r(i,2)*2-1)*half;local roof,offset=curtain(side);local ht=roof+r(i,3)*5-13*q-22*q*q
      if q>=0 and ht>y+.3 then local fade=envelope(q,min(d,1.45),.05,.36)*a
       put(i,x+e.rx*side+e.rz*((r(i,4)-.5)*3-offset),ht,z+e.rz*side-e.rx*((r(i,4)-.5)*3-offset),id=='curtain' and .40 or .32,id=='curtain' and 2 or 1.6,fade*.6,id=='curtain' and col(i) or color(1,.38+.36*(1-smooth(q)),.08+.24*(1-smooth(q))),id=='curtain' and 9 or 8,0,0,0,-1,0)
      end
     end
    elseif id=='comets' then
     local groups=quality=='low' and 5 or 9;local trail=min(12,floor(per/groups));for g=1,groups do local az=r(g,1)*tau;local dx,dz=cos(az),sin(az);local cx=x-dx*30;local cz=z-dz*30
      if cast then
       local s=(g-1)/(groups-1)-.5
       local k=cast==1 and (g%2)*pi or pi/2+s*1.9
       dx,dz=e.rx*cos(k)-e.rz*sin(k),e.rz*cos(k)+e.rx*sin(k)
       cx=x-dx*27-e.rz*s*22;cz=z-dz*27+e.rx*s*22
      end
      for j=1,trail do local q=t-(g-1)*.045-(j-1)*.035;if q>=0 then local speed=55+20*r(g,3);local ht=y+58+(r(g,2)-.5)*24-12*q;local f=(1-(j-1)/trail)^2
       put(j,cx+dx*speed*q,ht,cz+dz*speed*q,1.05*f+.22,2.5*f+.35,a*.66*f,col(g),8,0,0,dx,-.16,dz)
      end end
     end
    elseif id=='terrain' and e.terrain then
     local wv=e.terrain;local radius=Payoff.waveRadius573(wv,t/min(d,1.25))
     for i,lane in ipairs(wv.lanes)do local edge=Payoff.waveEdge573(lane,radius);local px,pz,certWidth=Payoff.wavePoint574(wv,lane,radius,1)
      -- Actual horizontal depth-tested ground receiver strips, not a screen wash.
      put(i,px,wv.y+.16,pz,min(2.5+radius*.20,wv.shape574=='directional_front' and certWidth*.80 or 100),2.2,a*edge*.42,col(i),3,math.atan2 and math.atan2(lane.dz,lane.dx) or math.atan(lane.dz,lane.dx),0)
     end
    elseif id=='confetti' or id=='streamers' then
     local groups=id=='streamers' and min(18,floor(per/6)) or per
     for i=1,groups do local s=e.sites[(i-1)%#e.sites+1];local az=r(i,1)*tau;local speed=11+r(i,2)*22;local vy=40+r(i,3)*23
      local q=t-r(i,4)*.22
      if cast then
       local lane=i/groups-.5
       az=(i%2)*pi+lane*(id=='confetti' and .86 or .35)
       if cast==2 and id=='confetti' then az=i*tau/groups end
       speed=10+math.abs(lane)*34;vy=60-26*math.abs(lane)
      end
      local function path(v)
       local flutter=sin(v*7+i)*v*2.5
       if cast then
        local k=az
        if id=='confetti' and cast==2 then k=k+v*1.2 end
        local side,depth=cos(k)*speed*v,sin(k)*speed*v
        if id=='streamers' and cast==1 then
         side=side+sin(v*10+i)*v*3.3;depth=depth+cos(v*10+i)*v*3.3
        else depth=depth+flutter end
        return s.x+e.rx*side-e.rz*depth,s.y+2+vy*v-25*v*v,s.z+e.rz*side+e.rx*depth
       end
       return s.x+cos(az)*speed*v+sin(az)*flutter,s.y+2+vy*v-25*v*v,s.z+sin(az)*speed*v-cos(az)*flutter
      end
      if id=='streamers' and q>.02 then
       local endQ=q;local begin=max(0,q-.32*smooth(q/.28));local step=(endQ-begin)/6
       for j=1,6 do local ax,ay,az1=path(begin+(j-1)*step);local bx,by,bz=path(begin+j*step);local dx,dy,dz=bx-ax,by-ay,bz-az1
        local len=sqrt(dx*dx+dy*dy+dz*dz)
        if len>.04 and min(ay,by)>s.y+.4 then put(i,(ax+bx)*.5,(ay+by)*.5,(az1+bz)*.5,.42,len*.51,a*.62,col(i),6,q*6+i+j*.35,0,dx,dy,dz)end
       end
      elseif id=='confetti' and q>=0 then
       local px,ht,pz=path(q);local yaw=az+q*(3+r(i,5)*6);local tilt=sin(q*7+i)*1.45
       if ht>s.y+.4 then put(i,px,ht,pz,.55+r(i,6)*.5,.65+r(i,7)*.8,a*.62,col(i),2,yaw,tilt)end
      end
     end
    elseif id=='sphere' or id=='celestial' or id=='swarm' then
     local particles=per;local shells=id=='celestial' and 3 or 1;local each=floor(particles/shells)
     for s=1,shells do for i=1,each do local dx,dy,dz=spherical(i,each);local rad=(id=='celestial' and (15+20*s) or 10+27*scale)*smooth(u);local height=id=='celestial' and 60 or 30;local twist=t*.8+s*.4;local px,pz=dx*cos(twist)-dz*sin(twist),dx*sin(twist)+dz*cos(twist)
      if id=='swarm' then local ang=i*tau/each;local minor=cos(i*2.4);local f=smooth((u-.12)/.6);px=(1-f)*cos(ang)*(1+.28*minor)+f*dx;pz=(1-f)*sin(ang)*(1+.28*minor)+f*dz;dy=(1-f)*sin(i*2.4)*.28+f*dy;rad=24+8*smooth(u)end
      if cast then px,dy,pz=Designs.shell(e,cast,id,i,each,s,u,px,dy,pz) end
      put(i,x+px*rad,y+height+dy*rad,z+pz*rad,.45+(s%2)*.23,id=='celestial' and 1.6 or .85,a*.60,col(i+s),id=='celestial' and 1 or 0,0,0,px,dy,pz)
     end end
     if id=='sphere' then volume(e,x,y+30,z,6+13*u,6+13*u,a*.35,col(0),2,.17)end
    elseif id=='gravity' or id=='vortex' then
     for i=1,per do local az=r(i,1)*tau;local rad=7+r(i,2)*21;local q=t-r(i,3)*.45
      if q>=0 then local h=1+10*q+24*q*q;local angle=az+(id=='vortex' and q*4.4 or q*.4);local rr=rad*(id=='vortex' and (.45+q*.68) or 1)
       local xx,zz=0,0
       if cast and id=='gravity' then
        if cast==1 then
         local width=math.ceil(sqrt(per));local size=44/width
         xx,zz=((i-1)%width-(width-1)*.5)*size,(floor((i-1)/width)-(width-1)*.5)*size
         rr=0
        else rr=6+(i%4)*6;angle=i*tau/per+.34*q;h=h+(i%4)*2 end
       elseif cast then
        if cast==1 then
         local k=i%2==0 and 1 or -1
         xx,zz=e.rx*12*k,e.rz*12*k;rr=rr*.54;angle=angle*k
        else rr=rad*(.19+abs(q-.75)) end
       end
       put(i,x+xx+cos(angle)*rr,y+h,z+zz+sin(angle)*rr,.45,.9,a*envelope(q,min(d,1.7),.10,.32)*.60,col(i),1,0,0,-sin(angle),1,cos(angle))
      end
     end
     if id=='vortex' then for i=1,min(pv,8)do local angle=i*.8+t*3;local rr=4+i*.8;volume(e,x+cos(angle)*rr,y+3+i*4*smooth(u),z+sin(angle)*rr,4,5,a*.32,col(i),2,r(i,4))end end
    elseif id=='fracture' then
     -- A deterministic branching crack, progressively revealed in world space.
     local pieces=min(per,56);for i=1,pieces do local lane=(i-1)%4;local j=floor((i-1)/4);local f=j/max(1,floor(pieces/4));local reveal=smooth((u-f*.60)/.10)
      local dir=(lane==0 or lane==2)and -1 or 1;local side=dir*(4+j*4.2);local branch=lane>=2 and 1 or -1;local hx=x+e.rx*side;local hz=z+e.rz*side;local ht=y+53+branch*j*1.15+sin(j*2.1+lane)*4
      if cast then
       local f=j/math.max(1,math.floor(pieces/4))
       if cast==1 then side=dir*(6+f*34);ht=y+43+16*sin(f*pi)+branch*6*f+sin(j*4)*2
       else side=dir*(3+f*(branch>0 and 26 or 10)+sin(j)*2);ht=y+22+f*46 end
       hx=x+e.rx*side;hz=z+e.rz*side
      end
      put(i,hx,ht,hz,.7,3.0,a*reveal*.65,col(i),1,0,0,dir*e.rx,branch*.25,dir*e.rz)
      if n-startN<per and i%3==0 then put(i,hx+sin(i)*2,ht-3*u,hz+cos(i)*2,.4,.5,a*reveal*.5,col(i),0)end
     end
    elseif id=='plasma' or id=='aurora' or id=='portal' then
     local count=min(pv,id=='aurora' and 14 or 12);for i=1,count do local f=(i-.5)/count;local angle=f*tau+t*1.4;local px,py,pz,w,h
      if id=='plasma' then px=x+cos(angle)*22;py=y+26+sin(angle*2+t)*12;pz=z+sin(angle)*22;w=6;h=7
      elseif id=='aurora' then local side=(f-.5)*86;px=x+e.rx*side+e.rz*sin(f*8+t*1.3)*8;pz=z+e.rz*side-e.rx*sin(f*8+t*1.3)*8;py=y+49+sin(f*5+t)*10;w=7;h=13
      else local rr=18+4*sin(angle*3+t);px=x+e.rx*cos(angle)*rr;pz=z+e.rz*cos(angle)*rr;py=y+28+sin(angle)*rr;w=4;h=5 end
      if cast then px,py,pz=Designs.field(e,cast,id,f,u,i) end
      volume(e,px,py,pz,w,h,a*(id=='aurora' and .52 or .62),col(i),2,r(i,4))
     end
     local motes=min(per,id=='aurora' and 32 or 96)
     for i=1,motes do local f=i/motes;local angle=f*tau+t*1.4;local rr=18+5*sin(angle*3+t);local px,py,pz
      if id=='portal' then px=x+e.rx*cos(angle)*rr;pz=z+e.rz*cos(angle)*rr;py=y+28+sin(angle)*rr
      elseif id=='aurora' then local side=(f-.5)*86;px=x+e.rx*side+e.rz*sin(f*8+t*1.3)*8;pz=z+e.rz*side-e.rx*sin(f*8+t*1.3)*8;py=y+49+sin(f*5+t)*10+sin(i)*8
      else px=x+cos(angle)*rr;py=y+26+sin(angle*2+t)*12;pz=z+sin(angle)*rr end
      if cast then px,py,pz=Designs.field(e,cast,id,f,u,i) end
      put(i,px,py,pz,.4,.7,a*.42,col(i),0)
     end
    elseif id=='crystal' then
     local count=min(floor(per/8),18);for i=1,count do local az=r(i,1)*tau;local rr=10+r(i,2)*25;local ht=y+6+30*smooth(u)+r(i,3)*15
      local yaw=az+t*(.7+r(i,4));local tilt=sin(t+i)*.55;local sz=1+r(i,5)*2
      if cast then
       local f=i/count
       if cast==1 then az=tau*f;rr=22;ht=y+8+f*38*smooth(u)
       else az=tau*f+u*2.4;rr=14+12*(i%2);ht=y+30+11*sin(az*2) end
      end
      put(i,x+cos(az)*rr*smooth(u),ht,z+sin(az)*rr*smooth(u),sz,sz*1.8,a*.62,col(i),5,yaw,tilt)
     end
    end
    -- Per-family allocation, independent of the number of configured trials.
    while n>startN+per do out[n]=nil;n=n-1 end
    while m>startM+pv do vol[m]=nil;m=m-1 end
   end
  end
 end
 for i=n+1,#out do out[i]=nil end;for i=m+1,#vol do vol[i]=nil end
 return out,vol,n,m
end
return M
