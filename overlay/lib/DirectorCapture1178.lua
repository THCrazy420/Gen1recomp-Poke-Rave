-- Translate a scheduled phrase into the existing Light FX vocabulary.
-- Project bars follow the source grid. Durations and key offsets are in
-- project seconds so destination tempo/meter edits are respected on paste.
-- This is an editor command, never part of the realtime renderer.
local V=...
local D={}
local min,max,abs,floor=math.min,math.max,math.abs,math.floor
local pattern={
 ['melodic bloom']='double_fan',['curtain reveal']='sky_sweep',
 ['receding tunnel']='burst_tunnel',['twin helix']='rave_portal',
 ['low recoil']='kinetic_grid',['radial break']='burst_tunnel',
 ['horizon peel']='sky_sweep',['open centre']='laser_cage',
 ['diagonal fracture']='scanner_lattice',['travelling fan']='double_fan',
 ['inverted cascade']='kinetic_grid',['echo arch']='rave_portal'}
local signatures={'double_fan','scanner_lattice','sky_sweep','burst_tunnel','rave_portal','laser_cage','kinetic_grid'}
local support={'laser_family','wash','cloud_brightness','fixture_focus','environmental_illumination'}
local group={'lasers','wash','clouds','fixture_focus','environment'}
local function unit(x)return min(1,max(0,x))end
local function position(s,t)
 local tr=s.tr
 if tr.custom and tr.tempoVerified and tr.tempoMap and #tr.tempoMap>0 then
  local origin=tr.beatOrigin or 0
  if t<origin then return (t-origin)*tr.tempoMap[1].bpm/(60*(tr._meter1177 or 4)) end
  local bar=V.require('CustomMusic').positionAtSeconds(tr,t)
  return bar
 end
 return t/s.book.bar
end
local function shape(t,v)return {at=t,value=unit(v),curve='SMOOTH'} end
-- Offset the saved aim rather than moving the fixture. Source control
-- points use (horizontal, depth, elevation), map axes use X, Z, Y.
local function motion(scene,c,t,rank)
 local mx,my,mz=0,0,0
 if c then
  local C=V.require('DirectorConcert1175')
  local a=c.rhythm1175
  local u=unit((t-c.arrival-a[rank*2+1])/(a[rank*2+2]-a[rank*2+1]))
  local phase=unit((t-c.arrival)/max(.01,c.finish-c.arrival))*2
  local k=phase<1 and 1 or 2
  local f=phase-(k-1)
  local x,y=C.pose(c,rank,rank%2==0 and -.7 or .7,.05)
  local d1,y1,x1=C.leg(c,rank,k,0,y,x)
  local d2,y2,x2=C.leg(c,rank,k+1,0,y,x)
  mx=u*16*(x1+(x2-x1)*f)
  my=u*20*(y1+(y2-y1)*f)
  mz=u*28*(d1+(d2-d1)*f)
 elseif scene and scene.staging1177 then
  local p=scene.staging1177
  local u=unit((t-scene.start)/(scene.finish-scene.start))
  local k=u<.5 and 2 or 5
  local f=min(1,u*2-(k==5 and 1 or 0))
  mx=p[k]+(p[k+3]-p[k])*f
  mz=p[k+1]+(p[k+4]-p[k+1])*f
  my=p[k+2]+(p[k+5]-p[k+2])*f
 end
 return mx,my,mz
