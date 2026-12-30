-- Poke DAW / Light FX / Directors. A recording-aware audition desk.
-- The private stream never seeks the world transport or edits the beat.
local V=...
local M={}
local R=V.require('RaveMusic')
local plan=V.require('DirectorProduction488')
local Story=V.require('DirectorLaserStory556')
local C=V.require('DirectorConcert1175')
local A=V.require('WorldTourSongAnalyzer')
local Custom=V.require('CustomMusic')
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local takes={'Soft','Full','Hold','Solo','Mirror','Clear','False'}
local modes={'Banks','Floor','Cloud','Gobo','Ambient','Wave'}
local regions={'solo','break','build','clear'}
local tempoRates={1,.75,.5,.25}
local Sync=V.require('DirectorSync1177')
local function leave(s)
 if s.live then V.require('DirectorScope1177').leave(s.owner,s) end
 s.hold=nil
end
local steps={'Beat','Bar','0.05s','0.01s'}
local function clock(t)local n=floor(t*100+.5);return string.format('%d:%02d.%02d',floor(n/6000),floor(n/100)%60,n%100) end
local function release(s)
 s.cal=nil
 leave(s)
 if s.src then R.closeConcert1175(s.src);s.src=nil end
 if s.ready then R.closeConcert1175(s.ready);s.ready=nil end
end
function M.close(sc)
 local s=sc.concert1175
 if s then release(s);sc.concert1175=nil;sc._rackFocus=nil end
end
local bars={4,8,16,2}
local function shift(s,t,beats)
 local tr=s.tr
 if tr.custom and tr.tempoVerified and tr.tempoMap and #tr.tempoMap>0 then
  local _,q=Custom.positionAtSeconds(tr,t)
  local start=tonumber(tr.beatOrigin) or 0
  local beat=60/(tr.tempoMap[1].bpm or tr.bpm or 128)
  if t<start then q=(t-start)/beat end
  if q+beats<0 then return start+(q+beats)*beat end
  return Custom.secondsAtBeat(tr,q+beats)
 end
 return t+beats*s.book.bar*.25
end
local function jump(s,t)
 local b=s.book
 s.proposal=nil
 if not b then return end
 s.draft=nil
 s.anchor=max(.01,min(t,b.duration-.05))
 local half=bars[s.span]*(s.tr._meter1177 or 4)*.5
 s.from=max(0,shift(s,s.anchor,-half))
 s.to=min(b.duration,shift(s,s.anchor,half))
 s.time=s.hold and s.anchor or s.from;s.seek=(s.seek or 0)+1;s.tap=nil;s.guide=nil;s.cal=nil
 if s.src and not pcall(s.src.seek,s.src,s.time,'seconds') then release(s) end
