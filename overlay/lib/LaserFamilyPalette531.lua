-- Private trial: independently select an existing show palette slot for each
-- positively identified ordinary laser family. No new cue, oscillator,
-- fixture, motor, dimmer, shutter, alpha, width or global palette authority.
local V=...
local M={}
local performance1178
local function source1178(book,tr,t)
 if book.source=='recording_spectral_events_499' then
  if book.import612 then return false end
  if not tr or not tr.custom then return true end
  if not V or not V.require then return false end
  local C=V.require('CustomMusic')
  if not C.match612 then return false end
  local file,sha=C.match612(tr)
  return file==book.path and sha==book.sha
 end
 if book.source~='measured_import_events_612' or not V or not V.require then return false end
 performance1178=performance1178 or V.require('DirectorLaserPerformance499')
 return performance1178.palette1178(book,tr,t)
end
M.keys={core='raveCoreColor531',wide='raveWideColor531',cloudfan='raveCloudFanColor531',mapfan='raveMapFanColor531',reference='raveReferenceColor531'}
local order={'core','wide','cloudfan','mapfan','reference'}
local owner={manual=true,user=true,authored=true,safety=true}
local function finite(v)return type(v)=='number' and v==v and math.abs(v)<math.huge end
local function num(v,d)return finite(v) and v or d end
local function on(v)return v==true or v=='on' or type(v)=='table' or (finite(v) and v~=0) end
local function smooth(v)v=math.max(0,math.min(1,v));return v*v*(3-2*v) end
local veto={'manualLaserOff','livingHardOff','fakeDrop','playerMusicSilence','livingAuthoredPriority','livingAuthoredProfile','authoredOwnsBlackout','authoredOwnsColor','authoredOwnsPalette','authoredOwnsLaserColor','authoredOwnsIntensity','authoredOwnsLaserBrightness','manualLaserColorLock','manualLaserPatternLock','manualDimmerLock','manualFixtureDimmerLock','userEventOverride','directorPublishedCueOwns485','directorSparseSolo617','raveFocalMotors861','battleShowSuppressLasers','manualBridgeDark504','manualBridgeTransition504','transitionChoreography','djTransition','finaleActive'}
-- A cache signature is based on the admitted treatment, not just menu values.
-- Turning OFF or losing any permission at a held source time rebuilds the
-- original RGB rather than preserving a stale recolored beam array.
local function admission(get,f,t,pattern,rapid)
 if type(get)~='function' or get('raveFamilyColor531')~='on' then return '',nil,'off' end
 if pattern~='auto' or get('raveLaserPattern')~='mixed' or get('raveShowType')~='director' or get('raveEnabled')~='on' or (tonumber(get('raveLasers'))or 0)<=0 then return '',nil,'manual' end
 -- Global palette and accessibility settings are a higher-priority owner.
 if get('ravePaletteMode')~='authored' or get('raveColorVision')~='standard' or get('raveFlashSafety')~='standard' then return '',nil,'global_palette_or_safety' end
 if type(f)~='table' or not finite(t) or f.raveEnabled==false or f.decoderQualified577~=true or f.decoderAuthority576~='source' or f.directorSharedConductor~=true or f.laserDirectorAuthority~=true or f.directorSharedStage~='groove' or rapid~=1 then return '',nil,'unqualified_or_rapid' end
 for _,k in ipairs(veto)do if on(f[k]) then return '',nil,k end end
 if owner[f.executionOwnerPalette] or owner[f.executionOwnerIntensity] or f.raveBlackout==true or num(f.raveBlackout,0)>=.02 or num(f.blackout,0)>=.02 or num(f.lightingPreDropBlackout,0)>=.02 or num(f.laserBusGate,0)<=.001 or num(f.whiteAccent,0)>.05 or num(f.authoredCuePulse,0)>.001 or num(f.lightingDropRelease,0)>.001 or num(f.sourceImpactEnvelope486,0)>.001 or on(f.directorEventImpact804) or on(f.directorEventPrepare804) or num(f.executionSafetyPriority,0)>=100 then return '',nil,'protected_optics' end
 local prep=f.executionPrepositionState;local intent=f.lightingIntent
 if prep=='fade_out' or prep=='dark_move' or prep=='reveal' or prep=='authored' or prep=='safety' or intent=='fake_drop' or intent=='pre_drop' or intent=='blackout' or intent=='finale_blackout' or intent=='transition' then return '',nil,'protected_transition' end
 local p=f.directorProduction488;local scene=p and p.scene;local book=p and p.eventScore499
 if not (p and p.applied and not p.blocked and scene and not p.preparation489 and not scene.payoff and not scene.finalPayoff and p.sourceClock=='original_song_seconds' and p.grid=='existing_grid' and finite(p.time) and math.abs(t-p.time)<.08 and math.abs(num(f.time,-1e9)-p.time)<.08 and book and source1178(book,f.track,t) and book.allowHit==false and book.allowFlash==false and type(book.sha)=='string' and #book.sha==64 and type(book.director)=='string' and p.planId==book.sha..':'..book.director) then return '',nil,'no_source_score' end
 -- Respect existing short note/relay attacks independently of the requested
 -- motion amount. Binary seek the already authenticated event intervals.
 for _,part in ipairs(book.parts or {})do
  local lo,hi=1,#part
  while lo<=hi do local mid=math.floor((lo+hi)/2);local q=part[mid]
   if num(q.finish,-1)<t then lo=mid+1 elseif num(q.start,1e9)>t then hi=mid-1 else
    if math.abs(t-num(q.peak,-1e9))<=.30 then return '',nil,'protected_note' end
    break
   end
  end
 end
 if not (finite(scene.start) and finite(scene.finish) and t>=scene.start and t<scene.finish and finite(f.paletteA) and finite(f.paletteB)) then return '',nil,'invalid_palette' end
 local weight=smooth(math.min(t-scene.start,scene.finish-t)/1.0)
 if weight<=0 and get('raveColorStory534')~='on' then return '',nil,'scene_edge' end
 return weight,nil,'admitted'
end
local storyChoice534
function M.prepare(get,f,t,pattern,rapid)
 local weight,_,reason=admission(get,f,t,pattern,rapid)
 if type(weight)~='number' then return '',nil,reason end
 local colors={};local weights={};local sig={};local count=0
 for _,family in ipairs(order)do local v=get(M.keys[family]);local w=weight;if v=='director' then local choice,autoWeight=storyChoice534(get,f,family,t);v=choice or v;w=autoWeight or w end;local h=v=='primary' and f.paletteA or v=='secondary' and f.paletteB or nil
  if h and w>0 then colors[family]=h%1;weights[family]=w;count=count+1;sig[#sig+1]=family..':'..string.format('%.12g:%.12g',h%1,w) end
 end
 if count==0 then return '',nil,'director' end
 return table.concat(sig,',')..':'..string.format('%.12g',weight),{colors=colors,weights=weights,weight=weight},'admitted'
end
-- Hue alone: preserve the input minimum and maximum RGB channels exactly
-- (same white component/chroma/peak channel). No color change for neutral or
-- white hits. Hue changes can change perceived luminance; this is opt-in.
function M.tint(r,g,b,h,w)
 if not (finite(r) and finite(g) and finite(b) and finite(h) and finite(w)) or w<=0 then return r,g,b end
 local high,low=math.max(r,g,b),math.min(r,g,b);local d=high-low
 if low<0 or high>1 or d<.12 then return r,g,b end
 local old=high==r and ((g-b)/d)%6 or high==g and (b-r)/d+2 or (r-g)/d+4
 old=old/6;h=(old+((h-old+.5)%1-.5)*math.min(1,w))%1
 local x=h*6;local i=math.floor(x);local z=x-i
 local up=low+d*z;local down=high-d*z
 if i==0 then return high,up,low elseif i==1 then return down,high,low elseif i==2 then return low,high,up elseif i==3 then return low,down,high elseif i==4 then return up,low,high else return high,low,down end
end
-- Dev532: same source admission and palette slots, with independent local
-- property locks. Never changes shared palette, creates fixtures or alters
-- beam contacts. The continuous fog base, venue gobos and existing steady
-- professional emitters each consume only their own admitted color.
M.effectKeys532={fog='raveFogColor532',gobo='raveVenueGoboColor532',pro='raveProColor532',floor='raveFloorLedColor532',cloud1='raveCloud1Color533',cloud2='raveCloud2Color533'}
local scopes={fog={'Atmosphere','Fog','FogColor'},gobo={'Projection','Gobo','ProjectionMotion','GoboColor','Environment'},pro={'Fixture','Professional','Pro','ProColor'},floor={'Fixture','Professional','Pro','Floor','FloorColor'},cloud1={'Atmosphere','Cloud','CloudColor','CloudPalette','CloudBank1','CloudBank1Color','CloudBank1Palette'},cloud2={'Atmosphere','Cloud','CloudColor','CloudPalette','CloudBank2','CloudBank2Color','CloudBank2Palette'}}
local steadyPro={searchlights=true,followspots=true,architectural_uplight=true,silhouette_lighting=true,prism_heads=true}
-- The automatic pair is atomic at settings/ownership admission. Both members
-- must be enabled, have unclaimed selectors and positive existing buses. The
-- actual renderers still determine whether a fixture exists or is illuminated.
local storyBuses534={core='beam',pro='fixture',floor='floor',fog='environment'}
local function localOwner534(f,scope)
 for _,k in ipairs(scopes[scope] or {})do
  if on(f['authoredOwns'..k]) or on(f['manual'..k..'Lock']) or owner[f['executionOwner'..k]] then return true end
 end
 return false
end
local function available534(get,f,scope)
 local bus=storyBuses534[scope];local key=M.keys[scope] or M.effectKeys532[scope]
 if not bus or not key or get(key)~='director' or num(f[bus],0)<=.001 or localOwner534(f,scope) then return false end
 if scope=='core' then return get('raveMuteCore527')=='off' end
 if scope=='fog' then return (tonumber(get('raveFog'))or 0)>0 and num(f.fog,0)>.001 and get('raveEnvironmentLight')=='authored' end
 if get('raveProMaster')~='on' or (tonumber(get('raveProBrightness'))or 0)<=0 then return false end
 if scope=='floor' then return get('ravePro_floor_led_grids')=='on' and (get('raveFloorLights')=='subtle' or get('raveFloorLights')=='full' or get('raveFloorLights')=='max') end
 return get('ravePro_searchlights')=='on' or get('ravePro_followspots')=='on' or get('ravePro_architectural_uplight')=='on' or get('ravePro_silhouette_lighting')=='on' or get('ravePro_prism_heads')=='on'
end
-- A texture echo never becomes the foreground: at most one existing
-- atmosphere/projection family borrows a restrained secondary hue. Every
-- manual bank/palette/light choice remains authoritative.
local function textureScope535(get,f,r)
 if r.textureBus=='environment' and num(f.environment,0)>.001 and get('clouds')=='on' and get('raveTranceClouds')=='off' then
  for _,scope in ipairs({'cloud1','cloud2'})do
   local first=scope=='cloud1';local prefix=first and 'cloudBank1' or 'cloudBank2'
   if get(M.effectKeys532[scope])=='director' and get(prefix..'Enabled')=='on' and (tonumber(get(prefix..'Amount'))or 0)>0
    and (tonumber(get(prefix..'Brightness'))or 0)>0 and get(first and 'raveCloudPalette' or 'cloudBank2Palette')=='authored'
    and get(first and 'raveCloudLight' or 'cloudBank2Light')=='authored' and not localOwner534(f,scope) then return scope end
  end
 elseif r.textureBus=='fixture' and num(f.fixture,0)>.001 and get(M.effectKeys532.gobo)=='director'
  and get('raveGoboAnimation')=='director' and get('raveEnvironmentLight')=='authored' and not localOwner534(f,'gobo') then return 'gobo' end
end
storyChoice534=function(get,f,scope,t)
 if get('raveColorStory534')~='on' or get('raveFamilyColor531')~='on' then return nil end
 local p=f.directorProduction488;local s=p and p.scene;local c=s and s.craft;local r=p and p.colorStory534
 if not (r and c and p.craft489 and num(p.story,0)>0 and r.source=='committed_palette_slots_534' and r.planId==p.planId and r.index==s.index and r.motif==s.motif and r.lease==c.lease and r.start==s.start and r.finish==s.finish and r.leadBus==c.lead and r.supportBus==c.support and p.craft489.sceneLease==c.lease and not c.dialogue and c.answer==c.lead) then return nil end
 -- Dev541: palette authority follows a *committed and still valid* swap,
 -- never a preference alone. Rebind only the already approved original pair;
 -- do not revive motif memory, dialogue or an old multi-scene hold.
 local role=get('raveLaserRole');local swapped=false
 if p.creativeApplied530 or p.creativeRole530 then
  local a,q=p.creativeApplied530,p.creativeRole530;local k=p.craft489
  if type(a)~='table' or type(q)~='table' or type(a.settings)~='table' or type(a.changed)~='table' or type(a.baseline)~='table' or type(k.gains)~='table'
   or get('raveCreativeEmphasis530')~='on' or role~=q.preference or not ((role=='dominant' and c.support=='beam' and c.lead~='beam') or (role=='accents' and c.lead=='beam' and c.support~='beam'))
   or not finite(k.sourceTime) or math.abs(k.sourceTime-p.time)>.000001 or (s.action~='develop' and s.action~='open') or q.lead~=c.support or q.support~=c.lead or q.originalLead~=c.lead or q.lease~=c.lease
   or a.lead~=q.lead or a.originalLead~=c.lead or a.other~=q.other or a.lease~=c.lease or k.lead~=q.lead or k.answer~=q.lead
   or a.other~=(role=='dominant' and c.lead or c.support) or p.supportApplied537 or p.sentence498
   or s.recursFrom or s.reserveFor or s.returnVariation496 or s.anticipation497 or s.phraseIn494 or s.phraseOut494 or s.sentence498
   or f.authoredOwnsMovement or f.manualMovementLock or f.manualFixtureMovementLock or f.lightingManualMovementLock or owner[f.executionOwnerMovement] then return nil end
  -- Frozen snapshots must still agree with every captured authority key,
  -- including settings that are nil (not stored in Lua tables).
  for _,key in ipairs({'raveCreativeEmphasis530','raveLaserRole','raveEnabled','raveLasers','raveShowType','raveLaserPattern','raveMusicalStorytelling','raveFloorLights','raveEnvironmentLight','raveFog','raveReactiveFog','raveCloudLight','cloudBank2Light','clouds','cloudBank1Enabled','cloudBank2Enabled','raveGoboAnimation','raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'})do if get(key)~=a.settings[key] then return nil end end
  for _,key in ipairs({'raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'})do if get(key)=='on' then return nil end end
  local domainBus={fixture='fixture',floor='floor',environment='environment',fog='environment',cloud='environment',gobo='fixture'}
  local changed=false
  for domain,flag in pairs(a.changed)do
   local before,after=a.baseline[domain],k.gains[domain]
   if flag~=true or domainBus[domain]~=a.other or not finite(before) or not finite(after) or before<.72 or before>1 or after<.72 or after>1 then return nil end
   local title=domain:sub(1,1):upper()..domain:sub(2)
   if on(f['authoredOwns'..title]) or on(f['manual'..title..'Lock']) or owner[f['executionOwner'..title]] or (domain=='gobo' and f.authoredOwnsProjection) then return nil end
   if math.abs(before-after)>1e-9 then changed=true end
  end
  if not changed then return nil end
  swapped=true
 else
  if p.craft489.lead~=c.lead or p.craft489.answer~=c.lead then return nil end
  if role~='authored' and not (get('raveCreativeEmphasis530')=='on' and ((role=='dominant' and c.lead=='beam') or (role=='accents' and c.lead~='beam'))) then return nil end
 end
 -- A borrowed phrase, answer, or anticipation has the original composition
 -- authority. Do not introduce a competing color foreground.
 if (p.phrase494 and p.phrase494.kind~='sustain') or p.anticipation497 or p.returnVariation496 then return nil end
 if p.phrase494 and (p.phrase494.leadFrom~=c.lead or p.phrase494.leadTo~=c.lead) then return nil end
 if storyBuses534[r.primary]~=c.lead or storyBuses534[r.secondary]~=c.support or r.primary==r.secondary then return nil end
 if r.textureBus~=nil and r.textureBus~=c.texture then return nil end
 local primary,secondary=r.primary,r.secondary
 if swapped then primary,secondary=secondary,primary end
 local texture=scope~=primary and scope~=secondary
 if texture and (swapped or scope~=textureScope535(get,f,r)) then return nil end
 local accent=f.directorAccent560
 if type(accent)=='table' and (num(accent.roomEnvelope,0)>.001 or num(accent.laserEnvelope,0)>.001) then return nil end
 -- If the Director's existing slots are almost indistinguishable, no artificial
 -- contrast is introduced. Do not fabricate a third palette color.
 if math.abs((f.paletteA-f.paletteB+.5)%1-.5)<.08 then return nil end
 if not available534(get,f,r.primary) or not available534(get,f,r.secondary) then return nil end
 -- A valid compiled hold may eliminate internal scene-edge fades, but
 -- never extends past the enclosing committed interval. Missing/malformed
 -- metadata falls back to the original one-second per-scene envelope.
 local start,finish=s.start,s.finish
 if not swapped and finite(r.holdStart) and finite(r.holdFinish) and r.holdStart<=start and r.holdFinish>=finish and r.holdFinish-r.holdStart<=48
  and finite(r.holdFirst) and finite(r.holdLast) and r.holdFirst>=1 and r.holdFirst<=s.index and r.holdLast>=s.index and r.holdLast-r.holdFirst<=3 then
  start,finish=r.holdStart,r.holdFinish
 end
 local w=smooth(math.min(t-start,finish-t))
 if w<=0 then return nil end
 if texture then
  -- Confirm the new metadata against the actual scene proof. The texture
  -- returns to the original hue before either scene edge, even within a
  -- held lease. No additional flashes, brightness or motion are introduced.
  local q=s.sequence493;local contour=q and q.contour
  local turn,center=r.echoTurn536,r.echoCenter536
  if finite(turn) and turn>0 and turn<=.72 and finite(center) and center>=.4 and center<=.6
   and finite(r.echoVisit536) and r.echoVisit536>=2 and r.echoVisit536==math.floor(r.echoVisit536)
   and finite(s.recursFrom) and s.recursFrom>=1 and s.recursFrom==math.floor(s.recursFrom) and s.recursFrom<s.index-1
   and q and q.intent=='theme_return' and q.relation=='ordered_texture' and type(contour)=='table'
   and contour.source=='corroborated_ordered_acoustic_texture_not_melody' and finite(contour.agreement) and contour.agreement>=.72 and contour.agreement<=1
   and finite(s.recurrenceSimilarity) and s.recurrenceSimilarity>=.88 and s.recurrenceSimilarity<=1
   and not s.reserveFor and not s.returnVariation496 and not s.anticipation497 and s.finish-s.start>=5 then
   local u=(t-s.start)/(s.finish-s.start)
   local e=smooth((u-.18)/(center-.18))*smooth((.82-u)/(.82-center))
   local hue=(f.paletteB+((f.paletteA-f.paletteB+.5)%1-.5)*turn*e)%1
   return 'secondary',w*.35,hue
  end
  return 'secondary',w*.35
 end
 return scope==primary and 'primary' or 'secondary',w
end
function M.prepareEffect532(get,f,t,pattern,rapid,scope)
 if type(get)~='function' or not scopes[scope] or get('raveFamilyColor531')~='on' then return nil,'off' end
 local choice=get(M.effectKeys532[scope]);if choice~='primary' and choice~='secondary' and (choice~='director' or get('raveColorStory534')~='on') then return nil,'director' end
 local weight,_,why=admission(get,f,t,pattern,rapid)
 if type(weight)~='number' then return nil,why end
 local hueOverride
 if choice=='director' then local autoWeight;choice,autoWeight,hueOverride=storyChoice534(get,f,scope,t);if not choice then return nil,'director' end;weight=autoWeight or weight end
 -- Local owners have higher priority than the family-color experiment.
 for _,k in ipairs(scopes[scope])do
  if on(f['authoredOwns'..k]) or on(f['manual'..k..'Lock']) or owner[f['executionOwner'..k]] then return nil,'local_owner' end
 end
 if scope=='cloud1' or scope=='cloud2' then
  local first=scope=='cloud1'
  if get(first and 'cloudBank1Enabled' or 'cloudBank2Enabled')~='on' or get(first and 'raveCloudPalette' or 'cloudBank2Palette')~='authored' or get(first and 'raveCloudLight' or 'cloudBank2Light')~='authored' or get('raveTranceClouds')~='off' then return nil,'cloud_manual_or_off' end
 end
 if scope=='fog' and (tonumber(get('raveFog'))or 0)<=0 then return nil,'fog_off' end
 if scope=='gobo' and get('raveEnvironmentLight')~='authored' then return nil,'world_manual' end
 if (scope=='pro' or scope=='floor') and get('raveProMaster')~='on' then return nil,'pro_off' end
 if scope=='floor' and get('raveFloorLights')=='off' then return nil,'floor_off' end
 local accent=f.directorAccent560
 if type(accent)=='table' and (num(accent.roomEnvelope,0)>.001 or num(accent.laserEnvelope,0)>.001) then return nil,'protected_accent' end
 if weight<=0 then return nil,'scene_edge' end
 return {hue=(hueOverride or (choice=='primary' and f.paletteA or f.paletteB))%1,weight=weight},'admitted'
end
function M.effectTint532(plan,r,g,b)
 if not plan then return r,g,b end
 return M.tint(r,g,b,plan.hue,plan.weight)
end
function M.proTint532(plans,family,r,g,b,white)
 if white or type(plans)~='table' then return r,g,b end
 local plan=family=='floor_led_grids' and plans.floor or steadyPro[family] and plans.pro or nil
 return M.effectTint532(plan,r,g,b)
end
-- Palette rotation, not a single-color replacement. Anchor each existing
-- three-stop cloud palette at its first stop; translate every pigment by the
-- same shortest hue arc. Previous and current palettes retain their own
-- anchors so the existing per-cloud stagger still blends both looks.
local anchors533={
 [4]={.980,.350,.070},[5]={.290,.050,.770},[6]={.980,.070,.480},[7]={.990,.070,.280},
 [8]={.020,.800,.960},[9]={.010,.180,.630},[10]={.090,.560,.980},[11]={.040,.880,.530},
 [12]={.050,.340,.120},[13]={.250,.970,.080},[14]={.920,.050,.020},[15]={.820,.370,.350},
 [16]={.980,.270,.670},[17]={.050,.070,.450},[18]={.990,.420,.130},[19]={.380,.220,.830},
}
function M.hue533(r,g,b)
 local hi,lo=math.max(r,g,b),math.min(r,g,b);local d=hi-lo
 if d<.000001 then return nil end
 return ((hi==r and ((g-b)/d)%6 or hi==g and (b-r)/d+2 or (r-g)/d+4)/6)%1
end
function M.cloudShift533(plan,id)
 local a=anchors533[id]
 if not a or not plan or not finite(plan.hue) or not finite(plan.weight) or plan.weight<=0 then return 0 end
 return ((plan.hue-M.hue533(a[1],a[2],a[3])+.5)%1-.5)*math.min(1,plan.weight)
end
function M.cloudRotate533(r,g,b,shift)
 if not finite(shift) or math.abs(shift)<.000001 then return r,g,b end
 local h=M.hue533(r,g,b)
 if not h then return r,g,b end
 return M.tint(r,g,b,(h+shift)%1,1)
end
-- The renderer clears color531Original on every pooled row before reuse.
-- Ground memory copies RGB scalars, never a reference to this scratch.
-- Keep one private buffer per *live* row. Other callers retain snapshots.
local original1178=setmetatable({},{__mode='k'})
function M.apply(rows,n,plan,epoch,solo,pooled)
 if not plan or solo or not finite(epoch) then return 0 end
 local count=0
 for i=1,n do local r=rows[i];local h=r and plan.colors[r.family527]
  if h and r.color531Epoch==epoch and not r.color531Original and r.rapidEpoch446~=epoch and num(r[10],0)>.001 then
   local a,b,c=M.tint(r[7],r[8],r[9],h,plan.weights and plan.weights[r.family527] or plan.weight)
   if a~=r[7] or b~=r[8] or c~=r[9] then
    local prior=pooled and original1178[r]
    if prior then prior[1],prior[2],prior[3]=r[7],r[8],r[9]
    else
     prior={r[7],r[8],r[9]}
     if pooled then original1178[r]=prior end
    end
    r.color531Original=prior;r[7],r[8],r[9]=a,b,c;count=count+1
   end
  end
 end
 return count
end
return M
