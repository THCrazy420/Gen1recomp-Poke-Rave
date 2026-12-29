-- Cue Finder is a navigation tool for PROGRAM. It has no transport, playback
-- clock, optical output or project edits. Follow the selected ID into the
-- existing timeline or cue inspector to make the actual edit.
local F={}
F.actions={
 {'findBack','Prev section'},{'findAhead','Next section'},{'findFilter','Filter ›'},
 {'findPrev','Prev cue'},{'findFrame','Frame cue'},{'findInspect','Edit cue'},
 {'findNow','At playhead'},{'findAll','Whole song'},{'findRefresh','Refresh'},
}
local filters={'All','Tails','Locked','Muted','Flash','Orphaned'}
local function finite(x)
 return type(x)=='number' and x==x and x>=0 and x<math.huge
end
local function earlier(a,b)
 if a.bar==b.bar then return a.index<b.index end
 return a.bar<b.bar
end
local function current(sc)
 local s=sc._lightFinder1173
 local p=sc.project
 if s and s.refs.project==p and s.serial==p._changeSerial and
    s.refs.cues==p.lightshow.cues and s.refs.sections==p.arrangement and
    s.n==#p.lightshow.cues and s.a==#(p.arrangement or {}) then return s end
end
local function selected(sc,s)
 local item=s.matches[s.pos]
 if not item then return end
 local q=sc.project.lightshow.cues[item.index]
 if q and q.id==item.id and q.bar==item.bar and q.duration==item.duration and
    sc.lightCueIndex==item.index then return q end
