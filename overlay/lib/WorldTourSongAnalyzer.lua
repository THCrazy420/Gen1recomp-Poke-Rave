-- Poke Rave 2.0.1 -- World Tour musical structure analysis.
-- Uses the existing real-audio semantic maps where available. Semantic section
-- labels for unknown songs are deliberately heuristic; signal/event values are
-- never presented as more precise than the source analysis supports.
-- 2.0.18 keeps sustained-drop validation and adds semantic drop classes.
-- A loud transient is not automatically a drop, and a validated drop now carries
-- a musical identity (bass/melodic/trance/halftime/vocal/minimal) so the Director
-- can choose a matching lighting language instead of using one generic payoff.
local V=...
local A={CACHE_VERSION=11,RATE=6}
local mod=V.mod
local Director=V.require("RaveShowDirector")
local ok486,Attacks486=pcall(V.require,'DirectorRecordedAttacks486')
if not ok486 or type(Attacks486)~='table' or type(Attacks486.forTrack)~='function' then Attacks486=nil end
local _cmOk,Custom=pcall(V.require,"CustomMusic");if not _cmOk then Custom=nil end
local _mbOk,MyBeats=pcall(V.require,"MyBeats");if not _mbOk then MyBeats=nil end
-- Pass411: the original bundled catalog may omit duration. The old fallback
-- stopped the analysis at the LAST authored show bar, cutting off the actual
-- recorded tail (e.g., first festival song by 8.4 seconds). Restore duration
-- from the original, SHA-indexed OGG measurements only for exact known
-- built-in media, never for imports, Beat Maker, or changed checksums.
local _atlasOk,AudioAtlas=pcall(V.require,"DirectorThesisAudioAtlas")
if not _atlasOk or type(AudioAtlas)~="table"then AudioAtlas=nil end
local function authenticatedBuiltInDuration(track)
 if type(track)~="table"or track.custom or track.imported or track.myBeat then return nil end
 if track.externalPath or track.relativePath or track.folderToken then return nil end
 local path=tostring(track.file or "")
 if not (path:sub(1,11)=="festival50/" or path:sub(1,17)=="classic_original/") then return nil end
 local v=AudioAtlas and AudioAtlas.tracks and AudioAtlas.tracks[path]
 if not v then return nil end
 local bpm=tonumber(track.bpm)
 if not bpm or math.abs(bpm-(tonumber(v.bpm)or 0))>.75 then return nil end
 local checksum=track.audioSha256 or track.sha256 or track.contentHash
 if checksum and checksum~=v.sha256 then return nil end
 local duration=tonumber(v.duration)
 if not duration or duration<10 or duration>7200 then return nil end
 return duration
end