end
local function resolve(s,reset)
 local tr=s.tr
 if reset then s.analysis=A.get(tr) end
 local p=plan.forTrack(tr,s.analysis,C.order[s.director])
 s.draft=nil;s.style=nil;s.plan=p;s.book=Story.concertBook(p)
 s.message=nil
 if not s.book then s.blind=nil;s.message='Play this track in Rave first, then retry';release(s);return end
 local b=s.book
 local cues={}
 for _,list in ipairs({b.cues,b.gentle607 or {},b.breaks})do
  for _,c in ipairs(list)do
   if not c.return1175 then cues[#cues+1]={t=c.arrival,c=c,name=c.figure607 or c.kind or c.phase} end
  end
 end
 local lines=b.import612 and b.import612.solos or V.require('DirectorSoloAtlas607').tracks[b.path]
 for _,list in ipairs({lines and lines.events or {},b.lines1175 or {}})do
  for _,e in ipairs(list)do cues[#cues+1]={t=e.start,name='Lead / '..e.kind,ending=e.finish} end
 end
 for _,m in ipairs(C.edits(b))do cues[#cues+1]={t=m.t,name='Saved / '..m.k} end
 for _,r in ipairs(C.regions and C.regions(b) or {}) do
  cues[#cues+1]={t=r.start,name='Region / '..r.kind,ending=r.finish}
  cues[#cues+1]={t=r.finish,name='End / '..r.kind}
 end
 if #cues==0 then for _,sn in ipairs(b.sceneScores) do cues[#cues+1]={t=sn.start,name=sn.figure608} end end
 table.sort(cues,function(a,b)return a.t<b.t end)
 s.cues=cues;s.guide=nil
 if reset then
  local first=cues[1] and cues[1].t or b.bar*2
  for _,e in ipairs(cues)do if e.c and e.c.phase=='drop' then first=e.t;break end end
  jump(s,first)
 else jump(s,s.anchor or b.bar*2) end
end
local function selectSong(s)
 release(s)
 s.draft=nil;s.loading=nil;s.blind=nil;s.tap=nil;s.guide=nil;s.cues=nil;s.analysis=nil;s.book=nil
 s.plan=nil;s.page=nil;s.proposal=nil;s.patch=nil;s.style=nil;s.stage1178=nil;s.receipt=nil;s.inAt=nil;s.outAt=nil;s.cal=nil;s.grid=nil;s.mode=1;s.savedMode=nil
 s.original=s.tracks[s.index] or s.personal[s.index-#s.tracks]
 s.tr=s.original
 if s.tr.custom then
  -- Browsing is metadata-only, even for a folder of unanalysed music.
  s.message='Load to analyse this recording'
 else resolve(s,true) end
end
local function valid(s)
 if not s.book or not s.tr.custom then return s.book~=nil end
 if s.book.import612 then
  return V.require('DirectorImportPerformance612').matches(s.book.import612,s.tr)
 end
 local file,sha=Custom.match612(s.tr)
 return file==s.book.path and sha==s.book.sha
end
local function prepareSong(s)
 local old=s.book
 local hash=s.tr.contentHash or s.tr._streamIdentity
 release(s)
 local src,tr=R.prepareConcert1176(s.original)
 if not src then selectSong(s);s.message='Audio or analysis unavailable';return false end
 s.ready=src;s.tr=tr
 local changed=old and (hash~=(tr.contentHash or tr._streamIdentity) or
   not tr.duration or abs(tr.duration-old.duration)>.05)
 -- Recompile after reopening the file. If it changed, present its own first
 -- cue and require another deliberate action before saving or playing.
 s.analysis=A.get(tr)
 resolve(s,false)
 if not valid(s) then
  selectSong(s);s.message='No verified score for this file';return false
 end
 if not old or changed or s.book.sha~=old.sha then
  local first=s.cues[1] and s.cues[1].t or s.book.bar*2
  for _,e in ipairs(s.cues)do if e.c and e.c.phase=='drop' then first=e.t;break end end
  jump(s,first)
  if old then s.blind=nil;s.message='Source changed / check new cues';return false end
 end
 if not tr.contentHash then s.message='Session preview / no saved edits' end
 return true
end
local function busy(sc)
 local t=sc.transport and sc.transport.state
 return t=='playing' or t=='preparing' or t=='recording'
end
local function beginLoop(s,volume)
 local ready=s.ready;s.ready=nil
 s.src=R.openConcert1175(s.tr,s.from,volume,ready)
 if not s.src then s.message='Audio unavailable'
 elseif s.speed~=1 and not pcall(s.src.setPitch,s.src,tempoRates[s.speed]) then
  s.speed=1;s.message='Slow playback unavailable'
 end
end
local function defer(s,cmd,volume)
 s.loading=cmd;s.waitPaint=true;s.volume=volume
 s.message='Loading audio and checking cues...'
end
local function save(s)
 if not valid(s) then
  selectSong(s);s.message='Recording changed / reload';return
 end
 if s.tr.custom and not s.tr.contentHash then s.message='Session preview / no saved edits';return end
 local action=takes[s.take]
 local success,why=C.save(s.book,s.anchor,action:lower())
 if not success then s.message=why;return end
 resolve(s,false)
 s.message=(action=='Clear' and 'Cleared' or 'Saved '..action)..' at '..clock(s.anchor)
 if s.book and s.book.held1175 then
  for t in pairs(s.book.held1175)do if abs(t-s.anchor)<.005 then s.message='Saved / protected passage has priority' end end
 end
end
function M.open(sc)
 M.close(sc)
 local songs,personal=R.ALL_TRACKS,R.customTracks()
 local count=#songs+#personal
 if count==0 then return false end
 local now=R._track
 local index=1
 if now then
  local hit=R.concertIndex1176(now.custom and personal or songs,now)
  if hit then index=hit+(now.custom and #songs or 0) end
 end
 local s={owner=sc,region=1,speed=1,ab=2,tracks=songs,personal=personal,count=count,index=index,span=1,director=1,mode=1,step=1,take=1,serial=1}
 sc.concert1175=s;selectSong(s)
 return true
end
local function event(s)
 local found,dist,releaseCue,releaseDist=nil,math.huge,nil,.750001
 for _,e in ipairs(s.cues)do
  local dif=abs(e.t-floor(s.anchor*1000+.5)*.001)
  if e.c and e.c.rhythm1175 and dif<releaseDist then releaseCue=e;releaseDist=dif end
  if dif<dist or dif==dist and e.c then found=e;dist=dif end
 end
 if releaseCue then return releaseCue end
 if found and dist<.750001 then return found end
end
local function lanes(s,c)
 local m=c.mix1177 or 11
 if s.draft==c then return s.answer,s.bed end
 return floor(m*.1),m%10
end
local applyEdit
function M.update(sc)
 local s=sc.concert1175
 if not s then return end
 if sc.approvedTab~='LIGHTSHOW' or sc._raveFullCanvas995 or sc.projectSwitchConfirm or sc.exitConfirm then M.close(sc);return end
 if s.live and (sc.keyboard or sc.publishJob or sc.masterJob or sc.lightshowJob or sc.exportModal or
  sc.projectImportModal or not sc._raveLiveCamera970 or sc.lightStudioMode~='CAMERA' or
  not sc.game or not sc.game.stack or sc.game.stack:top()~=sc) then
  release(s);s.message='Preview closed';return
 end
 if busy(sc) then
  if s.src or s.ready or s.loading then release(s);s.loading=nil;s.message='Stop project playback first';s.serial=s.serial+1 end
  return
 end
 if s.loading then
  if s.waitPaint then s.waitPaint=false;return end
  local cmd=s.loading;s.loading=nil;s.serial=s.serial+1
  local preference=cmd=='stylesave' and s.style
  local pending=cmd=='mixsave' and s.draft and s.draft.arrival
  local ok,ready=pcall(prepareSong,s)
  if ready and ok and preference then s.style=preference end
  if ready and ok and pending then
   local e=event(s)
   if e and e.c and e.c.arrival==pending and e.c.rhythm1175 then s.draft=e.c end
  end
  if not ok then selectSong(s);s.message='Could not analyse this recording';return end
  if ready and cmd=='play' then beginLoop(s,s.volume)
  elseif ready and cmd~='load' then applyEdit(s,cmd) end
  return
 end
 if not s.src then return end
 local src=s.src
 local ok,t=pcall(src.tell,src,'seconds')
 local readable,playing=pcall(src.isPlaying,src)
 if not ok or not readable or type(t)~='number' or t~=t then release(s);s.message='Audio disconnected';return end
 if s.hold then s.time=t;return end
 if t>=s.to or not playing then
  local good,started=pcall(function()src:seek(s.from,'seconds');return src:play()end)
  if not good or started==false then release(s);s.message='Playback stopped';return end
  t=s.from;s.seek=(s.seek or 0)+1
 end
 s.time=t
end
local function gridAction(s,cmd)
 if not s.tr.custom or not s.tr.contentHash or not Custom.setGrid1177 or not s.book.import612 then
  s.message='Needs a verified personal grid';return
 end
 local g=s.grid or Custom.getGrid1177(s.tr) or {meter=4,rate=1,origin=s.tr.beatOrigin or 0}
 s.grid=g
 if cmd=='meter' then g.meter=g.meter==4 and 3 or g.meter==3 and 6 or 4
 elseif cmd=='rate' then g.rate=g.rate==1 and .5 or g.rate==.5 and 2 or 1
 elseif cmd=='downbeat' then g.origin=s.anchor
 else
  local ok,msg=Custom.setGrid1177(s.tr,cmd=='gridapply' and g or nil)
  if not ok then s.message=msg;return end
  s.grid=nil;s.analysis=A.get(s.tr);resolve(s,false);s.message=cmd=='gridapply' and 'Saved grid' or 'Grid reset';return
 end
 s.message='Grid pending / press Apply'
end
applyEdit=function(s,cmd)
 if cmd=='save' then save(s);return end
 if not valid(s) then selectSong(s);s.message='Recording changed / reload';return end
 if cmd=='stylesave' then
  if not s.style then s.message='Choose a style first';return end
  local ok,msg=C.style(s.book,s.style)
  if ok then s.style=nil;resolve(s,false) end
  s.message=msg;return
 end
 if cmd=='mixsave' then
  local e=event(s)
  if not e or not e.c or e.c~=s.draft then s.message='Select an envelope first';return end
  local ok,msg=C.mix(s.book,e.c,s.answer,s.bed)
  if ok then s.draft=nil;resolve(s,false) end
  s.message=msg;return
 end
 if cmd~='regionapply' then gridAction(s,cmd);return end
 local tag=regions[s.region]
 if tag~='clear' and not(s.inAt and s.outAt and s.outAt>s.inAt)then s.message='Choose In and Out first';return end
 if not C.region then s.message='Regions unavailable';return end
 local ok,msg=C.region(s.book,tag=='clear' and s.anchor or s.inAt,tag=='clear' and s.anchor or s.outAt,tag)
 if ok then resolve(s,false) end
 s.message=msg or (ok and 'Region saved' or 'Region unavailable')
end
local function changePage(s,page)
 if s.page=='stage' and s.resume1178 and s.src then
  local ok,resumed=pcall(s.src.play,s.src)
  if not ok or resumed==false then release(s) else s.hold=nil end
 end
 s.stage1178=nil;s.resume1178=nil
 local held=s.hold
 leave(s)
 if s.src and held then s.hold=true end
 s.proposal=nil;s.style=nil;s.detail=1;s.report=1
 if not s.page then s.savedMode=s.mode end
 s.draft=nil;s.page=page;s.mode=page=='mix' and 2 or page and 6 or s.savedMode or 1
 if not page then s.savedMode=nil end
 s.guide=nil;s.cal=nil;s.message=nil
end
local function auditionTap(s)
 if not s.src or s.hold or s.speed~=1 then s.message='Loop at normal speed to tap';return end
 local ok,t=pcall(s.src.tell,s.src,'seconds')
 local got,playing=pcall(s.src.isPlaying,s.src)
 if not ok or not got or not playing or type(t)~='number' or abs(t-s.anchor)>.25 then s.message='Tap closer to the orange marker';return end
 local v=s.cal or {};s.cal=v
 if #v>=5 then table.remove(v,1)end
 v[#v+1]=(t-s.anchor)*1000
 local ordered={}
 for k=1,#v do ordered[k]=v[k]end
 table.sort(ordered)
 local i=floor((#v+1)*.5)
 v.ms=floor((ordered[i]+ordered[#v-i+1])*.5+.5)
 s.message=string.format('%d taps / %+d ms incl. reaction',#v,v.ms)
end
local function blocked(sc)
 return busy(sc) or sc.publishJob or sc.masterJob or sc.lightshowJob or sc.exportModal or sc.projectImportModal
end
local function proposal(sc,s)
 if blocked(sc) then s.message='Stop project and finish jobs';return end
 if not valid(s) then s.message='Recording changed / reload';return end
 local engine=V.require('MusicMaker')
 local capture=V.require('DirectorCapture1178')
 local v,msg=capture.preview(engine,s,sc.project,s.target,s.patch)
 s.proposal=v;s.report=1;s.message=msg
end
local function captureAction(sc,s,cmd)
 local view=s.proposal
 if cmd=='preview' then proposal(sc,s)
 elseif cmd=='patch' then
  s.proposal=nil;s.patch=not s.patch
  s.message=s.patch and 'First four enabled patch lasers' or 'Unpatched / family curves'
 elseif cmd=='earlier' or cmd=='laterbar' or cmd=='cursor' then
  s.proposal=nil
  local target=s.target+(cmd=='earlier' and -1 or 1)
  if cmd=='cursor' then
   local c=sc.project and sc.project.lightshow.cues[sc.lightCueIndex or 1]
   target=c and c.bar or 0
  end
  s.target=min(4095,max(0,target))
 elseif cmd=='receipt' or cmd=='prevreceipt' then
  if view then s.report=(s.report-1+(cmd=='receipt' and 1 or -1))%#view.summary+1 end
 elseif cmd=='captureapply' then
  if not view or not valid(s) or view.book~=s.book or view.source~=s.tr.contentHash
    or view.first~=s.from or view.last~=s.to or blocked(sc) then
   s.message='Check source / preview again';s.proposal=nil;return true
  end
  local engine=V.require('MusicMaker')
  local p=sc.project
  local selected,msg=engine.captureDirector1178(p,view)
  s.proposal=nil
  if not selected then s.message=msg;return true end
  local _,index=engine.lightCueById(p,selected.id)
  sc.lightCueIndex=index;sc.lightCurveKeyIndex=1;sc.lightMotionKeyIndex=1
  s.receipt={project=p,revision=p._changeSerial,entry=p.undo[#p.undo],id=selected.id}
  s.message='Saved '..#view.add..' cues / Edit or Undo'
 elseif cmd=='captureundo' or cmd=='curves' then
  local r=s.receipt;local p=sc.project
  if not r or not p or r.project~=p or r.revision~=p._changeSerial or r.entry~=p.undo[#p.undo] or blocked(sc) then
   s.message='Project changed / check history';return true
  end
  local engine=V.require('MusicMaker')
  if cmd=='captureundo' then
   local ok,why=engine.undo(p)
   if ok then
    s.message='Phrase undone';s.receipt=nil;s.proposal=nil
    sc.lightCueIndex=max(1,min(sc.lightCueIndex,#p.lightshow.cues))
   else s.message=why end
  else
   local _,index=engine.lightCueById(p,r.id)
   if not index then s.message='Check cue identity';return true end
   M.close(sc);sc.lightCueIndex=index;sc.lightStudioMode='CURVE';sc.lightCurveKeyIndex=1
   sc.status='Captured phrase / edit intensity keys'
  end
 else return false end
 return true
end
function M.action(sc,id,settings)
 local cmd=id:match('^rehearse:(%w+)$')
 if cmd=='open' then return M.open(sc) end
 local s=sc.concert1175
 if not s or not cmd then return false end
 if s.loading and cmd~='exit' and cmd~='prevsong' and cmd~='song' then return true end
 s.serial=s.serial+1;s.message=nil
 local z=cmd:find('prev',1,true) and -1 or 1
 if cmd=='exit' then M.close(sc)
 elseif s.page=='stage' then
  if cmd=='return' then changePage(s,'inspect')
  elseif cmd:match('^stage') then V.require('DirectorStage1178').action(s,cmd) end
 elseif cmd=='stage' and s.page=='inspect' then
  if s.src and not s.hold then
   local ok,t=pcall(s.src.tell,s.src,'seconds')
   if not ok or type(t)~='number' or not pcall(s.src.pause,s.src) then s.message='Pause unavailable';return true end
   s.time=t;s.hold=true;s.resume1178=true
  elseif not s.src then s.time=s.anchor end
  s.stage1178=nil;s.page='stage'
 elseif s.page=='capture' and captureAction(sc,s,cmd) then return true
 elseif cmd=='capture' and s.book and not s.blind then
  changePage(s,'capture')
  local at=sc.project and sc.project.lightshow and sc.project.lightshow.cues[sc.lightCueIndex or 1]
  s.target=at and at.bar or 0
 elseif cmd=='inspect' and s.book and not s.blind then
  changePage(s,'inspect')
 elseif s.page=='inspect' and cmd=='detail' then s.detail=s.detail%5+1
 elseif s.page=='inspect' and cmd=='style' then s.style=(s.style or s.book.style1178 or 1)%#C.personalities+1
 elseif s.page=='inspect' and cmd=='projectdir' then
  if blocked(sc) or not sc.project then s.message='Stop project playback first'
  else
   local engine=V.require('MusicMaker')
   local current=sc.project.lightshow.director1178
   local nextName
   if current~=s.book.director then nextName=s.book.director end
   local ok,msg=engine.projectDirector1178(sc.project,nextName)
   s.message=ok and (nextName and 'Director set for project Generate' or 'Project follows preset') or msg
  end
 elseif cmd=='prevsong' or cmd=='song' then s.index=(s.index-1+z)%s.count+1;selectSong(s)
 elseif cmd=='refresh' then
  if not s.book then
   if busy(sc) then s.message='Stop project playback first'
   elseif s.tr.custom then defer(s,'load')
   else resolve(s,true) end
  elseif s.blind then s.blind=nil;s.message=s.tap
  else
   s.blind=true
   -- Shuffle the listening exercise only, never the show or game RNG.
   s.director=1+floor(love.timer.getTime()*1000)%7
   resolve(s,false)
  end
 elseif cmd=='tap' and s.blind then
  if s.src then
   local ok,t=pcall(s.src.tell,s.src,'seconds')
   if ok and type(t)=='number' then s.tap=string.format('Tap   %+.0f ms from marker',(t-s.anchor)*1000);s.message=s.tap end
  else s.message='Start the loop, then tap the arrival' end
 elseif cmd=='prevartist' or cmd=='artist' then s.style=nil;local previous=s.director;s.director=(s.director-1+z)%7+1;if s.page and s.ab==s.director then s.ab=previous end;if s.book then resolve(s,false) else s.message='Load to analyse this recording' end
 elseif not s.book then return false
 elseif cmd=='play' then
  if s.src then release(s)
  elseif busy(sc) then s.message='Stop project playback first'
  elseif s.tr.custom and not s.ready then defer(s,'play',settings and settings.previewVolume)
  else beginLoop(s,settings and settings.previewVolume) end
 elseif cmd=='prevcue' or cmd=='cue' then
  local target
  for _,e in ipairs(s.cues)do if z*(e.t-s.anchor)>.006 and (not target or z*(e.t-target)<0) then target=e.t end end
  local fallback=s.cues[z==1 and 1 or #s.cues];jump(s,target or fallback and fallback.t or s.anchor)
 elseif cmd=='span' then s.span=s.span%4+1;jump(s,s.anchor)
 elseif cmd=='step' then s.step=s.step%4+1
 elseif cmd=='design' and not s.blind then
  changePage(s,'design');if s.director==s.ab then s.ab=s.director%7+1 end
 elseif (cmd=='answer' or cmd=='bed' or cmd=='automix') and s.page=='mix' then
  local e=event(s)
  if not(e and e.c and e.c.rhythm1175) then s.message='Choose a scored drop';return true end
  s.answer,s.bed=lanes(s,e.c);s.draft=e.c
  if cmd=='automix' then s.answer,s.bed=1,1
  else s[cmd]=s[cmd]%#C.envelopes+1 end
  s.message='Press Apply to update the guide'
 elseif cmd=='mix' or cmd=='regions' or cmd=='align' or cmd=='grid' then
  if not s.blind then changePage(s,cmd) end
 elseif cmd=='return' then changePage(s,s.page~='design' and 'design' or nil)
 elseif cmd=='speed' then
  s.cal=nil
  local i=s.speed%#tempoRates+1
  if s.src and not pcall(s.src.setPitch,s.src,tempoRates[i]) then s.message='Speed unavailable' else s.speed=i end
 elseif cmd=='ab' then s.ab,s.director=s.director,s.ab;resolve(s,false)
 elseif cmd=='live' then
  if s.live then leave(s);jump(s,s.anchor)
  elseif not s.src then s.message='Start the loop first'
  elseif s.hold then s.message='Resume playback first'
  else
   local ok,msg=V.require('DirectorScope1177').open(sc,s)
   if not ok then s.message=msg end
  end
 elseif cmd=='freeze' then
  if not s.src then s.message='Start the loop first'
  elseif s.hold then
   local ok,yes=pcall(s.src.play,s.src)
   if ok and yes~=false then s.hold=nil else release(s);s.message='Resume failed' end
  else
   local ok=pcall(s.src.pause,s.src)
   if ok then s.hold=true else s.message='Hold unavailable' end
  end
 elseif cmd=='fr' or cmd=='pr' then
  if not s.src or not s.hold then s.message='Start loop, then Hold'
  else
   local nextTime=min(s.to-.002,max(s.from,s.time+(cmd=='pr' and -1 or 1)/30))
   if pcall(s.src.seek,s.src,nextTime,'seconds') then s.time=nextTime;s.seek=(s.seek or 0)+1
   else release(s);s.message='Frame step unavailable' end
  end
 elseif cmd=='setin' then s.inAt=s.anchor
 elseif cmd=='setout' then s.outAt=s.anchor
 elseif cmd=='regionkind' then s.region=s.region%#regions+1
 elseif cmd=='profile' or cmd=='reset' or cmd=='sooner' or cmd=='later' or cmd=='early' or cmd=='late' then
  local ok
  if cmd=='profile' then ok=Sync.profile(1)
  elseif cmd=='reset' then ok=Sync.reset()
  else ok=Sync.adjust(({sooner=-10,later=10,early=-1,late=1})[cmd]) end
  s.message=ok and 'Saved / positive delays visuals' or 'Offset storage unavailable'
  s.cal=nil
 elseif cmd=='offsettap' then auditionTap(s)
 elseif cmd=='applytap' and s.page=='align' and s.cal and s.src and not s.hold and s.speed==1 then
  local _,offset=Sync.current()
  local ok=Sync.adjust(s.cal.ms-offset)
  s.cal=nil
  s.message=ok and 'Saved tap offset' or 'Offset storage unavailable'
 elseif cmd=='downbeat' or cmd=='meter' or cmd=='rate' then gridAction(s,cmd)
 elseif cmd=='prevtime' or cmd=='time' then jump(s,s.step<=2 and shift(s,s.anchor,z*(s.step==1 and 1 or s.tr._meter1177 or 4)) or s.anchor+z*(s.step==3 and .05 or .01))
 elseif cmd=='mode' then s.mode=s.mode%#modes+1
 elseif cmd=='edit' then s.take=s.take%#takes+1
 elseif (cmd=='save' or cmd=='gridapply' or cmd=='gridreset' or cmd=='regionapply' or cmd=='mixsave' or cmd=='stylesave' and s.page=='inspect') and not s.blind then
  if busy(sc) then s.message='Stop project playback first'
  elseif s.tr.custom and not s.tr.contentHash then s.message='Session preview / no saved edits'
  elseif s.tr.custom and not s.src and not s.ready then defer(s,cmd)
  else applyEdit(s,cmd) end
 else return false end
 return true
end
-- Rebuild the schematic only when its score or window changes. A moving
-- playhead must not re-evaluate all 288 envelopes on each screen redraw.
local function chart(s,count)
 local g=s.guide
 if g and g.count==count and g.mode==s.mode then return g end
 local b=s.book
 local rows=s.mode==1 and 4 or 1
 g={count=count,mode=s.mode,rows=rows,event=event(s),marks={}}
 local span=s.to-s.from
 local windows={}
 for _,item in ipairs(s.cues)do
  if item.t>=s.from and item.t<s.to then g.marks[#g.marks+1]=(item.t-s.from)/span end
  local c=item.c
  if c and c.rhythm1175 and c.finish>s.from and c.start<s.to then windows[#windows+1]=c end
 end
 for _,r in ipairs(b.sceneScores)do if s.anchor>=r.start and s.anchor<r.finish then g.current=r;break end end
 if s.mode==6 then
  local W=V.require('DirectorWaveform808')
  local wave=W.plan{sourceSignature=b.sha,waveformTrackFile=b.path,waveformOriginalSha256=b.sha,duration=b.duration}
  local bins={}
  g.label=wave and 'Waveform' or 'Spectrum'
  for i=0,count-1 do
   local t=s.from+span*(i+.5)/count
   local amp=0
   if wave then amp=W.sample(wave,t)
   elseif s.tr.custom and Custom.spectrumFill(s.tr,t,bins) then
    for k=1,32 do amp=max(amp,bins[k] or 0) end
   else g.label='No waveform' end
   g[i+1]=max(0,min(1,amp))
  end
  s.guide=g;return g
 end
 local wi,si=1,1
 for i=0,count-1 do
  local t=s.from+span*(i+.5)/count
  while windows[wi] and windows[wi].finish<=t do wi=wi+1 end
  while b.sceneScores[si] and b.sceneScores[si].finish<=t do si=si+1 end
  for rank=0,rows-1 do
   g[i*rows+rank+1]=C.preview(b,t,windows[wi],rank,s.mode,b.sceneScores[si])
  end
 end
 s.guide=g
 return g
end
-- Expose score intent independently of what a particular camera can see.
local function inspect(s,c,r)
 local b=s.book
 if s.detail==1 then return c and c.why1178 or r and r.intent617 or 'No release selected' end
 if s.detail==2 then return c and c.ensemble1178 and c.ensemble1178[1] or r and r.staging1177 and r.staging1177[1] or 'No staged banks' end
 if s.detail==3 then
  if b.held1175 then for t in pairs(b.held1175)do if abs(t-s.anchor)<.005 then return 'Edit held / protected passage' end end end
  if c and c.pair1175 then return 'Accent owns hit / motion only' end
  if c and c.take1175 then return 'Hand mark / '..c.take1175 end
  if b.import612 and not b.import612.verified then return 'Estimated grid / restrained' end
  return c and c.rhythm1175 and 'Scored opening / rig checks follow' or 'Phrase / no new attack'
 end
 if s.detail==4 then
  local pair=C.families1178[b.director]
  local a,z=pair[1],pair[2]
  if c and a~=3 and c.invert1175 then a,z=z,a end
  return modes[a]..' answers / '..modes[z]..' bed'
 end
 if c and c.rhythm1175 then
  local delay,fade=C.mixPoints(c,floor((c.mix1177 or 11)*.1))
  return string.format('Reply +%.2fs / fade %.2fs',delay,fade)
 end
 return r and ('Phrase ends '..clock(r.finish)) or 'No scheduled answer'
end
local bands={'pink','cyan','orange','green'}
function M.draw(sc,x,y,w,h,text,rect,button,image)
 local s=sc.concert1175;local b=s.book;local small=w<550
 local profile=C.styles[C.order[s.director]]
 local a=x+9;local width=w-18
 local function put(t,top,color,size)text(t,a,y+top,size or (small and 11 or 13),color,width)end
 local gap=4;local cw=(width-gap*3)/4
 local bh=min(35,max(19,floor((h-92)/4)-4))
 local bottom=y+h-9-(bh+gap)*4
 local function btn(row,col,k,title,color,off)
  if not b and k~='prevsong' and k~='song' and k~='prevartist' and k~='artist' and k~='refresh' and k~='exit' then off=true end
  button('rehearse:'..k,title,a+(cw+gap)*col,bottom+row*(bh+gap),cw,bh,color or 'panel2',off)
 end
 local title=C.order[s.director]:gsub('_',' '):upper()
 if s.page=='stage' and b then
  chart(s,max(1,min(72,floor(width/6))))
  V.require('DirectorStage1178').draw(s,x,y,w,h,text,rect,button,image)
  btn(3,3,'return','Back','pink')
  return
 end
 local header=s.page and (s.page=='design' and 'SHOW DESIGNER' or s.page:upper()) or 'DIRECTORS'
 local pad=h>=350 and (s.page=='design' or not s.page and not s.blind) and 10 or 0
 local caption=s.page=='design' and small and title or header..' / '..title
 text(s.blind and 'DIRECTORS   /   BLIND REHEARSAL' or caption,a,y+8,small and 11 or 14,'cyan',width-(b and not s.page and not s.blind and 96 or s.page=='design' and 196 or 0))
 put(s.index..' / '..s.count..'    '..(s.tr.custom and (s.tr.sourceKind=='linked' and 'Folder / ' or 'Import / ') or '')..(s.tr.title or s.tr.file),pad+(small and 25 or 29),'text')
 if b then
  local g=chart(s,max(1,min(72,floor(width/6))))
  local e=g.event;local c=e and e.c
  local current=g.current
  local name=s.blind and 'Listen for the arrival' or e and e.name or current and current.figure608 or 'Groove'
  local status=clock(s.anchor)..'   '..tostring(name):upper()..(c and c.pair1175 and ' + ACCENT' or '')
  if s.page=='inspect' then
   status=inspect(s,c,current)
  elseif s.page=='capture' then
   local v=s.proposal
   local free=b.import612 and not b.import612.verified
   status=string.format(free and 'Time / B%.2f' or 'Bar %.2f',s.target+1)..(v and ('  +'..#v.add..'  -'..#v.remove..'  keep '..v.protected..'  skip '..v.blocked) or
      ('   '..clock(s.from)..' - '..clock(s.to)))
  elseif s.page=='mix' then
   if c and c.rhythm1175 then
    local ax,bx=lanes(s,c)
    status=clock(e.t)..'   Answer '..C.envelopes[ax]..' / Bed '..C.envelopes[bx]..(s.draft==c and ' *' or '')
   else status='Select a drop with Cue' end
  elseif s.page=='regions' then
   status='In '..(s.inAt and clock(s.inAt) or '--')..'   Out '..(s.outAt and clock(s.outAt) or '--')..'   '..regions[s.region]:upper()
  elseif s.page=='align' then
   local profile,offset=Sync.current()
   status=profile..string.format('  %+.0f ms   /   + delays visuals',offset)
  elseif s.page=='grid' then
   local v=s.grid or Custom.getGrid1177(s.tr) or {meter=s.tr._meter1177 or 4,rate=1,origin=s.tr.beatOrigin or 0}
   status=v.meter..(v.meter==6 and '/8' or '/4')..'    '..v.rate..'x   /   Downbeat '..clock(v.origin)
  elseif s.page=='design' then status=clock(s.time or s.anchor)..'   '..tostring(name):upper() end
  put(status,pad+(small and 42 or 49),'orange')
  local top=y+pad+(small and 61 or 72)
  if bottom-top>108 and not s.live then
   local phrase=(c and c.sequence1177) or (current and current.staging1177)
   put(s.blind and 'Tap on the change. Reveal to identify the Director.' or (current and current.intent617 or profile[1])..' / '..(phrase and phrase[1] or profile[2]),top-y,'muted',small and 10 or 12)
   top=top+18
  end
  local hh=bottom-top-25
  local diagnostic
  if s.page=='capture' and s.proposal and hh>=13 then
   local line=s.proposal.summary[s.report]
   local q=line[2]
   local color=line[1]=='Add' and 'green' or line[1]=='Keep' and 'cyan' or line[1]=='Skip' and 'orange' or 'pink'
   local bins=g.count
   if line.rowCount~=bins then
    local engine=V.require('MusicMaker')
    line.rowCount=bins
    for k=1,bins do line[k+2]=engine.lightCueIntensityAt(q,(k-1)/max(1,bins-1)) end
   end
   rect(a,top,width,hh,'shadow',4)
   local span=width/bins
   for k=1,bins do
    local level=max(1,min(hh-2,line[k+2]*(hh-2)))
    rect(a+(k-1)*span,top+hh-1-level,max(1,span-1),level,color)
   end
  elseif s.live and image and hh>=13 then
   local frame,why=V.require('DirectorScope1177').frame(sc)
   rect(a,top,width,hh,'shadow',4)
   if frame then image(frame,a,top,width,hh) end
   diagnostic=why
  elseif hh>=13 then
   rect(a,top,width,hh,'shadow',4)
   local span=s.to-s.from
   if not s.blind then
    for _,u in ipairs(g.marks)do rect(a+(width-3)*u,top,2,hh,'panel3')end
   end
   local rows,count=g.rows,g.count
   local part=width/count
   for i=0,count-1 do
    for rank=0,rows-1 do
     local amp=g[i*rows+rank+1]
     local barH=max(1,(hh/rows-2)*amp)
     if s.mode==6 then rect(a+i*part,top+(hh-barH)/2,max(1,part-1),barH,'cyan')
     else rect(a+i*part,top+(rank+1)*hh/rows-barH-1,max(1,part-1),barH,bands[rank+1]) end
    end
   end
   if not s.blind then rect(a+(width-2)*(s.anchor-s.from)/span,top,2,hh,'orange') end
   if s.src then rect(a+(width-2)*max(0,min(1,(Sync.time(s.time,s.tr)-s.from)/span)),top,2,hh,'text') end
  end
  if s.page=='inspect' then diagnostic='Score '..s.detail..' / 5   '..clock(s.anchor)..'   '..C.personalities[b.style1178 or 1]
  elseif s.page=='capture' then
   local v=s.proposal
   if v then
    local r=v.summary[s.report]
    diagnostic=string.format('%d/%d %s %.2f %s / %.2fs',s.report,#v.summary,r[1],r[2].bar+1,r[2].type:gsub('_',' '),r[2].duration)
   else diagnostic='Copies light curves only / preview first' end
  end
  if hh>=0 then put(s.message or diagnostic or (s.page and (clock(s.anchor)..'   /   '..(g.label or modes[s.mode])..'   '..(s.page=='design' and ('B '..C.order[s.ab]:gsub('_',' ')) or tostring(name)))) or ((b.import612 and not b.import612.verified and 'Est. grid   ' or 'Motion guide   ')..clock(s.from)..' - '..clock(s.to)..'   /   '..modes[s.mode]),bottom-y-19,'cream',small and 10 or 12)end
 else put(s.message or 'Recording unavailable',46,'orange') end
 if s.page and b then
  local function nav()
   btn(1,0,'prevcue','< Cue');btn(1,1,'cue','Cue >');btn(1,2,'span',bars[s.span]..' bars');btn(1,3,'play',s.src and 'Stop' or 'Loop','green')
  end
  local function stepper()
   btn(2,0,'prevtime','-');btn(2,1,'step',steps[s.step]);btn(2,2,'time','+')
   if s.page=='align' then btn(2,3,'applytap','Use tap','purple',not s.cal)
   else btn(2,3,'mode',modes[s.mode],'purple')end
  end
  if s.page=='design' then
   button('rehearse:inspect','Inspect',a+width-191,y+3,68,22+pad,'cyan')
   button('rehearse:capture','Capture',a+width-119,y+3,68,22+pad,'orange')
   button('rehearse:mix','Mix',a+width-47,y+3,47,22+pad,'purple')
   btn(0,0,'artist','Dir >','purple');btn(0,1,'ab','A / B','cyan');btn(0,2,'speed',tempoRates[s.speed]..'x');btn(0,3,'live',s.live and 'Guide' or '3D laser','orange')
   nav()
   btn(2,0,'pr','- 1f');btn(2,1,'freeze',s.hold and 'Resume' or 'Hold');btn(2,2,'fr','+ 1f');btn(2,3,'mode',modes[s.mode],'purple',s.live~=nil)
   btn(3,0,'regions','Regions');btn(3,1,'align','Sync');btn(3,2,'grid','Grid','panel2',not b.import612)
  elseif s.page=='inspect' then
   btn(0,0,'detail','Detail >','cyan');btn(0,1,'style',C.personalities[s.style or b.style1178 or 1]..(s.style and '*' or ''),'purple')
   btn(0,2,'stylesave','Apply','orange',not s.style);btn(0,3,'stage','Stage','green')
   nav();stepper()
   btn(3,0,'artist','Dir >');btn(3,1,'projectdir',sc.project and sc.project.lightshow and sc.project.lightshow.director1178==b.director and 'Reset DAW' or 'Use in DAW','purple')
   btn(3,2,'capture','Capture','orange')
  elseif s.page=='capture' then
   local v=s.proposal
   btn(0,0,'earlier','Bar -');btn(0,1,'laterbar','Bar +');btn(0,2,'cursor','Selected');btn(0,3,'patch',s.patch and 'Rig 1-4' or 'Family','cyan')
   nav()
   btn(2,0,'prevreceipt','< Row','panel2',not v);btn(2,1,'receipt','Row >','panel2',not v)
   btn(2,2,'preview','Preview','cyan');btn(2,3,'captureapply','Apply','orange',not v)
   btn(3,0,'artist','Dir >');btn(3,1,'captureundo','Undo','pink',not s.receipt);btn(3,2,'curves','Edit','purple',not s.receipt)
  elseif s.page=='align' then
   btn(0,0,'profile','Device','cyan');btn(0,1,'sooner','-10 ms');btn(0,2,'later','+10 ms');btn(0,3,'reset','Reset')
   nav();stepper()
   btn(3,0,'early','-1 ms');btn(3,1,'late','+1 ms');btn(3,2,'offsettap','Tap','orange')
  else
   nav();stepper()
   if s.page=='mix' then
    btn(0,0,'answer','Answer','cyan');btn(0,1,'bed','Bed','cyan');btn(0,2,'automix','Auto');btn(0,3,'mixsave','Apply','orange',not s.draft)
    btn(3,0,'artist','Dir >')
   elseif s.page=='grid' then
    btn(0,0,'meter','Meter');btn(0,1,'rate','Tempo');btn(0,2,'downbeat','Bar 1');btn(0,3,'gridapply','Apply','orange')
    btn(3,0,'gridreset','Reset')
   else
    btn(0,0,'setin','In');btn(0,1,'setout','Out');btn(0,2,'regionkind',regions[s.region],'cyan');btn(0,3,'regionapply','Apply','orange')
    btn(3,0,'artist','Dir >')
   end
   btn(3,1,'speed',tempoRates[s.speed]..'x');btn(3,2,'align','Sync')
  end
  btn(3,3,'return','Back','pink')
  return
 end
 btn(0,0,'prevsong','< Song');btn(0,1,'song','Song >')
 btn(0,2,'prevartist','< Dir','purple');btn(0,3,'artist','Dir >','purple')
 btn(1,0,'prevcue','< Cue');btn(1,1,'cue','Cue >')
 btn(1,2,'span',bars[s.span]..' bars');btn(1,3,'play',s.src and 'Stop' or 'Loop','green')
 btn(2,0,'prevtime','-');btn(2,1,'step',steps[s.step]);btn(2,2,'time','+')
 btn(2,3,'mode',modes[s.mode],'purple')
 if s.blind then btn(3,0,'tap','Tap','cyan');btn(3,1,'refresh','Reveal','orange')
 else btn(3,0,'edit',takes[s.take],'cyan');btn(3,1,'save',s.tr.custom and b and not s.tr.contentHash and 'Live only' or 'Save','orange',s.tr.custom and not s.tr.contentHash) end
 if not s.blind then btn(3,2,'refresh',b and 'Blind' or s.loading and 'Wait' or 'Load',b and 'panel2' or 'cyan') end;btn(3,3,'exit','Back','pink')
 if b and not s.blind then button('rehearse:design','Designer',a+width-85,y+3,85,22+pad,'purple') end
end
return M