end
-- Called only on explicit requests. Do not retain a project, history or
-- fixture object graph when the editor opens a different song.
local function index(sc,M)
 local p=sc.project
 local cues,arr=p.lightshow.cues,p.arrangement or {}
 sc._lightFinder1173=nil
 if #cues>2048 then return nil,'Cue limit exceeded' end
 local s={serial=p._changeSerial,n=#cues,a=#arr,tracks={},sections={},section=0,
          matches={},pos=0,filter=1,invalid=0,
          refs=setmetatable({project=p,cues=cues,sections=p.arrangement},{__mode='v'})}
 local ids={}
 for _,q in ipairs(cues) do
  if type(q)=='table' and type(q.id)=='string' and q.id~='' then ids[q.id]=(ids[q.id] or 0)+1 end
 end
 for i,q in ipairs(cues) do
  if type(q)=='table' and ids[q.id]==1 and finite(q.bar) and finite(q.duration) and q.duration>0 then
   s.tracks[#s.tracks+1]={index=i,id=q.id,bar=q.bar,duration=q.duration}
  else s.invalid=s.invalid+1 end
 end
 table.sort(s.tracks,earlier)
 for i,a in ipairs(arr) do
  if type(a)=='table' and finite(a.startBar) and finite(a.bars) and a.bars>0 then
   s.sections[#s.sections+1]={index=i,bar=a.startBar,stop=a.startBar+a.bars}
  end
 end
 table.sort(s.sections,earlier)
 sc._lightFinder1173=s
 return s
end
local function at(p,M,item)
 if not item.first then item.first=M.secondsAtBar(p,item.bar) end
 return item.first
end
local function inRange(p,M,item,section,time)
 -- Half-open ranges. A cue ending exactly at the boundary belongs only
 -- to the section it just finished in. Durations are seconds, never bars.
 if time then
  local start=at(p,M,item)
  return start<=time and start+item.duration>time,start<time
 end
 if not section then return true,false end
 if item.bar>=section.stop then return false,false end
 if item.bar>=section.bar then return true,false end
 return at(p,M,item)+item.duration>at(p,M,section)+1e-9,true
end
local function matches(M,q,filter,tail)
 return filter==1 or (filter==2 and tail) or (filter==3 and q.manualLock) or
  (filter==4 and q.muted) or (filter==5 and M.isRapidFlashCue(q)) or
  (filter==6 and q.orphanedFixtureId)
end
local function selectMatch(sc,s,d)
 local n=#s.matches
 if n==0 then sc.status='No matching cues';return true end
 s.pos=(s.pos-1+d)%n+1
 sc.lightCueIndex=s.matches[s.pos].index
 sc.status='Cue Finder · '..s.pos..' / '..n
 return true
end
local function scan(sc,M,s)
 local p=sc.project
 s.matches={};s.pos=0
 local section=s.sections[s.section]
 for _,item in ipairs(s.tracks) do
  local q=p.lightshow.cues[item.index]
  local inside,tail=inRange(p,M,item,section,s.time)
  if inside and matches(M,q,s.filter,tail) then
   s.matches[#s.matches+1]=item
   if sc.lightCueIndex==item.index then s.pos=#s.matches end
  end
 end
 return selectMatch(sc,s,s.pos==0 and 1 or 0)
end
function F.open(sc,M)
 local s,why=index(sc,M)
 if not s then sc.status=why;return false end
 return scan(sc,M,s)
end
function F.describe(sc,M)
 local s=current(sc)
 if not s then return {'Show changed','Refresh to find current cues','No transport change'} end
 local section=s.sections[s.section]
 local title
 if section then
  local a=sc.project.arrangement[section.index]
  local scene=M.scene(sc.project,a.sceneId)
  local label=a.name or (scene and scene.name) or 'Section'
  title=string.format('%d/%d · B%g · %s%s',s.section,#s.sections,section.bar+1,a.muted and '[M] ' or '',label)
 elseif s.time then title=string.format('Playhead snapshot · %.3f s',s.time)
 else title='Whole song · '..#s.sections..' sections' end
 local info=filters[s.filter]..' · '..s.pos..' / '..#s.matches
 if s.invalid>0 then info=info..' · '..s.invalid..' skipped' end
 local q=selected(sc,s)
 local row=q and string.format('B%.3f · %s · %.2f s',q.bar+1,q.type or 'Cue',q.duration)
              or (#s.matches>0 and 'Selection changed · Refresh' or 'No matches in this range')
 return {title,info,row}
end
-- Keep in sync with the two banks in BeatMakerApprovedUI.lightWorkbench886.
local function lanePage(q)
 local t=(tostring(q.lane or '')..' '..tostring(q.type or '')):upper()
 if t:find('BLACK',1,true) then return 2 end
 for _,k in ipairs({'LASER','BEAM','COLOR','PALETTE','WASH','FOG','HAZE','STROBE'}) do
  if t:find(k,1,true) then return 1 end
 end
 return 2
end
function F.action(sc,key,M,clock)
 if key=='findRefresh' then return F.open(sc,M) end
 local s=current(sc)
 if not s then sc.status='Show changed · Refresh Cue Finder';return false end
 if key=='findFrame' or key=='findInspect' then
  local q=selected(sc,s)
  if not q then sc.status='No current cue · Refresh Cue Finder';return false end
  sc.lightCanvasPage=lanePage(q)
  local span=math.max(4,tonumber(sc.lightSpan) or (sc.touchMode and 8 or 16))
  sc.lightScroll=math.max(0,math.floor(q.bar-span/4))
  sc.lightSourcePreview596=nil
  sc.lightStudioMode=key=='findInspect' and 'INSPECT' or 'TIMELINE'
  sc.status='Cue '..sc.lightCueIndex..' · bar '..string.format('%.3f',q.bar+1)
  return true
 end
 if key=='cue' or key=='findPrev' then return selectMatch(sc,s,key=='cue' and 1 or -1) end
 if key=='findAll' then
  s.section=0;s.filter=1;s.time=nil
 elseif key=='findNow' then
  local t,why=clock.cursor(sc)
  if not finite(t) then sc.status=why or 'Clock unavailable';return false end
  s.section=0;s.filter=1;s.time=t
 elseif key=='findBack' or key=='findAhead' then
  if #s.sections==0 then sc.status='Add a section in Arrange first';return false end
  local delta=key=='findAhead' and 1 or -1
  if s.section==0 and delta<0 then s.section=#s.sections
  else s.section=(s.section-1+delta)%#s.sections+1 end
  s.time=nil
 elseif key=='findFilter' then
  s.filter=s.filter%#filters+1
  if s.filter==2 and s.section==0 and not s.time then s.filter=3 end
 else return false end
 return scan(sc,M,s)
end
return F