local function clamp(v,a,b)v=tonumber(v)or 0;if v<a then return a elseif v>b then return b end;return v end
local function esc(s)return tostring(s or""):gsub("%%","%%25"):gsub("/","%%2F"):gsub("[^%w%._%-%%]",function(c)return string.format("%%%02X",string.byte(c))end)end
local function hash(s)local h=5381;for i=1,#s do h=(h*33+s:byte(i))%4294967296 end;return string.format("%08x",h)end
local function cacheRead(k)local c=mod and mod.cache;if not(c and type(c.read)=="function")then return nil end;local ok,v=pcall(function()return c:read(k)end);return ok and v or nil end
local function cacheWrite(k,v)local c=mod and mod.cache;if not(c and type(c.write)=="function")then return false end;local ok,r=pcall(function()return c:write(k,v)end);return ok and r~=false end
local function q(s)return string.format("%q",tostring(s or""))end
local function ser(v,d)d=d or 0;if d>16 then return"nil"end;local t=type(v);if t=="string"then return q(v)elseif t=="number"or t=="boolean"then return tostring(v)elseif t~="table"then return"nil"end;local ks={};for k in pairs(v)do ks[#ks+1]=k end;table.sort(ks,function(a,b)return tostring(a)<tostring(b)end);local o={"{"};for _,k in ipairs(ks)do o[#o+1]="["..(type(k)=="number"and tostring(k)or q(k)).."]="..ser(v[k],d+1)..","end;o[#o+1]="}";return table.concat(o)end
local function de(raw)if type(raw)~="string"then return nil end;local loader=loadstring or load;local f;if load==loader and _VERSION~="Lua 5.1"then f=load("return "..raw,"WorldTourAnalysis","t",{})else f=loader("return "..raw)end;if not f then return nil end;if setfenv then pcall(setfenv,f,{})end;local ok,v=pcall(f);return ok and type(v)=="table"and v or nil end

function A.identity(track)
  track=track or{}
  local src=table.concat({tostring(track.file or""),tostring(track.id or track.projectId or""),tostring(track.title or""),tostring(track.bpm or""),tostring(track.duration or""),tostring(track.showSeed or""),tostring(track.modified or""),tostring(track.size or track.bytes or""),tostring(track.sha256 or track.contentHash or""),tostring(track.analysisKey or""),tostring(track.externalPath or track.relativePath or""),tostring(track.folderToken or""),tostring(track.projectFormatVersion or""),tostring(track.lightshowFormatVersion or"")} ,"|")
  if track.custom and track.importGrid612 then src=src.."|pulse612|"..tostring(track.beatOrigin) end
  return "song_"..hash(src),src
end
local function cacheKey(track)local id=A.identity(track);return"world_tour/analysis/v"..A.CACHE_VERSION.."/"..esc(id)..".lua"end
local function semantic(track,t)
  local k,b,s,h,l,v,r,i,f,d,p,m,n=Director.instrumentAt(track,t)
  local sub,body,high,air,flux,width=Director.musicLightAt(track,t)
  return{kick=clamp(k,0,1),bass=clamp(b,0,1),snare=clamp(s,0,1),hat=clamp(h,0,1),lead=clamp(l,0,1),vocal=clamp(v,0,1),riser=clamp(r,0,1),impact=clamp(i,0,1),fill=clamp(f,0,1),drop=clamp(d,0,1),pan=clamp(p,0,1),melody=clamp(m,0,1),density=clamp(n,0,1),sub=clamp(sub,0,1),body=clamp(body,0,1),high=clamp(high,0,1),air=clamp(air,0,1),flux=clamp(flux,0,1),width=clamp(width,0,1)}
end
local function energy(x)return clamp(x.kick*.13+x.bass*.19+x.snare*.07+x.hat*.05+x.lead*.10+x.density*.16+x.sub*.12+x.body*.08+x.flux*.10,0,1)end
local function brightness(x)return clamp(x.high*.38+x.air*.36+x.lead*.16+x.riser*.10,0,1)end
local function authoredSections(track,duration)
  if track and (track.custom or track.imported) and track.recordingSilent~=nil then return nil end
  if not Director.barsForTrack then return nil end
  local ok,bars=pcall(Director.barsForTrack,track);if not(ok and type(bars)=="table"and#bars>=8)then return nil end
  local names={"intro","build","drop","breakdown","build","drop","climax","outro"};local bpm=clamp(track and track.bpm or 128,40,260);local secPerBar=240/bpm;local out={}
  local published=track and track.myBeat and MyBeats and MyBeats.secondsAtBar
  local function edge(bar) return published and published(track,bar) or bar*secPerBar end
  for i=1,8 do
    local start=math.max(0,edge(tonumber(bars[i]) or 0))
    local finish=math.min(duration,tonumber(bars[i+1]) and edge(bars[i+1]) or duration)
    if finish>start then
      out[#out+1]={kind=names[i],start=start,finish=finish,confidence=published and .6 or .98,source=published and 'published_duration_plan' or 'authored'}
    end
  end
  return out
end
local function classify(seg,prev,next_,where)
  local e,b,r,d,i,v,n=seg.energy,seg.brightness,seg.riser,seg.drop,seg.impact,seg.vocal,seg.density
  local de=(next_ and next_.energy or e)-(prev and prev.energy or e);local db=(next_ and next_.brightness or b)-(prev and prev.brightness or b)
  local pe=prev and prev.energy or e;local pv=prev and prev.vocal or v
  if where<.07 and e<.62 then return"intro",.78 end
  if where>.91 and(de<-.04 or e<.48)then return"outro",.78 end
  if d>.52 or(i>.63 and e>.58)then return"drop",.88 end
  if r>.58 or(de>.13 and db>.08 and e>.38)then return(v>.38 and"pre_chorus"or"build"),.78 end
  if v>.61 and e>.56 and n>.45 then return"chorus",.76 end
  if e<.25 and b>.34 and n<.30 then return"ambient_release",.72 end
  if e<.38 and b<.50 then return"breakdown",.75 end
  if n>.62 and v<.30 and e>.46 and e<.76 then return"percussion_break",.66 end
  if v>.48 and e<.68 then return"verse",.68 end
  if pv<.35 and v>.50 and e>pe+.08 then return"pre_chorus",.62 end
  if math.abs(de)<.05 and e>.58 then return"drive",.60 end
  return"bridge",.52
end
local function mergeSections(raw,duration)
  local out={};for _,s in ipairs(raw)do local last=out[#out];if last and last.kind==s.kind and s.start-last.finish<.05 then last.finish=s.finish;last.confidence=math.max(last.confidence or 0,s.confidence or 0)else out[#out+1]={kind=s.kind,start=s.start,finish=s.finish,confidence=s.confidence,source=s.source or"heuristic"}end end
  if #out>0 then out[1].start=0;out[#out].finish=duration end;return out
end
local function addEvent(out,seen,kind,t,strength,major,reason,meta)
  local slot=math.floor((tonumber(t)or 0)*8+.5);local key=kind..":"..slot;if seen[key]then return nil end;seen[key]=true;local e={kind=kind,time=math.max(0,tonumber(t)or 0),strength=clamp(strength,0,1),major=major==true,reason=reason or kind};for k,v in pairs(meta or{})do e[k]=v end;out[#out+1]=e;return e
end
local function sampleWindow(rows,a,b)
  local out={energy=0,brightness=0,kick=0,bass=0,sub=0,density=0,lead=0,vocal=0,hat=0,high=0,air=0,body=0,riser=0,impact=0,drop=0,flux=0};local c=0
  for _,x in ipairs(rows)do if x.t>=a and x.t<b then c=c+1;out.energy=out.energy+x.energy;out.brightness=out.brightness+x.brightness;out.kick=out.kick+x.kick;out.bass=out.bass+x.bass;out.sub=out.sub+x.sub;out.density=out.density+x.density;out.lead=out.lead+(x.lead or 0);out.vocal=out.vocal+(x.vocal or 0);out.hat=out.hat+(x.hat or 0);out.high=out.high+(x.high or 0);out.air=out.air+(x.air or 0);out.body=out.body+(x.body or 0);out.riser=math.max(out.riser,x.riser);out.impact=math.max(out.impact,x.impact);out.drop=math.max(out.drop,x.drop);out.flux=math.max(out.flux,x.flux)end end
  if c>0 then for _,k in ipairs({"energy","brightness","kick","bass","sub","density","lead","vocal","hat","high","air","body"})do out[k]=out[k]/c end end;return out,c
end

local function classifyDropType(pre,post,sustain,hit,bpm)
  local bass=clamp(((post.bass or 0)+(post.sub or 0))*0.5,0,1)
  local melodic=clamp((post.lead or 0)*.52+(post.high or 0)*.25+(post.air or 0)*.23,0,1)
  local vocal=clamp(post.vocal or 0,0,1);local density=clamp(post.density or 0,0,1);local bright=clamp(post.brightness or 0,0,1)
  local kick=clamp(post.kick or 0,0,1);local hat=clamp(post.hat or 0,0,1);local flux=clamp(math.max(post.flux or 0,hit.flux or 0),0,1);local tempo=tonumber(bpm)or 128
  local sustainMel=clamp((sustain.lead or 0)*.55+(sustain.high or 0)*.25+(sustain.air or 0)*.20,0,1)
  local cls="bass_drop"
  if vocal>.78 and melodic>.64 and bright>.80 and (post.air or 0)>.70 and (post.high or 0)>.72 then cls="euphoric_vocal_chorus"
  elseif tempo>=164 and density>.56 and hat>.45 and kick>.48 then cls="dnb_doubletime_drop"
  elseif tempo>=145 and tempo<164 and kick>.68 and bass>.55 and density>.42 and vocal<.45 then cls="hardstyle_kick_switch"
  elseif tempo>=126 and tempo<=150 and kick>.60 and density>.62 and hat>.52 and melodic<.46 and vocal<.34 then cls="techno_percussion_drop"
  elseif tempo>=134 and tempo<=154 and bass>.67 and flux>.56 and density<.66 then cls="dubstep_redrop"
  elseif (post.energy or 0)<.34 and bright>.35 and bass<.45 then cls="ambient_release"
  elseif vocal>.58 and melodic>.42 then cls="vocal_release"
  elseif melodic>.64 and bright>.68 and sustainMel>.52 and (post.air or 0)>.72 and (post.high or 0)>.76 and tempo>=124 then cls="trance_euphoric"
  elseif melodic>.56 and melodic>bass*.86 then cls="melodic_release"
  elseif bass>.62 and density<.44 and tempo>=132 then cls="halftime_drop"
  elseif density<.34 and bass<.66 and melodic<.54 then cls="minimal_drop"
  end
  return cls,{bass=bass,melodic=melodic,vocal=vocal,density=density,brightness=bright,kick=kick,hat=hat,flux=flux,bpm=tempo}
end
local function nearestRow(rows,t)
  local best,bestD=nil,1e9;for _,x in ipairs(rows)do local d=math.abs(x.t-t);if d<bestD then best,bestD=x,d end end;return best or rows[1]
end
-- Authored phrase lanes may arrive out of order or overlap after edits.
-- Within an overlap the most recently started phrase wins; keep the source
-- array untouched and avoid a per-frame allocation or sorting pass.
local function sectionAt(sections,t)
  local best,bestStart=nil,-math.huge
  for _,s in ipairs(sections or{})do
    local start=tonumber(s.start);local finish=tonumber(s.finish)
    if start and finish and start<=t and t<finish and start>=bestStart then best,bestStart=s,start end
  end
  return best
end
local function collectDropCandidateTimes(rows,sections,beat,bar)
  local times={};local function add(t,hint)
    t=math.max(0,tonumber(t)or 0);for _,p in ipairs(times)do if math.abs(p.time-t)<math.max(beat*.75,.35)then if hint then p.hint=true end;return end end;times[#times+1]={time=t,hint=hint==true}
  end
  local last=-999
  for _,x in ipairs(rows)do
    if (x.drop>.46 or x.impact>.70 or (x.riser>.62 and x.flux>.58)) and x.t-last>math.max(beat*1.5,.65) then add(x.t,false);last=x.t end
  end
  for _,s in ipairs(sections or{})do if s.kind=="drop"or s.kind=="climax"then add(s.start,true)end end
  table.sort(times,function(a,b)return a.time<b.time end);return times
end
local function scoreDrop(rows,sections,t,beat,bar,hint,bpm)
  local pre=sampleWindow(rows,math.max(0,t-beat*4),math.max(0,t-beat*.35));local post=sampleWindow(rows,t+beat*.10,t+beat*2.1);local sustain=sampleWindow(rows,t+beat*2.1,t+beat*4.2);local hit=nearestRow(rows,t)or{}
  local preE=pre.energy or 0;local postE=post.energy or 0;local sustainE=sustain.energy or postE;local lift=clamp(.5+(postE-preE)*1.5,0,1);local bassLift=clamp(.5+((post.bass or 0)-(pre.bass or 0))*1.25,0,1)
  local sustainScore=clamp((postE*.58+sustainE*.42),0,1);local anticipation=clamp(math.max(pre.riser or 0,hit.riser or 0)*.68+(pre.brightness or 0)*.18+(pre.flux or 0)*.14,0,1)
  local section=sectionAt(sections,t);local sectionHint=(hint or(section and(section.kind=="drop"or section.kind=="climax")))and 1 or 0
  local rhythmLift=clamp(.5+((post.kick or 0)+(post.density or 0)-(pre.kick or 0)-(pre.density or 0))*.62,0,1)
  local subLift=clamp(.5+((post.sub or 0)-(pre.sub or 0))*1.35,0,1)
  local onsetContrast=clamp((hit.flux or 0)*.40+(hit.impact or 0)*.35+math.max(0,postE-preE)*.85,0,1)
  local real=clamp((hit.drop or 0)*.15+(hit.impact or 0)*.13+(post.kick or 0)*.11+(post.bass or 0)*.12+(post.sub or 0)*.09+(post.density or 0)*.07+sustainScore*.13+lift*.06+bassLift*.04+rhythmLift*.05+subLift*.03+onsetContrast*.05+sectionHint*.10,0,1)
  local collapse=clamp(.5+(preE-postE)*1.4,0,1);local noSustain=clamp(1-sustainScore,0,1);local falseImpact=clamp((hit.impact or 0)*.54+(hit.flux or 0)*.28-(post.kick or 0)*.18-(post.sub or 0)*.14,0,1)
  local fake=clamp(anticipation*.27+(hit.impact or 0)*.16+(hit.drop or 0)*.06+collapse*.18+noSustain*.20+falseImpact*.08+(1-sectionHint)*.05,0,1)
  -- Authored drop sections are strong evidence, but a dramatic stop immediately
  -- after the impact can still be identified as a fake drop instead of blindly
  -- firing peak/headline choreography.
  local isFake=(fake>=.58 and fake>real+.04)or(anticipation>.66 and(hit.impact or 0)>.60 and sustainScore<.38)
  local isReal=not isFake and real>=.52 and(sustainScore>=.36 or sectionHint>0)
  if not isReal and not isFake and real>=.62 then isReal=true end
  local dropClass,dropTraits=classifyDropType(pre,post,sustain,hit,bpm)
  if isFake then dropClass="fake_drop" end
  return{time=t,realDropConfidence=real,fakeDropConfidence=fake,isReal=isReal,isFake=isFake,strength=math.max(real,fake,hit.drop or 0,hit.impact or 0),preEnergy=preE,postEnergy=postE,sustainEnergy=sustainE,energyLift=postE-preE,bassLift=(post.bass or 0)-(pre.bass or 0),rhythmLift=rhythmLift,subLift=subLift,onsetContrast=onsetContrast,anticipation=anticipation,impact=hit.impact or 0,rawDrop=hit.drop or 0,sectionHint=sectionHint,dropClass=dropClass,dropTraits=dropTraits}
end
-- Pass118: a percussive transient is not a concert fake-drop cue.
-- Only an explicit fake section or the final two bars of a build leading to
-- an identified real section may suspend the world fixture bank. Preserve
-- the raw candidates for musical analysis, but do not promote each hit to a
-- long-lived stage cue, particularly within an authored real drop.
local function fakeCueEligible(sections,t,bar)
  t=tonumber(t)or -1;bar=math.max(.1,tonumber(bar)or 2)
  -- The same timestamp/overlap authority as sectionAt must apply here.
  -- Imported/autoscripted editable phrases need not arrive in song order;
  -- a newer fake-drop overlay can temporarily supersede an older build.
  local active=sectionAt(sections,t)
  if not active then return false end
  local kind=tostring(active.kind or ""):lower()
  if kind=="fake_drop" or kind=="fake" then return true end
  if kind~="build" and kind~="pre_drop" and kind~="predrop" then return false end
  -- Determine the NEXT future section transition in musical time, not
  -- sections[i+1]. Later equal-time authorship is resolved by sectionAt.
  local nextTime=math.huge
  for _,s in ipairs(sections or {})do
    local at=tonumber(s.start)
    if at and at>t+0.000001 and at<nextTime then nextTime=at end
  end
  if nextTime==math.huge or nextTime-t>bar*2+0.000001 then return false end
  local next_=sectionAt(sections,nextTime+0.00001)
  local nk=next_ and tostring(next_.kind or ""):lower() or ""
  return nk=="drop" or nk=="climax"
end
local function addAnticipation(events,seen,c,beat,bar)
  local target=c.time;local meta={targetDropTime=target,targetKind=c.isFake and"fake"or"real",realDropConfidence=c.realDropConfidence,fakeDropConfidence=c.fakeDropConfidence}
  local stages={{"anticipation_8bar",bar*8,.26},{"anticipation_4bar",bar*4,.42},{"anticipation_2bar",bar*2,.58},{"anticipation_1bar",bar,.72},{"anticipation_1beat",beat,.94}}
  for _,s in ipairs(stages)do local at=target-s[2];if at>0 then addEvent(events,seen,s[1],at,s[3],false,"drop anticipation",meta)end end
end
-- Pass411: compact, distinct descriptors for the ACTUAL imported recording.
-- Derived from the sampler already used by section classification; no second
-- audio decode, no untrusted original-music atlas inheritance, no tempo offsets.
-- Five channels: energy, low-frequency proxy, high-frequency proxy, entry energy
-- difference, mean energy. These are NOT recorded RMS dB or proven instrument IDs.
local function phraseFeaturesFor(rows,bar,duration)
 local window=math.max(.35,bar*4)
 local count=math.min(512,math.max(1,math.ceil(duration/window)))
 local acc={}
 for i=1,count do acc[i]={0,0,0,0,0,0}end
 for _,r in ipairs(rows or{})do
  local idx=math.max(1,math.min(count,math.floor((tonumber(r.t)or 0)/window)+1))
  local a=acc[idx]
  a[1]=a[1]+clamp(r.energy,0,1)
  a[2]=a[2]+clamp(((tonumber(r.bass)or 0)+(tonumber(r.sub)or 0)+(tonumber(r.body)or 0))/3,0,1)
  a[3]=a[3]+clamp(((tonumber(r.high)or 0)+(tonumber(r.air)or 0))/2,0,1)
  a[4]=a[4]+clamp(r.impact,0,1)
  a[5]=a[5]+clamp(r.flux,0,1)
  a[6]=a[6]+1
 end
 local out={}
 local prev=nil
 for i,a in ipairs(acc)do
  local n=math.max(1,a[6]);local e=a[1]/n
  -- Smoothed transition contrast, not a future timecode for visible cues.
  local change=prev and clamp((e-prev)*1.5,-1,1)or 0
  out[i]={math.floor(e*1000+.5)/1000,math.floor(a[2]/n*1000+.5)/1000,
   math.floor(a[3]/n*1000+.5)/1000,math.floor(change*1000+.5)/1000,
   math.floor(clamp(.70*e+.20*a[4]/n+.10*a[5]/n,0,1)*1000+.5)/1000}
  prev=e
 end
 return out
end
local function publishedTimingKey(track)
 if track and track.myBeat then
  return 'published-bars-1:'..ser({meter=track.meter or '4/4',tempo=track.tempoAutomation or {},meters=track.meterAutomation or {}})
 end
end
local function build(track)
  local id,signature=A.identity(track);local bpm=clamp(track and track.bpm or 128,40,260);local duration=tonumber(track and track.duration)or 0
  local builtInDuration=authenticatedBuiltInDuration(track)
  if builtInDuration and (duration<=0 or math.abs(duration-builtInDuration)<1.0) then duration=builtInDuration end
  if duration<=0 then local ok,b=pcall(Director.barsForTrack,track);if ok and type(b)=="table"and tonumber(b[#b])then duration=math.max(30,tonumber(b[#b])*240/bpm)else duration=180 end end
  duration=clamp(duration,1,7200);local beat=60/bpm;local bar=beat*4;local step=math.max(.125,1/A.RATE);local rows={};local t=0
  while t<=duration+.0001 do local x=semantic(track,t);x.t=t;x.energy=energy(x);x.brightness=brightness(x);rows[#rows+1]=x;t=t+step end
  -- 2.0.42: Player Music gets a second macro-analysis view. The raw semantic
  -- transients remain untouched for live lights, while section detection uses a
  -- short robust neighbourhood so compressed/noisy recordings do not flicker
  -- between verse/build/drop labels every analysis sample. Peaks (impact/riser/
  -- drop/flux) are preserved with max pooling instead of being averaged away.
  local playerMusic=track and (track.custom==true or track.imported==true)
  if playerMusic and #rows>=5 then
    local smoothed={}
    for i=1,#rows do
      local o={};for k,v in pairs(rows[i])do o[k]=v end
      local a,b,c,d,e=rows[math.max(1,i-2)],rows[math.max(1,i-1)],rows[i],rows[math.min(#rows,i+1)],rows[math.min(#rows,i+2)]
      for _,k in ipairs({"energy","brightness","kick","bass","sub","density","lead","vocal","hat","high","air","body","width"})do o[k]=(tonumber(a[k])or 0)*.08+(tonumber(b[k])or 0)*.17+(tonumber(c[k])or 0)*.50+(tonumber(d[k])or 0)*.17+(tonumber(e[k])or 0)*.08 end
      for _,k in ipairs({"riser","impact","drop","flux","fill"})do o[k]=math.max(tonumber(a[k])or 0,tonumber(b[k])or 0,tonumber(c[k])or 0,tonumber(d[k])or 0,tonumber(e[k])or 0) end
      smoothed[i]=o
    end
    rows=smoothed
  end
  local sections=authoredSections(track,duration)
  local measured=playerMusic and track.recordingSilent~=nil
  if measured and track.recordingSilent then sections={{kind="silence",start=0,finish=duration,confidence=1,source="measured_quiet"}} end
  if not sections then local phrase=math.max(playerMusic and bar*3 or bar*4,playerMusic and 3 or 4);if duration>420 then phrase=math.max(phrase,bar*4)end;local segs={};local at=0;while at<duration do local z=math.min(duration,at+phrase);local e,b,r,d,i,v,n,k,h,l,hi,air,fl=0,0,0,0,0,0,0,0,0,0,0,0,0;local c=0;for _,x in ipairs(rows)do if x.t>=at and x.t<z then c=c+1;e=e+x.energy;b=b+x.brightness;r=math.max(r,x.riser);d=math.max(d,x.drop);i=math.max(i,x.impact);v=v+x.vocal;n=n+x.density;k=k+x.kick;h=h+x.hat;l=l+x.lead;hi=hi+x.high;air=air+x.air;fl=math.max(fl,x.flux) end end;c=math.max(1,c);segs[#segs+1]={start=at,finish=z,energy=e/c,brightness=b/c,riser=r,drop=d,impact=i,vocal=v/c,density=n/c,kick=k/c,hat=h/c,lead=l/c,high=hi/c,air=air/c,flux=fl};at=z end;local raw={};for j,s in ipairs(segs)do local kind,confidence=classify(s,segs[j-1],segs[j+1],s.start/math.max(.001,duration))
    if measured then
      local previous=segs[j-1];local nextSegment=segs[j+1];local change=previous and s.energy-previous.energy or 0
      if not previous then kind,confidence="groove",.55
      elseif (kind=="drop" or kind=="chorus" or kind=="climax") and (change<.09 or (nextSegment and nextSegment.energy<s.energy-.11)) then kind,confidence="groove",.55
      elseif kind=="verse" or kind=="chorus" or kind=="bridge" or kind=="drive" then kind,confidence="groove",.55 end
    end
    raw[#raw+1]={kind=kind,start=s.start,finish=s.finish,confidence=confidence,source="heuristic"}end;sections=mergeSections(raw,duration)end
  if measured then
    for _,q in ipairs(track.quietIntervals or {})do
      if not track.recordingSilent then
        local split={}
        for _,sec in ipairs(sections)do
          local a,b=math.max(q.start,sec.start),math.min(q.finish,sec.finish)
          if b<=a then split[#split+1]=sec else
            if sec.start<a then split[#split+1]={kind=sec.kind,start=sec.start,finish=a,source=sec.source,confidence=sec.confidence}end
            split[#split+1]={kind="silence",start=a,finish=b,source="measured_quiet",confidence=1}
            if b<sec.finish then split[#split+1]={kind=sec.kind,start=b,finish=sec.finish,source=sec.source,confidence=sec.confidence}end
          end
        end
        sections=split
      end
    end
    sections=mergeSections(sections,duration)
  end
  local events,seen={},{};local lastImpact=-99;local prev=rows[1]
  for idx,x in ipairs(rows)do local next_=rows[idx+1]or x;local rising=(next_.energy-x.energy)+(next_.brightness-x.brightness)*.55
    if not measured and x.impact>.72 and x.t-lastImpact>.40 then addEvent(events,seen,"impact",x.t,x.impact,x.impact>.90,"transient impact");lastImpact=x.t end
    if x.riser>.66 and rising>.01 and(not prev or prev.riser<=.66)then addEvent(events,seen,"riser",x.t,x.riser,false,"riser onset")end
    if x.fill>.72 and x.t-lastImpact>.20 then addEvent(events,seen,"fill",x.t,x.fill,false,"rhythmic fill")end
    if not measured and x.energy<.12 and x.density<.12 and(not prev or prev.energy>=.12)then addEvent(events,seen,"silence",x.t,1-x.energy,false,"quiet passage")end
    prev=x
  end
  if measured then
    for _,at in ipairs(track.pulseTimes or {})do
      local _,_,_,_,_,_,_,impact=Director.instrumentAt(track,at)
      addEvent(events,seen,"impact",at,math.max(.25,tonumber(impact)or 0),false,"measured onset")
    end
  end
  local dropCandidates={};for _,raw in ipairs(collectDropCandidateTimes(rows,sections,beat,bar))do local c=scoreDrop(rows,sections,raw.time,beat,bar,raw.hint,bpm);if measured and c.isFake and not ((c.preEnergy or 0)>(c.sustainEnergy or 0)+.12 or Custom.silenceAt(track,math.min(duration,c.time+beat))) then c.isFake=false;c.fakeDropConfidence=0 end
  if c.isReal or c.isFake or math.max(c.realDropConfidence,c.fakeDropConfidence)>.48 then dropCandidates[#dropCandidates+1]=c;if c.isReal then addEvent(events,seen,"drop",c.time,c.realDropConfidence,true,"validated sustained drop",c);addAnticipation(events,seen,c,beat,bar)elseif c.isFake and fakeCueEligible(sections,c.time,bar) then addEvent(events,seen,"fake_drop",c.time,c.fakeDropConfidence,true,"phrase-qualified fake drop",c);addAnticipation(events,seen,c,beat,bar)end end end
  -- Pass122: a transient classified as fake inside a real drop/climax may be
  -- useful raw evidence, but is NOT evidence that the whole section is fake.
  -- Keep the conflict for diagnostics, never copy isFake/dropClass onto the
  -- authoritative section marker or the one-beat-before marker. A heuristic
  -- section with conflicting audio gets a restrained accent in WorldTour;
  -- an authored section keeps its payoff, but cannot consume HEADLINE budget
  -- on the strength of the conflicting transient.
  for n,s in ipairs(sections)do
    local meta={sectionSource=s.source or "heuristic",sectionConfidence=s.confidence}
    if s.kind=="drop" or s.kind=="climax" then
      local nearest=nil
      for _,c in ipairs(dropCandidates)do
        local d=math.abs(c.time-s.start)
        if d<=bar and(not nearest or d<nearest.d)then nearest={c=c,d=d}end
      end
      if nearest then
        if nearest.c.isFake then
          meta.classificationConflict=true
          meta.rawFakeDropConfidence=nearest.c.fakeDropConfidence
          meta.rawRealDropConfidence=nearest.c.realDropConfidence
        else
          for k,v in pairs(nearest.c)do meta[k]=v end
        end
      end
    end
    addEvent(events,seen,"section:"..s.kind,s.start,s.confidence or .5,(s.kind=="drop"or s.kind=="climax"),"section change",meta)
    local nx=sections[n+1]
    if nx and(nx.kind=="drop"or nx.kind=="climax")then
      local pre=math.max(s.start,nx.start-beat)
      addEvent(events,seen,"pre_drop",pre,.85,true,"one beat before major section",meta)
    end
  end
  table.sort(events,function(a,b)return a.time<b.time end)
  local dropEvents={};for _,e in ipairs(events)do if e.kind=="drop"and e.isFake~=true then dropEvents[#dropEvents+1]=e end end
  table.sort(dropEvents,function(a,b)if(a.realDropConfidence or a.strength or 0)==(b.realDropConfidence or b.strength or 0)then return(a.time or 0)<(b.time or 0)end;return(a.realDropConfidence or a.strength or 0)>(b.realDropConfidence or b.strength or 0)end)
  for rank,e in ipairs(dropEvents)do e.dropRank=rank;e.biggestDrop=(rank==1)end
  -- Narrative identity is chronological, not only loudness-ranked. The last
  -- validated drop is tagged as the final drop; close paired drops get a
  -- double-drop tag without destroying their underlying musical class.
  local chronological={};for _,e in ipairs(dropEvents)do chronological[#chronological+1]=e end
  table.sort(chronological,function(a,b)return(a.time or 0)<(b.time or 0)end)
  for i,e in ipairs(chronological)do
    e.dropOrdinal=i;e.dropCount=#chronological;e.isFinalDrop=(i==#chronological)
    local nx=chronological[i+1];e.doubleDrop=nx and ((nx.time or 0)-(e.time or 0))<=bar*4 or false
    if e.isFinalDrop then e.dropNarrative="final" elseif i==1 then e.dropNarrative="first" else e.dropNarrative="middle" end
  end
  local biggest=dropEvents[1]
  -- Imported/MyBeats song thesis uses this recording's own cached evidence.
  -- Bundled originals still prefer their checksum-verified spectral atlas.
  local phraseFeatures=phraseFeaturesFor(rows,bar,duration)
  local conductor
  if track and track.myBeat and MyBeats and MyBeats.positionAtSeconds then
    conductor={bpm=bpm,meter=track.meter,tempoAutomation=track.tempoAutomation,meterAutomation=track.meterAutomation}
  end
  local barCount,beatCount=duration/bar,duration/beat
  if conductor then barCount,beatCount=MyBeats.positionAtSeconds(conductor,duration) end
  local measuredClock
  if measured and track.tempoVerified then
    measuredClock={tempoMap=track.tempoMap,beatOrigin=track.beatOrigin,bpm=bpm}
    barCount,beatCount=Custom.positionAtSeconds(measuredClock,duration)
  end
  return{measuredClock=measuredClock,recordingSilent=measured and track.recordingSilent or nil,formatVersion=A.CACHE_VERSION,id=id,signature=signature,publishedTimingKey=publishedTimingKey(track),conductor=conductor,title=tostring(track and track.title or track and track.file or"UNKNOWN"),duration=duration,bpm=bpm,beatSeconds=beat,barSeconds=bar,rate=A.RATE,
    timeline={beatOrigin=0,beatSeconds=beat,beatCount=math.max(1,math.ceil(beatCount-1e-9)),barOrigin=0,barSeconds=bar,barCount=math.max(1,math.ceil(barCount-1e-9)),beatsPerBar=4},
    phraseFeatures=phraseFeatures,phraseFeatureSource="semantic_live_6hz_NOT_PCM_NOT_TIMING_AUTHORITY",
    originalAudioDurationVerified=(builtInDuration~=nil and math.abs(duration-builtInDuration)<.05),
    sections=sections,events=events,dropCandidates=dropCandidates,biggestDropTime=biggest and biggest.time or nil,biggestDropStrength=biggest and(biggest.realDropConfidence or biggest.strength)or nil,
    source=(track and track.myBeat and"mybeats")or(track and (track.custom or track.imported) and"player_music")or"bundled",semanticPrecision=(track and(track.myBeat or track.custom))and"analyzed"or"authored_or_analyzed",
    analysisQuality=(measured and track.recordingSilent) and 0 or (measured and not track.tempoVerified) and math.min(.45,.20+.25*(track.bpmConfidence or 0)) or (track and (track.custom or track.imported))and clamp(.52+.26*(tonumber(track.bpmConfidence)or 0)+.12*(tonumber(track.keyConfidence)or 0)+.10*math.min(1,#dropCandidates/3),.52,.98)or .98,
    detectedBpmConfidence=tonumber(track and track.bpmConfidence)or nil,keyConfidence=tonumber(track and track.keyConfidence)or nil,macroSmoothing=playerMusic and"robust_5_sample"or"native"}
end
-- Keep the original editable event list and its indices, including saved user corrections.
-- The independently measured, non-semantic attack sequence is a playback view of the original only.
local function clock486(track,plan)
 local score=Attacks486 and Attacks486.forTrack(track)
 if score then plan.recordingImpactClock486=score end
 return plan
end
function A.get(track,force)
  if not track then return nil end
  if track.custom and Custom and Custom.ensureAnalysis then
    pcall(Custom.ensureAnalysis,track)
    local verified=Custom.verifiedScore and Custom.verifiedScore(track)
    if verified then return A.get(verified,force) end
  end
  local key=cacheKey(track);if not force then local cached=de(cacheRead(key));local _,sig=A.identity(track);if cached and cached.formatVersion==A.CACHE_VERSION and cached.signature==sig and cached.publishedTimingKey==publishedTimingKey(track) then
    if track.custom then track.acousticSections=cached.sections end
    return clock486(track,cached) end end
  local p=build(track);if track.custom then track.acousticSections=p.sections end
  cacheWrite(key,ser(p));return clock486(track,p)
end
function A.regenerate(track)return A.get(track,true)end
local function timelinePosition(profile,t)
  local beat=math.max(.001,tonumber(profile and profile.beatSeconds)or .5);local bar=math.max(beat,tonumber(profile and profile.barSeconds)or beat*4)
  if profile and profile.measuredClock then
    local b,q=Custom.positionAtSeconds(profile.measuredClock,t);local whole=math.floor(b);local beatWhole=math.floor(q)
    return beatWhole+1,beatWhole%4+1,q-beatWhole,whole+1,b-whole
  end
  if profile and profile.conductor and MyBeats and MyBeats.positionAtSeconds then
    local b,q,_,qpb=MyBeats.positionAtSeconds(profile.conductor,t)
    local whole=math.floor(b);local beatWhole=math.floor(q)
    return beatWhole+1,math.floor((b-whole)*qpb+1e-9)+1,q-beatWhole,whole+1,b-whole
  end
  local beatFloat=t/beat;local beatIndex=math.floor(beatFloat)+1;local beatPhase=beatFloat-math.floor(beatFloat)
  local barFloat=t/bar;local barIndex=math.floor(barFloat)+1;local barPhase=barFloat-math.floor(barFloat)
  local beatInBar=((beatIndex-1)%4)+1
  return beatIndex,beatInBar,beatPhase,barIndex,barPhase
end
function A.nextDrop(profile,t,includeFake)
  t=math.max(0,tonumber(t)or 0);local best,bestTime=nil,math.huge
  if profile and profile.recordingImpactClock486 then profile=Attacks486.view(profile) end
  for _,c in ipairs(profile and profile.dropCandidates or{})do
    local time=tonumber(c.time)
    if time and time>t and time<bestTime and(c.isReal or(includeFake and c.isFake))then best,bestTime=c,time end
  end
  return best
end
function A.at(profile,t)
  if not profile then return nil end;t=math.max(0,tonumber(t)or 0)
  -- Editable lanes can overlay another musical section for a short span.
  -- The most recently started *active* phrase wins; when an overlay ends,
  -- restore the still-active underlying phrase. Only genuine empty gaps
  -- hold the most recently started prior phrase. Never reorder the input.
  local active,activeStart=nil,-math.huge
  local prior,priorStart=nil,-math.huge
  local first,firstStart=nil,math.huge
  for _,s in ipairs(profile.sections or{})do
    local start=tonumber(s.start)
    local finish=tonumber(s.finish)or math.huge
    if start then
      if start<=firstStart then first,firstStart=s,start end
      if start<=t then
        if start>=priorStart then prior,priorStart=s,start end
        if t<finish and start>=activeStart then active,activeStart=s,start end
      end
    end
  end
  local cur=active or prior or first
  local nextMajor,nextTime=nil,math.huge
  local playback=profile.recordingImpactClock486 and Attacks486.view(profile) or profile
  for _,e in ipairs(playback.events or{})do local time=tonumber(e.time)
    if time and e.major and time>t and time<nextTime then nextMajor,nextTime=e,time end
  end
  local nextDrop=A.nextDrop(profile,t,true);local beatIndex,beatInBar,beatPhase,barIndex,barPhase=timelinePosition(profile,t)
  return{section=cur and cur.kind or"unknown",sectionStart=cur and cur.start or 0,sectionFinish=cur and cur.finish or profile.duration or 0,confidence=cur and cur.confidence or 0,nextMajor=nextMajor,timeToNext=nextMajor and math.max(0,nextMajor.time-t)or nil,beatIndex=beatIndex,beatInBar=beatInBar,beatPhase=beatPhase,barIndex=barIndex,barPhase=barPhase,biggestDropTime=profile.biggestDropTime,biggestDropStrength=profile.biggestDropStrength,nextDropTime=nextDrop and nextDrop.time or nil,timeToDrop=nextDrop and math.max(0,nextDrop.time-t)or nil,nextDropType=nextDrop and(nextDrop.isFake and"fake"or"real")or nil,nextDropClass=nextDrop and nextDrop.dropClass or nil,nextDropNarrative=nextDrop and nextDrop.dropNarrative or nil,nextDropConfidence=nextDrop and(nextDrop.isFake and nextDrop.fakeDropConfidence or nextDrop.realDropConfidence)or nil}
end
function A.beatAt(profile,t)
  local index,inBar,phase=timelinePosition(profile,math.max(0,tonumber(t) or 0))
  local seconds=(index-1)*(profile and profile.beatSeconds or .5)
  if profile and profile.conductor then seconds=MyBeats.secondsAtBeat(profile.conductor,index-1) end
  if profile and profile.measuredClock then seconds=Custom.secondsAtBeat(profile.measuredClock,index-1)end
  return {index=index,inBar=inBar,phase=phase,time=seconds}
end
function A.barAt(profile,t)
  local _,_,_,index,phase=timelinePosition(profile,math.max(0,tonumber(t) or 0))
  local sec=tonumber(profile and profile.barSeconds) or 2
  local start,finish=(index-1)*sec,index*sec
  if profile and profile.conductor then
    start=MyBeats.secondsAtBar(profile.conductor,index-1)
    finish=MyBeats.secondsAtBar(profile.conductor,index)
  end
  if profile and profile.measuredClock then start=Custom.secondsAtBeat(profile.measuredClock,(index-1)*4);finish=Custom.secondsAtBeat(profile.measuredClock,index*4)end
  return {index=index,phase=phase,time=start,finish=finish}
end
function A.signalAt(track,t)
  if not track then return nil end;local x=semantic(track,math.max(0,tonumber(t)or 0));x.energy=energy(x);x.brightness=brightness(x);return x
end
function A.timelineAt(profile,track,t)local o=A.at(profile,t)or{};o.signal=A.signalAt(track,t);return o end
function A.significantBetween(profile,a,b)
  local ordered={};a=tonumber(a)or 0;b=tonumber(b)or a;if b<a then a,b=b,a end
  local playback=profile and profile.recordingImpactClock486 and Attacks486.view(profile) or profile
  for i,e in ipairs(playback and playback.events or {}) do
    local t=tonumber(e.time)
    if t and t>a and t<=b then ordered[#ordered+1]={event=e,time=t,index=i} end
  end
  -- Sort a private set of wrappers, retaining source author order for tied
  -- timestamps. Never reorder the editable source events themselves.
  table.sort(ordered,function(x,y)
    if x.time==y.time then return x.index<y.index end
    return x.time<y.time
  end)
  local result={};for _,v in ipairs(ordered)do result[#result+1]=v.event end
  return result
end
-- Pass118 production eligibility hook for exact fixture tests.
A._fakeCueEligibleForTest=fakeCueEligible
-- Test hooks use exact production classification/scoring logic.
function A._scoreDropForTest(rows,sections,t,bpm)local beat=60/clamp(bpm or 128,40,260);for _,x in ipairs(rows or{})do x.energy=x.energy or energy(x);x.brightness=x.brightness or brightness(x)end;return scoreDrop(rows or{},sections or{},t,beat,beat*4,false,bpm or 128)end
function A._classifySectionForTest(seg,prev,next_,where)return classify(seg,prev,next_,where or .5)end
function A._classifyDropTypeForTest(pre,post,sustain,hit,bpm)return classifyDropType(pre or{},post or{},sustain or{},hit or{},bpm or 128)end
return A
