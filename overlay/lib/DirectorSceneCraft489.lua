-- Dev489: a committed multi-bus treatment on top of the dev488 production score.
-- Descriptive acoustic evidence only; never schedules a hit, blackout, flash, fixture birth or motor target.
local V=...
local ReturnVariation=V.require('DirectorReturnVariation496')
local Anticipation=V.require('DirectorAnticipation497')
local Sentence=V.require('DirectorMusicalSentence498')
local Authority526=V.require('SettingsAuthority882')
local Dialogue537=V.require('DirectorSupportDialogue537')
local MotifTreatment555=V.require('DirectorMotifTreatment555')
local M={VERSION='dev489-scene-craft-1'}
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local function number(x,d)if type(x)=='number' and x==x and abs(x)<1e8 then return x end;return d end
local function clamp(x,a,b)return min(b,max(a,number(x,a)))end
local function smooth(x)x=clamp(x,0,1);return x*x*(3-2*x)end
local buses={'beam','fixture','floor','environment'}
local domains={'fixture','floor','environment','fog','cloud','gobo'}
local depths={fixture=.17,floor=.26,environment=.20,fog=.18,cloud=.16,gobo=.24}
local roles={headliner={beam=1,floor=.77,fixture=.72,environment=.65},laser_architect={beam=1,fixture=.94,floor=.58,environment=.60},
 cinematic={environment=1,beam=.81,fixture=.66,floor=.56},bass_destroyer={floor=1,beam=.86,fixture=.74,environment=.42},
 trance_dream={beam=1,environment=.93,fixture=.69,floor=.61},underground={fixture=1,floor=.90,beam=.68,environment=.42},
 chaos={beam=1,fixture=.97,floor=.88,environment=.80}}