end
local function records(M,s,p,start,fixture)
 local C=V.require('DirectorConcert1175')
 local book,lo,hi=s.book,s.from,s.to
 local origin=position(s,lo)
 local free=book.import612 and not book.import612.verified
 local startTime=M.secondsAtBar(p,start)
 local function bar(t)
  if free then return M.barAtSeconds(p,startTime+(t-lo)) end
  return start+(position(s,t)-origin)
 end
 local boundaries,events={lo,hi},{}
 local function edge(t)if t>lo and t<hi then boundaries[#boundaries+1]=t end end
 for _,e in ipairs(s.cues)do
  local c=e.c
  if c and c.rhythm1175 and c.finish>lo and c.start<hi then
   events[#events+1]=c
   edge(c.start);edge(c.arrival);edge(c.finish)
  end
 end
 for _,r in ipairs(book.sceneScores)do
  if r.finish>lo and r.start<hi then
   -- A scene boundary under a protected arrival cannot split its attack.
   local inside=false
   for _,c in ipairs(events)do if c.start<r.start and r.start<c.finish then inside=true;break end end
   if not inside then edge(r.start) end
  end
 end
 table.sort(boundaries)
 local out={}
 local pair=C.families1178[book.director]
 for i=2,#boundaries do
  local a,z=boundaries[i-1],boundaries[i]
  local mid=(a+z)*.5
  local c,scene
  for _,ev in ipairs(events)do if ev.start<=mid and mid<ev.finish then c=ev;break end end
  for _,r in ipairs(book.sceneScores)do if r.start<=mid and mid<r.finish then scene=r;break end end
  local first,last=bar(a),bar(z)
  local st=M.secondsAtBar(p,first)
  local span=M.secondsAtBar(p,last)-st
  if span>=.02 and (c or scene) then
   local seq=c and c.sequence1177
   local name=seq and seq[1] or scene and scene.staging1177 and scene.staging1177[1] or 'phrase'
   local speed=c and c.bar/max(.15,c.rhythm1175[2]-c.rhythm1175[1])*.25 or 1
   local opening=c and mid>=c.arrival
   local slots=fixture and #fixture>0 and #fixture or 1
   local function lane(mode,index)
    local laser=mode==1
    local rank=(index-1)%4
    local keys,aim={},nil
    if laser and fixture and fixture[index] then aim={} end
    local q={type=support[mode],lane=group[mode],bar=first,duration=span,
     movementPattern=laser and (pattern[name] or signatures[s.director]) or 'hold',
     movementSpeed=laser and min(4,max(.25,speed)) or 1,
     spread=laser and (opening and .85 or c and .32 or .56) or .5,
     intensityKeys=keys,fixtureMotionKeys=aim,fixtureId=aim and fixture[index].id,
     fixtureRole=laser and 'laser_projector' or nil,layer=mode,
     amount=laser and (c and (c.gentle607 and .73 or .95) or .72) or .66,
     director1178=book.director,phrase1178=name,origin='GENERATED'}
    -- Sample in source seconds, retaining the leading edge on the way
    -- out. Keep key spacing valid on abrupt tempo changes.
    local samples={a,z}
    for j=1,7 do samples[#samples+1]=a+(z-a)*j/8 end
    if opening and not laser then
     local first=pair[1]
     if first~=3 and c.invert1175 then first=pair[2] end
     local mix=c.mix1177 or 11
     local delay,fade=C.mixPoints(c,mode==first and floor(mix*.1) or mix%10)
     for _,offset in ipairs({delay,delay+fade})do
      local t=c.arrival+offset
      if t>a and t<z then samples[#samples+1]=t end
     end
    elseif opening then
     local dt=c.rhythm1175
     for k=1,8 do
      local t=c.arrival+dt[k]
      if t>a and t<z and (not aim or k==2*rank+1 or k==2*rank+2) then samples[#samples+1]=t end
     end
    end
    table.sort(samples)
    for j,t in ipairs(samples)do
     local x=(M.secondsAtBar(p,bar(t))-st)/span
     local lastKey=keys[#keys]
     if j==1 or j==#samples or (x-lastKey.at>=.01 and x<=.99 and #keys<(aim and 11 or 15)) then
      x=j==1 and 0 or j==#samples and 1 or x
      local moment=min(z-1e-7,t)
      local v=C.preview(book,moment,c,rank,mode,scene)
      if laser and not aim and c then
       for r=1,3 do v=v+C.preview(book,moment,c,r,mode,scene)end
       v=v*.25
      end
      local solo,pan,rise,weight,clearance,reply
      if not c then
       solo,pan,rise,weight,clearance,reply=V.require('DirectorInstrumentSolo607').at(book,moment,true)
       if solo and (not laser or rank>0) then v=v*(1-.38*clearance+.15*reply) end
      end
      keys[#keys+1]=shape(x,v)
      if aim then
       local dx,dy,dz=motion(scene,c,moment,rank)
       if solo and rank==0 then
        dx=dx*(1-weight)+pan*64*weight
        dy=dy*(1-weight)+rise*64*weight
       end
       aim[#aim+1]={at=x,dx=dx,dy=dy,dz=dz,mix=.25+.5*v,curve='SMOOTH'}
      end
     end
    end
    -- Keep default fades at true scene boundaries. At the split itself
    -- the contraction ends exactly where the outward journey begins.
    if c and abs(a-c.arrival)<1e-6 and a>lo then q.fadeIn=0 end
    if c and abs(z-c.arrival)<1e-6 and z<hi then q.fadeOut=0 end
    out[#out+1]=q
   end
   for slot=1,slots do lane(1,slot) end
   lane(pair[1],1);lane(pair[2],1)
  end
 end
 return out,bar(hi)
end
local function overlaps(a,b,c,d)return a<d-.000001 and c<b-.000001 end
-- Per-lane replacement protects manual records, locks, muted cues and
-- crossing tails. A protected control on one lane does not block another.
function D.preview(M,s,p,start,patch)
 if not (s.book and s.from and s.to and s.to>s.from and p and p.lightshow and p.lightshow.cues)then
  return nil,'Choose a verified phrase and project'
 end
 if type(start)~='number' or start<0 or start>4095 or start~=start then return nil,'Check destination bar' end
 local fixtures={}
 if patch then
  for _,f in ipairs(p.lightshow.fixtures or {})do
   if f.enabled and f.role=='laser_projector' and f.anchorMode=='WORLD_FIXED' then
    fixtures[#fixtures+1]=f
    if #fixtures==4 then break end
   end
  end
  if #fixtures==0 then return nil,'Patch an enabled laser in Light FX' end
 end
 local rows,finish=records(M,s,p,start,fixtures)
 local view={project=p,show=p.lightshow,revision=p._changeSerial,book=s.book,
  start=start,finish=finish,first=s.from,last=s.to,source=s.tr.contentHash,
  free=s.book.import612 and not s.book.import612.verified,keep={},add={},remove={},blocked=0,protected=0,summary={},fixtures=#fixtures}
 local left,right=M.secondsAtBar(p,start),M.secondsAtBar(p,finish)
 local veto,candidates={},{}
 for _,q in ipairs(p.lightshow.cues)do
  local a=M.secondsAtBar(p,q.bar)
  local z=a+q.duration
  if overlaps(a,z,left,right) then
   if q.origin=='GENERATED' and not (q.manualLock or q.muted or q.orphanedFixtureId or q.timingMarkerId)
     and a>=left-.000001 and z<=right+.000001 then
    candidates[#candidates+1]={q,a,z}
   else
    veto[#veto+1]={q,a,z}
    view.protected=view.protected+1
    view.summary[#view.summary+1]={'Keep',q}
   end
  end
 end
 local removed={}
 for _,q in ipairs(rows)do
  local a=M.secondsAtBar(p,q.bar)
  local z=a+q.duration
  local enabled=(p.lightshow.lanes or {})[q.lane]
  local blocked=enabled and enabled.enabled==false
  for _,v in ipairs(veto)do
   if (v[1].lane==q.lane or v[1].type=='blackout') and overlaps(a,z,v[2],v[3]) then blocked=true;break end
  end
  if blocked then
   view.blocked=view.blocked+1
   view.summary[#view.summary+1]={'Skip',q}
  else
   view.add[#view.add+1]=q
   view.summary[#view.summary+1]={'Add',q}
   for _,v in ipairs(candidates)do
    if v[1].lane==q.lane and overlaps(a,z,v[2],v[3]) then removed[v[1]]=true end
   end
  end
 end
 for _,q in ipairs(p.lightshow.cues)do
  if removed[q] then
   view.remove[#view.remove+1]=q
   view.summary[#view.summary+1]={'Replace',q}
  else view.keep[#view.keep+1]=q end
 end
 if #view.add+#view.keep>2048 then return nil,'Cue limit / shorten the loop' end
 if #view.add==0 then return nil,'No free lanes in this phrase' end
 return view
end
return D
