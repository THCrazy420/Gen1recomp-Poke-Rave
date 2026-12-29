local V=...
local D={}
local Finder=V.require('LightFxCueFinder1173')
local function sourceTime(sc,clock)
 local t,why=clock.cursor(sc)
 if type(t)~='number' or t~=t or t<0 or t==math.huge then
  return nil,why or 'Source clock unavailable'
 end
 return t
end
D.pages={'CUE & LOOKS','FIXTURE GROUPS','TIMING MARKS','SOURCE & CAMERA','CUE FINDER'}
D.actions={
 {{'trim','Trim tail…'},{'stretch','Stretch…'},{'looknext','Select look ›'},{'newlook','New look…'},{'updatelook','Edit look…'},{'linklook','Link look'},{'override','Cue colors…'},{'nolook','Use project colors'},{'users','Next linked cue'}},
 {{'fixture','Fixture ›'},{'group','Group ›'},{'newgroup','New group…'},{'member','Toggle member'},{'role','Group by role…'},{'patch','Patch group'},{'membercolor','Member colors…'},{'inherit','Inherit colors'},{'isolate','Rehearse group'},{'membermute','Mute / unmute'}},
 {{'track','Guide track ›'},{'mark','Select mark ›'},{'newmark','Add mark here…'},{'movemark','Move mark…'},{'snap','Snap cue once'},{'follow','Follow mark'},{'unlink','Unlink cue'}},
 {{'fixture','Fixture ›'},{'owner','Go to color owner'},{'background','Previous source'},{'beam','Go to active beam'},{'camera','Hold time / camera'},{'snapshots','Read A/B pair'},{'recordwalk','Record walk'},{'reviewwalk','Review walk'},{'intentview','Intent view ›'},{'intent','Set framing intent'}},
 Finder.actions,
}
local function pick(rows,index) return rows and rows[math.max(1,math.min(#rows,tonumber(index) or 1))] end
local function cycle(rows,i) return #rows>0 and (i or 1)%#rows+1 or 1 end
local guides={'VOCALS','DRUMS','PHRASES','ALL'}
local function marks(p,lane)
 local r={};for i,m in ipairs(p.markers or {}) do if lane=='ALL' or m.type=='timing_'..lane then r[#r+1]={index=i,item=m} end end;return r
end
local function selection(sc)
 local p=sc.project;local s=p.lightshow
 local lane=guides[sc.guideTrack482 or 1]
 local ms=marks(p,lane)
 return pick(s.cues,sc.lightCueIndex),pick(s.looks,sc.look482),pick(s.fixtures,sc.fixture482),pick(s.fixtureGroups,sc.group482),
        lane,pick(ms,sc.mark482),ms
end
local function name(r,default) return r and (r.name or r.id) or default end
local function coltext(a,b) return a and b and string.format('%.3f / %.3f',a,b) or 'automatic' end
function D.describe(sc,M,clock)
 if sc.programPage482==5 then return Finder.describe(sc,M) end
 local p=sc.project;local c,look,f,g,lane,m=selection(sc)
 local index=sc.programPage482 or 1
 local text={}
 text[1]=c and ('Cue '..(sc.lightCueIndex or 1)..' · '..c.type..' · bar '..string.format('%.3f',c.bar+1)) or 'Select or add a cue in Timeline'
 if index==1 then
  local a,b,_,linked=M.LightAuthor.colors(p.lightshow,c or {})
  text[2]='Selected look · '..name(look,'none')..(look and (' · '..#M.lookUsers(p,look.id)..' linked cues') or '')
  text[3]=(linked and ('Linked · '..linked.name) or 'Cue / project')..' · '..coltext(a,b)..(c and (' · '..string.format('%.2f s',c.duration)) or '')
 elseif index==2 then
  text[2]='Group · '..name(g,'none')..(g and (' · '..#g.members..' members') or '')
  text[3]='Fixture · '..name(f,'none')
  if f and g then for _,id in ipairs(g.members) do if id==f.id then text[3]=text[3]..' · member' end end end
  if c and g and c.fixtureGroupId==g.id and f then
   local ov=c.fixtureOverrides and c.fixtureOverrides[f.id]
   if ov and ov.muted then text[3]='MUTED · '..text[3] end
  end
 elseif index==3 then
  text[2]=lane..' · '..name(m and m.item,'no timing mark')..(m and (' · bar '..string.format('%.3f',m.item.bar+1)) or '')
  local linked='independent'
  if c and c.timingMarkerId then for _,q in ipairs(p.markers or {})do if q.id==c.timingMarkerId then linked='follows '..q.name end end end
  text[3]='Cue · '..linked
 else
  local t,why=sourceTime(sc,clock)
  if not t then return {text[1],why,'Resume or stop playback to review'},g,f end
  local owner=M.lightColorSource(p,t,f and f.id)
  text[1]=string.format('%.3f s · Scene · %s',t,name(owner.scene,'Director / project'))
  if owner.scene then text[1]=text[1]..' · '..coltext(owner.scene.colorA,owner.scene.colorB) end
  local bg=owner.background
  text[2]='Previous · '..name(bg,'Director / project')..' · '..coltext(bg and bg.colorA or owner.projectA,bg and bg.colorB or owner.projectB)
  local view=M.LightAuthor.views[sc.intentView482 or 1]
  local expectation=c and c.viewIntent and c.viewIntent[view]
  text[2]=text[2]..' · '..view..' '..(expectation=='VISIBLE' and 'visible intended' or expectation=='OFF_CAMERA' and 'off-camera intended' or 'unmarked')
  local b=owner.fixtures[1]
  for _,q in ipairs(owner.fixtures) do if c and q.cueId==c.id then b=q;break end end
  text[3]=name(f,'Choose fixture')..' · '..(b and (b.cueId..' · '..coltext(b.colorA,b.colorB)..' · '..(b.sourceA==b.sourceB and b.sourceA or b.sourceA..'/'..b.sourceB)) or 'no active fixture cue')
 end
 return text,g,f
end
function D.action(sc,key,M,H,clock,camera,dirty)
 if key=='page' then
  sc.programPage482=cycle(D.pages,sc.programPage482)
  if sc.programPage482==5 then return Finder.open(sc,M) end
  return true
 end
 if sc.programPage482==5 then return Finder.action(sc,key,M,clock) end
 local p=sc.project
 local c,look,f,g,lane,m,ms=selection(sc)
 local projectId=p.id
 local function finish(ok,why)
  if ok then
   local _,index;if c then _,index=M.lightCueById(p,c.id) end
   if index then sc.lightCueIndex=index end
   dirty(sc,false);sc.status=type(why)=='string' and why or 'SHOW UPDATED'
  else sc.status=tostring(why or 'Selection unavailable') end
  return ok~=nil and ok~=false
 end
 local function jump(id)
  local _,i=M.lightCueById(p,id);if not i then return false end
  sc.lightCueIndex=i;sc.status='SELECTED '..id;return true
 end
 local function prompt(label,initial,apply)
  local revision=p._changeSerial
  H.beginKeyboard(sc,label,initial,function(value)
   if sc.project~=p or sc.approvedTab~='LIGHTSHOW' or sc.lightStudioMode~='PROGRAM' or p._changeSerial~=revision then
    sc.status='Show changed during edit';return
   end
   local q,e=apply(value);finish(q,e)
  end)
  return true
 end
 local function colors(raw)
  local x,y=raw:match('^%s*([%d.]+)%s*,%s*([%d.]+)%s*$')
  x,y=tonumber(x),tonumber(y)
  if x and y and x>=0 and x<=1 and y>=0 and y<=1 then return x,y end
 end
 local function initial(a,b) return string.format('%.3f, %.3f',a or 0,b or .5) end
 if key=='cue' then sc.lightCueIndex=cycle(p.lightshow.cues,sc.lightCueIndex);return true end
 if key=='looknext' then sc.look482=cycle(p.lightshow.looks or {},sc.look482);return true end
 if key=='fixture' then sc.fixture482=cycle(p.lightshow.fixtures,sc.fixture482);return true end
 if key=='group' then sc.group482=cycle(p.lightshow.fixtureGroups or {},sc.group482);return true end
 if key=='track' then sc.guideTrack482=cycle(guides,sc.guideTrack482);sc.mark482=1;return true end
 if key=='mark' then sc.mark482=cycle(ms,sc.mark482);return true end
 if key=='newlook' then
  local a,b=M.LightAuthor.colors(p.lightshow,c or {})
  return prompt('LOOK NAME','New look',function(raw)
   local q,e=M.createShowLook(p,raw,a or 0,b or .5);if q then sc.look482=#p.lightshow.looks end;return q,e
  end)
 elseif key=='updatelook' and look then
  return prompt(look.name..' / HUES A,B (0–1)',initial(look.colorA,look.colorB),function(raw)
   local a,b=colors(raw);return M.updateShowLook(p,look.id,look.name,a,b)
  end)
 elseif key=='users' and look then
  local users=M.lookUsers(p,look.id);if #users==0 then return finish(false,'Look has no linked cues') end
  local at=0;for i,q in ipairs(users) do if c and c.id==q.id then at=i end end
  return jump(users[at%#users+1].id)
 elseif key=='linklook' and c and look then return finish(M.setCueLook(p,c.id,look.id))
 elseif key=='nolook' and c then return finish(M.setCueLook(p,c.id,nil))
 elseif key=='override' and c then
  local a,b=M.LightAuthor.colors(p.lightshow,c)
  return prompt('CUE HUES A,B (0–1)',initial(a,b),function(raw)
   local x,y=colors(raw);if not x then return nil,'Enter two hues, each 0–1' end
   return M.editLightCue(p,c.id,{colorA=x,colorB=y,palette='Custom',manualLock=true})
  end)
 elseif (key=='trim' or key=='stretch') and c then
  return prompt(key=='trim' and 'TRIM TAIL TO SECONDS' or 'STRETCH TO SECONDS',tostring(c.duration),function(raw)
   local d=tonumber(raw);if not d or d~=d or d<.02 or d>600 then return nil,'Enter .02–600 seconds' end
   if key=='trim' then return M.trimLightCue(p,c.id,d) end
   return M.editLightCue(p,c.id,{duration=d,manualLock=true})
  end)
 elseif (key=='newgroup' or key=='role') and f then
  return prompt('FIXTURE GROUP NAME',key=='role' and f.role or 'New group',function(raw)
   local ids={};if key=='role' then for _,q in ipairs(p.lightshow.fixtures) do if q.role==f.role and q.mapId==f.mapId then ids[#ids+1]=q.id end end else ids[1]=f.id end
   local q,e=M.createFixtureGroup(p,raw,ids);if q then sc.group482=#p.lightshow.fixtureGroups end;return q,e
  end)
 elseif key=='member' and g and f then return finish(M.toggleFixtureGroupMember(p,g.id,f.id))
 elseif key=='patch' and c and g then
  if c.fixtureGroupId==g.id and not c.fixtureId and not c.orphanedFixtureId then
   sc.status='Group already patched';return true
  end
  return finish(M.assignCueGroup(p,c.id,g.id))
 elseif (key=='membercolor' or key=='membermute' or key=='inherit') and c and f then
  if not g or c.fixtureGroupId~=g.id then return finish(false,'Select the group patched to this cue') end
  local ov=c.fixtureOverrides and c.fixtureOverrides[f.id] or {}
  if key=='membermute' then
   return finish(M.setGroupMemberOverride(p,c.id,f.id,{colorA=ov.colorA,colorB=ov.colorB,muted=not ov.muted}))
  elseif key=='inherit' then
   return finish(M.setGroupMemberOverride(p,c.id,f.id,ov.muted and {muted=true} or nil))
  end
  local a,b=M.LightAuthor.colors(p.lightshow,c)
  return prompt('MEMBER HUES A,B (0–1)',initial(ov.colorA or a,ov.colorB or b),function(raw)
   local a,b=colors(raw);if not a then return nil,'Enter two hues, each 0–1' end
   return M.setGroupMemberOverride(p,c.id,f.id,{colorA=a,colorB=b,muted=ov.muted})
  end)
 elseif key=='intentview' then sc.intentView482=cycle(M.LightAuthor.views,sc.intentView482);return true
 elseif key=='intent' and c then
  local view=M.LightAuthor.views[sc.intentView482 or 1];local value=c.viewIntent and c.viewIntent[view]
  local nextValue
  if not value then nextValue='VISIBLE' elseif value=='VISIBLE' then nextValue='OFF_CAMERA' end
  return finish(M.setCueViewIntent(p,c.id,view,nextValue))
 elseif key=='recordwalk' then
  local t=clock.cursor(sc);local ok,msg=camera.beginWalk(sc,t);sc.status=msg;return ok
 elseif (key=='isolate' and g) or key=='camera' or key=='reviewwalk' then
  local time,why=clock.cursor(sc);if not time then return finish(false,why) end
  local route
  if key=='reviewwalk' then
   route=camera.walkFor(sc);if not route or #route.poses<2 then return finish(false,'Record walk, close Studio and walk on this map first') end
   time=route.time
  end
  if sc.transport and sc.transport.project==p and sc.transport.state=='playing' then sc.transport:pause() end
  local ok,e=clock.seek(sc,time);if not ok then return finish(false,e) end
  sc.groupPreview482=key=='isolate' and {projectId=projectId,id=g.id} or nil
  sc.lightStudioMode='CAMERA';sc.lightPreviewMode972=(key~='isolate' and c) and 'CUE' or 'ALL'
  local armed,msg=camera.armLive(sc,true);sc.status=armed and ('HOLD '..string.format('%.3f',time)..' s / CAPTURE A, CHANGE VIEW, CAPTURE B') or tostring(msg)
  if armed and route then
   local ok,why=camera.select(sc,'APPROACH')
   sc.status=ok and ('Walk 1/'..#route.poses..' / tap Walk > to advance') or why
   return ok
  end
  return armed
 elseif key=='newmark' and lane~='ALL' then
  local t,why=sourceTime(sc,clock);if not t then return finish(false,why) end
  local bar=M.barAtSeconds(p,t)
  return prompt('TIMING MARK NAME','Pickup',function(raw)
   local label=raw:match('^%s*(.-)%s*$');if #label<1 or #label>48 then return nil,'Name must be 1–48 characters' end
   local q=M.addMarker(p,bar,label,'timing_'..lane)
   for i,v in ipairs(marks(p,lane)) do if v.item==q then sc.mark482=i end end;return q
  end)
 elseif key=='movemark' and m then
  return prompt('TIMING MARK BAR (1-BASED)',tostring(m.item.bar+1),function(raw)
   local bar=tonumber(raw);if not bar or bar~=bar or bar<1 or bar>131072 then return nil,'Enter a valid song bar' end
   return M.moveMarker(p,m.index,bar-1)
  end)
 elseif (key=='snap' or key=='follow') and c and m then return finish(M.linkCueMarker(p,c.id,m.index,key=='follow'))
 elseif key=='unlink' and c then return finish(M.editLightCue(p,c.id,{bar=c.bar}))
 elseif key=='owner' or key=='background' or key=='beam' then
  local t,why=sourceTime(sc,clock);if not t then return finish(false,why) end
  local a=M.lightColorSource(p,t,f and f.id)
  local q=key=='owner' and a.scene or key=='background' and a.background
  if key=='beam' and #a.fixtures>0 then
   local index=0;for i,v in ipairs(a.fixtures)do if c and v.cueId==c.id then index=i end end
   q=a.fixtures[index%#a.fixtures+1]
  end
  if q then return jump(q.cueId or q.id) end;return finish(false,'No authored source at this time')
 elseif key=='snapshots' then sc.status=camera.comparisonSummary(sc);return true end
 return finish(false,'Choose a cue, look, timing mark or fixture for this edit')
end
return D