local function readrow(t,i)return type(t)=='table' and t[i] or nil end
-- Precompute four ordered acoustic windows per chapter. Existing stock atlas is
-- source-locked and contains quarter-second tonal-register proxies; not stems.
-- Optional PCM bar observations add an independent activity measurement.
local atlas,barAtlas
function M.stockEvidence(path,e)
 if not path or type(e)~='table' then return nil end
 atlas=atlas or V.require('DirectorSourceVoiceAtlas530');barAtlas=barAtlas or V.require('DirectorPCMEvidence483')
 local a=atlas.tracks[path];local b=barAtlas.tracks[path]
 if not a or not b or a.sha256~=e.sha or b.sha256~=e.sha or abs(a.duration-e.duration)>.06 or abs(b.duration-e.duration)>.06 then return nil end
 return M.windows(e,function(t)
  local r=readrow(a.rows,min(#a.rows,floor(t/a.step)+1));local z=readrow(b.rows,min(#b.rows,floor(t/b.barSeconds)+1))
  if not r or not z or number(z[8],1)>.85 then return nil end
  -- Tonal evidence per register and measured broadband transient activity.
  -- A low register is not necessarily a bass instrument or kick drum.
  local function tonal(off)
   local confidence=clamp(number(r[off+2],0)/100,0,1);local level=clamp(number(r[off+3],0)/100,0,1)
   return number(r[off+1],-1)>=0 and level*confidence or 0
  end
  return {tonal(0),tonal(4),tonal(8),clamp(number(z[7],0),0,1),clamp(number(z[1],0),0,1)}
 end,'sha_matched_register_and_bar_observations')
end
function M.windows(e,sample,source)
 if type(e)~='table' or type(e.rows)~='table' or #e.rows>384 or type(sample)~='function' then return nil end
 local result={source=source,rows={}}
 for i,r in ipairs(e.rows) do
  local w={}
  for part=1,4 do
   local accum={0,0,0,0,0};local n=0
   for k=1,4 do
    local t=r[1]+(r[2]-r[1])*((part-1)*4+k-.5)/16
    local v=sample(t)
    if type(v)=='table' then
     n=n+1;for j=1,5 do accum[j]=accum[j]+clamp(v[j],0,1) end
    end
   end
   for j=1,5 do accum[j]=accum[j]/max(1,n) end
   accum.coverage=n/4;w[part]=accum
  end
  result.rows[i]=w
 end
 return result
end
-- Conservative accent-cycle inference on a PREEXISTING verified pulse grid.
-- Three independent contiguous regions must agree on phase and period.
-- Result is an accent grouping candidate, NOT a time-signature/downbeat claim.
-- Never adjusts actual beat/drop timing. Neutral pulse trains remain unknown.
function M.accentCycle(observations)
 if type(observations)~='table' or #observations<48 or #observations>4096 then return nil end
 local prev=-1
 for _,o in ipairs(observations)do if type(o)~='table' or not number(o.beat,nil) or o.beat<=prev or o.beat~=floor(o.beat) or not number(o.strength,nil) then return nil end;prev=o.beat end
 local function rank(first,last)
  local list={};local total=0
  for i=first,last do total=total+clamp(observations[i].strength,0,1) end
  local mean=total/max(1,last-first+1)
  if mean<.06 then return list end
  for period=2,7 do
   local sum,n={},{};for p=1,period do sum[p]=0;n[p]=0 end
   for i=first,last do local o=observations[i];local p=floor(o.beat)%period+1;sum[p]=sum[p]+clamp(o.strength,0,1);n[p]=n[p]+1 end
   local lo,hi=-1,-1;local phase=0;local valid=true
   for p=1,period do
    if n[p]<3 then valid=false;break end
    local v=sum[p]/n[p];if v>hi then lo=hi;hi=v;phase=p-1 elseif v>lo then lo=v end
   end
   if valid then
    local score=(hi-lo)/max(.12,mean)*.75+(hi-mean)/max(.12,mean)*.25
    list[#list+1]={period=period,phase=phase,score=score}
   end
  end
  table.sort(list,function(a,b)if abs(a.score-b.score)<1e-8 then return a.period<b.period end;return a.score>b.score end)
  return list
 end
 -- A third independent contiguous region prevents a consistent beginning
 -- and ending from falsely granting the middle a periodic accent lease.
 if #observations/(observations[#observations].beat-observations[1].beat+1)<.8 then return nil end
 local n=#observations;local x,y=floor(n/3),floor(2*n/3)
 local windows={{1,x},{x+1,y},{y+1,n}};local first=nil;local weakest=1e9
 for _,w in ipairs(windows)do
  if (w[2]-w[1]+1)/(observations[w[2]].beat-observations[w[1]].beat+1)<.8 then return nil end
  local a=rank(w[1],w[2]);local best=a[1]
  if not best or best.score<.25 or best.score-(a[2] and a[2].score or 0)<.12 then return nil end
  if first and (best.period~=first.period or best.phase~=first.phase)then return nil end
  first=first or best;weakest=min(weakest,best.score)
 end
 return {period=first.period,phase=first.phase,confidence=clamp(weakest*.6,.3,.85),windows=3,source='held_out_accent_cycle_not_meter'}
end
-- Use the authenticated import cache and grid, never decode in a render call.
function M.importCycle(track,reader)
 if not track.tempoVerified or track.recordingSilent or (track.pulseStride or 1)>1 or type(track.pulseTimes)~='table' or not reader.positionAtSeconds or not reader.features then return nil end
 local observations,last={},nil
 for _,t in ipairs(track.pulseTimes) do
  if #observations>=4096 then break end
  local _,b=reader.positionAtSeconds(track,t)
  if number(b,nil) then
   local q=floor(b+.5)
   if abs(b-q)<=.14 and q~=last then
    local strength=nil
    for _,dt in ipairs({-.02,0,.02,.04,.06})do local v=reader.features(track,max(0,t+dt));if type(v)=='table' then strength=max(strength or 0,clamp(v[5],0,1))end end
    if strength then observations[#observations+1]={beat=q,strength=strength};last=q end
   end
  end
 end
 if #observations<48 then return nil end
 -- Missing-grid evidence cannot confidently establish an accent grouping.
 if #observations/(observations[#observations].beat-observations[1].beat+1)<.8 then return nil end
 return M.accentCycle(observations)
end
-- Accent group anchors influence only the slow crossfade of a preexisting
-- dialogue. No change to decoder clock, BPM, sections, attacks, strobe or bus.
function M.exchangeAnchors491(e,track,reader,cycle)
 local result={}
 if type(e)~='table' or not track.tempoVerified or type(cycle)~='table' or cycle.windows~=3 or cycle.confidence<.45 or not reader.secondsAtBeat or not reader.positionAtSeconds then return result end
 local period,phase=cycle.period,cycle.phase
 if not number(period,nil) or period~=floor(period) or period<2 or period>7 or not number(phase,nil) or phase~=floor(phase) or phase<0 or phase>=period then return result end
 for i,r in ipairs(e.rows)do
  local duration=r[2]-r[1];local _,beat=reader.positionAtSeconds(track,r[1]+duration*.5)
  if duration>=4 and number(beat,nil) then
   local q=phase+period*floor((beat-phase)/period+.5)
   if q>=0 then local t=reader.secondsAtBeat(track,q)
    if number(t,nil) then local u=(t-r[1])/duration;if u>=.40 and u<=.60 then result[i]=u end end
   end
  end
 end
 return result
end
local function mean(w,a,b)
 local r={0,0,0,0,0};local coverage=0
 for i=a,b do local x=w[i];if x then for j=1,5 do r[j]=r[j]+clamp(x[j],0,1) end;coverage=coverage+clamp(x.coverage,0,1) end end
 for j=1,5 do r[j]=r[j]/(b-a+1) end
 return r,coverage/(b-a+1)
end
local function preference(v)
 -- Compare spectral-register activity and event density, not inferred names.
 return {beam=.48*v[2]+.52*v[3],fixture=.55*v[3]+.45*v[4],floor=.65*v[1]+.35*v[4],environment=.55*(1-v[4])+.45*v[2]}
end
local function pick(v,style,initial,previous,excluded)
 local p=preference(v);local profile=roles[style];local best,score=nil,-1e9
 for _,bus in ipairs(buses)do if not(excluded and excluded[bus])then
  local n=(profile[bus]or .5)*.70+(p[bus]or 0)*.74+(bus==initial and .12 or 0)+(bus==previous and .09 or 0)
  if n>score then best,score=bus,n end
 end end
 return best,score
end
-- Rehearse the leading effect BUS as a sequence, not a new effect. Repeated
-- texture roots and their dependents are locked, as are low-confidence,
-- resolving, withdrawing and protected-payoff scenes. The existing optical
-- envelopes and runtime ownership checks remain the sole consumers.
local function rehearseRoles(plan,windows)
 local sequence=plan.sequence493
 if not sequence or not sequence.verifiedGrid or not windows or not windows.rows then return nil end
 local profile=roles[plan.director];if not profile then return nil end
 local referenced={};for _,s in ipairs(plan.scenes)do if s.recursFrom then referenced[s.recursFrom]=true end end
 local rows,baseline={},{}
 local inertia=({headliner=.20,laser_architect=.14,cinematic=.29,bass_destroyer=.15,trance_dream=.28,underground=.32,chaos=.09})[plan.director]
 for i,s in ipairs(plan.scenes)do
  local c=s.craft;local w=windows.rows[i];local left,right,cov
  if w then local x,a=mean(w,1,2);local y,b=mean(w,3,4);left,right,cov=x,y,min(a,b) end
  local intent=s.sequence493;local eligible=not s.recursFrom and not referenced[i] and not s.payoff and not s.finalPayoff and c.confidence>=.55 and cov and cov>=.75 and (s.action=='develop' or s.action=='open') and intent and intent.intent~='prepare'
  local r={base=c.lead,left=left,right=right,eligible=eligible,scores={},sustained=intent and intent.sustained==true}
  local prefs=left and preference(left)
  for _,b in ipairs(buses)do
   if b==c.lead or eligible then
    -- Use the SAME descriptive preferences as the existing role picker,
    -- plus a modest prior for the established scene treatment.
    r.scores[b]=(profile[b]or .5)*.70+(prefs and prefs[b]or 0)*.74+(b==c.lead and .045 or 0)
   end
  end
  if i>1 and left and rows[i-1].right then
   local d=0;for j=1,5 do d=d+abs(rows[i-1].right[j]-left[j])/5 end;r.boundaryNovelty=d
  end
  rows[i]=r;baseline[i]=c.lead
 end
 local function changeCost(i,a,b)
  if not a or a==b then return 0 end
  local r=rows[i]
  -- Never add a role switch to a previously committed boundary unless
  -- there is a substantial measured change AND a clear preference margin.
  if baseline[i]==baseline[i-1] then
   if r.sustained or (r.boundaryNovelty or 0)<.15 or not r.scores[a] or r.scores[b]-r.scores[a]<.10 then return nil end
  end
  return inertia*(r.sustained and 1.6 or .55)*(1-.65*clamp((r.boundaryNovelty or .10)/.25,0,1))
 end
 local function score(seq)
  local sum=0;for i,b in ipairs(seq)do local cost=changeCost(i,seq[i-1],b);if cost==nil then return nil end;sum=sum+rows[i].scores[b]-cost end;return sum
 end
 local states={[0]={value=0,bus=nil}};local evaluated=0
 for i,r in ipairs(rows)do
  local nextStates={}
  for k=0,4 do local old=states[k];if old then
   for j,b in ipairs(buses)do if r.scores[b] then
    evaluated=evaluated+1;local cost=changeCost(i,old.bus,b)
    if cost~=nil then local value=old.value+r.scores[b]-cost;local prior=nextStates[j]
     if not prior or value>prior.value+1e-10 then nextStates[j]={value=value,bus=b,previous=old} end
    end
   end end
  end end
  states=nextStates
 end
 local best=nil;for k=1,4 do local a=states[k];if a and (not best or a.value>best.value+1e-10) then best=a end end
 if not best then return nil end
 local chosen={};for i=#rows,1,-1 do chosen[i]=best.bus;best=best.previous end
 local function switches(seq)local total,sustain=0,0;for i=2,#seq do if seq[i]~=seq[i-1] then total=total+1;if rows[i].sustained then sustain=sustain+1 end end end;return total,sustain end
 local oldScore,newScore=score(baseline),score(chosen);local os,oh=switches(baseline);local ns,nh=switches(chosen)
 local accepted=newScore>oldScore+1e-6 and ns<=os and nh<=oh
 if not accepted then chosen=baseline;newScore=oldScore end
 local report={version='dev493-lead-role-sequence-1',baselineScore=oldScore,selectedScore=newScore,accepted=accepted,evaluated=evaluated,changed=0,baselineSwitches=0,selectedSwitches=0,baselineSustainedSwitches=0,selectedSustainedSwitches=0,eligible=0}
 for i,s in ipairs(plan.scenes)do
  local r=rows[i];local c=s.craft;local b=chosen[i]
  if r.eligible then report.eligible=report.eligible+1 end
  if i>1 then
   if baseline[i]~=baseline[i-1] then report.baselineSwitches=report.baselineSwitches+1;if r.sustained then report.baselineSustainedSwitches=report.baselineSustainedSwitches+1 end end
   if b~=chosen[i-1] then report.selectedSwitches=report.selectedSwitches+1;if r.sustained then report.selectedSustainedSwitches=report.selectedSustainedSwitches+1 end end
  end
  if b~=c.lead then
   -- Change only previously admitted roles, not the timing, gain range,
   -- fixture budget, effect selection authority or existing blackout rules.
   assert(r.eligible and r.left and r.right)
   local old=c.lead;c.lead=b
   c.support=pick(r.right,plan.director,c.support,chosen[i-1],{[b]=true})
   c.texture=pick(r.left,plan.director,c.texture,nil,{[b]=true,[c.support]=true})
   c.answer=b
   if c.contrast>.105 and s.action=='develop' then
    local reply,val=pick(r.right,plan.director,b,nil);local pp=preference(r.right)
    local oldVal=(profile[b]or .5)*.70+(pp[b]or 0)*.74+.12
    if reply~=b and val>oldVal+.08 then c.answer=reply end
   end
   c.dialogue=c.answer~=b
   c.exchangeAnchor491=c.dialogue and c.exchangeAnchor491 or nil
   c.sequence493={baseline=old,selected=b,reason=r.sustained and 'sustained_role_commitment' or 'whole_song_role_rehearsal'}
   s.leadBus,s.supportBus,s.textureBus=c.lead,c.support,c.texture
   report.changed=report.changed+1
  end
 end
 return report
end

-- Scene leases: roles and dialogue are committed once, at compile time. A
-- recurrence remembers its visual lead. No per-frame reranking or random flips.
function M.decorate(plan,e,windows)
 if type(plan)~='table' or not roles[plan.director] then return plan end
 plan.orchestrationVersion=M.VERSION;plan.acousticEvidence=windows and windows.source or 'chapter_only'
 plan.accentCycle=e.accentCycle
 local previous
 for i,s in ipairs(plan.scenes)do
  local w=windows and windows.rows[i];local left,right,coverage
  if w then local a,ac=mean(w,1,2);local b,bc=mean(w,3,4);left,right,coverage=a,b,min(ac,bc) end
  local safe=s.confidence>=.55 and coverage and coverage>=.75 and s.finish-s.start>=4
  local lead,support,texture=s.leadBus,s.supportBus,s.textureBus
  local root=s.recursFrom and plan.scenes[s.recursFrom]
  if root and root.craft then lead=root.craft.lead end
  local l2=lead;local contrast=0
  if safe then
   for j=1,5 do contrast=contrast+abs(left[j]-right[j]) end;contrast=contrast/5
   if root and root.craft then lead=root.craft.lead
   elseif s.action=='develop' or s.action=='open' then lead=pick(left,plan.director,s.leadBus,previous) end
   support=pick(right,plan.director,s.supportBus,previous,{[lead]=true})
   texture=pick(left,plan.director,s.textureBus,nil,{[lead]=true,[support]=true})
   if contrast>.105 and s.action=='develop' and not s.payoff and not s.finalPayoff then l2=pick(right,plan.director,lead,nil) else l2=lead end
  end
  if l2==nil then l2=lead end
  if support==lead then for _,b in ipairs(buses)do if b~=lead then support=b;break end end end
  if texture==lead or texture==support then for _,b in ipairs(buses)do if b~=lead and b~=support then texture=b;break end end end
  local confidence=safe and s.confidence or min(s.confidence,.46)
  s.craft={lead=lead,answer=l2,support=support,texture=texture,confidence=confidence,contrast=contrast,
    dialogue=safe and l2~=lead or false,source=plan.acousticEvidence,gesture=s.gesture,
    exchangeAnchor491=safe and l2~=lead and e.exchangeAnchors491 and e.exchangeAnchors491[i] or nil,
    lease=s.index..':'..s.motif,reason=safe and 'committed_register_contrast' or 'restrained_existing_scene'}
  -- Extensible production-only recipes read the same role contract. Do not
  -- change the legacy effect family selector or the exact musical hits.
  if safe then s.leadBus,s.supportBus,s.textureBus=lead,support,texture end
  previous=lead
 end
 plan.roleRehearsal493=rehearseRoles(plan,windows)
 return plan
end
local mapping={fixture='fixture',floor='floor',environment='environment',fog='environment',cloud='environment',gobo='fixture'}
local function roleWeight(c,bus,lead)
 if bus==lead then return 0 end
 if bus==c.support then return .45 end
 if bus==c.texture then return .72 end
 return 1
end
-- Six slow optical lanes. Smooth at every scene boundary; no hard gates.
-- The dialogue is a smooth crossfade of importance, not an extra strobe.
function M.sample(scene,u,story,allowReturn)
 local c=scene.craft;local gains={};story=clamp(story,0,1);u=clamp(u,0,1)
 if not c or scene.finish-scene.start<2 or c.confidence<.50 or story<=0 then return gains end
 local edge=min(.28,max(.12,1/(scene.finish-scene.start)))
 local env=smooth(u/edge)*smooth((1-u)/edge)
 local center=clamp(c.exchangeAnchor491 or .5,.40,.60)
 local exchange=c.dialogue and smooth((u-(center-.14))/.28) or 0
 local action=scene.action=='hold' and .55 or scene.action=='thin' and .82 or scene.action=='resolve' and .8 or 1
 for j,k in ipairs(domains)do
  local bus=mapping[k];local role=roleWeight(c,bus,c.lead)*(1-exchange)+roleWeight(c,bus,c.answer)*exchange
  -- Keep supporting atmosphere visible and never change its geometry.
  local phase=1-.10*(1-math.cos(u*2*math.pi+j*.4))
  if allowReturn~=false then role=role*ReturnVariation.weight(scene,u,k) end
  gains[k]=clamp(1-depths[k]*story*c.confidence*env*role*action*phase,.72,1)
 end
 return gains
end
-- Dev530: preference for an existing committed foreground/support pair, not a
-- second score or optical multiplier. Cache only motif-root membership.
local roots530=setmetatable({},{__mode='k'})
function M.prepareCreative530(plan,scene,get)
 if type(get)~='function' or get('raveCreativeEmphasis530')~='on' then return nil end
 local role=get('raveLaserRole');local c=scene.craft;local book=plan.eventScore499
 if role~='dominant' and role~='accents' then return nil end
 if not (plan.sourceClock=='original_song_seconds' and plan.grid=='existing_grid' and
   type(book)=='table' and book.source=='recording_spectral_events_499' and book.allowHit==false and book.allowFlash==false and
   type(book.sha)=='string' and #book.sha==64 and plan.identity==book.sha and plan.director==book.director and
   c and c.confidence>=.58 and c.answer==c.lead and not c.dialogue and scene.confidence>=.58 and
   scene.finish-scene.start>=4 and (scene.action=='develop' or scene.action=='open') and
   not scene.recursFrom and not scene.payoff and not scene.finalPayoff and not scene.reserveFor and
   not scene.phraseIn494 and not scene.phraseOut494 and not scene.sentence498 and
   not scene.anticipation497 and not scene.returnVariation496 and scene.sequence493 and not scene.sequence493.preparation and
   scene.sequence493.intent~='prepare' and scene.sequence493.intent~='theme_return' and scene.sequence493.intent~='texture_return') then return nil end
 local roots=roots530[plan]
 if not roots then roots={};for _,s in ipairs(plan.scenes)do if s.recursFrom then roots[s.recursFrom]=true end end;roots530[plan]=roots end
 if roots[scene.index] then return nil end
 -- The alternate MUST already be a selected supporting role; do not invent
 -- a new available effect or re-rank the Director's entire scene.
 local other=role=='dominant' and c.support=='beam' and c.lead~='beam' and c.lead
     or role=='accents' and c.lead=='beam' and c.support~='beam' and c.support
 if other~='fixture' and other~='floor' and other~='environment' then return nil end
 return {preference=role,lead=c.support,support=c.lead,originalLead=c.lead,other=other,lease=c.lease}
end
local creativeKeys530={'raveCreativeEmphasis530','raveLaserRole','raveEnabled','raveLasers','raveShowType','raveLaserPattern','raveMusicalStorytelling','raveFloorLights','raveEnvironmentLight','raveFog','raveReactiveFog','raveCloudLight','cloudBank2Light','clouds','cloudBank1Enabled','cloudBank2Enabled','raveGoboAnimation','raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'}
function M.revokeCreative530(frame,get)
 local c=frame and frame.creativeApplied530
 if not c then return frame end
 for _,k in ipairs(creativeKeys530)do
  if get(k)~=c.settings[k] then
   local out={};for key,v in pairs(frame)do out[key]=v end
   -- Frozen snapshots may not acquire new authority; revert to the exact
   -- pre-trial gains (M.gain still checks current ownership).
   out.creativeApplied530=nil;out.creativeRole530=nil
   local craft={};for key,v in pairs(frame.craft489)do craft[key]=v end
   craft.gains=c.baseline;craft.lead=c.originalLead;craft.answer=c.originalLead;out.craft489=craft
   return out
  end
 end
 return frame
end
local owner={manual=true,user=true,authored=true,safety=true}
local function denied(s,k)
 if s.raveEnabled==false or s.livingAuthoredPriority or s.livingAuthoredProfile or s.authoredOwnsIntensity or s.authoredOwnsPalette or s.authoredOwnsMovement or owner[s.executionOwnerIntensity] or owner[s.executionOwnerMovement] or owner[s.executionOwnerPalette] then return true end
 local title=k:sub(1,1):upper()..k:sub(2)
 return s['authoredOwns'..title]==true or s['manual'..title..'Lock']==true or owner[s['executionOwner'..title]] or (k=='gobo' and s.authoredOwnsProjection==true)
end
local function choice(get,key)if type(get)=='function' then return get(key) end end
local settings={floor='raveFloorLights',environment='raveEnvironmentLight',fog='raveFog',cloud='raveCloudLight',gobo='raveGoboAnimation'}
function M.admitted(s,k,get)
 local v=settings[k] and choice(get,settings[k]) or nil
 return not (denied(s,k) or v=='off' or v=='0' or (k=='environment' and v and v~='authored' and v~='director') or (k=='cloud' and v and v~='authored' and v~='director') or (k=='gobo' and v and v~='director'))
end
function M.replyAdmitted(s,bus,get)
 if bus=='beam' then return true end -- shared production veto already owns beam permission
 return (bus=='fixture' or bus=='floor' or bus=='environment') and M.admitted(s,bus,get) and number(s[bus],1)>.001
end
local dialogueKeys537={'raveSupportDialogue537','raveEnabled','raveShowType','raveLaserPattern','raveLasers','raveLaserRole','raveMusicalStorytelling','raveFloorLights','raveEnvironmentLight','raveGoboAnimation','raveFlashSafety','raveCreativeEmphasis530','raveColorStory534','raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'}
local function dialogueBus537(s,k,get)
 if not M.admitted(s,k,get) or number(s[k],0)<=.001 then return false end
 if k=='fixture' then return get('raveGoboAnimation')=='director' and M.admitted(s,'gobo',get) end
 if k=='floor' then return get('raveFloorLights')~='off' and get('raveFloorLights')~='0' and get('raveFloorLights')~=nil end
 if k=='environment' then return get('raveEnvironmentLight')=='authored' end
 return false
end
-- Diagnostic family mutes deliberately isolate the beam lead. Do not
-- alter supporting emphasis during that isolation. A relay must have all
-- three lanes admitted before any of them can be touched.
local function dialogueProof539(s,f,d,get)
 local c=f.scene.craft
 if d.lead~=c.lead or c.answer~=c.lead then return false end
 -- Non-beam foregrounds are only admitted for the new sustained focus,
 -- and neither participant may be that foreground or a beam lane.
 if c.lead~='beam' and (d.pattern~='sustained_support_focus_544' or (c.lead~='fixture' and c.lead~='floor' and c.lead~='environment') or d.first==c.lead or d.second==c.lead) then return false end
 if d.pattern=='cross_scene_exchange_542' then
  if not Dialogue537.validCross542(d) or d.sceneStart~=f.scene.start or d.sceneFinish~=f.scene.finish or f.time<d.sceneStart or f.time>=d.sceneFinish or f.scene.reserveFor or f.scene.recursFrom or f.scene.payoff or f.scene.finalPayoff or f.scene.anticipation497 or f.scene.returnVariation496 or f.scene.sentence498 or c.dialogue then return false end
 elseif d.start~=f.scene.start or d.finish~=f.scene.finish then return false end
 if d.pattern=='sustained_support_focus_544' and (not Dialogue537.validFocus544(d) or f.scene.reserveFor or f.scene.recursFrom or f.scene.payoff or f.scene.finalPayoff or f.scene.anticipation497 or f.scene.returnVariation496 or f.scene.sentence498 or c.dialogue) then return false end
 for _,k in ipairs({'raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'})do if get(k)=='on' then return false end end
 if d.pattern=='support_relay_539' then return d.third~=nil and dialogueBus537(s,d.third,get) end
 return d.third==nil and (d.first==c.support and d.second==c.texture or d.first==c.texture and d.second==c.support)
end
-- Recheck the complete protected-state gate independently of the plan proof.
local function dialogueRuntime537(s,f)
 local stage=s.directorSharedStage
 return s.directorSharedConductor==true and s.decoderQualified577==true and s.decoderAuthority576=='source' and s.laserDirectorAuthority==true and not s.manualDimmerLock and not s.manualFixtureDimmerLock and not s.authoredOwnsIntensity and not s.authoredOwnsBlackout and not s.authoredOwnsLaserBrightness and not s.manualMovementLock and not s.manualFixtureMovementLock and not s.lightingManualMovementLock and not s.manualLaserPatternLock and not s.livingAuthoredPriority and not s.livingAuthoredProfile and s.raveBlackout~=true and number(s.raveBlackout,0)<.20 and not s.playerMusicSilence and not s.fakeDrop and not s.livingHardOff and not s.manualLaserOff and not f.preparation489 and not f.blocked and number(s.authoredCuePulse,0)<=.001 and number(s.laserBusGate,0)>.001 and number(s.blackout,0)<.20 and number(s.lightingPreDropBlackout,0)<.20 and number(s.lightingDropRelease,0)<=.001 and number(s.sourceImpactEnvelope486,0)<=.001 and (not s.directorEventImpact804 or s.directorEventImpact804==0) and (not s.directorEventPrepare804 or s.directorEventPrepare804==0) and stage~='pre_drop' and stage~='blackout' and stage~='fake_drop' and s.executionPrepositionState~='dark_move' and not denied(s,'beam') and abs(number(s.time,-1e8)-f.time)<=.08
end
function M.revokeDialogue537(frame,get)
 local r=frame and frame.supportApplied537;if not r then return frame end
 for _,k in ipairs(dialogueKeys537)do if get(k)~=r.settings[k] then
  local out={};for a,b in pairs(frame)do out[a]=b end;out.supportApplied537=nil;out.supportDialogue537=nil
  local c={};for a,b in pairs(frame.craft489)do c[a]=b end;local g={};for a,b in pairs(c.gains)do g[a]=b end;for a,b in pairs(r.baseline)do g[a]=b end;c.gains=g;out.craft489=c;return out
 end end
 return frame
end
function M.revokeRecall555(frame,get) return MotifTreatment555.revoke(frame,get) end
function M.attach(s,frame,get)
 frame.craft489=nil;frame.recallApplied555=nil
 if not frame.applied or s.decoderQualified577~=true or s.decoderAuthority576~='source' or not frame.scene.craft or frame.blocked then return end
 local variation=frame.scene.returnVariation496
 local allowReturn=not variation or M.replyAdmitted(s,variation.receiver,get)
 local g=frame.phrase494 and frame.phrase494.gains or M.sample(frame.scene,frame.progress,frame.story,allowReturn)
 if variation and allowReturn and not frame.phrase494 and ReturnVariation.weight(frame.scene,frame.progress,variation.receiver)<1 then
  frame.returnVariation496={receiver=variation.receiver,lead=variation.lead,root=variation.root,sourceTime=frame.time,weight=ReturnVariation.weight(frame.scene,frame.progress,variation.receiver)}
 end
 local arc=frame.scene.anticipation497
 if arc and M.replyAdmitted(s,arc.receiver,get) then
  local amount=Anticipation.amount(frame.scene,frame.time,arc.receiver,frame.story)
  if amount>0 and g[arc.receiver] then
   local previous=g[arc.receiver]
   -- Reserve a little contrast in the existing subordinate lane only.
   -- Never increase brightness, change lead, or change any other lane.
   g[arc.receiver]=max(.72,previous-amount*(previous-.72)/.28)
   if g[arc.receiver]<previous then frame.anticipation497={receiver=arc.receiver,landmark=arc.landmark,sourceTime=frame.time,amount=previous-g[arc.receiver]} end
  end
 end
 frame.sentence498=Sentence.sample(frame.scene,frame.time,frame.story,g,function(k)return M.replyAdmitted(s,k,get)end)
 for _,k in ipairs(domains)do if not M.admitted(s,k,get) then g[k]=nil end end
 frame.craft489={gains=g,sceneLease=frame.scene.craft.lease,lead=frame.scene.craft.lead,answer=frame.scene.craft.answer,sourceTime=frame.time}
 -- Dev540: hue-only color authority does not spend the relative gain budget.
 -- A requested/actual foreground swap still has priority over a beam-led dialogue.
 local d=frame.supportDialogue537
 if d and type(get)=='function' and get('raveSupportDialogue537')=='on' and (get('raveLaserRole')=='authored' or (get('raveCreativeEmphasis530')=='on' and get('raveLaserRole')=='dominant' and frame.scene.craft.lead=='beam')) and not frame.creativeRole530 and get('raveFlashSafety')=='standard' and not frame.sentence498 and not frame.anticipation497 and not frame.returnVariation496 and not frame.phrase494 and d.planId==frame.planId and d.index==frame.scene.index and d.lease==frame.scene.craft.lease and dialogueRuntime537(s,frame) and dialogueProof539(s,frame,d,get) and dialogueBus537(s,d.first,get) and dialogueBus537(s,d.second,get) then
  local x=Dialogue537.sample(d,frame.time,frame.story,g)
  if x then x.settings={};for _,k in ipairs(dialogueKeys537)do x.settings[k]=get(k) end;frame.supportApplied537=x end
 end
 local candidate=frame.creativeRole530
 if candidate and not frame.phrase494 and M.creativeAdmitted530(s,frame,candidate,get) then
  local alt={};for k,v in pairs(frame.scene)do alt[k]=v end
  local role={};for k,v in pairs(frame.scene.craft)do role[k]=v end
  role.lead=candidate.lead;role.answer=candidate.lead;role.support=candidate.support;alt.craft=role
  local gains=M.sample(alt,frame.progress,frame.story,false)
  -- Only the selected other bus and its already-owned receiver lanes change.
  local changed={};local baseline={};for k,v in pairs(g)do baseline[k]=v end
  for _,k in ipairs(domains)do
   if mapping[k]==candidate.other and g[k] and gains[k] and M.creativeDomain530(s,k,get) then
    changed[k]=true;g[k]=gains[k]
   end
  end
  if next(changed) then
   local settings={};for _,k in ipairs(creativeKeys530)do settings[k]=get(k) end
   frame.creativeApplied530={baseline=baseline,changed=changed,settings=settings,originalLead=candidate.originalLead,lead=candidate.lead,other=candidate.other,lease=candidate.lease}
   frame.craft489.lead=candidate.lead;frame.craft489.answer=candidate.lead
  end
 end
 if frame.recallTreatment555 and dialogueRuntime537(s,frame) then
  frame.recallApplied555=MotifTreatment555.attach(s,frame,get,function(bus,lane) return dialogueBus537(s,bus,get) and M.admitted(s,lane,get) end)
 end
end
-- Call from existing environment/fixture emitters, not a parallel rendering path.
-- Recheck current ownership for frozen snapshots and reject stale timestamps.
-- Amplify attenuation only, preserving neutral gain and the established floor.
-- At <=100%, or on an already out-of-range legacy value, preserve exact output.
function M.contrast523(g,floorValue,scale)
 if number(scale,1)<=1 or not number(g,nil) or g<=floorValue or g>=1 then return g end
 return floorValue+(1-floorValue)*((g-floorValue)/(1-floorValue))^clamp(scale,1,5)
end
local atmosphereKeys526={'raveAtmosphereNarrative526','raveEnabled','raveLasers','raveShowType','raveLaserPattern','raveMusicalStorytelling','raveFog','raveReactiveFog','clouds','cloudBank1Enabled','cloudBank2Enabled','raveCloudLight','cloudBank2Light','raveEnvironmentLight'}
local atmosphereDomains526={fog=true,cloud=true,environment=true}
local function safeAtmosphere526(s,frame)
 if not frame or s.decoderQualified577~=true or s.decoderAuthority576~='source' or s.directorSharedConductor~=true or frame.sourceClock~='original_song_seconds' or frame.grid~='existing_grid' or abs(number(s.time,-1e8)-frame.time)>.08 then return false end
 if s.raveEnabled==false or s.manualLaserOff or s.livingHardOff or s.fakeDrop or s.raveBlackout==true or number(s.raveBlackout,0)>=.20 or s.playerMusicSilence or s.livingAuthoredPriority or s.livingAuthoredProfile or s.authoredOwnsBlackout or s.authoredOwnsMovement or s.authoredOwnsLaserBrightness or s.authoredOwnsIntensity or s.authoredOwnsPalette or s.manualLaserPatternLock or s.manualMovementLock or s.manualFixtureMovementLock or s.lightingManualMovementLock or s.manualDimmerLock or s.manualFixtureDimmerLock or owner[s.executionOwnerIntensity] or owner[s.executionOwnerMovement] or owner[s.executionOwnerPalette] then return false end
 if number(s.authoredCuePulse,0)>.001 or number(s.laserBusGate,0)<=.001 or number(s.blackout,0)>=.20 or number(s.lightingPreDropBlackout,0)>=.20 or number(s.lightingDropRelease,0)>.001 or number(s.sourceImpactEnvelope486,0)>.001 or (s.directorEventImpact804 and s.directorEventImpact804~=0) or (s.directorEventPrepare804 and s.directorEventPrepare804~=0) then return false end
 local stage=s.directorSharedStage
 return not (s.executionPrepositionState=='dark_move' or stage=='pre_drop' or stage=='blackout' or stage=='fake_drop' or frame.preparation489 or not frame.scene or frame.scene.payoff or frame.scene.finalPayoff)
end
function M.creativeDomain530(s,k,get)
 if not M.admitted(s,k,get) then return false end
 if k=='fog' then return get('raveReactiveFog')=='director' end
 if k=='cloud' then
  local function auto(v)return v=='authored' or v=='director' end
  return get('clouds')=='on' and (get('cloudBank1Enabled')=='on' or get('cloudBank2Enabled')=='on') and auto(get('raveCloudLight')) and (get('cloudBank2Enabled')=='off' or auto(get('cloudBank2Light')))
 end
 return true
end
function M.creativeAdmitted530(s,frame,c,get)
 if not (c and type(get)=='function' and get('raveCreativeEmphasis530')=='on' and get('raveLaserRole')==c.preference and
   get('raveEnabled')=='on' and get('raveShowType')=='director' and (get('raveLaserPattern')=='mixed' or get('raveLaserPattern')=='auto') and
   (tonumber(get('raveLasers')) or 0)>0 and frame.story>0 and safeAtmosphere526(s,frame) and s.laserDirectorAuthority==true and
   number(s.beam,0)>.001 and M.replyAdmitted(s,c.other,get)) then return false end
 -- Do not promote lasers that the player has deliberately isolated/muted.
 for _,k in ipairs({'raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'})do if get(k)=='on' then return false end end
 return true
end
function M.attachAtmosphere526(s,frame,get,story)
 if frame.applied or frame.blocked~='manual_settings' or not Authority526.atmosphereSettings526(get) or not safeAtmosphere526(s,frame) or not frame.scene.craft or story<=0 then return end
 local gain=M.sample(frame.scene,frame.progress,story,false) -- no beam reply or cross-bus authority loan
 local a={gains={},settings={},sourceTime=frame.time}
 for _,key in ipairs(atmosphereKeys526)do a.settings[key]=get(key) end
 for k in pairs(atmosphereDomains526)do
  local admitted=M.admitted(s,k,get)
  if k=='fog' then admitted=admitted and get('raveReactiveFog')=='director' end
  if k=='cloud' then
   local function auto(v)return v=='director' or v=='authored' end
   admitted=admitted and get('clouds')~='off' and get('clouds')~=false and auto(get('raveCloudLight')) and (get('cloudBank2Enabled')=='off' or auto(get('cloudBank2Light')))
  end
  if admitted then a.gains[k]=clamp(gain[k] or 1,.72,1) end
 end
 if next(a.gains) then frame.atmosphere526=a end
end
local Set1177
function M.gain(s,k)
 local f526=s.directorProduction488;local a526=f526 and f526.atmosphere526
 if a526 then
  if not atmosphereDomains526[k] or denied(s,k) or not safeAtmosphere526(s,f526) then return 1 end
  return a526.gains[k] or 1
 end
 local f=s.directorProduction488;local c=f and f.craft489
 if not c or not f.applied or denied(s,k) or abs(number(s.time,-1e8)-c.sourceTime)>.08 or s.manualLaserOff==true or s.livingHardOff==true or s.fakeDrop==true or s.playerMusicSilence==true or number(s.laserBusGate,0)<=.001 or number(s.blackout,0)>=.20 or number(s.lightingDropRelease,0)>.001 or number(s.sourceImpactEnvelope486,0)>.001 then return 1 end
 -- A two-role exchange is atomic. If ownership changes after attach but
 -- before consumption, the still-admitted partner must use its baseline.
 local scale=(not s.manualDimmerLock and not s.manualFixtureDimmerLock) and f.storyContrast523 or nil
 local pref=f.creativeApplied530
 if pref and pref.changed[k] and (not safeAtmosphere526(s,f) or denied(s,pref.other) or number(s[pref.other],1)<=.001 or number(s.beam,0)<=.001 or s.laserDirectorAuthority~=true) then
  return M.contrast523(clamp(pref.baseline[k],.72,1),.72,scale)
 end
 local support=f.supportApplied537
 if support and support.baseline[k] then
  local veto=not dialogueRuntime537(s,f)
  if support.buses then
   for _,b in ipairs(support.buses)do if denied(s,b) or number(s[b],0)<=.001 then veto=true end end
   for domain in pairs(support.baseline)do if denied(s,domain) then veto=true end end
  else
   veto=veto or denied(s,support.receiver) or denied(s,support.yielding) or denied(s,support.receiverBus) or denied(s,support.yieldingBus) or number(s[support.receiverBus],0)<=.001 or number(s[support.yieldingBus],0)<=.001
  end
  if veto then return M.contrast523(support.baseline[k],.72,scale) end
  -- At the default strength preserve the exact previously sampled pair.
  -- At higher narrative contrast, apply one shared headroom fit to all
  -- participating gains; independent nonlinear transforms are not a mix.
  if scale and scale>1 then
   local resolved=Dialogue537.effective539(support,M.contrast523,scale)
   return resolved and resolved[k] or M.contrast523(support.baseline[k],.72,scale)
  end
 end
 local reply=f.sentence498
 if reply and reply.yielding and reply.baseline and reply.baseline[k] then
  if denied(s,reply.receiver) or denied(s,reply.yielding) or number(s[reply.receiver],1)<=.001 or number(s[reply.yielding],1)<=.001 then return M.contrast523(clamp(reply.baseline[k],.72,1),.72,scale) end
 end
 local base=M.contrast523(clamp(c.gains[k] or 1,.72,1),.72,scale)
 if f.recallApplied555 and dialogueRuntime537(s,f) then
  return MotifTreatment555.gain(s,f,k,base,function(bus,lane) return not denied(s,bus) and not denied(s,lane) end)
 end
 -- Existing ownership, cue and manual vetoes above remain authoritative.
 if f.intent608 and (k==f.replyBus608 or k==f.bedBus608) and
    dialogueRuntime537(s,f) and not s.userEventOverride and not s.authoredOwnsBrightness then
  local scale=k==f.replyBus608 and f.replyGain608 or f.bedGain608
  if f.exitSha1177 and scale<.999 and base>.72 and
     (not f.sent1177 or (k==f.bedBus608 and f.sent1177~=k)) then
   -- Only one mark per consumed family. The bed takes precedence
   -- independently of the native drawing order.
   Set1177=Set1177 or V.require('DirectorSetPlanner')
   Set1177.remember1177(s,f,k)
   f.sent1177=k
  end
  f.used608=k
  return min(base,max(.72,base*scale))
 end
 return base
end
function M.review(plan)
 local out={scenes=0,dialogues=0,roles={},recurrencePreserved=0,errors={},maxDelta=0,roleRehearsal493=plan.roleRehearsal493}
 for _,s in ipairs(plan.scenes)do
  local c=s.craft;if not c then out.errors[#out.errors+1]='missing lease' else
   out.scenes=out.scenes+1;out.roles[c.lead]=(out.roles[c.lead] or 0)+1
   if c.dialogue then out.dialogues=out.dialogues+1 end
   if s.recursFrom and plan.scenes[s.recursFrom].craft then if c.lead==plan.scenes[s.recursFrom].craft.lead then out.recurrencePreserved=out.recurrencePreserved+1 else out.errors[#out.errors+1]='recurrence lead changed' end end
   if c.lead==c.support or c.lead==c.texture or c.support==c.texture then out.errors[#out.errors+1]='duplicate role' end
   local prev={};for i=0,64 do local g=M.sample(s,i/64,1);for _,k in ipairs(domains)do local x=g[k]or 1
    if x<.72 or x>1 or (i==0 or i==64) and abs(x-1)>1e-8 then out.errors[#out.errors+1]='optical range/edge '..s.index..' '..k end
    if prev[k] then out.maxDelta=max(out.maxDelta,abs(x-prev[k])) end;prev[k]=x
   end end
  end
 end
 return out
end
return M
