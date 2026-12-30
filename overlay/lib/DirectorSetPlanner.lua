-- Poke Rave 2.0.50 -- set-level visual narrative and per-song identity planner.
-- Extends the 64-bar Grand Director with a session-scale memory so consecutive
-- songs do not spend the same palettes, structures, focal grammars or finales.
local V=...
local P={VERSION="2.0.50",SET_SONG_WINDOW=12,SET_ARC_SONGS=8}
local max,min=math.max,math.min
local function clamp(v,a,b)v=tonumber(v)or 0;if v<a then return a elseif v>b then return b end;return v end
local function hash(s)local h=2166136261;s=tostring(s or"");for i=1,#s do h=(h*16777619+s:byte(i)*97)%2147483647 end;return h end
local function hue(v)v=(tonumber(v)or 0)%1;if v<0 then v=v+1 end;return v end
local S={lastSerial=nil,songIndex=0,history={},songMemory={},lastSongId=nil,currentBasis={},currentPlans={}}
P._state=S
local STRUCTURE_FAMILIES={"cathedral","kinetic","orbital","bridge","tower","crown","portal","arena"}
local FINALES={"blackout_reveal","progressive_stack","orbit_bloom","cathedral_release","split_world","white_resolve","mechanical_unfold","depth_collapse"}
local PALETTE_ARCS={"cool_to_warm","monochrome_expand","complement_rotate","analogous_drift","triadic_resolve","dark_neon","pastel_to_saturated","industrial_to_prism"}
local TOPOLOGY_FAMILIES={"depth","corridor","radial","opposed","arc","split","orbit","architectural"}
local function recentCount(key,value,history)
  local rows=history or S.history
  local n=0;for i=max(1,#rows-P.SET_SONG_WINDOW+1),#rows do local r=rows[i];if r and r[key]==value then n=n+1 end end;return n
end
local function pick(options,key,seed,history)
  local best,bscore=options[1],1e9
  for i,v in ipairs(options)do local q=recentCount(key,v,history)*100+((seed+i*41)%37);if q<bscore then best,bscore=v,q end end
  return best
end
local function songMem(id)
  local m=S.songMemory[id];if not m then m={plays=0,variants={},lastPalette=nil,lastStructure=nil,lastFinale=nil};S.songMemory[id]=m end;return m
end
function P.apply(s,ctx)
  if type(s)~="table"then return s end;ctx=ctx or{}
  local serial=tonumber(ctx.serial)or 0;local id=tostring(ctx.songId or s.songIdentity or"song")
  if S.lastSerial~=serial or S.lastSongId~=id then
    -- Freeze the previous set's repertoire before this song enters history.
    -- Otherwise the current song immediately counts against its own selected
    -- look, causing a palette/structure switch on the second render frame.
    S.currentBasis={};for i,r in ipairs(S.history)do S.currentBasis[i]=r end
    S.currentPlans={}
    S.lastSerial=serial;S.lastSongId=id;S.songIndex=S.songIndex+1
    local m=songMem(id);m.plays=m.plays+1
  end
  local director=tostring(ctx.director or s.directorPersonality or"headliner")
  local plan=S.currentPlans[director]
  if not plan then
    -- Rehearse each Director personality only once per actual song. A→B→A
    -- personality switching resumes A's same visual identity, without
    -- touching transport, physical world fixtures or music history.
    local seed=hash(id..":"..tostring(S.songIndex)..":"..director)
    local family=pick(STRUCTURE_FAMILIES,"structureFamily",seed,S.currentBasis)
    local finale=pick(FINALES,"finaleStyle",seed+101,S.currentBasis)
    local palette=pick(PALETTE_ARCS,"paletteArc",seed+211,S.currentBasis)
    local topo=pick(TOPOLOGY_FAMILIES,"topologyFamily",seed+307,S.currentBasis)
    local mem=songMem(id)
    local identitySeed=hash(id..":"..tostring(mem.plays))
    local signature={
      structureFamily=family,finaleStyle=finale,paletteArc=palette,topologyFamily=topo,
      entrance=(identitySeed%3==0 and"dark_reveal"or identitySeed%3==1 and"mechanical_assemble"or"depth_fan_in"),
      build=(identitySeed%2==0 and"progressive_lock"or"counter_motion_rise"),
      drop=(identitySeed%3==0 and"full_open"or identitySeed%3==1 and"opposed_release"or"orbit_expansion"),
      breakdown=(identitySeed%2==0 and"fold_to_silhouette"or"suspended_hold"),
      exit=(identitySeed%2==0 and"mechanical_fold"or"fade_to_architecture"),
    }
    plan={family=family,finale=finale,palette=palette,topo=topo,signature=signature}
    S.currentPlans[director]=plan
  end
  local family,finale,palette,topo=plan.family,plan.finale,plan.palette,plan.topo
  local signature=plan.signature
  local setPos=((S.songIndex-1)%P.SET_ARC_SONGS)/(P.SET_ARC_SONGS-1)
  local setChapter=(setPos<.16 and"opening")or(setPos<.42 and"development")or(setPos<.70 and"escalation")or(setPos<.90 and"peak_run")or"set_finale"
  local mem=songMem(id)
  mem.lastPalette=palette;mem.lastStructure=family;mem.lastFinale=finale;mem.signature=signature
  s.directorSetPlanner=true;s.directorSetPlannerVersion=P.VERSION;s.directorSetSongIndex=S.songIndex;s.directorSetArcProgress=setPos;s.directorSetChapter=setChapter
  s.directorSetReserve=clamp(.22+.52*setPos+(setChapter=="peak_run"and .12 or 0),0,1)
  s.directorSetStructureFamily=family;s.directorSetFinaleStyle=finale;s.directorSetPaletteArc=palette;s.directorSetTopologyFamily=topo
  s.songVisualIdentity=true;s.songVisualIdentityPlay=mem.plays;s.songSignatureEntrance=signature.entrance;s.songSignatureBuild=signature.build;s.songSignatureDrop=signature.drop;s.songSignatureBreakdown=signature.breakdown;s.songSignatureFinale=finale;s.songSignatureExit=signature.exit
  s.songSignatureStructureFamily=family;s.songSignaturePaletteArc=palette;s.songSignatureTopologyFamily=topo
  -- Hold back headline resources early in the set; spend them progressively.
  s.directorSetHeadlineCeiling=clamp(.62+.38*setPos,.58,1);s.directorSetNoveltyPressure=clamp((recentCount("structureFamily",family,S.currentBasis)+recentCount("paletteArc",palette,S.currentBasis)+recentCount("topologyFamily",topo,S.currentBasis))/6,0,1)
  local current=S.history[#S.history]
  if not current or current.serial~=serial or current.songId~=id then
    current={serial=serial,songId=id};S.history[#S.history+1]=current
    while #S.history>P.SET_SONG_WINDOW*2 do table.remove(S.history,1)end
  end
  -- Last-used appearance is for the NEXT song's diversity basis only.
  current.structureFamily=family;current.finaleStyle=finale;current.paletteArc=palette
  current.topologyFamily=topo;current.chapter=setChapter
  return s
end
-- Preserve the last support family actually used near the end of the
-- recording. Never retain frames or songs in set history. A new serial
-- may recall it at one early scene, without taking ownership of a cue.
function P.remember1177(s,f,k)
  local row=S.history[#S.history]
  if not row or row.serial~=s.serial or s.directorSetSongIndex~=S.songIndex or
     s.decoderQualified577~=true or s.decoderAuthority576~='source' then return end
  if row.at1177~=f.time or k==f.bedBus608 then
    row.at1177=f.time;row.exit1177=k;row.sha1177=f.exitSha1177
  end
end
function P.recall1177(s,b,k,start,t)
  local now,prev=S.history[#S.history],S.history[#S.history-1]
  if not prev or not prev.exit1177 or not now or not s.directorSetChapter or
     not s.serial or not s.transport1177 or not k or not start or not b.sha or
     prev.sha1177==b.sha or prev.serial==s.serial or now.serial~=s.serial or
     s.directorSetSongIndex~=S.songIndex or s.decoderQualified577~=true or
     s.decoderAuthority576~='source' or t<start or t>8*b.bar or
     s.djTransition or s.transitionChoreography or s.battleShowSuppressLasers then return end
  if not now.open1177 and t-start<=.35 then
    now.open1177=k;now.start1177=start;now.arrival1177=s.transport1177
  end
  if now.open1177==k and now.start1177==start and now.arrival1177==s.transport1177 then
    return prev.exit1177
  end
end
function P.describe()return{version=P.VERSION,songIndex=S.songIndex,historyDepth=#S.history,songMemory=S.songMemory,lastSongId=S.lastSongId}end
function P.resetForTest()S.lastSerial=nil;S.songIndex=0;S.history={};S.songMemory={};S.lastSongId=nil;S.currentBasis={};S.currentPlans={} end
return P
