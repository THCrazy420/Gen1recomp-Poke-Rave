-- Poke Rave private Pass852: measured source-mix context overlays Pass850 scene safely.
-- Poke Rave 2.0.54-dev.132 / Pass553 PRIVATE: Director source-clock production ownership; preserved laser/motor/cloud art.
-- Pass469 partial-blackout continuity and all existing released controls remain unchanged.
-- Poke Rave 2.0.50 WORLD TOUR DEFAULT POLICY -- Red/Blue/Yellow/Gold/Silver/Crystal compatibility.
-- The game remains authoritative. This mod owns only the RAVE presentation while enabled.
local mod = ...
local V = { mod=mod, path=mod.path, raveStandalone=true, _raveTickFrames=0 }
local loadChunk = loadstring or load
local function chunkFor(rel)
  local source=mod:read(rel)
  if not source then error(("rave_fx: %s is missing -- reinstall the mod"):format(rel),0) end
  local chunk,err=loadChunk(source,"@"..mod.path.."/"..rel)
  if not chunk then error(("rave_fx: %s did not compile: %s"):format(rel,tostring(err)),0) end
  return chunk
end
local modules={}
function V.require(name)
  local hit=modules[name]; if hit~=nil then return hit end
  local value=chunkFor("lib/"..name..".lua")(V); modules[name]=value; return value
end

-- 2.0.8: run before BATTLE_ART_VOXEL_GEN2 2.1.1. Its normal renderer
-- currently aborts on retired Gen2 free-movement probe names even when those
-- experimental camera rungs are unused. Existing engine seams always win.
-- Install sandboxed Gen2 bulk-byte-cache fallback before any cache consumers load.
V.require("Gen2CacheCompat").install(mod)

local Gen2Voxel211Compat=V.require("Gen2Voxel211Compat")
pcall(Gen2Voxel211Compat.install)

local Config=V.require("Config"); pcall(Config.load)
local SafeCall=V.require("SafeCall")
V.safeBind=SafeCall.bind; V.safeCall=SafeCall.bind("rave-fx-root")
local safe=SafeCall.bind("rave-fx-main")
local safeCanvas=SafeCall.bindCanvas("rave-fx-host-overlay")
local cachedEnginePipelines=nil
local function enginePipelines()
  -- 1.1.11: resolving the engine pipeline registry is stable after startup.
  -- Cache the first successful lookup instead of protected-requiring it every tick.
  if cachedEnginePipelines then return cachedEnginePipelines end
  local ok,P=safe(require,"src.render.Pipelines")
  if ok and P then cachedEnginePipelines=P;return P end
  return nil
end
local Settings=V.require("Settings")
local Scene=V.require("Scene")
local RaveMusic=V.require("RaveMusic")
local CustomMusic=V.require("CustomMusic")
local VoxelAtmos=V.require("VoxelAtmosBridge")
local PlaybackOverlay=V.require("PlaybackOverlay")
local StartupWarning=V.require("StartupWarning")
local MusicMakerStudio=V.require("MusicMakerStudio")
local WorldRehearsal966=V.require('WorldRehearsal966')
local MyBeatsBrowser=V.require("MyBeatsBrowser")
local WorldTour=V.require("WorldTour")
local WorldTourHUD=V.require("WorldTourHUD")
local DirectorSpectacles=V.require("SpectacleDirector")
local PerformanceGovernor=V.require("PerformanceGovernor")
local RaveNPCs=V.require("RaveNPCs")
local SettingsAuthority882=V.require('SettingsAuthority882')
WorldTour.install()
RaveNPCs.install()

-- Reuse the battle-tested Weather FX typed setting readers, but expose only controls
-- that belong to this standalone RAVE package. Hidden unrelated defaults remain
-- available to shared renderer code and are forced below to non-owning values.
local function oldRow(key)
  for _,r in ipairs(Settings.SCHEMA or {}) do if r.key==key then return r end end
end
local function cloneRow(key,label,help)
  local src=assert(oldRow(key),"missing source setting "..key)
  local r={key=src.key,label=label or src.label,type=src.type,default=src.default,choices=src.choices,help=help or src.help}
  return r
end
local DEFAULT_MUSIC_COLLECTION="current" -- FESTIVAL 50
local songChoices={
  {"AUTO / DJ MODE","shuffle"},
}
-- Direct song selection is intentionally one dedicated setting. The collection
-- selector controls shuffled playback; SELECT SONG can jump to any exact built-in
-- master without exposing internal filenames. Artist/title metadata is used for
-- Festival 50, while the exact Original 30 keeps its original titles.
for _,t in ipairs(RaveMusic.TRACKS or {}) do
  local artist=t.artist and tostring(t.artist) or "Poke Rave"
  songChoices[#songChoices+1]={(("FESTIVAL: "..artist.." - "..t.title):upper()),"festival:"..tostring(t.file)}
end
for _,t in ipairs(RaveMusic.ORIGINAL30 or {}) do
  songChoices[#songChoices+1]={(("ORIGINAL: "..t.title):upper()),"original:"..tostring(t.file)}
end
Settings.SCHEMA={
  {key="raveEnabled",label="RAVE MODE",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="ON enables the Poke Rave music and visual show. OFF disables the Poke Rave presentation and returns control to the normal game presentation."},
  cloneRow("sfx","MUSIC MASTER","Master volume for the standalone RAVE soundtrack. OFF releases native game-music ownership immediately."),
  cloneRow("raveMusic","SONG TRIM","Controls the song volume beneath MUSIC MASTER. OFF stops Poke Rave music while the visual show keeps running on its safe fallback timing."),
  {key="raveCatalog",label="MUSIC SOURCE",type="choice",default=DEFAULT_MUSIC_COLLECTION,choices={{"FESTIVAL 50","current"},{"ORIGINAL 30","original"},{"PLAYER MUSIC","player"},{"MY BEATS","mybeats"}},help="Chooses the active music library used by Smart DJ and Pure Random. FESTIVAL 50 is the main full-length set, ORIGINAL 30 is the exact original Poke Rave soundtrack, PLAYER MUSIC uses externally supplied linked/imported songs, and MY BEATS contains songs published from Poke DAW. MY BEATS uses exact project BPM, arrangement and lightshow data rather than treating player-created songs as Player Music."},
  {key="raveSong",label="SELECT SONG",type="choice",default="shuffle",choices=songChoices,help="AUTO / DJ MODE follows the selected MUSIC SOURCE and song-order settings. Choosing a named FESTIVAL or ORIGINAL track immediately plays that exact song while a built-in collection is active. PLAYER MUSIC is authoritative and automatically returns SELECT SONG to AUTO / DJ MODE so a stale built-in selection cannot override the linked folder."},
  {key="raveShowType",label="SHOW STYLE",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"}},help="The chosen SHOW PERSONALITY directs the complete concert. Retired INSTRUMENT, FESTIVAL, HEADLINER and RANDOM styles no longer compete with the seven Directors; existing saved choices safely use Director Control."},
  {key="raveSetBuilder",label="SONG ORDER",type="choice",default="smart",choices={{"SMART DJ SET","smart"},{"CONTINUOUS MIX","continuous"},{"PURE RANDOM","random"}},help="SMART DJ SET plans a varied song order and avoids repetitive styles or abrupt tempo jumps. CONTINUOUS MIX favors smoother mix-compatible song changes. PURE RANDOM simply shuffles the available songs."},
  {key="raveSetJourney",label="DJ SET ENERGY",type="choice",default="balanced",choices={{"BALANCED","balanced"},{"BUILD UP","build"},{"PEAK TIME","peak"},{"LATE NIGHT","late"}},help="Shapes Smart DJ's energy path without changing the songs themselves. BALANCED performs repeating party waves that build hype, go wild, release pressure, cool down and re-enter. BUILD UP climbs gradually across the set. PEAK TIME stays aggressive. LATE NIGHT favors a steadier darker mid/high-energy flow. PURE RANDOM ignores this setting."},
  {key="raveGenreFocus",label="GENRE FILTER",type="choice",default="all",choices={{"ALL GENRES","all"},{"HOUSE","house"},{"TECHNO + TECH","techno"},{"TRANCE / PSY","trance"},{"BASS MUSIC","bass"},{"HARD / RAVE","hard"},{"DRUM & BASS","dnb"},{"MELODIC","melodic"}},help="Filters Festival 50 or Original 30 when shuffle modes are active. ALL GENRES preserves the complete built-in collection. PLAYER MUSIC stays personal: linked and imported tracks are never removed by this filter."},
  {key="raveTransitions",label="SONG TRANSITION",type="choice",default="club",choices={{"OFF","off"},{"SHORT 3 SEC","short"},{"CLUB 7 SEC","club"},{"LONG 12 SEC","extended"},{"DJ AUTO","dj_auto"}},help="Controls song handoffs. DJ AUTO chooses a phrase-aware long blend, normal blend, fast handoff or slam from BPM and energy compatibility. CONTINUOUS MIX changes song selection toward mix-compatible tracks, but the transition length still follows the value selected here. Only DJ AUTO chooses transition length automatically."},
  -- Eighteen independent optional professional lighting families; existing laser rigs unchanged.
  {key="raveProMaster",label="PRO LIGHTS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Lets Directors use professional lighting. With lasers off, eligible light patterns keep playing. Floor lighting, gobos and clouds have separate controls."},
  {key="raveProQuality",label="PRO LIGHT QUALITY",type="choice",default="auto",choices={{"AUTO","auto"},{"LOW","low"},{"MEDIUM","medium"},{"HIGH","high"}},help="Budgets segments and simultaneous installations without replacing a system with another effect."},
  {key="raveProBrightness",label="PRO LIGHT LEVEL",type="choice",default="100",choices={{"OFF","0"},{"LOW","50"},{"70%","70"},{"100%","100"},{"130%","130"}},help="Additional installation strength, beneath the existing show master and author-controlled blackouts."},
  {key="raveProCoverage",label="PRO LIGHT RANGE",type="choice",default="100",choices={{"COMPACT","65"},{"VENUE","100"},{"LARGE","125"}},help="Controls non-ring fixtures. Monumental kinetic rings and Cathedral remain giant world-space rigs on all maps."},
  {key="ravePro_kinetic_rings",label="KINETIC RINGS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the kinetic rings installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_prism_heads",label="PRISM MOVING HEADS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the prism moving heads installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_architectural_uplight",label="ARCHITECTURAL UPLIGHTS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the architectural uplights installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_audience_blinders",label="AUDIENCE BLINDERS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the audience blinders installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_pixel_strobes",label="PIXEL STROBES",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the pixel strobes installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_followspots",label="FOLLOWSPOTS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the followspots installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_floor_led_grids",label="FLOOR LED GRIDS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the floor led grids installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_searchlights",label="SEARCHLIGHTS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the searchlights installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_meteor_lights",label="METEOR LIGHTS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the meteor lights installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_star_curtains",label="STAR CURTAINS",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the star curtains installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_silhouette_lighting",label="SILHOUETTES",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the silhouettes installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_orbital_cathedral",label="ORBITAL CATHEDRAL",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the orbital cathedral installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_solar_helix",label="SOLAR DOUBLE HELIX",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Director-chosen luminous world-space double helix. A song-timed spectacle, not a permanent overhead decoration."},
  {key="ravePro_prism_crown",label="PRISM LIGHT CROWN",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Director-chosen aerial prismatic crown, pure light and world-anchored."},
  {key="ravePro_aurora_bridge",label="AURORA SKY BRIDGES",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Director-chosen arching aurora light ribbons, fixed to the world, not camera."},
  {key="ravePro_living_canopy",label="LIVING CANOPY",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the living canopy installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_volumetric_sculptures",label="VOLUMETRIC SCULPTURES",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Independently enables or disables the volumetric sculptures installation without changing the existing laser, cloud, gobo or music systems."},
  {key="ravePro_spatial_pixel_tubes",label="TRIAL PIXEL TUBES",type="choice",default="off",choices={{"ON","on"},{"OFF","off"}},help="Enables independently animated 3D light columns mounted at the certified map-owned world venue. Every pixel follows an independent smooth musical phase and four fixture banks. OFF leaves all other installations untouched; this experimental system is OFF on first install."},
  {key="raveProjectionZoneCeiling",label="3D ZONE LIMIT",type="choice",default="100",choices={{"100%","100"},{"75%","75"},{"50%","50"},{"25%","25"},{"OFF","0"}},help="Maximum permitted strength of certified premium 3D laser structures AND their cloud glow. Zone OFF closes every existing premium optical layer including cloud embedding without touching regular lasers or opening any shutter. A manually locked venue preserves its cap until explicitly released or changed."},
  {key="raveProjectionZoneControl",label="3D ZONE CONTROL",type="choice",default="preserve",choices={{"PRESERVE LOCK","preserve"},{"HOLD CHOSEN LIMIT","lock"},{"RELEASE LOCK","release"}},help="PRESERVE maintains each existing map projector manual lock, otherwise follows 3D LASER ZONE LIMIT. HOLD explicitly owns the current venue ceiling until you change or release it. RELEASE explicitly unlocks the current venue and follows the displayed limit. This changes no hardware mount or fixture identity."},
  {key="raveProPixelTubeLook",label="PIXEL TUBE MOTION",type="choice",default="weave",choices={{"COUNTERPOINT WEAVE","weave"},{"VERTICAL CASCADE","cascade"},{"SLOW AURORA","aurora"}},help="Changes the animation of existing 3D Pixel Tubes when enabled. Their sockets stay world-fixed. Each light cell follows source-song time, with independent banks and smooth transitions; no extra strobe, shutter flash or fixture allocations."},
  {key="raveDirector",label="SHOW DIRECTOR",type="choice",default="chaos",choices={{"HEADLINER","headliner"},{"LASER ARCHITECT","laser_architect"},{"CINEMATIC","cinematic"},{"BASS DESTROYER","bass_destroyer"},{"TRANCE DREAM","trance_dream"},{"UNDERGROUND","underground"},{"CHAOS","chaos"}},help="CHAOS is the new first-install and RESET SETTINGS Director. Each Director retains its own committed song-aware movement, light color, reveals, and restrained moments."},
  {key="raveMasterLevel",label="SHOW INTENSITY",type="choice",default="100",choices={{"25%","25"},{"40%","40"},{"50%","50"},{"60%","60"},{"75%","75"},{"85%","85"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="NEW SCALE: 100% equals the earlier 200% SHOW INTENSITY output. Extra 125%-500% rungs offer graduated stronger spectacle without changing fixture count, music timing, manual OFF, blackouts or the 25% synchronized-rapid-flash cohort. Very high levels use optical limiting."},
  {key="customMusicAction",label="PLAYER MUSIC TOOL",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"LINK FOLDER","link"},{"ADD MUSIC FILE","import_file"},{"RESCAN FOLDER","refresh_link"},{"UNLINK FOLDER","unlink"},{"DELETE IMPORTS","clear_imports"}},help="Player Music commands are A-press actions and are never restored from a save. Desktop can link a live folder or copy individual files; Android/iOS uses ADD MUSIC FILE and stores the selected recording privately inside Poke Rave."},
  {key="raveDirectorAuthorityAction",label="RESTORE DIRECTOR",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"RESTORE DIRECTOR CUES","restore"}},help="One-time command to return creative palette, gobo, laser pattern, movement, cloud colors and other manually changed styles to Director control. Explicit OFF choices, flash safety, master intensity, music, physical fixtures and graphics are preserved."},
  {key="raveDirectorAction",label="LIVE SHOW CUE",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"BLACKOUT NOW","blackout"},{"FULL SEND","full_send"},{"BASS CANNON","bass_cannon"},{"LASER HIT","laser_hit"},{"FOG BLAST","fog_blast"},{"RELEASE CUE","clear"}},help="Instant live-show commands. They temporarily override the automatic show, then hand control back cleanly. BASS CANNON forces a giant sub-bass pressure sequence. LIVE CUE LENGTH controls BLACKOUT and FOG BLAST holds. Impact cues retain their established four-second limit."},
  {key="raveCueLength",label="LIVE CUE LENGTH",type="choice",default="4",choices={{"1 SEC","1"},{"2 SEC","2"},{"4 SEC","4"},{"6 SEC","6"},{"8 SEC","8"}},help="Hold length for manual BLACKOUT and FOG BLAST only. Impact cues retain their existing four-second duration; this is not a flash-duration setting. RELEASE CUE ends the active cue."},
  {key="raveRealism",label="SHOW SIZE",type="choice",default="realistic",choices={{"CLASSIC","classic"},{"FESTIVAL","realistic"},{"MEGA FESTIVAL","super"}},help="Changes the physical size and programming density of the light show. CLASSIC keeps the smaller original Poke Rave scale. FESTIVAL uses a larger professional moving-head and laser rig with stronger atmosphere and floor landings. MEGA FESTIVAL uses the largest festival-scale rig and broadest coverage."},
  {key="raveMusicLightSync",label="MUSIC ANALYSIS",type="choice",default="full",choices={{"DIRECTOR FULL","full"}},help="Every Director receives complete simultaneous musical evidence. Retired OFF and BASIC overlay settings no longer suppress or distort the automatic show; old saves safely use full Director analysis."},
  {key="raveBassVisuals",label="BASS EFFECTS",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"OFF","off"},{"SUBTLE","subtle"},{"FULL","full"},{"MASSIVE","massive"},{"SUBWOOFER","subwoofer"}},help="Makes low frequencies physically visible. Bass and kicks drive expanding world-space pressure rings, floor-light breathing, fog displacement, cloud pulses, beam widening and environmental light hits. DIRECTOR CONTROLLED follows the selected Director and song section; named modes are deliberate manual overrides. MASSIVE and SUBWOOFER exaggerate the effect without changing audio volume."},
  {key="raveBassWaveShape",label="BASS WAVE STYLE",type="choice",default="rings",choices={{"CLASSIC RINGS","rings"},{"VOLUMETRIC","volumetric"}},help="CLASSIC RINGS preserves the clean flat world-space bass wave. VOLUMETRIC adds three low, translucent depth-tested layers above each expanding pulse, so the wave has visible height and parallax. Both follow the same music and world positions and use safe alpha blending."},
  {key="raveBassReach",label="BASS EFFECT RANGE",type="choice",default="world",choices={{"TIGHT","tight"},{"ROOM","room"},{"FESTIVAL","festival"},{"WORLD","world"}},help="Controls how far the visible bass-pressure rings travel through the voxel world. TIGHT stays close to the player, ROOM fills a small venue, FESTIVAL keeps an outdoor festival-scale wave, while WORLD is the fresh-install default and pushes the ring toward the active RAVE render radius. This changes visuals only."},
  {key="raveDropImpact",label="DROP IMPACT",type="choice",default="authored",choices={{"SUBTLE","subtle"},{"SHOW DEFAULT","authored"},{"BIG","big"},{"HUGE","huge"}},help="Manual creative override. SHOW DEFAULT preserves the selected Director's chosen drop scale; SUBTLE, BIG and HUGE explicitly change it without changing timing or safety."},
  {key="raveMovementEnergy",label="LEGACY LIGHT MOTION",type="choice",default="authored",choices={{"LOW","low"},{"SHOW DEFAULT","authored"},{"HIGH","high"}},help="Legacy energy override. SHOW DEFAULT preserves automatic motion. LOW and HIGH normally block additional musical movement. Combined Motion can permit ordinary core-head movement alongside LOW or HIGH; supplementary and dark motion remain unchanged. Physical limits still apply."},
  {key="raveBlackoutStyle",label="PRE-DROP DARKNESS",type="choice",default="authored",choices={{"NO BLACKOUT","off"},{"SOFT","soft"},{"SHOW DEFAULT","authored"},{"DEEP","deep"}},help="Controls how strongly the SHOW LIGHTS power down immediately before a drop. This never darkens the underlying game world or screen. SHOW DEFAULT keeps each song's intended rig blackout; SOFT leaves more show light visible, DEEP suppresses more show light, and NO BLACKOUT disables this cue."},
  {key="ravePaletteMode",label="SHOW COLORS",type="choice",default="authored",choices={{"SHOW DEFAULT","authored"},{"MONOCHROME","mono"},{"COMPLEMENTARY","complementary"},{"RAINBOW","rainbow"},{"ULTRAVIOLET","ultraviolet"},{"SYNTHWAVE","synthwave"},{"ICE BLUE","ice"},{"RED + GOLD","red_gold"},{"ACID","acid"},{"AMBER + CYAN","amber_cyan"},{"OCEAN","ocean"},{"SUNSET","sunset"},{"PASTEL","pastel"},{"INDUSTRIAL","industrial"},{"WHITE + DARK","white_dark"}},help="Manual palette override. SHOW DEFAULT preserves each chosen Director's palette. Named palettes deliberately remap colors but cannot override manual safety or cloud identities."},
  {key="raveFlashSafety",label="FLASH SAFETY",type="choice",default="standard",choices={{"STANDARD","standard"},{"REDUCED FLASH","reduced"},{"NO RAPID FLASH","no_flash"}},help="Master photosensitivity control. REDUCED FLASH caps strobe, white hits and rapid blackout contrast. NO RAPID FLASH removes rapid strobing and hard white flashes while keeping color, beams, fog and normal motion."},
  {key="raveColorVision",label="COLOR VISION",type="choice",default="standard",choices={{"STANDARD","standard"},{"PROTAN SAFE","protan"},{"DEUTAN SAFE","deutan"},{"TRITAN SAFE","tritan"}},help="Optional color-vision-safe concert palettes. These modes preserve show timing and intensity while remapping palette pairs toward more distinguishable hues."},
  {key="raveWhiteAccents",label="WHITE LIGHT HITS",type="choice",default="authored",choices={{"OFF","off"},{"SUBTLE","subtle"},{"SHOW DEFAULT","authored"},{"STRONG","strong"}},help="Controls brief white-light hits used on phrase starts and impacts. SHOW DEFAULT keeps each song's intended amount. This is separate from STROBE FLASHES; OFF removes white hits while keeping colored movement and blackout cues."},
  {key="raveLaserCoverageMode",label="LASER COVERAGE",type="choice",default="director",choices={{"DIRECTOR FULL WORLD","director"},{"LEGACY SPARSE 25%","sparse"}},help="DIRECTOR FULL WORLD preserves the physically selected sustained beams across the world; it does not turn all lasers on. Only up to 25% of eligible heads may participate in synchronized rapid flashes, even at 200% intensity. LEGACY SPARSE 25% restores the previous all-beam aperture if you want the older sparse look. Both respect hard OFF, score, bank ownership, culling and performance budgets."},
  {key="raveFixtureDensity",label="LIGHT COUNT",type="choice",default="75",choices={{"FOLLOW SHOW SIZE","auto"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"200%","200"}},help="Requested ordinary-rig fixture budget, not a count of illuminated beams. FOLLOW SHOW SIZE uses the selected show size; performance and safety caps still apply. Professional installations have separate capacity rules. The optional Pro Count Trial uses this request for three steady paired-head families only; other installations retain authored counts."},
  {key="raveDirectorStrobeColor",label="STROBE COLOR",type="choice",default="show",choices={{"WHITE ONLY","white"},{"SHOW MIX (WHITE + COLOUR)","show"},{"COLOUR ONLY","color"}},help="Applies only to Director-owned strobe hits and the pixel-strobe installation, not ordinary moving laser colours, clouds, or steady looks. WHITE ONLY removes coloured strobe hits. Does not turn strobes ON: STROBE FLASHES, Full Screen Strobe opt-in and FLASH SAFETY remain authoritative."},
  cloneRow("raveStrobe","STROBE FLASHES","Controls fixture shutter strobes, not the entire display. OFF removes fixture strobe hits; REDUCED softens them; FULL preserves the Director's authored fixture flashes. To flash the WHOLE display as well, explicitly select FULL DISPLAY (STRONG) under FULL SCREEN STROBE below."),
  {key="raveFullScreenStrobe",label="FULL SCREEN STROBE",type="choice",default="off",choices={{"OFF","off"},{"FULL DISPLAY (STRONG)","full"},{"DIRECTOR WHITE AND COLOR","director"},{"WHITE ONLY","white"},{"COLOR ONLY","color"}},help="Explicit opt-in: FULL DISPLAY (STRONG) flashes the entire screen briefly for Director-approved musical payoffs, in white or song color. This is separate from STROBE FLASHES = FULL, which controls fixture flashes only. All modes obey FLASH SAFETY, pause/stop, blackouts and manual OFF. Default OFF; FULL DISPLAY never adds continuous flashes or extra illuminated lasers."},
  {key="raveFocalSpectacles",label="LASER FOCAL SHOWS",type="choice",default="director",choices={{"DIRECTOR CONTROL","director"},{"OFF","off"}},help="Director can turn distributed world-space lasers toward one fixed world focal point during selected build and drop phrases. Includes white or colored laser payoff. Never attaches fixtures to the player or camera; turning OFF keeps ordinary wide-area laser movement."},
  {key="raveLaserRole",label="LASER EMPHASIS",type="choice",default="authored",choices={{"ACCENTS","accents"},{"SHOW DEFAULT","authored"},{"DOMINANT","dominant"}},help="Optical weighting of the existing beam, accent and effect buses. ACCENTS attenuates them, SHOW DEFAULT keeps authored weighting, and DOMINANT boosts them. This is not a guarantee of additional choreography or fixtures. Creative Emphasis Trial lets these choices also guide eligible musical foreground roles; legacy optical weighting remains unchanged."},
  {key="raveLasers",label="LASER BRIGHTNESS",type="choice",default="100",choices={{"OFF","off"},{"25%","25"},{"40%","40"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="OFF keeps independent floor lights, projections and non-laser fixtures available. 100% equals the former 350% LASER BRIGHTNESS. Up to 500% provides a logarithmically eased stronger output without multiplying actual laser count. Manual OFF, blackout, projector limits, FLASH SAFETY and the rapid-flash participation cap remain absolute."},
  {key="raveStructureBrightness",label="SKY BRIGHTNESS",type="choice",default="100",choices={{"FOLLOW LASERS","follow"},{"OFF","off"},{"25%","25"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"},{"550%","550"},{"600%","600"},{"650%","650"},{"700%","700"},{"750%","750"},{"800%","800"},{"850%","850"},{"900%","900"},{"950%","950"},{"1000%","1000"}},help="Steady light for giant sky sculptures. Start at 100%. Try 550% to 1000% against bright beams. High settings roll off. FOLLOW LASERS uses the global level. Laser OFF, shutter, blackout and projector limits still apply."},
  {key="raveGoboAnimation",label="GOBO ANIMATION",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"STATIC","off"},{"SLOW","slow"},{"MUSICAL","musical"},{"EXPRESSIVE","expressive"}},help="Animates each of the 20 projected gobos differently: travelling lines, opening shutters, flowing waves, blooming petals, receding tunnels and restrained counter-rotation. STATIC freezes the internal pattern without moving a world-owned projector. DIRECTOR CONTROLLED follows the selected Director; MUSICAL and EXPRESSIVE are optional manual override speeds. Music pulse only changes small optical details, without sudden full-screen flashes."},
  {key="raveLaserDisplay",label="LASER DISPLAY",type="choice",default="world",choices={{"3D WORLD","world"},{"35 DEGREE HYBRID","hybrid"},{"2D + 3D WORLD","overlay"}},help="3D WORLD retains depth-occluded world beams. 35 DEGREE HYBRID adds a restrained musical screen-space laser fan in 35-degree/overhead play without changing world events. 2D OVERLAY + WORLD adds that layer in every view. 2D screen fans are suppressed indoors in BOTH hybrid and overlay modes to protect the 3D room silhouette; depth-tested world lasers and the indoor show remain active. Overlays obey laser OFF, musical blackouts and flash safety and do not attach the underlying fixtures to the camera."},
  {key="raveNpcBounce",label="NPC BOUNCE",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Hard ON or OFF for ALL Poke Rave-added musical NPC bounce, including ordinary human NPCs and added rave guests in 2D, 3D and first-person. OFF grounds them immediately without stopping ordinary walking, collisions, native game animations, music or lighting."},
  {key="raveIndoorLasers",label="INDOOR RAVE SHOW",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="ON keeps the RAVE visual show active inside buildings, caves, Gyms, Pokemon Centers and indoor battles: lasers, festival FX, base/reactive fog, floor pools, world lighting and human-NPC bounce remain live and depth-occluded by the voxel interior. RAVE CLOUDS stay outdoor-only because indoor maps have no sky. NPC BOUNCE OFF always suppresses music-driven NPC motion, even indoors. OFF keeps the soundtrack running but removes the indoor RAVE visual presentation."},
  {key="raveBattleShow",label="BATTLE SHOW",type="choice",default="full",choices={{"OFF","off"},{"AMBIENT","ambient"},{"FULL","full"}},help="Controls Poke Rave presentation during battles. OFF keeps the music but removes battle-specific show effects. AMBIENT keeps color, fog and world glow while suppressing large lasers and flashes. FULL keeps the complete battle choreography."},
  {key="raveLaserPattern",label="LASER PATTERN",type="choice",default="mixed",choices={{"DIRECTOR CONTROLLED","mixed"},{"STANDARD","standard"},{"FAN","fan"},{"TUNNEL","tunnel"},{"FAN + TUNNEL","fan_tunnel"},{"LIQUID SKY","liquid_sky"},{"SCANNER","scanner"},{"STAR BURST","starburst"},{"HELIX","helix"},{"SPIRAL TUNNEL","spiral_tunnel"},{"LASER CAGE","laser_cage"},{"GRID / LATTICE","grid"},{"CROSS FIRE","cross_fire"},{"UMBRELLA","umbrella"},{"WAVE","wave"},{"CHASE","chase"},{"CEILING SWEEP","ceiling_sweep"},{"SKY SWEEP","sky_sweep"},{"ARCH / DOME","arch_dome"},{"VORTEX","vortex"},{"DIAMOND GRID","diamond_grid"},{"FAN CHASE","fan_chase"},{"DOUBLE FAN","double_fan"},{"LASER WALL","laser_wall"},{"BURST TUNNEL","burst_tunnel"},{"VOXEL LASERS","voxel"},{"BEAM STORM","beam_storm"},{"POKEBALL BURST","pokeball"},{"LIGHTNING","lightning"}},help="DIRECTOR CONTROLLED lets all seven Directors select from the full compatible laser vocabulary by phrase and verified song evidence. Legacy AUTO saves also use this mode. FAN + TUNNEL is the older fixed combination. STANDARD uses the core programmed rig. Every other option forces the named laser shape or movement style and can block the advanced musical narrative and motion routes. Headline families such as LIQUID SKY can become full world spectacles sized from the live voxel render distance, while normal fan/scanner/tunnel patterns remain local show structures."},
  -- Pass524: own optical controls for all 50 world-fixed monumental structures.
  -- Kept separate from ordinary moving-head CORE/HALO; original artworks intact.
  {key="raveMonumentCoreWidth",label="MONUMENT CORE",type="choice",default="100",choices={{"25%","25"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="Width of the sharp luminous CORE of the 50 monumental structures, independently of normal LASER CORE. 100% keeps the original geometry. Width does not move or lengthen a ray, change music timing or override safety/zone OFF."},
  {key="raveMonumentHaloWidth",label="MONUMENT HALO",type="choice",default="100",choices={{"25%","25"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="Width of the monumental structures' surrounding atmospheric HALO, independently of ordinary LASER HALO. Affects only premium beams and their atmosphere layers. 100% preserves the existing look; CORE remains separately adjustable."},
  {key="raveLaserCoreWidth",label="LASER CORE WIDTH",type="choice",default="100",choices={{"25%","25"},{"40%","40"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="NEW SCALE: 100% equals the earlier 300% core width; settings reach 500% of that new baseline. Width changes only optical beam cross-section, not world-space origin, physical aim, collisions or fixture participation."},
  {key="raveLaserHaloWidth",label="LASER HALO WIDTH",type="choice",default="100",choices={{"25%","25"},{"40%","40"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="NEW SCALE: 100% equals the earlier 250% halo width; settings reach 500% of that new baseline. This changes optical atmosphere only; the coherent core, ray endpoints and blackout/shutter controls remain independent."},
  {key="raveFloorLights",label="FLOOR LIGHTS",type="choice",default="max",choices={{"OFF","off"},{"SUBTLE","subtle"},{"FULL","full"},{"MAX","max"}},help="Controls floor pools on verified ground. With lasers off, FULL or MAX lets Directors project patterns to the music. GOBO ANIMATION controls the rotating masks."},
  {key="raveEnvironmentLight",label="WORLD LIGHTING",type="choice",default="authored",choices={{"OFF","off"},{"SUBTLE","subtle"},{"SHOW DEFAULT","authored"},{"STRONG","strong"}},help="Controls how strongly Poke Rave lights tint nearby buildings, terrain, trees, NPCs and other world surfaces. It does not change laser brightness, floor-light pools, fog amount or music volume."},
  {key="raveFog",label="FOG AMOUNT",type="choice",default="200",choices={{"OFF","off"},{"25%","25"},{"50%","50"},{"75%","75"},{"100%","100"},{"125%","125"},{"150%","150"},{"175%","175"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"}},help="RESET uses 200% fog. The range now extends to 500%, with bounded optical depth rather than extra unbounded geometry. OFF still removes the fog bodies, not the lasers or soundtrack."},
  {key="raveFogShape",label="FOG SHAPE",type="choice",default="blanket",choices={{"VOLUMETRIC FOG","volumes"},{"WORLD FOG BLANKET","blanket"}},help="WORLD FOG BLANKET is the new reset default. Persistent low world-space coverage remains anchored to the map, not to the camera; FOG HEIGHT controls its thickness."},
  {key="raveFogHeight",label="FOG HEIGHT",type="choice",default="150",choices={{"GROUND 25%","25"},{"VERY LOW 40%","40"},{"LOW 55%","55"},{"LOW-MED 75%","75"},{"NORMAL 100%","100"},{"RAISED 125%","125"},{"HIGH 150%","150"}},help="150% is the new reset default. WORLD FOG BLANKET remains grounded while its vertical thickness grows; volumetric pockets use this as a vertical-placement scale."},
  {key="raveReactiveFog",label="REACTIVE FOG",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"0%","0"},{"50%","50"},{"100%","100"},{"150%","150"},{"200%","200"},{"250%","250"},{"300%","300"},{"350%","350"},{"400%","400"},{"450%","450"},{"500%","500"},{"550%","550"},{"600%","600"},{"650%","650"},{"700%","700"},{"750%","750"},{"800%","800"},{"850%","850"},{"900%","900"},{"950%","950"},{"1000%","1000"}},help="Controls the floor-hugging fog that grows and pulses with the music. DIRECTOR CONTROLLED follows the selected Director. 100% is neutral when manually selected; higher values make the ground fog denser. 0% removes only this music-reactive ground-fog layer."},
  cloneRow("raveMusicalStorytelling","MUSICAL NARRATIVE","100% reset default. 0-500%: controls musical anticipation, returning themes and phrase contrast. Above 100% deepens qualified existing contrast within current dimmer limits. Zero disables the additional narrative and dependent musical motion. Protected cues and flash limits still apply."),
  cloneRow("raveLaserChoreography","MUSICAL MOTION","100% reset default. 0-500%: expands qualified musical movement requests above 100%, not motor speed limits or laser count. Zero removes additional musical motion, not the established show. Protected attacks, floor targets and manual controls retain priority."),
  cloneRow("raveEnsembleFormation491","TRIAL FORMATIONS","Experimental eight-bank aerial formations. OFF keeps the established musical movements. ON permits fans, arches and braids on eligible supporting banks. Motor settling and full visual approval are still pending. Select A to toggle."),
  {key="raveCombinedMotion525",label="COMBINED MOTION TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="OFF preserves legacy LOW and HIGH as manual overrides. ON lets those energy preferences coexist with source-qualified ordinary core-head musical movement. No extra dark preparation, supplementary lasers, formations, optics, speed limits or flash authority. Real manual and authored locks still win. Approval pending."},
  {key="raveAtmosphereNarrative526",label="ATMOSPHERE NARRATIVE TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="With a manually selected named laser pattern, lets eligible Director-controlled fog, cloud illumination and world light keep bounded source-based narrative contrast. Does not control the laser pattern, movement, fixtures, floor lights, gobos, colors or flashes. Approval pending."},
  {key="raveProCount526",label="PRO COUNT TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Allows LIGHT COUNT and FOLLOW SHOW SIZE to select complete pairs of existing searchlights, facade uplights and silhouette lights in eligible ordinary Director shows. At requests up to 100%, two of four heads; above 100%, up to four. Low quality keeps its existing two. No extra heads, flash changes, monumental changes or changes to authored cues. Approval pending."},
  {key="raveFamilyColor531",label="FAMILY COLOR TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Trial: choose an existing show palette slot independently for ordinary lasers and selected independent effects during qualified steady music. Existing Director colors remain the default. Global manual palettes, accessibility and protected hits win. No change to alpha, width, shutter or movement. Approval pending."},
  {key="raveMajorSteam561",label="DROP STEAM TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Reserved vertical volumetric vapor bursts on selected source-confirmed drops and climaxes only. Uses the committed laser focal layout, never ordinary beats, builds, accents or breakdowns. Replaces legacy CO2-style laser shafts while ON. Outdoor only. No new flashes. Visual approval pending."},
  {key="ravePayoffContrast563",label="DROP LASER CONTRAST",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Reserved final-buildup negative space: dim non-focal ordinary laser families gradually, then restore existing brightness on a confirmed drop or climax. Does not open shutters or exceed source brightness. Standard flash safety only; visual approval pending."},
  {key="raveMajorWave562",label="DROP PRESSURE WAVE",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Ground-hugging volumetric vapor expands from the committed focal layout on selected confirmed drops and climaxes only. May combine with Drop Steam on major arrivals. Terrain-limited, outdoor only, no new flashes. Visual approval pending."},
  {key="raveSupportDialogue537",label="DIALOGUE TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Qualified source passages may exchange relative emphasis, return to an opening role, relay among three active supporting roles, or shape a sustained support focus while the lead remains unchanged. Compatible Color Story and Emphasis preferences may coexist. Foreground swaps, protected cues, manual settings and safety retain priority. Approval pending."},
  {key="raveColorStory534",label="COLOR STORY TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Requires FAMILY COLOR TRIAL ON. On qualified steady phrases, the committed lead and supporting buses can use primary and secondary colors. Compatible adjacent musical scenes may hold their color roles. One restrained cloud or venue-gobo texture may support them and evolve on corroborated returning motifs. Only Director-default selectors participate. Compatible Dialogue and Emphasis may coexist; role swaps, manual choices and protected cues win. Approval pending."},
  {key="raveCoreColor531",label="CORE COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: select the show primary or secondary palette slot for this ordinary laser family. Director keeps the original color. Global palette locks and safety retain priority."},
  {key="raveWideColor531",label="WIDE COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: select the show primary or secondary palette slot for this ordinary laser family. Director keeps the original color. Global palette locks and safety retain priority."},
  {key="raveCloudFanColor531",label="CLOUD FAN COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: select the show primary or secondary palette slot for this ordinary laser family. Director keeps the original color. Global palette locks and safety retain priority."},
  {key="raveMapFanColor531",label="MAP FAN COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: select the show primary or secondary palette slot for this ordinary laser family. Director keeps the original color. Global palette locks and safety retain priority."},
  {key="raveReferenceColor531",label="WING COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: select the show primary or secondary palette slot for this ordinary laser family. Director keeps the original color. Global palette locks and safety retain priority."},
  {key="raveCloud1Color533",label="BANK 1 BODY COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: Rotate the existing multi-color bank 1 palette toward a show color; keep cloud identity and shading. Named palettes, manual lighting, Trance and protected cues win. Approval pending."},
  {key="raveCloud2Color533",label="BANK 2 BODY COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: Independent bank 2 palette rotation. Requires bank 2 enabled and Show Default color/lighting. Approval pending."},
  {key="raveFogColor532",label="FOG AMBIENT COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: Ambient fog base tint only. Laser-lit scattering retains its source beam color. Approval pending."},
  {key="raveVenueGoboColor532",label="VENUE GOBO COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: Independent map-fixed venue gobo tint only. Laser-contact and authored stencils keep their original colors. Approval pending."},
  {key="raveProColor532",label="PRO FIXTURE COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: Steady searchlights, followspots, architectural uplights, silhouettes and prism heads only. Strobes, white accents, packs and monuments are excluded. Approval pending."},
  {key="raveFloorLedColor532",label="FLOOR LED COLOR",type="choice",default="director",choices={{"DIRECTOR","director"},{"PRIMARY","primary"},{"SECONDARY","secondary"}},help="Family Color Trial: Existing professional floor LED grids only. Laser landing pools and bass waves retain their original color. Approval pending."},
  {key="raveCreativeEmphasis530",label="EMPHASIS TRIAL",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Lets Laser Emphasis favor an existing laser or supporting musical role during qualified ordinary scenes. SHOW DEFAULT leaves the score unchanged. No new fixtures, hits, movement targets or palette changes. Existing optical weighting and manual locks remain authoritative. Approval pending."},
  {key="raveSyncPause529",label="SYNC MENU PAUSE",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Trial: hold both DJ decks and the show in START and Poke Rave settings menus. Song choices apply on exit. The editor shares the same hold. Review audition requires this trial OFF. Live cues cannot be armed while held. Explicit RAVE or music OFF stops playback. Approval pending."},
  {key="raveMuteCore527",label="MUTE CORE HEADS",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Diagnostic trial. ON mutes the ordinary core moving-head lattice in the ordinary world beam pipeline, including its ray contacts. OFF leaves original show behavior unchanged. Does not mute other families, professional installations, monuments, or separately authored effects. Motors and score remain active. Approval pending."},
  {key="raveMuteWide527",label="MUTE WIDE HEADS",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Diagnostic trial. ON mutes the wide cloud-mounted laser heads in the ordinary world beam pipeline, including its ray contacts. OFF leaves original show behavior unchanged. Does not mute other families, professional installations, monuments, or separately authored effects. Motors and score remain active. Approval pending."},
  {key="raveMuteCloudFan527",label="MUTE CLOUD FANS",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Diagnostic trial. ON mutes the five-head cloud fans in the ordinary world beam pipeline, including its ray contacts. OFF leaves original show behavior unchanged. Does not mute other families, professional installations, monuments, or separately authored effects. Motors and score remain active. Approval pending."},
  {key="raveMuteMapFan527",label="MUTE MAP FANS",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Diagnostic trial. ON mutes the map fan stations (sites 3/4) in the ordinary world beam pipeline, including its ray contacts. OFF leaves original show behavior unchanged. Does not mute other families, professional installations, monuments, or separately authored effects. Motors and score remain active. Approval pending."},
  {key="raveMuteReference527",label="MUTE REFERENCE WINGS",type="choice",default="off",choices={{"OFF","off"},{"ON","on"}},help="Diagnostic trial. ON mutes the map reference wings (sites 1/2) in the ordinary world beam pipeline, including its ray contacts. OFF leaves original show behavior unchanged. Does not mute other families, professional installations, monuments, or separately authored effects. Motors and score remain active. Approval pending."},
  cloneRow("raveIndependentWidth492","TRIAL LASER WIDTH","Experimental ordinary laser core correction. ON separates core width from low brightness in qualified sustained scenes. Perceived brightness may change. OFF keeps established optics. Visual approval pending. Select A to toggle."),
  cloneRow("clouds","CLOUD SYSTEM","Master switch for both RAVE cloud banks. OFF hides both banks; lasers, fog, music and the rest of the show remain active."),
  {key="raveTranceClouds",label="TRANCE CLOUDS",type="choice",default="off",choices={{"OFF","off"},{"RAINBOW PULSE","rainbow_pulse"},{"KALEIDOSCOPE","kaleidoscope"},{"HYPNOTIC SPIRAL","hypnotic_spiral"},{"PRISMATIC WAVES","prismatic_waves"},{"LIQUID RAINBOW","liquid_rainbow"},{"FRACTAL BLOOM","fractal_bloom"},{"CHROMATIC VORTEX","chromatic_vortex"},{"DREAM DRIFT","dream_drift"}},help="OFF preserves authored cloud colors. Other choices animate the COLOR PALETTE of the selected volumetric, blocky, flower, cirrus or equalizer cloud style; cloud shape, volume, placement, weather and bank settings stay unchanged."},
  {key="raveTranceSpeed",label="TRANCE SPEED",type="choice",default="normal",choices={{"NORMAL","normal"},{"FAST","fast"},{"VERY FAST","very_fast"},{"HYPER","hyper"},{"ULTRA","ultra"},{"EXTREME","extreme"},{"WARP","warp"}},help="Shared palette band-travel rate for Trance Clouds on all enabled banks. Normal is the slowest available; Warp is the fastest. Does not alter song tempo, cloud placement or shape."},
  {key="raveCloudDirectorFade",label="CLOUD COLOR FADE",type="choice",default="smart",choices={{"SMART","smart"},{"SMOOTH","smooth"},{"INSTANT","instant"}},help="SMART crossfades Director colors across persistent clouds as songs and musical chapters change. SMOOTH uses longer fades; INSTANT stages rapid changes. The clouds keep their positions and shapes. Named manual color palettes take priority over the Director."},
  {key="cloudBank1Enabled",label="CLOUD BANK 1",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Turns cloud bank 1 on or off without changing cloud bank 2."},
  {key="cloudBankStyle",label="BANK 1 STYLE",type="choice",default="volumetric",choices={{"VOLUMETRIC","volumetric"},{"BLOCKY","blocky"},{"CUMULUS","cumulus"},{"CIRRUS","cirrus"},{"FLOWER","flower"},{"EQ HORIZON","eq_horizon"},{"EQ CATHEDRAL","eq_cathedral"},{"EQ WAVE","eq_wave"}},help="Cloud shape for bank 1. FLOWER creates bold groovy 1970s-style cloud flowers with a large round center and six broad rounded petals. EQ styles turn the entire horizontal rendered cloud bank into a full-footprint 32-band real-time spectrum at 50 Hz."},
  {key="cloudHeight",label="BANK 1 HEIGHT",type="choice",default="raised",choices={{"SKY HIGH","raised"},{"HIGH","original"},{"MEDIUM","lower"},{"LOW","lowest"}},help="Sets bank 1 altitude only. BANK 2 HEIGHT is independent."},
  {key="cloudDensity",label="BANK 1 DENSITY",type="choice",default="normal",choices={{"LOW","low"},{"NORMAL","normal"},{"HIGH","high"},{"VERY HIGH","veryhigh"}},help="Controls how thick/detailed each bank 1 cloud formation is."},
  {key="cloudBank1Amount",label="BANK 1 COVERAGE",type="choice",default="100",choices={{"25 PCT","25"},{"50 PCT","50"},{"75 PCT","75"},{"100 PCT","100"},{"125 PCT","125"},{"150 PCT","150"}},help="Controls how much of bank 1 fills the sky. DENSITY controls body thickness; COVERAGE controls how many formations are present."},
  {key="cloudBank1Scale",label="BANK 1 SIZE",type="choice",default="100",choices={{"60 PCT","60"},{"80 PCT","80"},{"100 PCT","100"},{"125 PCT","125"},{"150 PCT","150"}},help="Physical size of bank 1 cloud formations."},
  {key="raveCloudPalette",label="BANK 1 COLORS",type="choice",default="authored",choices={{"SHOW DEFAULT","authored"},{"PASTEL FLOW","pastel_flow"},{"WHITE","white"},{"MONOCHROME","mono"},{"SUNSET","sunset"},{"ULTRAVIOLET","ultraviolet"},{"SYNTHWAVE","synthwave"},{"CYBERPUNK","cyberpunk"},{"NEON NIGHTS","neon_nights"},{"OCEAN","ocean"},{"ICE","ice"},{"AURORA","aurora"},{"FOREST","forest"},{"TOXIC","toxic"},{"FIRE","fire"},{"ROSE GOLD","rose_gold"},{"CANDY","candy"},{"COSMIC","cosmic"},{"TROPICAL","tropical"},{"LAVENDER","lavender"}},help="SHOW DEFAULT follows the Director palette on each song and musical chapter, including mid-song changes. A named color palette is a manual override until you select SHOW DEFAULT again. TRANCE CLOUDS animate whichever palette is selected. Each bank keeps its own shape and density."},
  {key="raveCloudPaletteSpeed",label="BANK 1 COLOR RATE",type="choice",default="normal",choices={{"SLOW","slow"},{"NORMAL","normal"},{"FAST","fast"},{"HYPER","hyper"}},help="How quickly an animated bank 1 color pattern travels."},
  {key="cloudBank1Brightness",label="BANK 1 BRIGHTNESS",type="choice",default="100",choices={{"50 PCT","50"},{"75 PCT","75"},{"100 PCT","100"},{"125 PCT","125"},{"150 PCT","150"}},help="Brightness of bank 1 only."},
  {key="cloudBank1Spread",label="BANK 1 SPREAD",type="choice",default="normal",choices={{"TIGHT","tight"},{"NORMAL","normal"},{"WIDE","wide"},{"WORLD","world"}},help="How widely bank 1 formations spread around the world anchor."},
  {key="raveCloudLight",label="BANK 1 LIGHTING",type="choice",default="authored",choices={{"OFF","off"},{"SUBTLE","subtle"},{"SHOW DEFAULT","authored"},{"STRONG","strong"}},help="How strongly show lighting illuminates bank 1."},
  {key="raveEqResponse",label="BANK 1 EQ SPEED",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"SMOOTH","smooth"},{"BALANCED","balanced"},{"PUNCHY","punchy"}},help="How quickly bank 1 EQ reacts to the measured 32-band spectrum. All modes are fast; PUNCHY is nearly immediate while SMOOTH keeps a short readable decay."},
  {key="raveEqHeight",label="BANK 1 EQ HEIGHT",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"LOW","low"},{"NORMAL","normal"},{"TALL","tall"},{"MASSIVE","massive"}},help="Controls how strongly the flat bank-1 EQ surface lifts and pulses with band energy. It does not rotate the equalizer upright."},
  {key="cloudBank2Enabled",label="CLOUD BANK 2",type="choice",default="off",choices={{"ON","on"},{"OFF","off"}},help="Turns cloud bank 2 on or off without changing cloud bank 1."},
  {key="cloudBank2Style",label="BANK 2 STYLE",type="choice",default="volumetric",choices={{"VOLUMETRIC","volumetric"},{"BLOCKY","blocky"},{"CUMULUS","cumulus"},{"CIRRUS","cirrus"},{"FLOWER","flower"},{"EQ HORIZON","eq_horizon"},{"EQ CATHEDRAL","eq_cathedral"},{"EQ WAVE","eq_wave"}},help="Cloud shape for bank 2, independent from bank 1. FLOWER creates bold groovy 1970s-style cloud flowers with a large round center and six broad rounded petals. EQ styles turn the entire horizontal rendered cloud bank into a full-footprint 32-band real-time spectrum at 50 Hz."},
  {key="cloudBank2Height",label="BANK 2 HEIGHT",type="choice",default="high",choices={{"SKY HIGH","upper"},{"HIGH","high"},{"MEDIUM","mid"},{"LOW","low"}},help="Sets bank 2 altitude only. BANK 1 HEIGHT is independent."},
  {key="cloudBank2Density",label="BANK 2 DENSITY",type="choice",default="normal",choices={{"LOW","low"},{"NORMAL","normal"},{"HIGH","high"},{"VERY HIGH","veryhigh"}},help="Controls how thick/detailed each bank 2 cloud formation is."},
  {key="cloudBank2Amount",label="BANK 2 COVERAGE",type="choice",default="50",choices={{"25 PCT","25"},{"50 PCT","50"},{"75 PCT","75"},{"100 PCT","100"},{"125 PCT","125"},{"150 PCT","150"}},help="Controls how much of bank 2 fills the sky. DENSITY controls body thickness; COVERAGE controls how many formations are present."},
  {key="cloudBank2Scale",label="BANK 2 SIZE",type="choice",default="100",choices={{"60 PCT","60"},{"80 PCT","80"},{"100 PCT","100"},{"125 PCT","125"},{"150 PCT","150"}},help="Physical size of bank 2 cloud formations."},
  {key="cloudBank2Palette",label="BANK 2 COLORS",type="choice",default="authored",choices={{"SHOW DEFAULT","authored"},{"PASTEL FLOW","pastel_flow"},{"WHITE","white"},{"MONOCHROME","mono"},{"SUNSET","sunset"},{"ULTRAVIOLET","ultraviolet"},{"SYNTHWAVE","synthwave"},{"CYBERPUNK","cyberpunk"},{"NEON NIGHTS","neon_nights"},{"OCEAN","ocean"},{"ICE","ice"},{"AURORA","aurora"},{"FOREST","forest"},{"TOXIC","toxic"},{"FIRE","fire"},{"ROSE GOLD","rose_gold"},{"CANDY","candy"},{"COSMIC","cosmic"},{"TROPICAL","tropical"},{"LAVENDER","lavender"}},help="SHOW DEFAULT follows the Director palette on each song and musical chapter, including mid-song changes. A named color palette is a manual override until you select SHOW DEFAULT again. TRANCE CLOUDS animate whichever palette is selected. Each bank keeps its own shape and density."},
  {key="cloudBank2PaletteSpeed",label="BANK 2 COLOR RATE",type="choice",default="normal",choices={{"SLOW","slow"},{"NORMAL","normal"},{"FAST","fast"},{"HYPER","hyper"}},help="How quickly an animated bank 2 color pattern travels."},
  {key="cloudBank2Brightness",label="BANK 2 BRIGHTNESS",type="choice",default="100",choices={{"50 PCT","50"},{"75 PCT","75"},{"100 PCT","100"},{"125 PCT","125"},{"150 PCT","150"}},help="Brightness of bank 2 only."},
  {key="cloudBank2Spread",label="BANK 2 SPREAD",type="choice",default="normal",choices={{"TIGHT","tight"},{"NORMAL","normal"},{"WIDE","wide"},{"WORLD","world"}},help="How widely bank 2 formations spread around the world anchor."},
  {key="cloudBank2Light",label="BANK 2 LIGHTING",type="choice",default="authored",choices={{"OFF","off"},{"SUBTLE","subtle"},{"SHOW DEFAULT","authored"},{"STRONG","strong"}},help="How strongly show lighting illuminates bank 2."},
  {key="cloudBank2EqResponse",label="BANK 2 EQ SPEED",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"SMOOTH","smooth"},{"BALANCED","balanced"},{"PUNCHY","punchy"}},help="How quickly bank 2 EQ reacts to the measured 32-band spectrum. All modes are fast; PUNCHY is nearly immediate while SMOOTH keeps a short readable decay."},
  {key="cloudBank2EqHeight",label="BANK 2 EQ HEIGHT",type="choice",default="director",choices={{"DIRECTOR CONTROLLED","director"},{"LOW","low"},{"NORMAL","normal"},{"TALL","tall"},{"MASSIVE","massive"}},help="Controls how strongly the flat bank-2 EQ surface lifts and pulses with band energy. It does not rotate the equalizer upright."},
  {key="raveWorldTourProfile",label="SHOW PRESET",type="choice",default="current",choices={{"CURRENT SETTINGS","current"},{"HUGE FESTIVAL","huge_festival"},{"DARK WAREHOUSE","dark_warehouse"},{"NEON TRANCE","neon_trance"},{"HEAVY BASS","heavy_bass"},{"MINIMAL CLUB","minimal_club"},{"PERFORMANCE MODE","performance_mode"},{"PHONE SAVER","phone_saver"}},help="Loads a production/venue preset, never replacing your chosen SHOW PERSONALITY, motion grammar or colors. CURRENT SETTINGS restores non-creative settings from before the preset. PHONE SAVER is a low-end phone friendly preset that preserves the World Tour structure while trimming the heaviest cloud/projection/reflection work. Saved custom slots are handled through CUSTOM PRESETS so an empty slot can never look like a working preset."},
  {key="raveProfilePerformance",label="PRESET GRAPHICS",type="choice",default="keep",choices={{"KEEP MY SETTINGS","keep"},{"USE PRESET","follow"}},help="Controls whether SHOW PRESET can change graphics and performance options. KEEP MY SETTINGS changes only the show. USE PRESET also allows the selected preset to change graphics quality, target FPS, reflections, show range, texture detail, background rate and max particles."},
  {key="raveProfileAction",label="CUSTOM VENUE PRESETS",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"SAVE PRESET 1","save_1"},{"LOAD PRESET 1","load_1"},{"SAVE PRESET 2","save_2"},{"LOAD PRESET 2","load_2"},{"SAVE PRESET 3","save_3"},{"LOAD PRESET 3","load_3"},{"REGENERATE SONG SHOW","regenerate"},{"RESET SONG TO AUTO","reset_auto"}},help="Save or load three venue presets: show scale, fixture count, monument widths and HUD. Graphics are optional. Director, musical gains, safety and manual effect settings are not overwritten. Regenerate or reset the current automatic song show separately."},
  {key="raveWorldTourHUD",label="SHOW INFO HUD",type="choice",default="minimal",choices={{"OFF","off"},{"MINIMAL","minimal"},{"SMART","smart"},{"EXPANDED","expanded"}},help="Controls the on-screen show-information display. MINIMAL shows song/time/section. SMART adds the most useful changing item—drop/transition/finale/active structure—without expanding the full panel. EXPANDED adds complete show, venue, profile and performance context."},
  {key="raveHistoryFilter",label="HISTORY LIST",type="choice",default="recent",choices={{"RECENTLY PLAYED","recent"},{"MOST PLAYED","most_played"},{"FAVORITES","favorites"},{"SIGNATURE SHOWS","signatures"},{"CUSTOM SHOWS","custom"}},help="Chooses which saved show-history list HISTORY CONTROLS browses. History keeps play count, favorite status, signature-show information, show personality and preset data across sessions."},
  {key="raveHistoryAction",label="HISTORY CONTROLS",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"PREVIOUS SHOW","previous"},{"NEXT SHOW","next"},{"TOGGLE FAVORITE","favorite"},{"REPLAY SELECTED SHOW","replay"}},help="Controls the selected HISTORY LIST. Move between saved shows, toggle the favorite flag, or replay the selected song and show."},
  {key="raveDiagnostics",label="SHOW DEBUG INFO",type="choice",default="off",choices={{"OFF","off"},{"SUMMARY","summary"},{"PERFORMANCE","performance"},{"EVENT INSPECTOR","events"},{"FULL INSPECTOR","deep"},{"MUSIC MONITOR","listening"}},help="Music Monitor shows lead, bass, drum and air evidence with the current motion and lighting. Developer overlay with song clock, beat/bar structure, semantic signal channels, spectacle budgets, director, fixture/laser/environment counts, authored/preset state, analysis confidence, active structure, performance budgets/culling, map-transition telemetry and live World Show Event identities/coordinates."},
  {key="raveQADebugDraw",label="WORLD DEBUG VIEW",type="choice",default="off",choices={{"OFF","off"},{"EVENT IDS","event_ids"},{"WORLD COORDS","world_coords"},{"FIXTURE BOUNDS","fixture_bounds"},{"ALL","all"}},help="Development-only World Tour telemetry. EVENT IDS and WORLD COORDS inspect live persistent events. FIXTURE BOUNDS shows the exact renderer-reported primary-rig local bounds/radius and owning World Show Event without drawing fake geometry."},
  {key="raveQAAction",label="QA COMMAND",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"FREEZE SHOW","freeze"},{"RESUME SHOW","resume"},{"NEXT EFFECT","next_effect"},{"PREVIOUS EFFECT","previous_effect"},{"NEXT EVENT ID","next_event"},{"PREVIOUS EVENT ID","previous_event"},{"SHOW EVENT IDS","show_event_ids"},{"SHOW WORLD COORDINATES","show_world_coords"},{"SHOW FIXTURE BOUNDS","show_fixture_bounds"},{"SHOW ALL DEBUG","show_all_debug"},{"HIDE WORLD DEBUG","hide_world_debug"},{"NEXT DIRECTOR","next_director"},{"NEXT VENUE","next_venue"},{"CLEAR VENUE OVERRIDE","clear_venue"},{"NEXT CLOUD TYPE","next_cloud"},{"NEXT FOG LEVEL","next_fog"},{"NEXT SHOW COLOR","next_color"},{"NEXT REFLECTION DETAIL","next_reflection"},{"NEXT GRAPHICS QUALITY","next_quality"},{"FORCE BUILD","force_build"},{"FORCE BREAKDOWN","force_breakdown"},{"FORCE DROP","force_drop"},{"TRIGGER HEADLINE","headline"}},help="Development QA controls. Freeze/resume the show; step real rendered effect families and event IDs; expose event IDs, world coordinates and exact fixture-bound telemetry; cycle director, venue, clouds, fog, color, reflections and quality; or force musical presentation states without changing gameplay state or RNG."},
  {key="raveResetAction",label="RESET CATEGORY",type="choice",default="ready",transient=true,choices={{"NO ACTION","ready"},{"RESET MUSIC","music"},{"RESET SHOW","show"},{"RESET ATMOSPHERE","atmosphere"},{"RESET PERFORMANCE","performance"},{"RESET TRIALS","experimental"}},help="Resets only the selected group to its fresh-install defaults. Other settings, linked Player Music, My Beats and saved files are left alone."},
  {key="ravePlaybackPanel",label="MUSIC CONTROLS",type="choice",default="always",choices={{"ALWAYS","always"},{"WIDESCREEN ONLY","wide"},{"OFF","off"}},help="Controls the compact Previous, Pause, Next, Shuffle and Repeat buttons. ALWAYS shows them in the world and battles, WIDESCREEN ONLY shows them outside the 4:3 playfield, and OFF hides them."},
  {key="ravePlaybackLayout",label="CONTROLS LAYOUT",type="choice",default="vertical",choices={{"VERTICAL","vertical"},{"HORIZONTAL","horizontal"}},help="Choose the familiar two-row transport controls or a single horizontal row with all five buttons. Changes layout and hitboxes together; all playback actions are unchanged."},
  {key="raveStartupWarning",label="FLASH WARNING",type="choice",default="on",choices={{"ON","on"},{"OFF","off"}},help="Controls the flashing-light/photosensitivity warning shown on a true cold boot before the opening movie. ON shows the warning; OFF skips it on future cold boots."},
  cloneRow("pauseMenuWeather","PAUSE EFFECTS","Controls Poke Rave visuals while pause menus are open. ANIMATED keeps the show moving. FROZEN holds visual updates only. The soundtrack and source clock may keep advancing; resuming can jump to the current song position. To pause the music too, enable Sync Menu Pause in Music and DJ."),
  cloneRow("quality","GRAPHICS QUALITY","Sets the overall visual-quality/performance level for Poke Rave. AUTO adjusts detail automatically and is recommended for most players; manual levels stay fixed."),
  cloneRow("effectDistance","SHOW RANGE","Controls how far Poke Rave effects extend through the 3D world. FULL WORLD uses the entire voxel render radius; MEDIUM, NEAR and MINIMUM progressively shorten large cloud, fog and laser effects for performance."),
  cloneRow("autoPerformance","AUTO PERFORMANCE","Used only when GRAPHICS QUALITY is AUTO. BALANCED changes detail gradually, FAST RESPONSE reduces workload sooner on weaker hardware, and OFF stops automatic quality changes."),
  cloneRow("performanceTarget","TARGET FRAME RATE","Sets the FPS goal used by AUTO PERFORMANCE. Lower targets allow more visual detail before the mod reduces workload. This never changes game speed or music timing."),
  cloneRow("textureDetail","TEXTURE DETAIL","Controls generated texture detail for shared atmosphere effects. FOLLOW QUALITY is recommended; lower tiers reduce memory and texture-processing cost."),
  cloneRow("reflectionDetail","REFLECTION DETAIL","Controls how much reflection detail compatible water and show surfaces render. FOLLOW QUALITY lets GRAPHICS QUALITY decide; SIMPLE uses the least processing."),
  cloneRow("simulationDetail","BACKGROUND RATE","Controls how often distant/background show calculations update. Lower levels reduce CPU use while keeping nearby effects responsive."),
  cloneRow("particleCap","MAX PARTICLES","Sets an optional maximum number of live particles after GRAPHICS QUALITY rules are applied. FOLLOW QUALITY uses only the quality-tier budget; numbered choices add a hard ceiling."),

}

for _,effect in ipairs(V.require('DirectorEffectPacks').entries) do
  Settings.SCHEMA[#Settings.SCHEMA+1]={key='ravePro_'..effect.id,label=effect.title,type='choice',
    default=effect.defaultOn and 'on' or 'off',choices={{'OFF','off'},{'ON','on'}},help=effect.help}
end

-- Pass1114: every new spectacle owns a persistent independent opt-in.
for _,effect in ipairs(V.require('DirectorSpectacle564').entries) do
  Settings.SCHEMA[#Settings.SCHEMA+1]={key=effect.key,label=effect.label,type='choice',default='off',choices={{'OFF','off'},{'ON','on'}},help=effect.help}
end
Settings.SCHEMA[#Settings.SCHEMA+1]={key=V.require('DirectorSpectacle564').sequenceKey,label='DROP MULTI-STAGE',type='choice',default='off',choices={{'OFF','off'},{'ON','on'}},help='When ON, selected climaxes can sequence two complementary enabled effects on the same confirmed arrival clock. OFF chooses one new spectacle at a time. No added beat triggers or flashes. Approval pending.'}
Settings.SCHEMA[#Settings.SCHEMA+1]={key='raveLegacyFestivalStreaks564',label='LEGACY FX STREAKS',type='choice',default='on',choices={{'OFF','off'},{'ON','on'}},help='Controls older spark, confetti, streamer and meteor laser-like festival streaks separately from the new physical effect trials. OFF removes those older streaks. Default ON preserves previous shows.'}

-- Pass1159. Approved controls keep saved IDs, explicit toggles and shipped defaults.
Settings.APPROVED_ORDER607={"raveMajorSteam561","raveMajorWave562","ravePayoffContrast563","raveSupportDialogue537","raveFamilyColor531","raveColorStory534","raveCoreColor531","raveWideColor531","raveCloudFanColor531","raveMapFanColor531","raveReferenceColor531","raveCloud1Color533","raveCloud2Color533","raveFogColor532","raveVenueGoboColor532","raveProColor532","raveFloorLedColor532","raveCreativeEmphasis530","raveSyncPause529","raveMuteCore527","raveMuteWide527","raveMuteCloudFan527","raveMuteMapFan527","raveMuteReference527","raveEnsembleFormation491","raveIndependentWidth492","raveCombinedMotion525","raveAtmosphereNarrative526","raveProCount526",
  "ravePro_spatial_pixel_tubes","raveProPixelTubeLook"}
Settings.APPROVED_TYPES607={raveMajorSteam561='switch',raveMajorWave562='switch',ravePayoffContrast563='switch',raveSupportDialogue537='switch',raveFamilyColor531='switch',raveColorStory534='switch',raveCoreColor531='dependent',raveWideColor531='dependent',raveCloudFanColor531='dependent',raveMapFanColor531='dependent',raveReferenceColor531='dependent',raveCloud1Color533='dependent',raveCloud2Color533='dependent',raveFogColor532='dependent',raveVenueGoboColor532='dependent',raveProColor532='dependent',raveFloorLedColor532='dependent',raveCreativeEmphasis530='switch',raveSyncPause529='switch',raveMuteCore527='switch',raveMuteWide527='switch',raveMuteCloudFan527='switch',raveMuteMapFan527='switch',raveMuteReference527='switch',raveEnsembleFormation491='switch',raveIndependentWidth492='switch',raveCombinedMotion525='switch',raveAtmosphereNarrative526='switch',raveProCount526='switch',
  ravePro_spatial_pixel_tubes='switch',raveProPixelTubeLook='dependent'}
-- Include the bundled optional installations.
for _,effect in ipairs(V.require('DirectorEffectPacks').entries) do
  if not effect.defaultOn then
    local key='ravePro_'..effect.id
    Settings.APPROVED_ORDER607[#Settings.APPROVED_ORDER607+1]=key
    Settings.APPROVED_TYPES607[key]='switch'
  end
end
for _,effect in ipairs(V.require('DirectorSpectacle564').entries) do
  Settings.APPROVED_ORDER607[#Settings.APPROVED_ORDER607+1]=effect.key;Settings.APPROVED_TYPES607[effect.key]='switch'
end
Settings.APPROVED_ORDER607[#Settings.APPROVED_ORDER607+1]=V.require('DirectorSpectacle564').sequenceKey
Settings.APPROVED_TYPES607[V.require('DirectorSpectacle564').sequenceKey]='switch'
for _,row in ipairs(Settings.SCHEMA) do
  row.showControl607=Settings.APPROVED_TYPES607[row.key]
  if row.showControl607=='switch' then
    assert(row.default=='off','Unexpected show switch default '..row.key)
    local names={ravePro_pack_counterpoint_canopy='COUNTERPOINT FAN',
     raveSupportDialogue537='SUPPORT DIALOGUE',raveCreativeEmphasis530='LEAD EXCHANGE',
     raveEnsembleFormation491='BEAM FORMATIONS',raveIndependentWidth492='INDEPENDENT WIDTH',
     raveProCount526='ADAPTIVE PRO COUNT',raveAtmosphereNarrative526='ATMOSPHERE STORY'}
    row.label=names[row.key] or row.label:gsub('TRIAL ',''):gsub(' TRIAL','')
  end
end

-- Pass1157. The same player guide feeds host options and SELECT help.
-- Keep scope local so the loader, tick and render paths retain no guide tables.
do
 local text={
  ravePayoffContrast563="Try on busy builds. In the last 1.65s, support fades around two or more lit focal beams. It returns at the hit. Needs Director lasers and standard safety. Cannot brighten a weak drop.",
  raveSupportDialogue537="Try first on long grooves. Two or three support roles trade focus. Use Show Default laser emphasis. Color Story can join. A lead swap, laser mute or safety limit can block the exchange.",
  raveCreativeEmphasis530="A laser role can trade places with another lead. Set Laser Emphasis to Dominant or Accents. Show Default adds nothing here. A swap takes priority over Dialogue.",
  raveEnsembleFormation491="Adds fans, arches and braids to some backing beams. The song usually sets their path first. Most useful when there is no scored move. Use Director lasers.",
  raveIndependentWidth492="Try if steady Director lasers get too thin. Very dim lines can widen up to 12 times and look brighter. Leave off if nearby lines blend together.",
  raveCombinedMotion525="With Legacy Light Motion on Low or High, some main beams can follow the phrase. No change on Show Default. Does not restore the full group choreography.",
  raveAtmosphereNarrative526="With a fixed Laser Pattern in a Director show, soften cloud, fog and world light. Needs automatic lighting and storytelling. No added effect with Director Controlled lasers.",
  raveProCount526="Reduce busy scenes. Can halve selected searchlights, silhouettes and wall lights. Needs Director lasers and medium or high Pro Lights. Use Light Count 75 or 100 pct, or Follow with Classic size.",
  raveFamilyColor531="Enables color choices for steady passages with Director lasers. Try Color Story with all rows on Director, or Core Primary and Wide Secondary. Alone it changes no colors.",
  raveColorStory534="Needs Family Color on. Try Director on Core, Pro, Floor LED and Fog. The lead and support share a color pair. Picking either color by hand can cancel the pair. A saves your choice even if inactive.",
  ravePro_spatial_pixel_tubes="Four banks of lit columns at a suitable venue. Needs Pro Lights. Works with lasers off. Competes for space with other rigs. Try Weave first.",
  raveProPixelTubeLook="Needs active Pixel Tubes. Weave alternates banks. Cascade climbs faster. Aurora drifts slowly. Changes movement only.",
  ravePro_pack_counterpoint_canopy="Four overhead banks answer selected open and returning phrases. Needs Director lasers and medium or high Pro Lights. Other rigs can take the available space.",
  ravePro_pack_tidal_arches="Slow arcs move in an eight beat wave. Try for quieter passages. Needs Pro Lights and lasers. Shares space with other rigs at all quality levels.",
  raveSpectacleSequence564="Optional second effect. Pick a ground and a sky effect. Ground goes first on select outdoor peaks lasting at least 1.15s. Underground uses one. No effect by itself.",
  raveMajorSteam561="Vertical mist on selected outdoor drops. Replaces old CO2 streaks even when idle. Steam and Wave alone can pair on some peaks without Multi-Stage, except in Cinematic and Underground.",
  raveMajorWave562="Low mist spreads over open ground on selected outdoor drops. Competes with Terrain Energy. Try alone or with Steam. They can pair without Multi-Stage on some peaks.",
  raveSyncPause529="Hold both decks and the show in START or Rave settings. Frozen pauses visuals alone. Song changes apply on exit. Poke DAW also holds playback. Turn off for review auditions. No live hits while held."
 }
 local colors={
  raveCoreColor531="Main shafts. A manual color can cancel a beam-led Color Story.",
  raveWideColor531="Wide beams. Try Secondary for contrast. The Story pair stays free.",
  raveCloudFanColor531="Beams from cloud fans. Cloud bodies have separate controls.",
  raveMapFanColor531="Fan beams at map sites 3 and 4. Wings use separate sites.",
  raveReferenceColor531="Reference wings at map sites 1 and 2. Leaves map fans alone.",
  raveCloud1Color533="First cloud layer. Turn its bank on. Named palettes and Trance can take priority.",
  raveCloud2Color533="Second cloud layer. Needs Bank 2 on. Can echo Color Story when Bank 1 is busy.",
  raveFogColor532="Ambient fog only. Scattered light keeps its beam color. Can override Color Story.",
  raveVenueGoboColor532="Venue light patterns. Can add texture to a Color Story. Leaves custom patterns alone.",
  raveProColor532="Steady Pro lights. Excludes tubes, packs, strobes and white accents. Can override Color Story.",
  raveFloorLedColor532="Pro floor grid only. Leaves bass waves alone. Can override Color Story."
 }
 for key,note in pairs(colors)do text[key]=note.." Needs Family Color and lasers on. Director allows automatic color." end
 local mute={
  raveMuteCore527="main moving beams",raveMuteWide527="wide beams",
  raveMuteCloudFan527="cloud fans",raveMuteMapFan527="map fans at sites 3 and 4",
  raveMuteReference527="wings at sites 1 and 2"
 }
 for key,part in pairs(mute)do
  text[key]="Test only. Hides "..part.." and contacts. Motors still move. Any mute can block Dialogue, lead swaps and cloud fan support. Leave off for shows."
 end
 local look={
  flame="Tall fire and embers.",fireworks="Rising shells burst into blooms.",
  sparks="Gold sparks shoot up and cool.",waterfall="A falling sheet of sparks.",
  comets="Fast trails arc across the sky.",terrain="Color spreads over the ground. Competes with Pressure Wave.",
  confetti="Short bursts of colored paper.",streamers="Long twisting ribbons.",
  water="Lit arcs of water and spray.",curtain="Patterns on sheets of water.",
  sphere="A bright core in a growing shell.",gravity="Soft specks drift upward.",
  fracture="Branches split across the sky.",plasma="Twisting glowing ribbons.",
  swarm="Lights form a ring then a ball.",vortex="A spiral rises and widens.",
  aurora="Broad waves of sky color.",crystal="Turning shards. Try alone to see this rare pick.",
  portal="A turning ring around a spiral.",celestial="Layers of stars bloom outward."
 }
 local replaces={fireworks="meteor",comets="meteor",sparks="spark",waterfall="spark",confetti="confetti",streamers="confetti"}
 for _,e in ipairs(V.require('DirectorSpectacle564').entries)do
  if look[e.id] then
   local old=replaces[e.id]
   text[e.key]=look[e.id].." "..(e.layer=="ground" and "Ground" or "Sky").." choice for selected outdoor drops or peaks."..
    (old and " Replaces old "..old.." streaks even when idle." or " Works alone. Other effects compete for the same moment.")
  end
 end
 for _,row in ipairs(Settings.SCHEMA)do
  if row.showControl607 and text[row.key] then row.help=text[row.key] end
  if row.help then
   row.help=row.help:gsub('Experimental Settings','Show options'):gsub('EXPERIMENTAL SETTINGS','SHOW OPTIONS')
    :gsub('Combined Motion Trial','Combined Motion'):gsub('trial','option'):gsub('Trial','Option')
  end
 end
end

-- 1.1.32 default policy: when a player-facing control offers an explicit
-- AUTHORED choice, that is the canonical fresh-install/reset value. Keeping
-- this schema-driven means new authored controls inherit the same rule instead
-- of silently defaulting to a manual override later.
for _,row in ipairs(Settings.SCHEMA) do
  for _,choice in ipairs(row.choices or {}) do
    if tostring(choice[2] or ""):lower()=="authored" then
      row.default=choice[2]
      break
    end
  end
end

-- 2.0.32 smart-default policy. Every persistent player setting is explicit so
-- fresh installs, RESET SETTINGS, and future schema edits all converge on one
-- predictable setup. Prefer AUTHORED / AUTO / FOLLOW choices whenever they
-- exist; otherwise use the intended middle/best-looking production value.
local SMART_DEFAULTS={
  raveEnabled="on",sfx="medium",raveMusic="100",raveCatalog="current",raveSong="shuffle",
  raveShowType="director",raveSetBuilder="smart",raveSetJourney="balanced",raveGenreFocus="all",raveTransitions="dj_auto",
  raveDirector="chaos",raveMasterLevel="100",raveRealism="realistic",raveMusicLightSync="full",
  raveBassVisuals="director",raveBassWaveShape="rings",raveBassReach="world",raveDropImpact="authored",raveMovementEnergy="authored",
  raveBlackoutStyle="authored",ravePaletteMode="authored",raveFlashSafety="standard",raveColorVision="standard",
  raveWhiteAccents="authored",raveDirectorStrobeColor="show",raveFixtureDensity="auto",raveStrobe="full",raveFullScreenStrobe="off",raveFocalSpectacles="director",raveLaserRole="authored",
  raveLasers="100",raveStructureBrightness="100",raveMonumentCoreWidth="100",raveMonumentHaloWidth="100",raveLaserCoreWidth="100",raveLaserHaloWidth="100",raveGoboAnimation="director",raveNpcBounce="on",raveIndoorLasers="on",raveBattleShow="full",raveLaserPattern="mixed",raveBeamWidth="standard",
  raveFloorLights="max",raveEnvironmentLight="authored",raveFog="200",raveFogShape="blanket",raveFogHeight="150",raveReactiveFog="director",clouds="on",raveTranceClouds="off",raveTranceSpeed="normal",raveCloudDirectorFade="smart",
  cloudBank1Enabled="on",cloudBankStyle="volumetric",cloudHeight="raised",cloudDensity="normal",cloudBank1Amount="100",cloudBank1Scale="100",raveCloudPalette="authored",raveCloudPaletteSpeed="normal",cloudBank1Brightness="100",cloudBank1Spread="normal",raveEqResponse="director",raveEqHeight="director",raveCloudLight="authored",
  cloudBank2Enabled="off",cloudBank2Style="volumetric",cloudBank2Height="high",cloudBank2Density="normal",cloudBank2Amount="50",cloudBank2Scale="100",cloudBank2Palette="authored",cloudBank2PaletteSpeed="normal",cloudBank2Brightness="100",cloudBank2Spread="normal",cloudBank2Light="authored",cloudBank2EqResponse="director",cloudBank2EqHeight="director",
  raveWorldTourProfile="current",raveProfilePerformance="keep",
  raveWorldTourHUD="minimal",raveHistoryFilter="recent",raveDiagnostics="off",raveQADebugDraw="off",
  ravePlaybackPanel="always",ravePlaybackLayout="vertical",raveStartupWarning="on",pauseMenuWeather="animated",quality="auto",effectDistance="far",
  autoPerformance="balanced",performanceTarget="60",textureDetail="full",reflectionDetail="quality",
  simulationDetail="full",particleCap="tier",
}
for _,row in ipairs(Settings.SCHEMA) do
  local wanted=SMART_DEFAULTS[row.key]
  if wanted~=nil and not row.transient then
    for _,choice in ipairs(row.choices or {}) do
      if tostring(choice[2])==tostring(wanted) then row.default=choice[2];break end
    end
  end
end

-- The native Pokemon-style font used by the in-game options UI does not
-- contain several punctuation glyphs. Keep internal values untouched, but make
-- every player-facing label/value/help string safe before Settings.define()
-- publishes it to either the host options UI or Poke Rave's categorized menu.
local function fontSafeText(text)
  if type(text)~="string" then return text end
  text=text:gsub("—","-"):gsub("–","-")
  text=text:gsub("&"," AND "):gsub("%%"," PCT "):gsub("_"," "):gsub("%+"," PLUS ")
  text=text:gsub("%s+"," "):gsub("%s+([,%.:;/%-])","%1")
  return text
end
local function makePlayerFacingTextFontSafe()
  for _,row in ipairs(Settings.SCHEMA or {}) do
    row.label=fontSafeText(row.label);row.help=fontSafeText(row.help)
    for _,choice in ipairs(row.choices or {}) do choice[1]=fontSafeText(choice[1]) end
  end
  for _,group in ipairs(Settings.GROUPS or {}) do
    group.label=fontSafeText(group.label);group.help=fontSafeText(group.help)
    for _,action in ipairs(group.actions or {}) do
      action.label=fontSafeText(action.label);action.help=fontSafeText(action.help)
      if type(action.value)=="string" then action.value=fontSafeText(action.value) end
    end
  end
end

local QUICK_SETUPS={
  recommended={
    raveDirector="headliner",raveMasterLevel="100",raveRealism="realistic",raveMusicLightSync="full",
    raveBassVisuals="full",raveBassWaveShape="rings",raveBassReach="world",raveDropImpact="authored",raveMovementEnergy="authored",
    raveBlackoutStyle="authored",ravePaletteMode="authored",raveWhiteAccents="authored",raveFixtureDensity="auto",
    raveStrobe="full",raveLaserRole="authored",raveLasers="100",raveStructureBrightness="100",raveMonumentCoreWidth="100",raveMonumentHaloWidth="100",raveLaserCoreWidth="100",raveLaserHaloWidth="100",raveGoboAnimation="musical",raveIndoorLasers="on",raveBattleShow="full",
    raveLaserPattern="mixed",raveBeamWidth="standard",raveFloorLights="full",raveEnvironmentLight="authored",
    raveFog="100",raveFogShape="volumes",raveFogHeight="100",raveReactiveFog="300",clouds="on",raveTranceClouds="off",raveTranceSpeed="normal",raveCloudDirectorFade="smart",cloudBankStyle="eq_horizon",raveEqResponse="balanced",
    raveEqHeight="normal",raveCloudLight="authored",cloudDensity="normal",cloudHeight="raised",quality="auto",
    effectDistance="far",autoPerformance="balanced",performanceTarget="60",textureDetail="quality",
    reflectionDetail="quality",simulationDetail="quality",particleCap="tier",raveFlashSafety="standard",
  },
  authored={
    raveDirector="headliner",raveMasterLevel="100",raveRealism="realistic",raveMusicLightSync="full",
    raveBassVisuals="full",raveBassWaveShape="rings",raveBassReach="festival",raveDropImpact="authored",raveMovementEnergy="authored",
    raveBlackoutStyle="authored",ravePaletteMode="authored",raveWhiteAccents="authored",raveFixtureDensity="auto",
    raveStrobe="full",raveLaserRole="authored",raveLasers="100",raveLaserPattern="mixed",raveBeamWidth="standard",
    raveFloorLights="full",raveEnvironmentLight="authored",raveFog="100",raveFogShape="volumes",raveFogHeight="100",raveReactiveFog="300",clouds="on",raveTranceClouds="off",raveTranceSpeed="normal",raveCloudDirectorFade="smart",
    cloudBankStyle="volumetric",raveCloudLight="authored",cloudDensity="normal",cloudHeight="raised",
  },
  reactive={
    raveDirector="headliner",raveMasterLevel="100",raveRealism="realistic",raveMusicLightSync="full",
    raveBassVisuals="full",raveBassWaveShape="rings",raveBassReach="festival",raveDropImpact="authored",raveMovementEnergy="authored",
    raveBlackoutStyle="authored",ravePaletteMode="authored",raveWhiteAccents="authored",raveFixtureDensity="auto",
    raveStrobe="full",raveLaserRole="authored",raveLasers="100",raveLaserPattern="mixed",raveBeamWidth="standard",
    raveFloorLights="full",raveEnvironmentLight="authored",raveFog="100",raveFogShape="volumes",raveFogHeight="100",raveReactiveFog="350",clouds="on",
    cloudBankStyle="eq_horizon",raveEqResponse="punchy",raveEqHeight="tall",raveCloudLight="authored",
    cloudDensity="normal",cloudHeight="raised",
  },
  festival={
    raveDirector="headliner",raveMasterLevel="125",raveRealism="super",raveMusicLightSync="full",
    raveBassVisuals="massive",raveBassWaveShape="rings",raveBassReach="world",raveDropImpact="big",raveMovementEnergy="high",
    raveBlackoutStyle="deep",ravePaletteMode="authored",raveWhiteAccents="strong",raveFixtureDensity="125",
    raveStrobe="full",raveLaserRole="dominant",raveLasers="125",raveLaserPattern="mixed",raveBeamWidth="wide",
    raveFloorLights="max",raveEnvironmentLight="strong",raveFog="150",raveFogShape="volumes",raveFogHeight="100",raveReactiveFog="400",clouds="on",
    cloudBankStyle="eq_cathedral",raveEqResponse="balanced",raveEqHeight="tall",raveCloudLight="strong",
    cloudDensity="high",cloudHeight="raised",
  },
  performance={
    raveDirector="headliner",raveMasterLevel="75",raveRealism="realistic",raveMusicLightSync="full",
    raveBassVisuals="subtle",raveBassWaveShape="rings",raveBassReach="room",raveDropImpact="authored",raveMovementEnergy="authored",
    raveBlackoutStyle="authored",ravePaletteMode="authored",raveWhiteAccents="authored",raveFixtureDensity="75",
    raveStrobe="reduced",raveLaserRole="authored",raveLasers="75",raveLaserPattern="mixed",raveBeamWidth="standard",
    raveFloorLights="subtle",raveEnvironmentLight="subtle",raveFog="75",raveFogShape="volumes",raveFogHeight="100",raveReactiveFog="150",clouds="on",
    cloudBankStyle="eq_horizon",raveEqResponse="smooth",raveEqHeight="normal",raveCloudLight="subtle",
    cloudDensity="low",cloudHeight="raised",quality="auto",effectDistance="medium",autoPerformance="aggressive",
    performanceTarget="60",textureDetail="quality",reflectionDetail="quality",simulationDetail="quality",particleCap="tier",
  },
  low_flash={
    raveDirector="headliner",raveMasterLevel="100",raveRealism="realistic",raveMusicLightSync="full",
    raveBassVisuals="full",raveBassWaveShape="rings",raveBassReach="festival",raveDropImpact="authored",raveMovementEnergy="authored",
    raveBlackoutStyle="soft",ravePaletteMode="authored",raveWhiteAccents="off",raveFixtureDensity="auto",
    raveStrobe="off",raveLaserRole="authored",raveLasers="100",raveLaserPattern="mixed",raveBeamWidth="standard",
    raveFloorLights="full",raveEnvironmentLight="authored",raveFog="100",raveFogShape="volumes",raveFogHeight="100",raveReactiveFog="300",clouds="on",raveTranceClouds="off",raveTranceSpeed="normal",raveCloudDirectorFade="smart",
    cloudBank1Enabled="on",cloudBankStyle="eq_horizon",cloudHeight="raised",cloudDensity="normal",cloudBank1Amount="100",cloudBank1Scale="100",raveCloudPalette="authored",raveCloudPaletteSpeed="normal",cloudBank1Brightness="100",cloudBank1Spread="normal",raveEqResponse="balanced",raveEqHeight="normal",raveCloudLight="authored",
  cloudBank2Enabled="on",cloudBank2Style="volumetric",cloudBank2Height="high",cloudBank2Density="normal",cloudBank2Amount="50",cloudBank2Scale="100",cloudBank2Palette="authored",cloudBank2PaletteSpeed="normal",cloudBank2Brightness="100",cloudBank2Spread="normal",cloudBank2Light="authored",cloudBank2EqResponse="balanced",cloudBank2EqHeight="normal",
    raveFlashSafety="no_flash",
  },
}
-- Pass552 private: dormant historic Quick Setup entrypoint stays guarded if
-- re-enabled by an old menu or plugin. A venue preset may choose PHYSICAL
-- capacity/performance only, never re-author a Director's creative settings
-- or reopen hard user optical OFF. LOW FLASH alone may tighten safety.
local SAFE_QUICK_SETUP_FIELDS={
  raveRealism=true,raveFixtureDensity=true,quality=true,effectDistance=true,
  autoPerformance=true,performanceTarget=true,textureDetail=true,
  reflectionDetail=true,simulationDetail=true,particleCap=true,
}
local function applyQuickSetup(name)
  name=tostring(name or ""):lower()
  local preset=QUICK_SETUPS[name]
  if not preset then return false end
  local ok=true
  for key,value in pairs(preset) do
    if SAFE_QUICK_SETUP_FIELDS[key] then
      if Settings.set(key,value)==false then ok=false end
    end
  end
  -- The explicitly requested LOW FLASH setup can *reduce* flash exposure.
  -- Other setups NEVER turn a manually disabled laser, strobe or fixture on.
  if name=="low_flash" then
    for key,value in pairs({raveFlashSafety="no_flash",raveStrobe="off",
       raveFullScreenStrobe="off",raveWhiteAccents="off"}) do
      if Settings.set(key,value)==false then ok=false end
    end
  end
  V.raveQuickSetup=name
  return ok
end

-- One action for START, the Rave root and the existing Music and DJ route.
-- Keep music_maker and the original project, cache and screen identities.
Settings.dawAction={
  id="music_maker",label="Poke DAW",value="A:OPEN STUDIO",
  help="Make beats, arrange tracks, mix and design lights. Publish songs to My Beats. Also available from START.",
  activate=function(game)
    local active=WorldRehearsal966.activeSession
    if active and active.game==game then return WorldRehearsal966.returnToEditor(game) end
    local sc=MusicMakerStudio._activeScreen
    if sc and game and game.stack and game.stack:top()==sc then return false end
    return MusicMakerStudio.open(game)
  end,
}
Settings.GROUPS={
  {id="general",label="MAIN SHOW",help="Choose whether Poke Rave is on, the show personality, overall show intensity and physical show size.",keys={"raveEnabled","raveDirector","raveMasterLevel","raveRealism"}},
  {id="music",label="MUSIC",help="Choose what plays, inspect Player Music health, open Poke DAW, browse MY BEATS, or manage independent Player Music. Desktop can link a live folder; Android/iOS imports selected OGG, MP3, WAV and FLAC files into Poke Rave's private music cache.",keys={"sfx","raveMusic","raveCatalog","raveSong","raveSetBuilder","raveSetJourney","raveGenreFocus","raveTransitions"},actions={
    Settings.dawAction,
    {id="my_beats_browser",label="MY BEATS",value=function() local n=V.require("MyBeats").count();return n>0 and (tostring(n).." SONGS") or "EMPTY" end,activate=function(game) return MyBeatsBrowser.open(game) end,help="Browse songs published from Poke DAW. A starts the selected song immediately and SELECT toggles it as a favorite. MY BEATS remains separate from PLAYER MUSIC."},
    {id="player_music_status",label="PLAYER MUSIC STATUS",value=function() local x=CustomMusic.folderSummary and CustomMusic.folderSummary() or (CustomMusic.libraryStatus and CustomMusic.libraryStatus()) or{};local n=tonumber(x.total or x.count)or (CustomMusic.count and CustomMusic.count()or 0);local a=tonumber(x.analyzed)or 0;return n>0 and (tostring(n).." SONGS"..(a>0 and (" | "..tostring(a).." ANALYZED") or "")) or "EMPTY" end,disabled=function() return true end,help="Read-only Player Music health row. It shows the current linked/imported library size and analysis progress without changing or copying any source files."},
    {id="link_music",label="LINK MUSIC FOLDER",value=function() return CustomMusic.folderActionLabel and CustomMusic.folderActionLabel() or "CHOOSE" end,disabled=function() return CustomMusic.isMobile and CustomMusic.isMobile() or not (CustomMusic.folderLinkAvailable and CustomMusic.folderLinkAvailable()) end,key="customMusicAction",actionValue="link",help="Desktop-only no-copy library. Choose a folder and all supported music in its subfolders stays in place. On Android/iOS this row is deliberately disabled; use ADD MUSIC FILE instead."},
    {id="import_music",label="ADD MUSIC FILE",value=function() return CustomMusic.importFileActionLabel and CustomMusic.importFileActionLabel() or "ADD FILE" end,disabled=function() return CustomMusic.importFileAvailable and not CustomMusic.importFileAvailable() end,key="customMusicAction",actionValue="import_file",help="Choose one OGG, MP3, WAV and FLAC file. On Android/iOS the normal system Files/Documents picker opens and the selected recording is copied into Poke Rave's private Player Music cache. Add more files by pressing this again."},
    {id="refresh_music",label="RESCAN FOLDER",value="RESCAN",disabled=function() return CustomMusic.isMobile and CustomMusic.isMobile() or not (CustomMusic.folderLinkAvailable and CustomMusic.folderLinkAvailable()) end,key="customMusicAction",actionValue="refresh_link",help="Desktop: rescan the linked folder and subfolders after adding, removing or renaming music."},
    {id="unlink_music",label="UNLINK FOLDER",value="UNLINK",disabled=function() return CustomMusic.isMobile and CustomMusic.isMobile() or false end,key="customMusicAction",actionValue="unlink",help="Desktop: disconnect the linked folder. Source files are never deleted or changed."},
    {id="clear_imported",label="DELETE IMPORTS",value=function() local n=CustomMusic.importedCount and CustomMusic.importedCount() or 0;return n>0 and ("CLEAR "..n) or "EMPTY" end,disabled=function() return not (CustomMusic.importedCount and CustomMusic.importedCount()>0) end,key="customMusicAction",actionValue="clear_imports",help="Deletes only Player Music files that Poke Rave copied into its private cache. Linked desktop folders and bundled Festival/Original music are untouched."},
  }},
  {id="show",label="SHOW RESPONSE",help="The chosen SHOW PERSONALITY runs the concert. Show Default leaves it in charge; individual settings here are deliberate user overrides. Safety controls always win.",keys={"raveShowType","raveMusicLightSync","raveBassVisuals","raveBassWaveShape","raveBassReach","raveDropImpact","raveMovementEnergy","raveBlackoutStyle","ravePaletteMode","raveColorVision","raveWhiteAccents","raveFlashSafety"}},
  {id="worldtour",label="WORLD TOUR",help="Persistent concert architecture, complete show profiles, show history/favorites and the player HUD.",keys={"raveWorldTourProfile","raveProfilePerformance","raveProfileAction","raveWorldTourHUD","raveHistoryFilter","raveHistoryAction"}},
  {id="lighting",label="LIGHTS & LASERS",help="Control fixtures, gobos, strobes, indoor and battle effects. Detailed laser programming is separate.",keys={"raveFixtureDensity","raveLaserCoverageMode","raveStrobe","raveFullScreenStrobe","raveDirectorStrobeColor","raveFocalSpectacles","raveLaserRole","raveLasers","raveGoboAnimation","raveLaserDisplay","raveNpcBounce","raveIndoorLasers","raveBattleShow","raveLaserPattern","raveLaserCoreWidth","raveLaserHaloWidth","raveFloorLights","raveEnvironmentLight"}},
  {id="monuments",label="MONUMENTAL LASERS",help="Dedicated controls for all 50 world-fixed monumental laser sculptures. Their BRIGHTNESS, CORE and HALO are separate from ordinary lasers. The 3D projector-zone lock still applies.",keys={"raveStructureBrightness","raveMonumentCoreWidth","raveMonumentHaloWidth"}},
  {id="prolighting",label="PRO INSTALLATIONS",help="World-anchored professional lighting installations and optional Director effects. Show master/flash safety remain in their existing menus.",keys={"raveProMaster","raveProQuality","raveProBrightness","raveProCoverage","ravePro_kinetic_rings","ravePro_prism_heads","ravePro_architectural_uplight","ravePro_audience_blinders","ravePro_pixel_strobes","ravePro_followspots","ravePro_floor_led_grids","ravePro_searchlights","ravePro_meteor_lights","ravePro_star_curtains","ravePro_silhouette_lighting","ravePro_orbital_cathedral","ravePro_solar_helix","ravePro_prism_crown","ravePro_aurora_bridge","ravePro_living_canopy","ravePro_volumetric_sculptures","raveProjectionZoneCeiling","raveProjectionZoneControl"},actions={
    {id="active_world_projection_zone",label="ACTIVE 3D PROJECTOR",value=function()
      local D=V.require("DramalessAtmos");local C=D and D._cin
      local z=C and C._raveProjectorZone515
      if not(z and z.certified) then return "NOT CERTIFIED" end
      local pct=math.floor((tonumber(z.maxTransmission) or 0)*100+.5)
      return (z.manualLock and "LOCK " or "LIVE ")..tostring(pct).."%"
    end,disabled=function()return true end,help="Read-only actual 3D venue state from the native voxel renderer, not a guessed setting. A certified world mount and limit remain stationary while you walk, rotate, change music or return to the connected map."},
  }},
  {id="atmosphere",label="FOG & CLOUDS",help="Control rave fog and the master switch for both sky cloud banks.",keys={"raveFog","raveFogShape","raveFogHeight","raveReactiveFog","clouds","raveTranceClouds","raveTranceSpeed","raveCloudDirectorFade"}},
  {id="cloudbank1",label="CLOUD BANK 1",help="Complete controls for cloud bank 1. Style, altitude, coverage, density, size, colors, brightness, spread, lighting and EQ behavior are independent from bank 2.",keys={"cloudBank1Enabled","cloudBankStyle","cloudHeight","cloudDensity","cloudBank1Amount","cloudBank1Scale","raveCloudPalette","raveCloudPaletteSpeed","cloudBank1Brightness","cloudBank1Spread","raveCloudLight","raveEqResponse","raveEqHeight"}},
  {id="cloudbank2",label="CLOUD BANK 2",help="Complete controls for cloud bank 2. Every setting is independent from bank 1.",keys={"cloudBank2Enabled","cloudBank2Style","cloudBank2Height","cloudBank2Density","cloudBank2Amount","cloudBank2Scale","cloudBank2Palette","cloudBank2PaletteSpeed","cloudBank2Brightness","cloudBank2Spread","cloudBank2Light","cloudBank2EqResponse","cloudBank2EqHeight"}},
  {id="display",label="DISPLAY & SPEED",help="Control music buttons, the flash warning, pause-menu animation, graphics quality, show range and advanced performance limits.",keys={"ravePlaybackPanel","ravePlaybackLayout","raveStartupWarning","raveResetAction","pauseMenuWeather","quality","effectDistance","autoPerformance","performanceTarget","textureDetail","reflectionDetail","simulationDetail","particleCap"}},
  {id="advanced",label="DEVELOPER TOOLS",help="Developer-only diagnostics and QA controls. Normal players can ignore this menu.",keys={"raveDiagnostics","raveQADebugDraw","raveQAAction"}},
}

for _,effect in ipairs(V.require('DirectorEffectPacks').entries) do
  local keys=Settings.group('prolighting').keys
  local key='ravePro_'..effect.id
  if not Settings.APPROVED_TYPES607[key] then keys[#keys+1]=key end
end

-- DEV524: One normal route for each setting. Details belong to their parent
-- category; the old advanced screen stays registered for compatibility only.
do
  local old={};for _,g in ipairs(Settings.GROUPS)do old[g.id]=g end
  local function actions(id,selected)
    local out={};for _,a in ipairs((old[id] and old[id].actions)or{})do
      if not selected or selected[a.id] then out[#out+1]=a end
    end;return out
  end
  local basic,details,byId,assigned,usedActions={},{},{},{},{}
  local function add(target,id,label,keys,help,act,parent,experimental)
    local g={id=id,label=label,keys=keys,help=help,actions=act or {},parent=parent,experimental=experimental,compact=false}
    for _,key in ipairs(keys)do assert(not assigned[key],'Duplicate settings route '..key);assigned[key]=id end
    for _,a in ipairs(g.actions)do assert(not usedActions[a.id],'Duplicate action '..a.id);usedActions[a.id]=true end
    target[#target+1]=g;byId[id]=g
    return g
  end
  local function primary(id,label,keys,help,act)return add(basic,id,label,keys,help,act) end
  local function detail(id,label,parent,keys,help,act)return add(details,id,label,keys,help,act,parent)end
  primary('basic_show','SHOW AND DIRECTOR',{'raveEnabled','raveDirector','raveMasterLevel','raveRealism','raveMusicalStorytelling','raveLaserChoreography','ravePaletteMode'},'Choose the Director and the scale of its show. Musical gains share the source-qualified narrative path. Manual settings may limit it.',{
    {id='director_authority_status',label='DIRECTOR STATUS',value=function()return SettingsAuthority882.audit(Settings).label end,disabled=function()return true end,help='Configured creative overrides and explicit OFF choices. This does not certify the current song or visible output.'},
    {id='director_motion_status524',label='MUSICAL AUTHORITY',value=function()return SettingsAuthority882.musicalStatus(Settings).label end,disabled=function()return true end,help='Settings eligibility, not live output. CORE ONLY means the combined motion option can admit ordinary core-head motion. See Manual Overrides for separate narrative and supplementary status. Source and actual owner gates still apply.'},
    {id='director_authority_restore',label='RESTORE DIRECTOR CUES',value='A: RESTORE',key='raveDirectorAuthorityAction',actionValue='restore',help='Restore automatic creative choices. Explicit OFF, safety, graphics, intensity, musical gains and music are preserved.'},
  })
  detail('advanced_director_overrides','MANUAL OVERRIDES','basic_show',{'raveDropImpact','raveMovementEnergy','raveBlackoutStyle','raveCombinedMotion525','raveAtmosphereNarrative526'},'Deliberate manual creative overrides. Legacy LOW/HIGH normally blocks advanced musical motion. Combined Motion is optional and core-only.',{
    {id='narrative_status525',label='NARRATIVE AUTHORITY',value=function()return SettingsAuthority882.musicalStatus(Settings).narrativeLabel end,disabled=function()return true end,help='Configured eligibility for the additional musical narrative. Manual pattern or disabled lasers veto the broad narrative. ATMOS ONLY means eligible atmospheric contrast can remain without altering the manual laser pattern. Legacy energy alone does not disable narrative.'},
    {id='supplementary_status525',label='SUPPLEMENTARY MOTION',value=function()return SettingsAuthority882.musicalStatus(Settings).supplementaryLabel end,disabled=function()return true end,help='Configured eligibility for wide, cloud fan, map fan and reference movement. Combined Motion does not grant these families authority under legacy LOW or HIGH.'},
  })
  local musicActions=actions('music',{music_maker=true,my_beats_browser=true})
  musicActions[#musicActions+1]={id='music_analysis527',label='MUSIC ANALYSIS',value=function()return WorldTour.musicAnalysisStatus527().label end,disabled=function()return true end,help='Read-only recent source score witness. RECORDING SCORE means a matching recorded-audio score, IMPORT TEXTURE means cached imported spectral evidence, not verified notes or instruments. NO CURRENT SCORE means the advanced score has not been witnessed for the active source. UNVERIFIED or HELD means timing is not currently qualified. No analysis job runs when opening this row.'}
  primary('basic_music','MUSIC AND DJ',{'sfx','raveMusic','raveCatalog','raveSong','raveSetBuilder','raveSetJourney','raveGenreFocus','raveTransitions','raveSyncPause529'},'Song source, volume, DJ order and transitions.',musicActions)
  local libraryActions={};for _,a in ipairs(actions('music'))do if not usedActions[a.id] then libraryActions[#libraryActions+1]=a end end
  detail('advanced_music','PLAYER MUSIC','basic_music',{},'Link or import music and view library status. These commands never run when browsing.',libraryActions)
  primary('basic_lasers','LASERS',{'raveLasers','raveLaserCoreWidth','raveLaserHaloWidth','raveFixtureDensity','raveLaserRole','raveLaserPattern'},'Independent optical controls, count and musical pattern. Director Controlled keeps automatic programming.')
  detail('advanced_lasers','LASER DETAILS','basic_lasers',{'raveLaserCoverageMode','raveFocalSpectacles','raveLaserDisplay','raveIndependentWidth492'},'Optional focal shows, display and legacy sparse coverage. The rapid-flash cap is independent of steady coverage.')
  primary('basic_lights','LIGHTS AND EFFECTS',{'raveBassVisuals','raveGoboAnimation','raveFloorLights','raveEnvironmentLight','raveProMaster','raveProBrightness'},'Independent light installations and music-reactive effects.')
  detail('advanced_light_details','EFFECT DETAILS','basic_lights',{'raveBassWaveShape','raveBassReach','raveProQuality','raveProCoverage','raveProCount526','raveLegacyFestivalStreaks564'},'Specialist waveform and installation quality controls.')
  local installs={};local seen={};for _,k in ipairs(old.prolighting.keys)do if k:find('ravePro_',1,true)==1 and not Settings.APPROVED_TYPES607[k] and not seen[k] then installs[#installs+1]=k;seen[k]=true end end
  detail('advanced_prolighting','INSTALLATIONS','basic_lights',installs,'Individual professional light permissions. Pro Lights OFF still wins.')
  primary('basic_monuments','MONUMENTAL LASERS',{'raveStructureBrightness','raveMonumentCoreWidth','raveMonumentHaloWidth'},'Set sky sculpture brightness up to 1000% and adjust core and halo widths. Global laser OFF still wins.')
  detail('advanced_monuments','3D VENUE CONTROL','basic_monuments',{'raveProjectionZoneCeiling','raveProjectionZoneControl'},'Certified projector limits and per-venue lock.',actions('prolighting'))
  primary('basic_clouds','CLOUDS',{'clouds','raveTranceClouds','raveTranceSpeed','raveCloudDirectorFade'},'Cloud master, trance animation, transition and two independent banks.')
  detail('advanced_cloudbank1','CLOUD BANK 1','basic_clouds',{'cloudBank1Enabled','cloudBankStyle','cloudHeight','cloudBank1Amount','raveCloudPalette','cloudDensity','cloudBank1Scale','raveCloudPaletteSpeed','cloudBank1Brightness','cloudBank1Spread','raveCloudLight','raveEqResponse','raveEqHeight'},'Style, height, coverage and colors first; detailed bank controls follow.')
  detail('advanced_cloudbank2','CLOUD BANK 2','basic_clouds',{'cloudBank2Enabled','cloudBank2Style','cloudBank2Height','cloudBank2Amount','cloudBank2Palette','cloudBank2Density','cloudBank2Scale','cloudBank2PaletteSpeed','cloudBank2Brightness','cloudBank2Spread','cloudBank2Light','cloudBank2EqResponse','cloudBank2EqHeight'},'Independent bank 2 controls. Off does not erase saved preferences.')
  primary('basic_fog','FOG',{'raveFog','raveFogShape','raveFogHeight','raveReactiveFog'},'Ambient fog and music-reactive ground fog are separate.')
  primary('basic_safety','SAFETY AND ACCESS',{'raveFlashSafety','raveStrobe','raveFullScreenStrobe','raveWhiteAccents','raveDirectorStrobeColor','raveColorVision','raveStartupWarning'},'Flash controls, accessibility palettes and warning. Reduced flash does not guarantee medical safety.')
  primary('basic_controls','CONTROLS AND DISPLAY',{'ravePlaybackPanel','ravePlaybackLayout','raveNpcBounce','raveIndoorLasers','raveBattleShow','raveWorldTourHUD','pauseMenuWeather'},'Playback controls, NPC motion, HUD and pause effects.')
  primary('basic_graphics','GRAPHICS',{'quality','autoPerformance','performanceTarget','effectDistance'},'Quality, frame rate and show range.')
  detail('advanced_display','GRAPHICS DETAILS','basic_graphics',{'textureDetail','reflectionDetail','simulationDetail','particleCap'},'Texture detail, reflections, background work and particle budget.')
  primary('basic_presets','PRESETS AND LIVE SHOW',{'raveWorldTourProfile','raveProfilePerformance','raveProfileAction','raveResetAction'},'Venue presets restore only their allowed scope. Reset is a confirmed command.')
  detail('advanced_live_cues','LIVE SHOW CUES','basic_presets',{'raveCueLength','raveDirectorAction'},'Temporary live commands. Impact cue duration and flash protection remain unchanged.')
  detail('advanced_worldtour','SHOW HISTORY','basic_presets',{'raveHistoryFilter','raveHistoryAction'},'Browse history, favorites and replay a selected show.')
  -- One settings owner per key. All colour rows share the same master.
  detail('advanced_color_story','COLOR DIRECTION','basic_show',{'raveFamilyColor531','raveColorStory534'},'Family Color enables the three color folders. Keep a family on Director for automatic color, or select its own palette.')
  detail('advanced_beam_color','BEAM COLORS','advanced_color_story',{'raveCoreColor531','raveWideColor531','raveCloudFanColor531','raveMapFanColor531','raveReferenceColor531'},'Choose colors for beams and fans. Cloud bodies are in Atmosphere Colors.')
  detail('advanced_sky_color','ATMOSPHERE COLORS','advanced_color_story',{'raveCloud1Color533','raveCloud2Color533','raveFogColor532'},'Choose cloud and ambient fog colors. Existing cloud palettes still have priority.')
  detail('advanced_rig_color','LIGHT COLORS','advanced_color_story',{'raveVenueGoboColor532','raveProColor532','raveFloorLedColor532'},'Color steady fixtures, gobos and floor LEDs. Flash safety still applies.')
  detail('advanced_laser_roles','BEAM CHOREOGRAPHY','basic_lasers',{'raveSupportDialogue537','raveCreativeEmphasis530','raveEnsembleFormation491','ravePayoffContrast563'},'Use Support Dialogue with Show Default emphasis. For a lead exchange choose Dominant or Accents. Drop Laser Contrast protects the approach to a peak.')
  local rig={'ravePro_spatial_pixel_tubes','raveProPixelTubeLook'}
  for _,effect in ipairs(V.require('DirectorEffectPacks').entries) do
   if not effect.defaultOn then rig[#rig+1]='ravePro_'..effect.id end
  end
  detail('advanced_rig','STAGE RIGS','basic_lights',rig,'Enable Pro Lights first. Set Pixel Tube Motion after enabling the tubes. The rigs share a fixture budget.')
  detail('advanced_arrivals','DROP EFFECTS','basic_lights',{'raveSpectacleSequence564','raveMajorSteam561','raveMajorWave562'},'Select effects for major outdoor arrivals. Multi-Stage allows a second effect where the score permits it.')
  local concert,fantasy={},{}
  for _,effect in ipairs(V.require('DirectorSpectacle564').entries)do
   local slots=effect.category=='concert' and concert or fantasy
   slots[#slots+1]=effect.key
  end
  detail('advanced_concert','CONCERT EFFECTS','advanced_arrivals',concert,'Outdoor accents for selected drops. Start with a single effect to see when it appears. Pressure Wave and Terrain Energy share space.')
  detail('advanced_fantasy','FANTASY EFFECTS','advanced_arrivals',fantasy,'Sky and ground effects for selected outdoor peaks. Multiple enabled effects share the same slots.')
  detail('advanced_advanced','DEVELOPER TOOLS','basic_controls',{'raveDiagnostics','raveQADebugDraw','raveQAAction'},'Optional diagnostics and beam isolation. A mute can suppress support cues. Leave all five off for shows.')
  detail('advanced_beam_mutes','LASER MUTES','advanced_advanced',{'raveMuteCore527','raveMuteWide527','raveMuteCloudFan527','raveMuteMapFan527','raveMuteReference527'},'For troubleshooting only. Hidden beams still move. Turn all five mutes off to restore ordinary beams.')
  assert(#Settings.APPROVED_ORDER607==54)
  for _,key in ipairs(Settings.APPROVED_ORDER607) do assert(assigned[key],'Missing approved control '..key) end
  -- Schema validation prevents lost settings when new effects are added.
  local remaining={}
  for _,r in ipairs(Settings.SCHEMA)do if #(r.choices or{})>1 and not assigned[r.key] and r.key~='customMusicAction' and r.key~='raveDirectorAuthorityAction' then remaining[#remaining+1]=r.key end end
  if #remaining>0 then detail('advanced_other','OTHER SETTINGS','basic_presets',remaining,'Uncategorized controls retained for compatibility.') end
  Settings.MENU_BASIC_GROUPS=basic;Settings.MENU_ADVANCED_GROUPS=details;Settings.MENU_GROUP_BY_ID524=byId
  -- Generate scopes from the same menu ownership registry, including descendants.
  Settings.RESET_GROUPS524={}
  local function appendScope(out,g)
    for _,key in ipairs(g.keys)do local r=Settings.row(key);if r and not r.transient then out[#out+1]=key end end
    for _,child in ipairs(details)do if child.parent==g.id then appendScope(out,child) end end
  end
  for _,g in ipairs(basic)do local out={};appendScope(out,g);Settings.RESET_GROUPS524[g.id]=out end
  for _,g in ipairs(details)do local out={};appendScope(out,g);Settings.RESET_GROUPS524[g.id]=out end
  -- Preserve historical category command IDs for API callers. Safety is separate.
  local function join(...)
    local out,seen={},{};for _,id in ipairs({...})do for _,key in ipairs(Settings.RESET_GROUPS524[id]or{})do if not seen[key] then out[#out+1]=key;seen[key]=true end end end;return out
  end
  local r=Settings.RESET_GROUPS524
  r.music=join('basic_music');r.show=join('basic_show','basic_lasers','basic_lights','basic_controls','basic_presets');r.atmosphere=join('basic_clouds','basic_fog');r.performance=join('basic_graphics');r.monuments=join('basic_monuments');r.prolighting=join('advanced_prolighting','advanced_light_details','advanced_rig');r.prolighting[#r.prolighting+1]='raveProMaster';r.prolighting[#r.prolighting+1]='raveProBrightness';r.experimental={}
  for i,key in ipairs(Settings.APPROVED_ORDER607)do r.experimental[i]=key end
  r.advanced_experimental=r.experimental -- legacy command only
  local row=assert(Settings.row('raveResetAction'));row.choices={{'NO ACTION','ready'}}
  for _,g in ipairs(basic)do row.choices[#row.choices+1]={g.label,g.id} end
  row.choices[#row.choices+1]={'CLOUD BANK 1','advanced_cloudbank1'};row.choices[#row.choices+1]={'CLOUD BANK 2','advanced_cloudbank2'};row.choices[#row.choices+1]={'PRO INSTALLATIONS','prolighting'};row.choices[#row.choices+1]={'SHOW OPTIONS','experimental'}
  -- Existing callers can still queue legacy reset categories.
  for _,key in ipairs({'music','show','atmosphere','performance','monuments'})do row.choices[#row.choices+1]={'LEGACY '..key:upper(),key} end
end

makePlayerFacingTextFontSafe()
local SettingsMenu=V.require("SettingsMenu")
local forcedDefaultsTable=nil
local function forceSharedRendererDefaults()
  Settings._runtimeValues=Settings._runtimeValues or {}
  local r=Settings._runtimeValues
  -- These standalone ownership defaults are immutable during a Poke Rave run.
  -- Reassert only when Settings replaces its runtime table, not every frame.
  if forcedDefaultsTable==r then return end
  -- Poke Rave must never seize unrelated Weather FX systems from the active voxel host.
  r.present="3d"; r.waterStyle="original"; r.celestialRendering="2d"
  r.lightning="off"; r.puddles="off"; r.rainbows="off"; r.tornado="off"; r.hail="off"; r.hailIntensity="off"
  r.rainIntensity="off"; r.snowIntensity="off"; r.sandIntensity="off"; r.dustIntensity="off"
  r.weatherRenderDistance="25"; r.fronts="off"; r.seasons="off"; r.daytime="off"
  forcedDefaultsTable=r
end
local function ensureOptions()
  forceSharedRendererDefaults()
  local ok,err=safe(Settings.define)
  if not ok then safe(function() mod.log:warn("Poke Rave settings define failed: %s",tostring(err)) end) end
end
ensureOptions()
safe(SettingsMenu.install)
safe(MusicMakerStudio.install)
safe(MyBeatsBrowser.install)
forceSharedRendererDefaults()
safe(VoxelAtmos.init)

local reconcileRavePipelineAfterNativeRestore
if mod.events and mod.events.on then
  safe(function()
    mod.events:on("game.ready",function() ensureOptions(); safe(SettingsMenu.install); safe(MusicMakerStudio.install); safe(MyBeatsBrowser.install); forceSharedRendererDefaults(); safe(VoxelAtmos.init); if reconcileRavePipelineAfterNativeRestore then safe(reconcileRavePipelineAfterNativeRestore,"game.ready") end end)
    local function loadedShuffle(reason)
      ensureOptions(); forceSharedRendererDefaults()
      safe(RaveMusic.beginShuffleSession,Settings.get("raveSong"),reason,{setBuilder=Settings.get("raveSetBuilder"),journey=Settings.get("raveSetJourney"),catalogSet=Settings.get("raveCatalog"),genreFocus=Settings.get("raveGenreFocus"),transitions=Settings.get("raveTransitions"),preserveCurrent=true})
    end
    mod.events:on("save.loaded",function() loadedShuffle("save.loaded"); if reconcileRavePipelineAfterNativeRestore then safe(reconcileRavePipelineAfterNativeRestore,"save.loaded") end end)
    mod.events:on("save.created",function() loadedShuffle("save.created"); if reconcileRavePipelineAfterNativeRestore then safe(reconcileRavePipelineAfterNativeRestore,"save.created") end end)
    -- Native map/area BGM can be selected before the first post-warp render tick.
    -- Guard that handoff explicitly so the game source is born muted whenever
    -- Poke Rave already owns the soundtrack. The guard is short and fail-open:
    -- disabling RAVE MUSIC or leaving Poke Rave releases ownership immediately.
    mod.events:on("map.exited",function() safe(RaveMusic.guardNativeMusic,"map.exited",1.50) end)
    mod.events:on("map.reloaded",function() safe(RaveMusic.guardNativeMusic,"map.reloaded",1.50) end)
    mod.events:on("player.warped",function() safe(RaveMusic.guardNativeMusic,"player.warped",1.50) end)
    mod.events:on("screen.pushed",function(payload) safe(StartupWarning.maybeShowForBootScreen,payload,Settings) end)
  end)
end

local channels={rain=0,snow=0,hail=0,sand=0,ash=0,debris=0,fog=0,veil=0,dim=0,warm=0,glare=0,psy=0,strike=0,rave=1}
local state={id="RAVE",level=1,ch=channels,pinnedBy="rave_fx",_spatialStrength=1,_spatialCloud=1}
local clearChannels={rain=0,snow=0,hail=0,sand=0,ash=0,debris=0,fog=0,veil=0,dim=0,warm=0,glare=0,psy=0,strike=0,rave=0}
local clearState={id="CLEAR",level=0,ch=clearChannels,pinnedBy="rave_fx",_spatialStrength=1,_spatialCloud=1}
local sfxGain={off=0,low=.4,medium=.7,high=1}
local function masterGain()
  return sfxGain[tostring(Settings.get("sfx") or "medium"):lower()] or .7
end
local lastPipelineLevel=nil
local function enabledAuthority(level)
  local current=tonumber(level) or 0
  local optionOn=tostring(Settings.get("raveEnabled") or "on"):lower()~="off"
  local P=enginePipelines()
  if not (P and type(P.setLevel)=="function") then
    lastPipelineLevel=current
    return optionOn
  end
  -- On some Yellow/late mod-load sessions the engine pipeline module is
  -- require-able before rave_fx appears in its merged registry. Do not treat
  -- level=0 in that interval as a deliberate user toggle to OFF.
  if type(P.get)=="function" then
    local okDef,def=safe(P.get,"rave_fx")
    if not okDef or type(def)~="table" then
      lastPipelineLevel=nil
      V._ravePipelineReason="registry-not-ready"
      return optionOn
    end
  end
  if lastPipelineLevel~=nil and current~=lastPipelineLevel then
    -- The user changed the engine's RAVE ACTIVE row; only a registered row
    -- is allowed to change Poke Rave's own persistent authority.
    local v=current>0 and "on" or "off"
    Settings._runtimeValues=Settings._runtimeValues or {};Settings._runtimeValues.raveEnabled=v
    if Settings._frameStamps then Settings._frameStamps.raveEnabled=nil end
    safe(function() if mod.options and type(mod.options.set)=="function" then mod.options:set("raveEnabled",v) end end)
    optionOn=current>0
  else
    local wanted=optionOn and 1 or 0
    if current~=wanted then
      local okSet,setResult=safe(P.setLevel,"rave_fx",wanted)
      local actual=okSet and tonumber(setResult) or nil
      if actual==nil and type(P.level)=="function" then
        local okGet,got=safe(P.level,"rave_fx")
        if okGet then actual=tonumber(got) end
      end
      -- Do NOT pretend a failed setLevel committed: doing so makes the next
      -- HUD frame misinterpret the unchanged 0 as a user choosing RAVE OFF.
      if actual==nil or actual~=wanted then
        lastPipelineLevel=nil
        V._ravePipelineReason="level-not-committed"
        return optionOn
      end
      current=actual
    end
  end
  V._ravePipelineReason="ready"
  lastPipelineLevel=current
  return current>0
end

-- Gen1Recomp applies per-game pipeline levels again while restoring a save.
-- That engine-owned option snapshot can contain rave_fx=0 even when Poke Rave
-- explicitly owns ON (e.g., the vanilla Crystal golden QA save). At rung 0,
-- the host never calls our update, and its Gen2 HUD may not call render.hud.
-- Therefore reconcile once at game.ready / save.loaded / save.created AFTER
-- the engine's option replay. These lifecycle moments are not user switches;
-- invalidate only our previous rung observation, never modify the player's
-- explicit raveEnabled preference. Runtime/manual OFF still wins normally.
reconcileRavePipelineAfterNativeRestore=function(reason)
  local P=enginePipelines()
  if not (P and type(P.level)=="function") then return false,"no_pipeline_registry" end
  local ok,cur=safe(P.level,"rave_fx")
  if not ok or cur==nil then return false,"no_native_rave_row" end
  lastPipelineLevel=nil
  local on=enabledAuthority(cur)
  V._ravePipelineRestoreReason=reason or "unknown"
  return on
end

local function handleCustomMusicAction()
  -- Player Music folder rows are commands, not persistent options. Only the
  -- explicit submenu activation path can enqueue one. A stale save value such
  -- as customMusicAction="link" is ignored and can never open an OS picker
  -- during boot, save load, map load, or a host option-cache rebroadcast.
  local action=nil
  if Settings.consumeTransientAction then action=Settings.consumeTransientAction("customMusicAction") end
  action=tostring(action or "ready"):lower()
  if action=="ready" then return end
  if action=="link" then safe(CustomMusic.linkFolder)
  elseif action=="import_file" then safe(CustomMusic.importFile)
  elseif action=="refresh_link" then safe(CustomMusic.refreshLinked)
  elseif action=="unlink" then safe(CustomMusic.unlinkFolder)
  elseif action=="clear_imports" then safe(CustomMusic.clearImported)
  end
  safe(RaveMusic.reloadCustomMusic)
end

local lastHudCatalog=nil
local lastHudSong=nil
local playerMusicRecoveryClock=0
local function directorClock()
  if love and love.timer and love.timer.getTime then local ok,v=pcall(love.timer.getTime);if ok and tonumber(v) then return tonumber(v) end end
  return os.clock and os.clock() or 0
end
local function handleDirectorAction()
  local action=Settings.consumeTransientAction and Settings.consumeTransientAction("raveDirectorAction") or nil
  if not action or action=="ready" then return end
  if action=="clear" then V.raveDirectorCue=nil;return end
  local allowed={blackout=true,full_send=true,bass_cannon=true,laser_hit=true,fog_blast=true};if not allowed[action] then return end
  local dur=4
  if action=="blackout" or action=="fog_blast" then dur=tonumber(Settings.get("raveCueLength")) or 4;if dur<1 then dur=1 elseif dur>8 then dur=8 end end
  V.raveDirectorCueSerial=(tonumber(V.raveDirectorCueSerial) or 0)+1
  local now=directorClock();V.raveDirectorCue={kind=action,started=now,expires=now+dur,duration=dur,serial=V.raveDirectorCueSerial}
end

local function musicOpts()
 return {setBuilder=Settings.get("raveSetBuilder"),journey=Settings.get("raveSetJourney"),catalogSet=Settings.get("raveCatalog"),genreFocus=Settings.get("raveGenreFocus"),transitions=Settings.get("raveTransitions")}
end
local function reconcileMusicChoicesFromHud()
 if RaveMusic.isMenuPause529() then return end
 local catalog=Settings.get("raveCatalog");local song=Settings.get("raveSong")
 -- 1.1.44 retires the separate IMPORTED MUSIC collection. Old saves using
 -- that value migrate in-place to PLAYER MUSIC so the UI and engine remain valid.
 if tostring(catalog):lower()=="imported" then
  catalog="player"
  Settings._runtimeValues=Settings._runtimeValues or {};Settings._runtimeValues.raveCatalog="player"
  if Settings._frameStamps then Settings._frameStamps.raveCatalog=nil end
  safe(function() if mod.options and type(mod.options.set)=="function" then mod.options:set("raveCatalog","player") end end)
 end
 -- PLAYER MUSIC owns playback completely. If a named built-in
 -- song was persisted from Festival/Original, clear that stale direct-song
 -- override in the live settings view so the selected personal collection is
 -- what both the UI and audio engine actually use.
 local personal=(tostring(catalog):lower()=="player")
 if personal and tostring(song):lower()~="shuffle" and tostring(song):lower()~="auto" and tostring(song):lower()~="mixed_shuffle" and tostring(song):lower()~="custom_shuffle" then
  song="shuffle"
  Settings._runtimeValues=Settings._runtimeValues or {};Settings._runtimeValues.raveSong="shuffle"
  if Settings._frameStamps then Settings._frameStamps.raveSong=nil end
  safe(function() if mod.options and type(mod.options.set)=="function" then mod.options:set("raveSong","shuffle") end end)
 end
 local catalogChanged=(lastHudCatalog==nil) or (tostring(catalog)~=tostring(lastHudCatalog))
 -- PLAYER MUSIC is a live folder-backed collection. Before it becomes audio
 -- authority, rescan the linked folder so files copied into that folder since
 -- the original link are immediately discoverable. This also handles a folder
 -- that was empty when it was first linked.
 if personal and catalogChanged then
  safe(CustomMusic.refreshForPlayback)
  safe(RaveMusic.reloadCustomMusic)
 end
 if lastHudCatalog==nil then lastHudCatalog=catalog else
  if tostring(catalog)~=tostring(lastHudCatalog) then safe(RaveMusic.switchCatalogImmediate,catalog,song,musicOpts());lastHudCatalog=catalog end
 end
 if lastHudSong==nil then lastHudSong=song else
  if tostring(song)~=tostring(lastHudSong) then safe(RaveMusic.selectImmediate,song,musicOpts());lastHudSong=song end
 end
end
-- The HUD may acquire a hold immediately but cannot release it or select
-- audio while the trial is on. The normal update owns release and selection.
function V.syncMenuPause529(game,fromTick,enabled)
 local trial=Settings.get('raveSyncPause529')=='on'
 local held=RaveMusic.isMenuPause529()
 local audioOn=(Settings.raveMusicScale and Settings.raveMusicScale() or 1)>0 and masterGain()>0
 if not enabled or not audioOn then
  if held or trial then
   if RaveMusic._desired or RaveMusic._src or RaveMusic._nextSrc then RaveMusic.stop(false) end
  end
 end
 if trial and Scene.menuPauseAnchor529(game) then
  if not held then
   V._menuPauseSelection529={catalog=lastHudCatalog or Settings.get('raveCatalog'),song=lastHudSong or Settings.get('raveSong')}
   safe(RaveMusic.setMenuPause529,true)
  end
  return true
 end
 if held and fromTick and not RaveMusic.isBeatMakerOpen() then
  local old=V._menuPauseSelection529 or{}
  local changed=tostring(old.catalog)~=tostring(Settings.get('raveCatalog')) or tostring(old.song)~=tostring(Settings.get('raveSong'))
  local pending=RaveMusic._pendingMyBeat529
  RaveMusic._pendingMyBeat529=nil
  -- Explicit settings changes replace the old source without briefly
  -- resuming it. Personal selections are accepted only in their catalog.
  if pending and Settings.get('raveCatalog')~='mybeats' then pending=nil end
  safe(RaveMusic.setMenuPause529,false,changed or not enabled or not audioOn or pending~=nil)
  V._menuPauseSelection529=nil
  if pending and enabled and audioOn then V._menuPersonal529=pending end
 end
 return RaveMusic.isMenuPause529()
end

local function overlayVisible(viewport)
 if SettingsMenu.isOpen(mod.game) then return false end
 local sc=Scene and Scene.now or {};local vis=tostring(sc.visible or "")
 if sc.pauseMenu==true then return false end
 if vis~="world" and vis~="battle" then return false end
 if tostring(Settings.get("raveEnabled") or "on"):lower()=="off" then return false end
 local panel=tostring(Settings.get("ravePlaybackPanel") or "always"):lower();if panel=="off" then return false end
 if panel=="wide" then
  local w=tonumber(viewport and (viewport.width or viewport.windowW or viewport.gameWidth));local h=tonumber(viewport and (viewport.height or viewport.windowH or viewport.gameHeight))
  if love and love.graphics and love.graphics.getDimensions then local ok,a,b=pcall(love.graphics.getDimensions);if ok then w,h=tonumber(a) or w,tonumber(b) or h end end
  if not(w and h and h>0 and w/h>=1.35) then return false end
 end
 local musicScale=Settings.raveMusicScale and Settings.raveMusicScale() or 1
 return musicScale>0
end

-- Pass966: only the small visible RETURN affordance is consumed by the
-- world-rehearsal session; all other overworld input remains game-owned.
if mod.hooks and type(mod.hooks.wrap)=='function' then
 pcall(function()
  mod.hooks:wrap('input.pointer',function(next_,game,event)
   if WorldRehearsal966.pointer(event,game,WorldRehearsal966._lastViewport) then return true end
   return next_(game,event)
  end,9500)
 end)
end
-- Pass846: host-native window-coordinate transport input. Unlike draw-time
-- polling, a short press that starts/ends between HUD frames is never lost.
-- Priority is below Beat Maker's editor ownership; covered screens never
-- receive an overworld transport action. All events keep existing audio queue.
if mod.hooks and type(mod.hooks.wrap)=='function' then
  local ok=pcall(function()
    mod.hooks:wrap('input.pointer',function(next_,game,event)
      local stack=game and game.stack
      local top=stack and type(stack.top)=='function' and stack:top() or nil
      if top and top.screenId==MusicMakerStudio.SCREEN_ID then return next_(game,event) end
      if PlaybackOverlay.pointerEvent and PlaybackOverlay.pointerEvent(event,overlayVisible(PlaybackOverlay._lastViewport)) then
        return true
      end
      return next_(game,event)
    end,9000)
  end)
  if ok then PlaybackOverlay._eventBridgeInstalled=true end
end

local worldTourProfileSelection=nil
local worldTourHistoryFilter=nil
local function resetSettingsCategory(category)
  category=tostring(category or ""):lower()
  local keys=Settings.RESET_GROUPS524 and Settings.RESET_GROUPS524[category];if not keys then return false end
  local rows={};for _,r in ipairs(Settings.SCHEMA or{})do rows[r.key]=r end
  for _,key in ipairs(keys)do if key=='raveWorldTourProfile' then WorldTour.clearProfileForReset524();break end end
  local ok=true
  for _,key in ipairs(keys)do local row=rows[key];if row and not row.transient and row.default~=nil then if Settings.set(key,row.default)==false then ok=false end end end
  if Settings.invalidateCloudVisualState and (category=='atmosphere' or category=='basic_clouds' or category=='advanced_cloudbank1' or category=='advanced_cloudbank2') then Settings.invalidateCloudVisualState() end
  if (category=="performance" or category=="basic_graphics" or category=="advanced_display") and PerformanceGovernor and PerformanceGovernor.reset then safe(PerformanceGovernor.reset) end
  -- Mirror changes first, then persist one confirmed category transaction.
  local game=mod.game
  if ok and game and game.writeOptions then
   local wrote,result=pcall(game.writeOptions,game)
   if not wrote or result==false then return false end
  end
  return ok
end
local function handleWorldTourControls()
  local profile=tostring(Settings.get("raveWorldTourProfile") or "current"):lower()
  if profile~=worldTourProfileSelection then worldTourProfileSelection=profile;safe(WorldTour.selectProfile,profile) end
  local hf=tostring(Settings.get("raveHistoryFilter") or "recent"):lower();if hf~=worldTourHistoryFilter then worldTourHistoryFilter=hf;safe(WorldTour.setHistoryFilter,hf) end
  local ha=Settings.consumeTransientAction and Settings.consumeTransientAction("raveHistoryAction") or nil
  if ha and ha~="ready" then if ha=="previous" then safe(WorldTour.historyStep,-1) elseif ha=="next" then safe(WorldTour.historyStep,1) elseif ha=="favorite" then safe(WorldTour.toggleHistoryFavorite) elseif ha=="replay" then safe(WorldTour.replayHistoryCurrent) end end
  local qa=Settings.consumeTransientAction and Settings.consumeTransientAction("raveQAAction") or nil
  if qa and qa~="ready" then
    if qa=="freeze" then safe(WorldTour.freeze) elseif qa=="resume" then safe(WorldTour.resume) elseif qa=="next_effect" then safe(WorldTour.nextEffect,1) elseif qa=="previous_effect" then safe(WorldTour.previousEffect) elseif qa=="next_event" then safe(WorldTour.nextEvent) elseif qa=="previous_event" then safe(WorldTour.previousEvent) elseif qa=="show_event_ids" then safe(WorldTour.setQADebug,"event_ids") elseif qa=="show_world_coords" then safe(WorldTour.setQADebug,"world_coords") elseif qa=="show_fixture_bounds" then safe(WorldTour.setQADebug,"fixture_bounds") elseif qa=="show_all_debug" then safe(WorldTour.setQADebug,"all") elseif qa=="hide_world_debug" then safe(WorldTour.setQADebug,"off") elseif qa=="next_director" then safe(WorldTour.cycleDirector,1) elseif qa=="next_venue" then safe(WorldTour.cycleVenue,1) elseif qa=="clear_venue" then safe(WorldTour.clearVenueOverride) elseif qa=="next_cloud" then safe(WorldTour.cycleCloud,1) elseif qa=="next_fog" then safe(WorldTour.cycleFog,1) elseif qa=="next_color" then safe(WorldTour.cycleColor,1) elseif qa=="next_reflection" then safe(WorldTour.cycleReflection,1) elseif qa=="next_quality" then safe(WorldTour.cycleQuality,1) elseif qa=="force_build" then safe(WorldTour.forceSection,"build",8) elseif qa=="force_breakdown" then safe(WorldTour.forceSection,"breakdown",8) elseif qa=="force_drop" then safe(WorldTour.forceSection,"drop",8) elseif qa=="headline" then safe(WorldTour.triggerHeadline) end
  end
  local pa=Settings.consumeTransientAction and Settings.consumeTransientAction("raveProfileAction") or nil
  if pa and pa~="ready" then local n=tonumber(pa:match("_(%d)$"));if pa:find("save_",1,true)==1 then safe(WorldTour.savePresetSlot,n) elseif pa:find("load_",1,true)==1 then safe(WorldTour.loadPresetSlot,n) elseif pa=="regenerate" then safe(WorldTour.regenerateCurrentShow) elseif pa=="reset_auto" then safe(WorldTour.resetCurrentShow) end end  local ra=Settings.consumeTransientAction and Settings.consumeTransientAction("raveResetAction") or nil
  if ra and ra~="ready" then resetSettingsCategory(ra) end
  local authorityAction=Settings.consumeTransientAction and Settings.consumeTransientAction('raveDirectorAuthorityAction') or nil
  if authorityAction=='restore' then
    safe(SettingsAuthority882.restore,Settings)
  end
end

local function tickRave(dt,level)
  local trialEnabled529=nil
  if Settings.get('raveSyncPause529')=='on' or RaveMusic.isMenuPause529() then
    if Settings.beginFrame then Settings.beginFrame() end
    -- Acquire before a stale editor session releases its own lease.
    trialEnabled529=enabledAuthority(level)
    V.syncMenuPause529(mod.game,false,trialEnabled529)
    if MusicMakerStudio.maintainSession(mod.game) then return end
    local enabled=trialEnabled529
    if V.syncMenuPause529(mod.game,true,enabled) then
      safe(Scene.sample)
      if Scene.updateWeatherAnimationClock then safe(Scene.updateWeatherAnimationClock,0,true,0) end
      -- A manual impact cue selected while the concert is paused must not
      -- become an unexpected flash on menu exit. Cancel deferred live cues;
      -- allow an explicit CLEAR to release a prior manual override.
      local cue=Settings.consumeTransientAction and Settings.consumeTransientAction('raveDirectorAction')
      if cue=='clear' then V.raveDirectorCue=nil end
      safe(WorldTour.update,0);safe(RaveNPCs.update,0)
      channels.rave=enabled and 1 or 0
      safe(VoxelAtmos.syncFromWeatherFx,enabled and state or clearState,Settings)
      safe(VoxelAtmos.update,0)
      return
    end
  end
  -- The Studio screen is a presentation-wide pause lease, not an OFF switch.
  -- Keep song, world-event lifetime, atmospheric animation and every fixture
  -- exactly where they were until the dedicated studio exit releases it.
  if MusicMakerStudio.maintainSession(mod.game) then return end
  if trialEnabled529==nil and Settings.beginFrame then Settings.beginFrame() end
  -- dev.41: PerformanceGovernor is part of the live Poke Rave frame loop.
  -- WorldTour can arm a short expected-load window at a connected-map seam;
  -- without advancing the governor here that window never expires and AUTO
  -- performance remains stuck on stale frame timing. Update exactly once before
  -- world/show render consumers read its quality plan for this frame.
  safe(PerformanceGovernor.update,dt)
  forceSharedRendererDefaults()
  handleWorldTourControls()
  handleCustomMusicAction()
  -- Reconcile music-library changes before the audio update, not only later in
  -- render.hud. That makes PLAYER MUSIC take ownership in the same frame that
  -- the player selects it and guarantees its automatic linked-folder refresh
  -- happens before RaveMusic attempts to start a source.
  reconcileMusicChoicesFromHud()
  handleDirectorAction()
  local changed=false
  local okChanged,vChanged=safe(CustomMusic.update)
  if okChanged and vChanged then safe(RaveMusic.reloadCustomMusic) end
  -- PLAYER MUSIC is a live external library. If the selected folder currently
  -- indexes as empty, retry the real folder scan periodically while the player
  -- keeps PLAYER MUSIC selected. This recovers from a transient shell/provider
  -- miss and also discovers a song copied into the folder without requiring a
  -- library toggle or manual REFRESH action. The retry is deliberately slow so
  -- it has negligible impact on low-end hardware.
  if tostring(Settings.get("raveCatalog") or ""):lower()=="player" then
    local count=(CustomMusic.count and tonumber(CustomMusic.count())) or 0
    if count<=0 then
      playerMusicRecoveryClock=playerMusicRecoveryClock+math.max(0,math.min(.25,tonumber(dt) or 0))
      if playerMusicRecoveryClock>=2.0 then
        playerMusicRecoveryClock=0
        safe(CustomMusic.refreshForPlayback)
        safe(RaveMusic.reloadCustomMusic)
      end
    else
      playerMusicRecoveryClock=0
    end
  else
    playerMusicRecoveryClock=0
  end
  safe(Scene.sample)
  local sc=Scene and Scene.now or {}
  local frozen=sc.pauseMenu==true and tostring(Settings.get("pauseMenuWeather") or "animated"):lower()=="frozen"
  local visualDt=frozen and 0 or (tonumber(dt) or 0)
  local enabled=trialEnabled529
  if enabled==nil then enabled=enabledAuthority(level) end
  V._raveTickFrames=V._raveTickFrames+1
  local activeState=enabled and state or clearState
  channels.rave=enabled and 1 or 0
  if Scene.updateWeatherAnimationClock then safe(Scene.updateWeatherAnimationClock,visualDt,frozen,0) end
  -- Audio is the authoritative concert clock. Advance it first, then advance the
  -- World Tour event registry, then let every visual subsystem consume that one
  -- coherent snapshot. No renderer-owned clock is allowed to lead the music.
  local musicScale=Settings.raveMusicScale and Settings.raveMusicScale() or 1
  if V._menuPersonal529 then
    local pending=V._menuPersonal529;V._menuPersonal529=nil
    if enabled and musicScale>0 and masterGain()>0 and Settings.get('raveCatalog')=='mybeats' then safe(RaveMusic.selectMyBeat,pending.id,pending.opts) end
  end
  safe(RaveMusic.update,dt,enabled and "RAVE" or "CLEAR",masterGain()*musicScale,musicScale>0,Settings.get("raveSong"),{setBuilder=Settings.get("raveSetBuilder"),journey=Settings.get("raveSetJourney"),catalogSet=Settings.get("raveCatalog"),genreFocus=Settings.get("raveGenreFocus"),transitions=Settings.get("raveTransitions")})
  safe(WorldTour.update,dt)
  safe(RaveNPCs.update,visualDt)
  safe(VoxelAtmos.syncFromWeatherFx,activeState,Settings)
  safe(VoxelAtmos.update,visualDt)
end

if mod.hooks and type(mod.hooks.wrap)=="function" then
  mod.hooks:wrap("render.hud",function(next_,game,viewport)
    if Scene and Scene.setViewport then safe(Scene.setViewport,viewport) end
    -- RAVE ACTIVE must remain reversible even when the engine pipeline row is
    -- OFF. Some hosts do not call a pipeline's update function at rung 0, so
    -- reconciling only inside tickRave creates a split-brain state: the Mod
    -- Manager can say ON while the engine never gives Poke Rave a frame in
    -- which it can re-enable itself. render.hud is host-owned and continues to
    -- run regardless of the rave pipeline rung, making it the safe neutral
    -- place to reconcile the two controls in both directions.
    local P=enginePipelines()
    if P and type(P.level)=="function" then
      local okLevel,liveLevel=safe(P.level,"rave_fx")
      if okLevel and liveLevel~=nil then enabledAuthority(liveLevel) end
    end
    if Settings.get('raveSyncPause529')=='on' or RaveMusic.isMenuPause529() then
      V.syncMenuPause529(game,false,tostring(Settings.get('raveEnabled') or 'on'):lower()~='off')
    else
      reconcileMusicChoicesFromHud()
    end
    safe(WorldRehearsal966.update,game)
    local result=next_(game,viewport)
    -- The transport and World Tour summary formerly occupied the same
    -- top-right pixels at 1024x768. Share the live transport bounds with
    -- the summary; keep each approved control and its hitbox unchanged.
    local settingsOpen=SettingsMenu.isOpen(game)
    local showPlayback=not settingsOpen and overlayVisible(viewport)
    local playbackRect=nil
    if showPlayback then local ok,rect=safe(PlaybackOverlay.layout,viewport);if ok then playbackRect=rect end end
    local scene=Scene and Scene.now or {}
    if not settingsOpen and scene.pauseMenu~=true and (scene.visible=="world" or scene.visible=="battle") then
      safeCanvas(DirectorSpectacles.drawFullscreen,game,V.raveSpectacleSnapshot,Settings,RaveMusic)
    end
    safeCanvas(PlaybackOverlay.draw,viewport,showPlayback)
    if not settingsOpen then safeCanvas(WorldTourHUD.draw,viewport,playbackRect) end
    WorldRehearsal966._lastViewport=viewport
    if not settingsOpen then safeCanvas(WorldRehearsal966.draw,game,viewport) end
    -- Desktop Beat Maker is drawn AFTER the 160x144 game composite at native
    -- host resolution; its screen remains the authoritative project state.
    -- Beat Maker's actual host-size canvas is now drawn in its own final-layer
    -- wrapper. Painting here allows high-priority UI mods to draw after it,
    -- leaking transient overworld banners over the editing controls.
    -- The photosensitivity warning must remain readable at the host display's
    -- real resolution.  Its state paints the 160x144 game canvas black; this
    -- final HUD-space pass lays the supplied source artwork over the completed
    -- frame so safety text is never downsampled into Game Boy pixels first.
    safeCanvas(StartupWarning.drawHostOverlay,viewport)
    return result
  end)
  -- The game renders all HUD hooks through decreasing-priority wrappers.
  -- The top-priority wrapper calls downstream first, and paints ONLY when
  -- Beat Maker owns the screen. This is an ordering fix, not a blanket ban on
  -- native/other-mod location banners: they still render normally outdoors.
  mod.hooks:wrap("render.hud",function(next_,game,viewport)
    local result=next_(game,viewport)
    safeCanvas(MusicMakerStudio.drawApprovedHostOverlay,game,viewport)
    return result
  end,30000)
  -- Every native song choice (map, battle, direct, victory, etc.) passes this
  -- supported choke point. We do not replace the selected song; we only arm a
  -- short ownership guard before the engine creates/retargets its Source.
  mod.hooks:wrap("music.select",function(next_,song,ctx)
    local reason=type(ctx)=="table" and ctx.reason or "select"
    safe(RaveMusic.guardNativeMusic,"music.select:"..tostring(reason),1.50)
    return next_(song,ctx)
  end,10000)
  -- Highest-priority final duck. music.volume is re-applied by Gen1Recomp while
  -- a song is playing; returning zero after every downstream wrapper prevents a
  -- lower-priority audio mod from resurrecting native BGM under the rave mix.
  mod.hooks:wrap("music.volume",function(next_,volume,ctx)
    local base=next_(volume,ctx)
    if RaveMusic.ownsGameMusic and RaveMusic.ownsGameMusic() then return 0 end
    return base
  end,10000)
end

mod.content.render_pipelines:register("rave_fx",{
  label="Poke Rave",
  levels={"OFF","ON"},
  priority=6,
  update=tickRave,
  -- The visible world geometry is injected into the compatible voxel host's depth
  -- pass by VoxelAtmosBridge. Gen1Recomp still validates that every registered
  -- render pipeline owns at least one render stage, so provide an intentional
  -- pass-through final stage. It does not draw, allocate, or alter the frame.
  available=function() return false end,
  present=function(canvas,ctx)
    return canvas
  end,
  invalidate=function()
    -- Render-pipeline invalidation is a GPU/context-cache event (resize/hot
    -- reload), not a soundtrack stop. Keeping the streamed Source and ownership
    -- alive prevents a transition-sized hole where freshly selected map BGM can
    -- leak underneath Poke Rave. OFF is still handled by tickRave(level=0).
    if VoxelAtmos and VoxelAtmos.invalidate then safe(VoxelAtmos.invalidate) end
  end,
})

local publicExports={ version="4.2.0-dev.7", spectrumBands=32, spectrumRate=50, raveNpcVersion=RaveNPCs.VERSION, raveNpcState=RaveNPCs._state, worldTourVersion=WorldTour.VERSION, voxelDiagnostics=VoxelAtmos.diagnostics, worldTourState=WorldTour.describe, worldTourEvents=WorldTour.visibleEvents, worldTourRenderedEvents=WorldTour.visibleRenderedWorldEvents, worldTourFixtureAudit=WorldTour.fixtureAudit, directorProductionReview488=WorldTour.directorProductionReview488, tracks=RaveMusic.TRACKS, festival50=RaveMusic.TRACKS, original30=RaveMusic.ORIGINAL30, classic30=RaveMusic.ORIGINAL30, classic50=RaveMusic.ORIGINAL30,
  musicState=RaveMusic.describe, previousSong=RaveMusic.previous, pauseResume=RaveMusic.togglePause, nextSong=RaveMusic.next,
  toggleShuffle=RaveMusic.toggleShuffle, shuffleEnabled=RaveMusic.isShuffleEnabled, toggleRepeat=RaveMusic.toggleRepeat, repeatEnabled=RaveMusic.isRepeatEnabled,
  playbackWide=PlaybackOverlay.isWide, currentSongLabel=RaveMusic.currentLabel, resetSettingsCategory=resetSettingsCategory }
-- Developer-only live-audit seam. This is deliberately absent in normal player
-- sessions: POKEPORT_DEV=1 gives the cartridge-backed frame driver enough
-- authority to move the real music clock, exercise Director/settings changes,
-- and inspect persistent World Tour state without shipping a player-facing
-- cheat/control surface. The production render/audio/event paths remain the
-- exact ones used by ordinary play.
local developerAudit=(mod.developer==true)
if not developerAudit and type(os)=="table" and type(os.getenv)=="function" then developerAudit=(os.getenv("POKEPORT_DEV")=="1") end
if developerAudit then
  publicExports.qa={
    -- Pass985: disposable cartridge-backed *real UI path* rehearsal seam.
    -- Strictly developer-only; never saves, publishes, imports media or alters
    -- the seven Directors. Each action dispatches to the same editor handler
    -- as the visible SAVE A/B and camera buttons. A scripted driver is NOT a
    -- human pointer test or artistic approval.
    pass985NativeStudioAction=function(action,game,value)
      local Studio=MusicMakerStudio
      local sc=Studio._activeScreen
      if action=='open' then
        if not(game and ((game.overworld and game.stack and game.stack:top()==game.overworld)
            or (game.world and game.world.map and game.phase=='play'))) then
          return {ok=false,status='REAL YELLOW/CRYSTAL OVERWORLD MUST BE ACTIVE'}
        end
        local ok,reason=pcall(Studio.open,game)
        sc=Studio._activeScreen
        return {ok=ok and sc~=nil and game.stack:top()==sc,
          status=ok and 'BEAT MAKER OPEN' or tostring(reason),screenId=sc and sc.screenId}
      end
      if not(sc and game and sc.game==game and game.stack:top()==sc)then
        return {ok=false,status='NO ACTIVE NATIVE EDITOR SCREEN'}
      end
      local camera=Studio.camera969
      -- Pass1033: read-only workstation navigation in a disposable native song.
      -- The developer-only setup is the only writer; subsequent routes must
      -- preserve the project's source serial and original track IDs.
      if action=='context_setup1033' then
        local mm=V.require('MusicMaker')
        local p,why=mm.newProject{title='PASS1033 PRIVATE WORKSTATION QA',template='Empty Project',bpm=126}
        if not p then return {ok=false,status=tostring(why)}end
        local tr=mm.addTrack(p,'NATIVE LEAD','synth','Lead')
        local pat=tr and mm.addPattern(p,tr.id,'ORIGINAL MIDI',16)
        if not(tr and pat)then return {ok=false,status='TRACK OR PATTERN SETUP FAILED'}end
        sc.project=p;sc.tab=8;sc.approvedTab='MIXER';sc.mixerTrack=#p.tracks
        sc.fxTargetType='track';sc.fxTrackIndex=#p.tracks
        sc.approvedMixerPhoneDetail=false;sc.approvedWorkspaceTools=false
        sc._approvedOverlay=nil
        return {ok=true,status='ORIGINAL PROJECT TRACK/PATTERN CREATED FOR PRIVATE QA',
          trackId=tr.id,patternId=pat.id,projectId=p.id,sourceSerial=p._changeSerial}
      end
      -- Pass1073: native source-only workbench and painted-hit QA.  This is
      -- developer-only, in the disposable project and original game host.
      if action=='workbench1073' and type(value)=='string' then
        local p=sc.project
        local prior=p and (tonumber(p._changeSerial)or 0)
        local undo=p and #(p.undo or{}) or 0
        local result=Studio.approvedAction(sc,value)
        return {ok=result==true,status=tostring(sc.status),command=value,
          tab=sc.approvedTab,sourceSerial=p and p._changeSerial,
          serialUnchanged=p and (tonumber(p._changeSerial)or 0)==prior,
          undoUnchanged=p and #(p.undo or{})==undo,
          pane=sc._workbench1073 and sc._workbench1073.pane}
      end
      if action=='workbench1073_pointer' and type(value)=='string' then
        local ov=sc._approvedOverlay
        local p=sc.project
        if not(ov and p)then return{ok=false,status='NO PROJECT OR PAINTED HITMAP'}end
        local wb=Studio.workbench1073
        local command=wb and wb.command(value)
        if not(command and command.impact=='VIEW' and command.undo=='NONE')then
          return{ok=false,status='NOT A SOURCE-SAFE WORKBENCH COMMAND'}end
        local hit
        for _,h in ipairs(ov.hits or{})do if h.id==value then hit=h;break end end
        if not hit then return{ok=false,status='NO PAINTED WORKBENCH CONTROL '..value}end
        local previous=wb.state(sc)
        local prior=tonumber(p._changeSerial)or 0
        local undos=#(p.undo or{})
        local epoch=previous.layoutEpoch or 0
        local before=wb.exportUIPreferences(sc)
        local x=ov.ox+(hit.x+hit.w/2)*ov.scale
        local y=ov.oy+(hit.y+hit.h/2)*ov.scale
        sc:mousepressed(x,y,1);sc:mousereleased(x,y,1)
        local after=wb.exportUIPreferences(sc)
        local focus=value:match('^wb1073:focus:(%a+)$')
        local dock=value:match('^wb1073:dock:(%a+)$')
        local resize=value:match('^wb1073:resize:(%a+):[+-]$')
        local order=value:match('^wb1073:order:(%a+):[+-]$')
        local stateChanged=false
        if focus then stateChanged=after.focus==focus
        elseif dock then stateChanged=after.docks[dock]~=before.docks[dock]
        elseif resize then stateChanged=after.weights[resize]~=before.weights[resize]
        elseif order then
          local function at(t,v)for i,id in ipairs(t or{})do if id==v then return i end end end
          stateChanged=at(after.order,order)~=at(before.order,order)
        elseif value=='wb1073:reset' then
          stateChanged=after.focus=='all' and after.docks.browser and after.docks.inspector
            and not after.docks.devices and after.weights.browser==1
            and after.weights.inspector==1.22 and after.order[1]=='browser'
        end
        local serialUnchanged=(tonumber(p._changeSerial)or 0)==prior
        local undoUnchanged=#(p.undo or{})==undos
        local okay=stateChanged and wb.state(sc).layoutEpoch>epoch and serialUnchanged and undoUnchanged
        return {ok=okay,status=okay and'ORIGINAL PAINTED POINTER SOURCE-SAFE DOCK ACTION' or'WORKBENCH PAINTED ACTION FAILED',
          command=value,hitX=hit.x,hitY=hit.y,hitW=hit.w,hitH=hit.h,
          pane=after.focus,sourceSerial=p._changeSerial,
          serialUnchanged=serialUnchanged,undoUnchanged=undoUnchanged,
          undoDelta=#(p.undo or{})-undos,layoutEpoch=wb.state(sc).layoutEpoch}
      end
      -- Pass1073 dev.436: route-by-route original-host input/renderer witness.
      -- Each case begins with the isolated QA project and closes only the
      -- test-owned editor sheets. This never writes a user project or save.
      -- Command routes still dispatch through Studio.approvedAction.
      if action=='workbench436_route' and type(value)=='string' then
        local wb=Studio.workbench1073
        local cmd=wb.command('wb1073:go:'..value)
        if not(cmd and cmd.action)then return{ok=false,status='UNKNOWN ROUTE'}end
        for _,key in ipairs({'approvedWorkspaceMenu','approvedWorkspaceTools','approvedIdeas',
          'approvedTakeManager','approvedRecordSetup','approvedSmartCreate','approvedAudioClipTools',
          'approvedPadTools','approvedPianoTools','approvedPatternTools','approvedSynthDesign',
          'approvedSamplerTools','approvedMixSnapshots','approvedMixerRoute','approvedMixerEffect',
          'approvedFxMacros','approvedAddTrack','exportModal','keyboard','wizard',
          'approvedLoopLibrary','approvedSynthPatchLibrary','approvedBrowserFilters'})do sc[key]=nil end
        local p=sc.project
        if not p then return{ok=false,status='TEST PROJECT NOT OPEN'}end
        local serial=tonumber(p._changeSerial)or 0
        local undo=#(p.undo or{})
        local actionOk=Studio.approvedAction(sc,'wb1073:go:'..value)==true
        local sameSource=(tonumber(p._changeSerial)or 0)==serial and #(p.undo or{})==undo
        local routeTab=tostring(sc.approvedTab or '')
        local sourceHeld=(sc.project==p)
        -- A route may open a nested sheet. Verify it is the expected workspace
        -- or a documented modal/entry destination; do not fake tab coverage.
        return{ok=actionOk and sameSource and sourceHeld,
          status=actionOk and 'REAL HOST ROUTE DISPATCH' or tostring(sc.status),
          route=value,command=cmd.id,expectedTab=cmd.targetTab,tab=routeTab,
          sameSource=sourceHeld,serialUnchanged=(tonumber(p._changeSerial)or 0)==serial,
          undoUnchanged=#(p.undo or{})==undo,
          modalBlocked=wb.hasModal(sc)}
      end
      if action=='workbench1073_status' then
        local wb=Studio.workbench1073
        local v=wb and wb.state(sc)
        local overlay=sc._approvedOverlay
        local size=overlay and wb.geometry(overlay.w,overlay.h)
        local bad=overlay and wb.auditHits({w=overlay.virtualW,h=overlay.virtualH},overlay.hits)
        local M=V.require('MusicMaker')
        local saved=M.loadWorkbenchUIPreferences()
        local view=wb and wb.exportUIPreferences(sc)
        return{ok=wb~=nil,status='ORIGINAL HOST WORKBENCH STATE',
          pane=v and v.pane,tab=sc.approvedTab,routeCount=wb and #wb.ROUTES,
          profile=size and size.profile,paintedHits=overlay and #overlay.hits,
          outOfBounds=bad and #bad,sourceSerial=sc.project and sc.project._changeSerial,
          durable=sc._workbenchLayoutDurable435,saveReadback=type(saved)=='table',
          docks=view and view.docks,weights=view and view.weights,order=view and view.order,
          layoutEpoch=v and v.layoutEpoch,keyboardNav=v and v.keyboardNav435,
          keyboardTarget=v and v.keyboardTarget435}
      end
      -- Pass1073/dev.437: protected native source-only test setup. Everything
      -- below is in the disposable cartridge-backed editor, never a user song.
      if action=='workbench437_prepare_fx' then
        local mm=V.require('MusicMaker');local p=sc.project
        local tr=p and p.tracks and p.tracks[1]
        if not tr then return {ok=false,status='DISPOSABLE TRACK MISSING'}end
        local fx=mm.addTrackEffect(p,tr.id,{type='compressor',threshold=-10,ratio=2.5,
          attack=.02,release=.15,makeup=0})
        if not fx then return {ok=false,status='FX INSERT FAILED'}end
        sc.tab=9;sc.approvedTab='FX';sc.fxTargetType='track';sc.fxTrackIndex=1
        sc.fxEffectIndex=#(tr.effects or{});sc.fxParamIndex=1
        sc.approvedWorkspaceMenu=false;sc._approvedOverlay=nil
        sc._pass437TestFx=fx.id
        return{ok=true,status='DISPOSABLE FX PAINTED TEST PREPARED',effectId=fx.id}
      end
      if action=='workbench437_multitouch' then
        local p=sc.project;local o=sc._approvedOverlay
        local tr=p and p.tracks and p.tracks[1]
        if not(p and tr and o and sc.approvedTab=='FX')then
          return{ok=false,status='FX HAS NOT BEEN PAINTED'}end
        local fx,primary,secondary
        for _,q in ipairs(tr.effects or{})do if q.id==sc._pass437TestFx then fx=q end end
        if not fx then return{ok=false,status='TEST FX SOURCE MISSING'}end
        for _,hit in ipairs(o.hits or{})do
          if hit.id=='fxparam:'..tostring(fx.id)..':threshold' and hit.sliderX then primary=hit end
          if hit.id=='workspacemenu' or hit.id=='projectnav' or hit.id=='mobilemore' then
            secondary=secondary or hit
          end
        end
        if not(primary and secondary)then return{ok=false,status='PAINTED FX/ROUTE CONTROL MISSING'}end
        local wb=Studio.workbench1073
        local start=tonumber(fx.threshold)or 0
        local oldTab=sc.approvedTab;local oldProject=sc.project
        local undo=#(p.undo or{})
        local x=o.ox+(primary.sliderX+primary.sliderW*.3)*o.scale
        local y=o.oy+(primary.y+primary.h*.5)*o.scale
        local destX=o.ox+(primary.sliderX+primary.sliderW*.7)*o.scale
        local sx=o.ox+(secondary.x+secondary.w*.5)*o.scale
        local sy=o.oy+(secondary.y+secondary.h*.5)*o.scale
        sc:touchpressed('nativePrimary437',x,y,0,0,.9)
        local captured=sc._approvedFxDrag892 and sc._approvedFxDrag892.owner=='nativePrimary437'
        sc:touchpressed('nativeSecond437',sx,sy,0,0,.9)
        local suppressed=sc.approvedTab==oldTab and sc.project==oldProject and
          not sc.approvedWorkspaceMenu and not sc.approvedWorkspaceTools and
          sc._approvedFxDrag892 and sc._approvedFxDrag892.owner=='nativePrimary437'
        sc:touchreleased('nativeSecond437',sx,sy,0,0,.9)
        local retained=wb.nativeTouchOwner(sc)=='nativePrimary437'
        sc:touchmoved('nativePrimary437',destX,y,destX-x,0,.9)
        sc:touchreleased('nativePrimary437',destX,y,0,0,.9)
        local changed=tonumber(fx.threshold)or 0
        local delta=#(p.undo or{})-undo
        local clean=sc._approvedFxDrag892==nil and wb.nativeTouchOwner(sc)==nil
        return{ok=captured and suppressed and retained and clean and
          changed~=start and delta==1,
          status='ORIGINAL-HOST MULTIFINGER FX + ROUTE ARBITRATION',
          captured=captured,suppressed=suppressed,retained=retained,clean=clean,
          ownerAfter=wb.nativeTouchOwner(sc),undoDelta=delta,
          sourceBefore=start,sourceAfter=changed,tab=sc.approvedTab,
          sourceProjectUnchanged=sc.project==oldProject}
      end
      -- Original host's real input handler and paint hitmap, developer-only.
      -- No synthetic view-state setters, no source edit, no saving user songs.
      if action=='workbench1073_keyboard435' and type(value)=='string' then
        local keys={CTRL_SHIFT_D={'d',{ctrl=true,shift=true}},TAB={'tab',{}},SHIFT_TAB={'tab',{shift=true}},
          RETURN={'return',{}},ESC={'escape',{}},LEFT={'left',{}},RIGHT={'right',{}},UP={'up',{}},DOWN={'down',{}}}
        local event=keys[value];if not event then return{ok=false,status='INVALID KEY'}end
        local p=sc.project;local before=p and (tonumber(p._changeSerial)or 0);local undos=p and #(p.undo or{})
        local ok,ret=pcall(sc.keypressed,sc,event[1],event[2]);local wb=Studio.workbench1073
        local v=wb.state(sc)
        return{ok=ok and ret==true,status=ok and 'REAL NATIVE STUDIO KEY HANDLER' or tostring(ret),
          keyboardNav=v.keyboardNav435,keyboardTarget=wb.focusedId(sc),layoutEpoch=v.layoutEpoch,
          serialUnchanged=not p or (tonumber(p._changeSerial)or 0)==before,
          undoUnchanged=not p or #(p.undo or{})==undos}
      end
      if action=='workbench1073_touch435' and type(value)=='string' then
        local overlay=sc._approvedOverlay;local wb=Studio.workbench1073
        if not overlay then return{ok=false,status='PAINT NOT READY'}end
        local h;for _,v in ipairs(overlay.hits or{})do if v.id==value then h=v;break end end
        if not h then return{ok=false,status='TOUCH HIT MISSING '..value}end
        local p=sc.project;local before=p and (tonumber(p._changeSerial)or 0);local undos=p and #(p.undo or{})
        local prior=wb.exportUIPreferences(sc);local epoch=wb.state(sc).layoutEpoch
        local x=overlay.ox+(h.x+h.w/2)*overlay.scale;local y=overlay.oy+(h.y+h.h/2)*overlay.scale
        sc:touchpressed('qa435',x,y,.75);sc:touchreleased('qa435',x,y)
        local view=wb.exportUIPreferences(sc)
        local changed=not (view.focus==prior.focus and view.docks.browser==prior.docks.browser and
          view.docks.inspector==prior.docks.inspector and view.docks.devices==prior.docks.devices and
          view.weights.inspector==prior.weights.inspector and view.weights.devices==prior.weights.devices)
        return{ok=changed and wb.state(sc).layoutEpoch>epoch,status='ORIGINAL HOST STUDIO TOUCH INPUT',
          serialUnchanged=not p or (tonumber(p._changeSerial)or 0)==before,
          undoUnchanged=not p or #(p.undo or{})==undos,
          durable=sc._workbenchLayoutDurable435}
      end
      if action=='context_filter1033' then
        local chosen=tonumber(value)
        local serial=sc.project and sc.project._changeSerial
        local ok=chosen and Studio.approvedAction(sc,'sample_cat_direct1033:'..math.floor(chosen))
        return {ok=ok==true,status=tostring(sc.status),
          sourceSerial=sc.project and sc.project._changeSerial,originalSerial=serial,
          categoryIndex=sc.sampleCategoryIndex}
      end
      if action=='context_route1033' then
        local serial=sc.project and sc.project._changeSerial
        local route=tostring(value or'')
        local ok=Studio.approvedAction(sc,'proctx1030:'..route)
        local tr=sc.project and sc.project.tracks and sc.project.tracks[sc.mixerTrack or 0]
        return {ok=ok==true,status=tostring(sc.status),view=Studio.TABS[sc.tab],
          sourceSerial=sc.project and sc.project._changeSerial,
          originalSerial=serial,trackId=tr and tr.id or sc.trackId,
          melodyTrackId=sc.melodyTrackId,fxTrackIndex=sc.fxTrackIndex}
      end
      -- Pass1059-1060 developer-only native editor navigation. This is a
      -- disposable, cartridge-backed screenshot route, NOT manual pointer QA.
      -- Never registered in public/player exports or saved to the user's song.
      if action=='review_synth429' then
        local tr=sc.project and sc.project.tracks and sc.project.tracks[1]
        if not(tr and tr.synth)then return {ok=false,status='CREATE DISPOSABLE SYNTH TRACK FIRST'}end
        for i,name in ipairs(Studio.TABS or{})do if name=='SYNTH'then sc.tab=i;break end end
        sc.approvedTab='SYNTH';sc.melodyTrackId=tr.id
        sc._approvedOverlay=nil
        local ok=Studio.approvedAction(sc,'synthdesign')
        if not ok then return{ok=false,status='SYNTH DESIGN DID NOT OPEN'}end
        local page=tonumber(value)or 4
        sc.approvedSynthDesignPage=math.max(1,math.min(8,math.floor(page)))
        return {ok=true,status='SYNTH ADSR AUTHORING / UI REVIEW',page=sc.approvedSynthDesignPage,
          trackId=tr.id,serial=sc.project._changeSerial}
      end
      if action=='review_light429' then
        local p=sc.project
        if not p then return{ok=false,status='MISSING DISPOSABLE PROJECT'}end
        local mm=V.require('MusicMaker')
        local fixtures=p.lightshow and p.lightshow.fixtures or{}
        if #fixtures==0 then
          local ow=Scene.overworld()
          local map=ow and ow.map and tostring(ow.map.id)or'QA_DISPOSABLE_ONLY'
          for i=1,6 do
            local x=6+(i%3)*10;local z=5+math.floor((i-1)/3)*14
            local f,why=mm.addLightFixture(p,{name='NATIVE UI PATCH '..i,
              role='laser_projector',anchorMode='WORLD_FIXED',mapId=map,
              x=x,y=8,z=z,targetX=x+6,targetY=0,targetZ=z+5,
              beamAngle=12,range=66})
            if not f then return {ok=false,status=tostring(why)} end
          end
          fixtures=p.lightshow.fixtures
        end
        for i,name in ipairs(Studio.TABS or{})do if name=='LIGHTSHOW'then sc.tab=i;break end end
        sc.approvedSynthDesign=false;sc.approvedTab='LIGHTSHOW'
        sc.lightStudioMode='RIG';sc.lightRigPage='PLAN';sc.lightRigIndex=1
        sc._approvedOverlay=nil
        return {ok=true,status='NATIVE LIGHT FX PATCH MAP / UI REVIEW',
          fixtureCount=#fixtures,serial=p._changeSerial}
      end
      -- Pass1064-1068: real original-host, PRIVATE disposable DSP EQ UI QA.
      -- The fixture uses the actual MusicMaker.addTrackEffect path, never
      -- user projects, protected saves, or public exports without developerAudit.
      if action=='review_mixer431' or action=='review_eq431' or
         action=='review_eq_auto431' or action=='review_eq_flat431' then
        local mm=V.require('MusicMaker')
        local p=sc.project;local tr=p and p.tracks and p.tracks[1]
        if not(tr and tr.id)then return{ok=false,status='MISSING DISPOSABLE TRACK'}end
        local fx
        for _,q in ipairs(tr.effects or{})do if q.type=='eq' then fx=q;break end end
        if not fx then
          fx=mm.addTrackEffect(p,tr.id,{type='eq',enabled=true,low=7,mid=-4,high=-12})
        end
        if not(fx and fx.type=='eq')then return{ok=false,status='INSERT EQ FAILED'}end
        sc.approvedSynthDesign=false;sc.fxTargetType='track';sc.fxTrackIndex=1
        sc.mixerTrack=1;sc.tab=8;sc.approvedTab='MIXER';sc._approvedOverlay=nil
        if action=='review_mixer431' then
          return{ok=true,status='SOURCE MIXER / EXISTING EQ',effectId=fx.id,
            serial=p._changeSerial,low=fx.low,mid=fx.mid,high=fx.high}
        end
        local serial=p._changeSerial
        local routed=Studio.approvedAction(sc,'mixgotoeq431')
        if not routed then return{ok=false,status='EQ MIXER ROUTE FAILED'}end
        if p._changeSerial~=serial then return{ok=false,status='NAVIGATION MUTATED PROJECT'}end
        sc.approvedTab='FX';sc._approvedOverlay=nil
        if action=='review_eq_auto431' then
          if not Studio.approvedAction(sc,'fxeqmode:toggle431')then
            return{ok=false,status='REAL AUTOMATION VIEW FAILED'}end
        elseif action=='review_eq_flat431' then
          if not Studio.approvedAction(sc,'fxeqflat431')then
            return{ok=false,status='REAL DSP FLAT RESET FAILED'}end
        end
        return{ok=true,status='SOURCE DSP EQ / '..tostring(sc.fxEqView431),
          effectId=fx.id,view=sc.fxEqView431,
          low=fx.low,mid=fx.mid,high=fx.high,serial=p._changeSerial,
          navigationUnchanged=p._changeSerial==serial or action=='review_eq_flat431'}
      end
      -- Pass1069-1072: original-host PHYSICAL-EVENT-ROUTE QA. This uses the
      -- same screen mouse/touch dispatch as the player, not approvedAction.
      -- Only the disposable project from context_setup1033 may be used.
      if action=='eq_mouse432' or action=='eq_touch432' then
        local p=sc.project;local tr=p and p.tracks and p.tracks[1]
        local fx=tr and tr.effects and tr.effects[1]
        local o=sc._approvedOverlay
        local isTouch=action=='eq_touch432'
        local field=isTouch and'mid'or'low'
        local id=fx and('eqnode431:'..tostring(fx.id)..':'..field)
        if not(fx and fx.type=='eq' and o and sc.approvedTab=='FX')then
          return{ok=false,status='EQ VIEW NOT LIVE / RENDER CURRENT HITMAP FIRST'}
        end
        local hit
        for _,h in ipairs(o.hits or{})do if h.id==id and h.kind=='eq431-node'then hit=h;break end end
        if not hit then return{ok=false,status='SOURCE EQ CONTROL NOT VISIBLE: '..tostring(id)}end
        local start=tonumber(fx[field])or 0;local other=tonumber(fx[isTouch and'low'or'mid'])or 0
        local serial=p._changeSerial;local undos=#(p.undo or{})
        local x=o.ox+(hit.x+hit.w/2)*o.scale
        local y=o.oy+(hit.y+hit.h/2)*o.scale
        local delta=(isTouch and 30 or-30)*o.scale
        if isTouch then
          sc:touchpressed('qa-touch432',x,y,0,0,.8)
          sc:touchmoved('qa-touch432',x,y+delta,0,delta)
          sc:touchreleased('qa-touch432',x,y+delta,0,0,.8)
        else
          sc:mousepressed(x,y,1)
          sc:mousemoved(x,y+delta,0,delta)
          sc:mousereleased(x,y+delta,1)
        end
        local changed=tonumber(fx[field])or 0
        local changedOther=tonumber(fx[isTouch and'low'or'mid'])or 0
        local valid=(changed~=start)and changedOther==other
          and # (p.undo or{})==undos+1 and (tonumber(p._changeSerial)or 0)>serial
        return{ok=valid,status=valid and'HOST POINTER COMMIT + ONE UNDO' or 'HOST INPUT NO-EDIT / INSPECT',
          mode=isTouch and'TOUCH'or'MOUSE',field=field,before=start,after=changed,
          otherBefore=other,otherAfter=changedOther,sourceSerial=p._changeSerial,
          undoDelta=#(p.undo or{})-undos}
      end
      if action=='review_master_stale432' or action=='review_master_legacy432' then
        local mm=V.require('MusicMaker');local p=sc.project
        if not p then return{ok=false,status='NO PRIVATE PROJECT'}end
        local serial=tonumber(p._changeSerial)or 0
        -- ZERO manufactured audio readings: only a provenance status fixture.
        if action=='review_master_legacy432'then p.masterAnalysis={}
        else p.masterAnalysis={sourceProjectId=tostring(p.id),sourceProjectSerial=serial-1}end
        sc.approvedTab='MASTER';sc.tab=10;sc.proMasterFocus=false;sc.masterPlanPreview=nil
        sc._approvedOverlay=nil
        local current,why=mm.masterAnalysisStatus(p)
        local plan=mm.analysisMasterPlan(p)
        return{ok=(not current and plan==nil and serial==(p._changeSerial or 0)),
          status=why,serial=p._changeSerial,analysisBlocked=plan==nil}
      end
      if action=='review_select429' then
        local p=sc.project;local serial=p and p._changeSerial
        local idx=tonumber(value)or 2
        local ok=Studio.approvedAction(sc,'lightrig:select:'..tostring(math.floor(idx)))
        return {ok=ok==true,status=tostring(sc.status),selected=sc.lightRigIndex,
          serial=p and p._changeSerial,unchanged=(serial==p._changeSerial)}
      end
      if action=='author' or action=='author_multi' or action=='author_long' then
        local mm=V.require('MusicMaker')
        local ow=Scene.overworld()
        local player=ow and (ow.player or ow.hero or ow.avatar)
        local map=ow and ow.map and ow.map.id
        local px,pz=player and tonumber(player.px),player and tonumber(player.py)
        if not(map and px and pz and px==px and pz==pz)then
          return {ok=false,status='NO REAL MAP/PLAYER FOR WORLD-FIXED FIXTURE'}
        end
        local p,reason=mm.newProject{title='PASS985 NATIVE OPTICAL A/B TEST ONLY',template='Empty Project',bpm=120}
        if not p then return{ok=false,status=tostring(reason)}end
        -- Pass989: take only the original host's *already rendered* player
        -- view vector when authoring a disposable world-space fixture. Yellow
        -- can face south while Crystal faces east. Using a hard-coded +Z
        -- trial proved the first case but let the second fail the real
        -- frustum culler; never alter the culler or camera to force evidence.
        -- Once authored the fixture is WORLD_FIXED, not camera-attached.
        local D=V.require('DramalessAtmos')
        local vox=D and D.voxel3d and D.voxel3d()
        local eye,focus=vox and vox.eye,vox and vox.focus
        local dx=(type(eye)=='table' and type(focus)=='table')and
          (tonumber(focus[1]) or 0)-(tonumber(eye[1]) or 0) or 0
        local dz=(type(eye)=='table' and type(focus)=='table')and
          (tonumber(focus[3]) or 0)-(tonumber(eye[3]) or 0) or 0
        local horizontal=math.sqrt(dx*dx+dz*dz)
        if horizontal<.001 then
          return {ok=false,status='NO GENUINE FIRST-PERSON DIRECTION'}
        end
        local forwardX,forwardZ=dx/horizontal,dz/horizontal
        local rightX,rightZ=forwardZ,-forwardX
        local tx=px+forwardX*24+rightX*8
        local tz=pz+forwardZ*24+rightZ*8
        local f,why=mm.addLightFixture(p,{name='PASS985 3D WORLD LASER',role='laser_projector',
          mapId=tostring(map),anchorMode='WORLD_FIXED',enabled=true,
          x=tx,y=19,z=tz,targetX=tx+forwardX*28,targetY=0,targetZ=tz+forwardZ*28,
          beamAngle=12,range=96})
        if not f then return{ok=false,status=tostring(why)}end
        local cue=mm.addLightCue(p,{type='laser_activation',bar=0,duration=8,
          amount=1.0,fixtureId=f.id,anchorMode='WORLD_FIXED',manualLock=true,origin='MANUAL'})
        if not cue then return{ok=false,status='CUE AUTHORING FAILED'}end
        local moved,whyMove=mm.setLightCueFixtureMotion(p,cue.id,{
          {at=0,dx=0,dy=0,dz=0,mix=.12,curve='LINEAR'},
          {at=1,dx=12,dy=0,dz=6,mix=.88,curve='LINEAR'}})
        if not moved then return{ok=false,status=tostring(whyMove)}end
        -- Pass994: independent second authored head. This is a disposable,
        -- explicitly developer-only real-map fixture, never a duplicate mesh
        -- or a camera-attached synthetic light. The same production add/edit
        -- path is used for both project fixtures and source motor curves.
        local secondFixture=nil
        if action=='author_multi' or action=='author_long' then
          -- Place within the same certified real-world contact corridor as
          -- head one; the opposite side of Route 19 can be empty ocean with
          -- no solid ray endpoint, which correctly suppresses that beam.
          local sx=tx+rightX*1.6
          local sz=tz+rightZ*1.6
          local sf,whyF=mm.addLightFixture(p,{
            name='PASS994 SECOND WORLD LASER',role='laser_projector',
            mapId=tostring(map),anchorMode='WORLD_FIXED',enabled=true,
            x=sx,y=19,z=sz,targetX=sx+forwardX*28+rightX*1.6,
            targetY=0,targetZ=sz+forwardZ*28+rightZ*1.6,
            beamAngle=12,range=96})
          if not sf then return {ok=false,status=tostring(whyF)} end
          secondFixture=sf
          local scue,whyCue=mm.addLightCue(p,{type='laser_activation',bar=0,
            duration=8,amount=1.0,fixtureId=sf.id,
            anchorMode='WORLD_FIXED',manualLock=true,origin='MANUAL'})
          if not scue then return{ok=false,status=tostring(whyCue)}end
          local okMove,whyMotion=mm.setLightCueFixtureMotion(p,scue.id,{
            {at=0,dx=-1,dy=0,dz=0,mix=.70,curve='LINEAR'},
            {at=1,dx=-7,dy=0,dz=5,mix=.25,curve='LINEAR'}})
          if not okMove then return{ok=false,status=tostring(whyMotion)}end
        end
        -- Pass1012-1013: DEVELOPER-ONLY extended original-renderer source
        -- witness. 128 musical bars, 96 independently authored cues and eight
        -- real map fixtures. No standalone synthetic lighting renderer, no
        -- camera attached fixture, and no cartridge/media modification.
        if action=='author_long' then
          local heads={f,secondFixture}
          for index=3,8 do
            local lateral=(index-4.5)*.25
            local head,reasonLong=mm.addLightFixture(p,{
              name='PASS1013 SOURCE LONG-FORM HEAD '..index,
              role='laser_projector',mapId=tostring(map),
              anchorMode='WORLD_FIXED',enabled=true,
              x=tx+rightX*lateral,y=19,z=tz+rightZ*lateral,
              targetX=tx+forwardX*28+rightX*lateral,
              targetY=0,targetZ=tz+forwardZ*28+rightZ*lateral,
              beamAngle=12,range=96})
            if not head then return {ok=false,status='LONG RIG: '..tostring(reasonLong)} end
            heads[index]=head
          end
          for index=3,96 do
            local slot=index-1
            local startBar=math.floor(slot/3)*4+(slot%3)*.5
            local head=heads[slot%8+1]
            local c,whyLong=mm.addLightCue(p,{type='laser_activation',
              bar=startBar,duration=8,amount=.75,
              fixtureId=head.id,anchorMode='WORLD_FIXED',
              manualLock=true,origin='MANUAL'})
            if not c then return {ok=false,status='LONG CUE: '..tostring(whyLong)} end
            local moved,whyMoveLong=mm.setLightCueFixtureMotion(p,c.id,{
              {at=0,dx=0,dy=0,dz=0,mix=.13,curve='LINEAR'},
              {at=1,dx=6+(index%4),dy=0,dz=3,mix=.80,curve='SMOOTH'}})
            if not moved then return {ok=false,status='LONG MOTION: '..tostring(whyMoveLong)} end
          end
        end
        sc.project=p;sc.transport=mm.newTransport(p,{fastPreview=true})
        for i,name in ipairs(Studio.TABS or{})do if name=='LIGHTSHOW'then sc.tab=i;break end end
        sc.approvedTab='LIGHTSHOW';sc.lightStudioMode='CAMERA'
        sc.lightCameraView=camera.currentPlayerMode()=='fpv'and 'FPV'or'PLAYER'
        sc.lightCueIndex=1;sc.lightPreviewMode972='ALL'
        sc.lightPreviewCursor971=1.0
        return {ok=true,status=action=='author_long' and 'AUTHORED 128-BAR NATIVE LONG SHOW'
            or (secondFixture and 'AUTHORED TWO WORLD-FIXED LASERS'
            or 'AUTHORED ONE MOVING WORLD-FIXED LASER'),
          cueCount=#p.lightshow.cues,fixtureCount=#p.lightshow.fixtures,
          projectId=p.id,fixtureId=f.id,secondFixtureId=secondFixture and secondFixture.id,
          cueId=cue.id,map=tostring(map),
          fixtureX=f.x,fixtureZ=f.z,mode=camera.currentPlayerMode(),
          view=sc.lightCameraView,sourceSerial=p._changeSerial}
      end
      if action=='live' then
        local ok=Studio.approvedAction(sc,'lightcameralive')
        return {ok=ok==true,status=tostring(sc.status),live=sc._raveLiveCamera970==true,
          mode=camera.currentPlayerMode(),view=sc.lightCameraView}
      end
      if action=='seek' then
        local Clock=Studio.lightSourceClock971
        local ok,reason=Clock.seek(sc,tonumber(value))
        return {ok=ok==true,status=tostring(reason),sourceSeconds=Clock.cursor(sc)}
      end
      if action=='A' or action=='B' then
        local ok=Studio.approvedAction(sc,'lightcapture975:'..action)
        return {ok=ok==true,status=tostring(sc.status),
          receipt=camera.comparisonReceipt(sc,action)}
      end
      -- Pass995-999: developer-only semantic action driver uses the EXACT
      -- player-facing full-canvas buttons, while evidence comes from the
      -- original real 3D host framebuffer and completed optical receipts.
      -- Pass1014-1018 developer-only workstation layout QA.  Uses the
      -- EXACT player-facing action IDs; never adjusts fixture positions,
      -- publishes a song or writes player data.
      -- Pass1019-1025: safe read-only workstation navigation in the REAL
      -- host with the same visible pointer actions and source serial guards.
      if action=='timelinestatus' then
        local q=sc._raveDeskTimeline1020
        return {ok=q~=nil,status='SHARED 3D SONG TIMELINE',first=q and q.first,
          span=q and q.span,visible=q and q.hitCount,occluded=q and q.occluded,
          cueCount=q and q.cueCount,sourceSerial=sc.project and sc.project._changeSerial,
          selected=sc.arrangeDockLightCueId,pro=sc._raveProDesk1014==true}
      end
      if action=='timeline' and type(value)=='string' then
        local allowed={prev=true,next=true,zoomout=true,zoomin=true,filter=true}
        if not allowed[value]then return{ok=false,status='BAD TIMELINE COMMAND'} end
        local ok=Studio.approvedAction(sc,'lighttimeline1020:'..value)
        return{ok=ok==true,status=tostring(sc.status),sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='deskcue' then
        local q=sc._raveDeskTimeline1020
        local name=type(value)=='string' and value or nil
        if not name and q and q.drawn then
          for _,entry in ipairs(q.drawn)do if q.visible[entry.id]then name=entry.id;break end end
        end
        if not(name and q and q.visible[name])then return{ok=false,status='NO VISIBLE CUE TO SELECT'}end
        local ok=Studio.approvedAction(sc,'lightdeskcue1020:'..name)
        return{ok=ok==true,status=tostring(sc.status),selected=sc.arrangeDockLightCueId,
          sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='deskpane' and type(value)=='string' then
        local ok=Studio.approvedAction(sc,'lightdeskpane1021:'..value)
        return{ok=ok==true,status=tostring(sc.status),mode=sc._raveDeskPane1021,
         sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='deskedit' and type(value)=='string' then
        local ok=Studio.approvedAction(sc,'lightdeskedit1023:'..value)
        return{ok=ok==true,status=tostring(sc.status),mode=sc.lightStudioMode,
          sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='desk' or action=='deskstatus' then
        local ok=(action=='deskstatus') or Studio.approvedAction(sc,'lightprodesk1014')
        local g=sc._raveDeskGeometry1014
        return {ok=ok==true,status=tostring(sc.status),pro=sc._raveProDesk1014==true,
          dockW=g and g.w,selected=g and g.rigIndex,
          fixtureCount=g and g.fixtureCount,sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='deskfixture' then
        local i=tonumber(value)
        if not i or i<1 or i>64 then return{ok=false,status='INVALID FIXTURE INDEX'}end
        local ok=Studio.approvedAction(sc,'lightdeskfixture1014:'..tostring(math.floor(i)))
        return {ok=ok==true,status=tostring(sc.status),selected=sc.lightRigIndex,
          sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='worktab' and type(value)=='string' then
        local ok=Studio.approvedAction(sc,'lightworktab1015:'..value)
        return {ok=ok==true,status=tostring(sc.status),mode=sc.lightStudioMode,
          sourceSerial=sc.project and sc.project._changeSerial}
      end
      if action=='fullcanvas' then
        local ok=Studio.approvedAction(sc,sc._raveFullCanvas995 and
          'lightfullclose995' or 'lightfullscreen995')
        return {ok=ok==true,status=tostring(sc.status),full=sc._raveFullCanvas995==true,
          sourceSerial=sc.project and sc.project._changeSerial,
          live=sc._raveLiveCamera970==true}
      end
      if action=='wipe' then
        local ok=Studio.approvedAction(sc,'lightfocuspair995')
        local eligible,reason=camera.comparisonEligibility(sc)
        local q=sc._raveFocusInspect995
        return {ok=ok==true,status=tostring(sc.status),mode=q and q.mode,
          full=sc._raveFullCanvas995==true,wipe=sc._raveFocusPair995==true,
          sourceSerial=sc.project and sc.project._changeSerial,
          eligible=eligible,reason=reason,zoom=q and q.image and q.image.scale,
          previewW=q and q.image and q.image.w,previewH=q and q.image and q.image.h}
      end
      if action=='focusview' and (value=='LIVE' or value=='A' or value=='B') then
        local ok=Studio.approvedAction(sc,'lightfocusview995:'..value)
        return {ok=ok==true,status=tostring(sc.status),view=sc._raveCompareView975,
          wipe=sc._raveFocusPair995==true}
      end
      if action=='review' or action=='review_status' then
        local ok=(action=='review') and Studio.approvedAction(sc,'lightreview1007') or true
        local report,why=Studio.lightReview1007.current(sc)
        return {ok=ok and report~=nil,status=tostring(sc.status),
          issues=report and report.issueCount,laserCues=report and report.laserCues,
          validCues=report and report.validCues,
          maxOverlap=report and report.maxLaserOverlap,
          songSeconds=report and report.total,sourceOnly=report and report.sourceOnly,
          hardwareSafetyCertified=report and report.hardwareSafetyCertified,
          reason=why,serial=sc.project and sc.project._changeSerial}
      end
      if action=='review_next' or action=='review_prev' then
        local key=action=='review_next' and 'lightissue1008:+' or 'lightissue1008:-'
        local ok=Studio.approvedAction(sc,key)
        return {ok=ok==true,status=tostring(sc.status),
          cursor=Studio.lightSourceClock971.cursor(sc),
          serial=sc.project and sc.project._changeSerial}
      end
      if action=='focus_status' then
        local q=sc._raveFocusInspect995
        local eligible,reason=camera.comparisonEligibility(sc)
        return {ok=q~=nil,status=tostring(sc.status),full=sc._raveFullCanvas995==true,
          mode=q and q.mode,live=sc._raveLiveCamera970==true,
          eligible=eligible,reason=reason,sourceSerial=sc.project and sc.project._changeSerial,
          previewW=q and q.image and q.image.w,previewH=q and q.image and q.image.h,
          zoom=q and q.image and q.image.scale}
      end
      if action=='panel' then
        local ok=Studio.approvedAction(sc,'lightcamerafocus988')
        return {ok=ok==true,status=tostring(sc.status),large=sc._raveCameraLargePreview988~=false}
      end
      if action=='angle' and type(value)=='string' then
        local allowed={PLAYER=true,FPV=true,ANGLE35=true,LOOKUP=true,LOOKDOWN=true,
          LEFT=true,RIGHT=true,BACK=true,LOW=true,HIGH=true,OVERHEAD=true}
        if not allowed[value] then return {ok=false,status='INVALID CAMERA'}end
        local ok=Studio.approvedAction(sc,'lightcameraview:'..value)
        return {ok=ok==true,status=tostring(sc.status),view=sc.lightCameraView}
      end
      if action=='wipesplit' then
        local pct=tonumber(value)
        if not pct or pct~=pct then return{ok=false,status='INVALID WIPE POSITION'} end
        local ok=Studio.approvedAction(sc,string.format('lightwipesplit1002:%.5f',pct))
        return {ok=ok==true,status=tostring(sc.status),
          split=sc._raveWipeSplit1002,dirty=sc.project and sc.project.dirty,
          serial=sc.project and sc.project._changeSerial}
      end
      if action=='songseek' then
        local q=tonumber(value)
        if not q or q~=q then return {ok=false,status='INVALID SONG FRACTION'} end
        local ok=Studio.approvedAction(sc,string.format('lightsongseek1004:%.5f',q))
        return {ok=ok==true,status=tostring(sc.status),
          cursor=Studio.lightSourceClock971.cursor(sc),serial=sc.project and sc.project._changeSerial}
      end
      if action=='bar' then
        if value~=-1 and value~=1 then return {ok=false,status='INVALID BAR DIRECTION'} end
        local ok=Studio.approvedAction(sc,value<0 and'lightsource971:barprev'or'lightsource971:barnext')
        return {ok=ok==true,status=tostring(sc.status),
          cursor=Studio.lightSourceClock971.cursor(sc),serial=sc.project and sc.project._changeSerial}
      end
      if action=='beam' then
        local ok=Studio.approvedAction(sc,'lightcomparebeam:+')
        return {ok=ok==true,status=tostring(sc.status),
          focus=camera.comparisonFocusLabel(sc),
          summary=camera.comparisonSummary(sc),
          beamFocus=camera.comparisonFocusLabel(sc),
          pairedBeams=#camera.comparisonBeamChoices(sc),
          vector=camera.comparisonVectorDetail(sc)}
      end
      if action=='view' then
        local ok=Studio.approvedAction(sc,'lightcompare975')
        return {ok=ok==true,status=tostring(sc.status),
          view=sc._raveCompareView975,summary=camera.comparisonSummary(sc)}
      end
      if action=='camera' then
        local D=V.require('DramalessAtmos')
        local vox=D.voxel3d and D.voxel3d() or D._Voxel3D
        local out={ok=type(vox)=='table',cameraType=type(vox and vox.camera),
          projectionType=type(vox and vox.viewProjection),map=tostring((Scene.overworld() or{}).map and (Scene.overworld().map.id))}
        local c=vox and vox.camera
        if type(c)=='table' then
          for k,v in pairs(c) do
            if type(v)=='number' or type(v)=='string' or type(v)=='boolean' then out['camera_'..tostring(k)]=v
            elseif type(v)=='table' then
              local x,y,z=tonumber(v[1]),tonumber(v[2]),tonumber(v[3])
              if x and y and z then out['camera_'..tostring(k)]=string.format('%f,%f,%f',x,y,z)
              else out['camera_'..tostring(k)]=tostring(v)end
            end
          end
        end
        return out
      end
      if action=='status' then
        local frame,reason=camera.liveFrameFor(sc)
        local C=V.require('VoxelAtmosBridge')
        local d=C.diagnostics and C.diagnostics()or{}
        local a=sc._raveCompare975 and sc._raveCompare975.A
        local b=sc._raveCompare975 and sc._raveCompare975.B
        local function pose(q)
          local v=q and q.cameraPose
          if type(v)~='table'then return 'NONE'end
          return string.format('%.3f,%.3f,%.3f|%.3f,%.3f,%.3f',
            tonumber(v[1])or 0,tonumber(v[2])or 0,tonumber(v[3])or 0,
            tonumber(v[4])or 0,tonumber(v[5])or 0,tonumber(v[6])or 0)
        end
        local optical=C.completedStudioOptics974 and C.completedStudioOptics974() or{}
        local dA=V.require('DramalessAtmos')
        local nativeStats=dA and dA._cin and dA._cin._raveAuthoredFixtureStats957 or{}
        return {ok=frame~=nil,status=tostring(reason),live=sc._raveLiveCamera970==true,
          examined=nativeStats.examined,prepared=nativeStats.prepared,
          renderable=nativeStats.renderable,missingContact=nativeStats.missingContact,
          actorOccluded=nativeStats.actorOccluded,budgetSkipped=nativeStats.budgetSkipped,
          sceneSerial=d.endScenes,sceneActive=d.active,eligible=d.lastSceneEligible,
          poseA=pose(a),poseB=pose(b),renderPose=frame and frame.renderedPose and
            table.concat(frame.renderedPose,',') or 'NONE',
          opticalReason=tostring(optical.reason),submitted=optical.submitted,
          paired=frame and frame.pairedStudioScene974 or false,
          gpu=frame and frame.gpuDrawn or false,
          contacts=frame and frame.previewContacts or 0,
          cursor=frame and frame.previewTime,
          capA=camera.comparisonReceipt(sc,'A'),
          capB=camera.comparisonReceipt(sc,'B'),
          pairedBeams=#camera.comparisonBeamChoices(sc),
          beamFocus=camera.comparisonFocusLabel(sc),
          summary=camera.comparisonSummary(sc),
          vector=camera.comparisonVectorDetail(sc)}
      end
      return {ok=false,status='INVALID DEVELOPER TEST ACTION'}
    end,
    pass966WorldRehearsalStatus=function()return WorldRehearsal966.status()end,
    -- Pass958: native framebuffer driver may inspect the actual shared 3D
    -- renderer without creating phantom beams or publishing a player control.
    -- This is a read-only diagnostic; submitted rows remain shader/scene gated.
    pass958AuthoredOpticsStatus=function()
      local ok,O=pcall(V.require,'WorldFixtureOptics957')
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local stats=C and C._raveAuthoredFixtureStats957 or nil
      local copy={}
      if type(stats)=='table' then
        for k,v in pairs(stats) do
          if type(v)=='string' or type(v)=='number' or type(v)=='boolean' then copy[k]=v end
        end
      end
      return {rootModuleLoaded=ok and type(O)=='table' and type(O.collect)=='function',
        bridge3dActive=VoxelAtmos.active and VoxelAtmos.active() or false,
        realRendererStats=stats~=nil,stats=copy,
        nativeFramebufferCertified=false,eyesafeCertified=false}
    end,
    -- Pass958: isolated cartridge-backed *developer-only* optical probe.
    -- Uses real World Tour events, world-fixed map coordinates and the real
    -- renderer's physical tracer. Never modifies a song, saves a user fixture,
    -- changes a light safety setting or enters the normal player UI. Explicit
    -- cleanup is provided for tests that abort mid-session.
    pass958EphemeralFixtureTrial=(function()
      local planted={}
      local function clear()
        local S=WorldTour._state;local n=0
        for _,id in ipairs(planted) do
          local e=S.events[id]
          if e then
            if S.byKey[e.eventKey]==id then S.byKey[e.eventKey]=nil end
            S.events[id]=nil;n=n+1
          end
        end
        local keep=0
        for i=1,#S.order do local id=S.order[i]
          if S.events[id] then keep=keep+1;S.order[keep]=id end
        end
        for i=#S.order,keep+1,-1 do S.order[i]=nil end
        for i=#planted,1,-1 do planted[i]=nil end
        return n
      end
      return function(action)
        if action=='clear' then return {removed=clear()} end
        if action~='seed' then return {ok=false,reason='seed or clear only'} end
        clear()
        local ow=Scene and Scene.overworld and Scene.overworld()
        local player=ow and (ow.player or ow.hero or ow.avatar)
        local map=ow and ow.map and ow.map.id
        local px=player and tonumber(player.px)
        local pz=player and tonumber(player.py)
        if not(map and px and pz and px==px and pz==pz) then
          return {ok=false,reason='no authoritative live map/player'}
        end
        local x,z=px+8,pz+8
        local directions={{32,0},{0,32},{-32,0},{0,-32}}
        for i,v in ipairs(directions)do
          local e,created=WorldTour.createEvent{
            eventKey='__pass958_native_ephemeral_'..i,
            eventType='authored_cue',sourceCue='qa-pass958-test-only-'..i,
            originatingMap=tostring(map),localX=x,localZ=z,worldY=20,
            fixtureId='qa-pass958-fixture-'..i,
            fixtureOpticalRole='laser_projector',fixtureRole='laser_projector',
            fixturePanTargetX=x+v[1],fixturePanTargetY=0,fixturePanTargetZ=z+v[2],
            fixtureBeamAngle=12,fixtureRange=96,effectFamily='laser_activation',
            duration=8,fadeIn=.08,fadeOut=.5,intensity=1.0,
            performancePriority=1,renderPriority=1,spectacle='SUPPORTING',
            musicalTrigger='qa_only_native_source_tracer',
            persistenceBehavior='song_event',anchorMode='WORLD_FIXED',
          }
          if created and e then planted[#planted+1]=e.id end
        end
        return {ok=#planted>0,count=#planted,map=tostring(map),x=x,z=z}
      end
    end)(),
    -- Pass930: creates a disposable Arrange visual/gesture fixture in the
    -- original Gen1Recomp UI. Private QA only; no file reads, no user project
    -- overwrite and no player-facing imported audio/stage content.
    pass930ArrangeFixture=function(screen)
      if type(screen)~="table" or screen.screenId~="PokeRaveMusicMaker"then
        return nil,"Beat Maker screen is required"
      end
      local mm=V.require("MusicMaker")
      local p=mm.newProject{title="PASS930 FADE TEST",template="Empty Project",bpm=124}
      local tr=mm.addTrack(p,"ORIGINAL AUDIO LANE","sample","AUDIO")
      if not tr then return nil,"QA track could not be created"end
      p.audioClips={{id="pass930-native-fade",trackId=tr.id,name="STEREO AUDIO TEST",
       sample="QA_NONE_NOT_EXPORTED.wav",startBar=0,bars=8,start=0,finish=1,
       fadeIn=.12,fadeOut=.22,gain=1,loop=false,muted=false}}
      screen.project=p;screen.transport=mm.newTransport(p,{fastPreview=true})
      screen.tab=7;screen.proArrangePanel="ALL";screen.approvedWorkspaceTools=false
      screen.proArrangeFocus=false;screen.arrangePaneWidthDelta=0
      return p
    end,
    -- Pass932: disposable multi-island Arrange selection fixture. This
    -- private source is NEVER enabled without developer QA, never loaded
    -- from a user's saved Beat Maker project, and has no playable external
    -- audio sample. It exercises original native UI hit ownership only.
    pass932OverlapFixture=function(screen)
      if type(screen)~="table" or screen.screenId~="PokeRaveMusicMaker"then
        return nil,"Beat Maker screen is required"
      end
      local mm=V.require("MusicMaker")
      local p=mm.newProject{title="PASS932 RECONCILED OVERLAP PICKER",template="Empty Project",bpm=120}
      local tr=mm.addTrack(p,"SYNTH STACK","synth","SYNTH")
      if not tr then return nil,"QA instrument track unavailable"end
      local pat=mm.addPattern(p,tr.id,"PATTERN ONE",16)
      local scene=mm.addScene(p,"FIRST VERSE",4)
      scene.patterns[tr.id]=pat.id
      mm.placeScene(p,scene.id,1,5);mm.placeScene(p,scene.id,3,4)
      mm.placeScene(p,scene.id,10,5);mm.placeScene(p,scene.id,12,4)
      mm.addTrackRegion(p,tr.id,pat.id,1,5,{name="LAYER ONE"})
      mm.addTrackRegion(p,tr.id,pat.id,3,4,{name="LAYER TWO"})
      mm.addTrackRegion(p,tr.id,pat.id,10,5,{name="LAYER THREE"})
      mm.addTrackRegion(p,tr.id,pat.id,12,4,{name="LAYER FOUR"})
      p.audioClips={}
      for i,q in ipairs{{1,5},{3,4},{10,5},{12,4}}do
        p.audioClips[#p.audioClips+1]={id="pass931-native-"..i,
          trackId=tr.id,name="AUDIO LAYER "..i,
          sample="QA_ONLY_NOT_PLAYABLE.wav",startBar=q[1],bars=q[2],
          start=0,finish=1,gain=1,fadeIn=0,fadeOut=0,loop=false,muted=false}
      end
      screen.project=p;screen.transport=mm.newTransport(p,{fastPreview=true})
      screen.tab=7;screen.proArrangePanel="CANVAS"
      screen.approvedWorkspaceTools=false;screen.approvedWorkspaceMenu=false
      screen.proArrangeFocus=false;screen.arrangeViewBars=16;screen.arrangeViewStart=0
      screen._proLayerKey=nil;screen._proLayerGroupKey=nil;screen._proLayerCursor=nil;screen._proLayerViews=nil
      screen._proStackSelection=nil;screen._proCompactPick=nil
      return p
    end,
    -- Pass933: exercise the real Gen1Recomp mod-cache save, reload, portable
    -- package, rendered WAV, audio re-import and second durable reload.
    -- Developer-only. All files belong to an isolated QA profile, never a
    -- player's original save or another mod. No host Downloads API claimed.
    pass933DurableRoundTripFixture=function(screen)
      if type(screen)~="table" or screen.screenId~="PokeRaveMusicMaker"then
        return {ok=false,stage="screen",error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local n=0
        local function check(ok,label)
          n=n+1
          if not ok then error("PASS933 Q"..n.." "..label,2) end
        end
        local p=mm.newProject{title="PASS933 NATIVE PORTABLE SONG",template="Empty Project",bpm=180}
        local track=mm.addTrack(p,"QA SYNTH","synth","SYNTH")
        check(track and track.id,"instrument track")
        local pat=mm.addPattern(p,track.id,"REAL NOTE",16)
        check(pat and pat.id,"pattern")
        check(mm.addNote(p,track.id,pat.id,{pitch=72,start=0,length=.25,velocity=.8}),"note")
        local scene=mm.addScene(p,"CUE",1)
        check(scene and scene.id,"scene")
        scene.patterns[track.id]=pat.id
        check(mm.placeScene(p,scene.id,0,1),"first arrangement")
        check(mm.save(p,true),"original native cache save")
        local loaded=mm.load(p.id)
        check(loaded and loaded.title==p.title and #loaded.arrangement==1,"cold load")
        local pkg=mm.exportProjectPackage(loaded)
        check(type(pkg)=="string" and pkg:find("POKE_RAVE_PRBEAT",1,true),"portable bytes")
        local inspected=mm.inspectProjectData(pkg)
        check(inspected and inspected.title==loaded.title,"portable preflight")
        local copy,why=mm.importProjectData(pkg,{copy=true})
        check(copy,why or"portable copy")
        check(copy.id~=p.id and #copy.arrangement==1,"distinct project identity")
        check(mm.save(copy,true),"portable native save")
        local reopened=mm.load(copy.id)
        check(reopened and #reopened.arrangement==1,"portable native cold reload")
        local result,reason=mm.render(reopened,{cacheOnly=true,noAttach=true,
          cacheKey="music_maker/renders/pass933_qa_native.wav"})
        check(result and result.frames>0 and result.eventCount>0,reason or"native PCM render")
        local rendered=mod.cache:read("music_maker/renders/pass933_qa_native.wav")
        check(type(rendered)=="string" and #rendered==result.frames*4+44,"PCM cache readback")
        check(mm.validateUserWav(rendered),"native RIFF parser")
        local sample,why=mm.importUserSample("PASS933 NATIVE REIMPORT.wav",rendered)
        check(sample,why or"native source-import")
        check(mm.addAudioClip(reopened,sample,1,1),"audio clip insert")
        check(mm.save(reopened,true),"edited native project save")
        local final=mm.load(copy.id)
        check(final and #final.audioClips==1 and #mm.missingAssets(final)==0,"second cold reload")
        screen.project=final;screen.transport=mm.newTransport(final,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS";screen.approvedWorkspaceTools=false
        screen.proArrangeFocus=false;screen.arrangeViewStart=0;screen.arrangeViewBars=4
        return {ok=true,checks=n,frames=result.frames,events=result.eventCount,
         source=p.id,copy=copy.id,clips=#final.audioClips,title=final.title}
      end
      local ok,r=pcall(attempt)
      if ok then return r end
      return {ok=false,stage="native_roundtrip",error=tostring(r)}
    end,
    -- Pass934: real Gen1Recomp cache + long PCM-on-demand test.  Eight seconds
    -- crosses the 262,144-frame decoder threshold without shipping any QA WAV.
    -- Source-only 180s stress is run separately; this tests original host ABI.
    pass934LongPCMFixture=function(screen)
      if type(screen)~="table"or screen.screenId~="PokeRaveMusicMaker"then
        return {ok=false,stage="screen",error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local n=0
        local function ck(v,label)
          n=n+1;if not v then error("PASS934 Q"..n.." "..label,2)end
        end
        local function u16(x)
          x=math.floor(x)%65536
          return string.char(x%256,math.floor(x/256)%256)
        end
        local function u32(x)
          x=math.floor(x);return u16(x%65536)..u16(math.floor(x/65536))
        end
        local second={}
        for i=1,44100 do
          second[i]=u16(((i*73)%65536)-32768)..u16(32767-((i*49)%65536))
        end
        local payload=table.concat(second):rep(8)
        local wav="RIFF"..u32(#payload+36).."WAVEfmt "..u32(16)..u16(1)..
          u16(2)..u32(44100)..u32(176400)..u16(4)..u16(16)..
          "data"..u32(#payload)..payload
        ck(#wav==44+8*44100*4,"8s PCM header and payload")
        ck(mm.validateUserWav(wav),"native WAV preflight")
        local path,reason=mm.importUserSample("PASS934 LONG PCM 8S.wav",wav)
        ck(path,reason or"host cache import")
        mm._sampleCache=nil
        local slices=mm.sliceSample(path,"equal",8)
        ck(slices and #slices==8,"native clip slicer")
        local sample=mm._sampleCache and mm._sampleCache[path]
        ck(sample and sample.pcmOnDemand and sample.count==352800,"native on-demand PCM selected")
        local i=352800
        local expectedL=(((44100*73)%65536)-32768)/32768
        local expectedR=(32767-((44100*49)%65536))/32768
        ck(sample.L[i]==expectedL and sample.R[i]==expectedR,"final PCM frame exact")
        ck(sample.peak>.98 and sample.peak<=1,"full-source normalized peak")
        local p=mm.newProject{title="PASS934 NATIVE LONG PCM",template="Empty Project",bpm=240}
        local tr=mm.addTrack(p,"STEREO PCM","sample","AUDIO CLIPS")
        local pat=mm.addPattern(p,tr.id,"AUDIO",16)
        local scene=mm.addScene(p,"ONE BAR",1);scene.patterns[tr.id]=pat.id
        ck(mm.placeScene(p,scene.id,0,1),"real native timeline")
        ck(mm.addAudioClip(p,path,0,1,tr.id),"real native clip placement")
        ck(mm.save(p,true),"native long-input project save")
        local loaded=mm.load(p.id)
        ck(loaded and #loaded.audioClips==1,"native cold reload retains long audio reference")
        local before=mm.RENDER_RATE;mm.RENDER_RATE=11025
        local r,why=mm.render(loaded,{cacheOnly=true,noAttach=true,
          cacheKey="music_maker/renders/pass934_native_longpcm.wav"})
        mm.RENDER_RATE=before
        ck(r and r.frames==11025,why or"one-bar 11kHz native mix")
        local raw=mod.cache:read("music_maker/renders/pass934_native_longpcm.wav")
        ck(raw and #raw==44+r.frames*4 and mm.validateUserWav(raw),"native rendered WAV durable")
        screen.project=loaded;screen.transport=mm.newTransport(loaded,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS";screen.approvedWorkspaceTools=false
        screen.proArrangeFocus=false;screen.arrangeViewStart=0;screen.arrangeViewBars=4
        return{ok=true,checks=n,frames=r.frames,sourceFrames=sample.count,
          pcmOnDemand=sample.pcmOnDemand,clipCount=#loaded.audioClips}
      end
      local ok,result=pcall(attempt)
      if ok then return result end
      return{ok=false,stage="native_long_pcm",error=tostring(result)}
    end,
    -- Pass935: ORIGINAL game-host qualification of hardened WAV stem receipts.
    -- This disposable developer-only fixture never changes user projects and
    -- cannot export into an external Downloads folder.
    pass935StemWavIntegrityFixture=function(screen)
      if type(screen)~="table"or screen.screenId~="PokeRaveMusicMaker"then
        return{ok=false,stage="screen",error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local checks=0
        local function ck(v,why)
          checks=checks+1;if not v then error("PASS935 native "..checks.." "..why,2)end
        end
        local p=mm.newProject{title="PASS935 NATIVE STEREO STEMS",template="Empty Project",bpm=240}
        local tr=mm.addTrack(p,"SYNTH STEM","synth","Synth")
        local pat=mm.addPattern(p,tr.id,"TEST TONE",16)
        ck(mm.addNote(p,tr.id,pat.id,{pitch=64,start=0,length=.4,velocity=.6}),"real synth note")
        local scene=mm.addScene(p,"BAR ONE",1);scene.patterns[tr.id]=pat.id
        ck(mm.placeScene(p,scene.id,0,1),"native arranged bar")
        local job,reason=mm.newStemExportJob(p,{selected={mix=true,["track:"..tr.id]=true},
          folder="exports/PokeRaveStems/Pass935NativeQA",sampleRate=44100,bitDepth=16})
        ck(job,reason or"native stem job")
        for i=1,3000 do
          if job.state=="done"or job.state=="error"then break end
          job:update(20)
        end
        ck(job.state=="done",tostring(job.error or"stem job not finished"))
        ck(job.result and job.result.batchVerified==true,tostring(job.result and job.result.batchError))
        ck(job.result.count==2 and #job.result.files==2,"two original-host WAV stems")
        local row=job.result.files[1]
        local path=row.path:gsub("^mod_cache/rave_fx/","")
        local raw=mod.cache:read(path)
        ck(type(raw)=="string" and #raw>44,"real rendered audio in private mod cache")
        ck(row.frames and mm._verifiedStemWav(raw,row.frames,44100,16)==row.frames,"complete native PCM frames")
        ck(mm._verifiedStemWav(raw:sub(1,-2),row.frames,44100,16)==nil,"truncated native WAV rejected")
        ck(mm._verifiedStemWav(raw,math.max(0,row.frames-1),44100,16)==nil,"mismatched native frame count rejected")
        ck(mm._verifiedStemWav(raw,row.frames,48000,16)==nil,"mismatched native sample rate rejected")
        local batch=job.result.batchManifest
        local receipt=batch and mod.cache:read(batch:gsub("^mod_cache/rave_fx/",""))
        ck(type(receipt)=="string" and receipt:find("stems\t2",1,true),"verified host batch receipt")
        screen.project=p;screen.transport=mm.newTransport(p,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS"
        screen.approvedWorkspaceTools=false;screen.proArrangeFocus=false
        screen.arrangeViewStart=0;screen.arrangeViewBars=4
        return{ok=true,checks=checks,frames=row.frames,stemCount=job.result.count,
          batchStatus=job.result.batchStatus,batchVerified=job.result.batchVerified}
      end
      local ok,receipt=pcall(attempt)
      if ok then return receipt end
      return{ok=false,stage="native_stem_wav_integrity",error=tostring(receipt)}
    end,
    -- Pass937: genuine original-game test of installed, DESKTOP-converted
    -- PCM WAV and visible but unsupported compressed input. This private QA
    -- path never invokes codecs inside Gen1Recomp or reads arbitrary files.
    pass937DesktopImportFixture=function(screen)
      if type(screen)~="table" or screen.screenId~="PokeRaveMusicMaker"then
        return{ok=false,error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local checks=0
        local function ck(v,label)
          checks=checks+1;if not v then error("PASS937 native "..checks.." "..label,2)end
        end
        local items,err=mm.scanUserSampleFolder()
        ck(type(items)=="table" and not err,"scoped sample listing")
        local shown={};for _,row in ipairs(items)do shown[row.path]=true end
        local wav="imports/PokeRaveSamples/PASS937_CONVERTED_FLAC.wav"
        local ogg="imports/PokeRaveSamples/PASS937_ORIGINAL_OGG.ogg"
        ck(shown[wav] and shown[ogg],"both converted WAV and OGG visible")
        local unsafe,why=mm.importUserSampleFile(ogg)
        ck(not unsafe and type(why)=="string"and why:find("desktop conversion",1,true),
          "unsupported compressed format reports safe recovery")
        local path,importErr=mm.importUserSampleFile(wav)
        ck(type(path)=="string"and not importErr,"real desktop FLAC->PCM WAV import")
        ck(path:find("mod_cache/rave_fx/music_maker/user_samples/",1,true)==1,
          "owned sample location")
        local importedList=mm.listUserSamples()
        local found=false
        for _,sample in ipairs(importedList)do if sample.path==path then found=true end end
        ck(found,"sample appears in in-game user library")
        local project=mm.newProject{title="PASS937 COMPRESSED IMPORT BRIDGE",template="Empty Project",bpm=240}
        local clip,clipErr=mm.addAudioClip(project,path,0,1)
        ck(clip and not clipErr and clip.sample==path,"actual arranger audio clip")
        local audio,renderErr=mm.render(project,{cacheOnly=true,noAttach=true,
          cacheKey="music_maker/renders/PASS937_NATIVE_IMPORT.wav",sampleRate=44100})
        ck(audio and not renderErr and audio.frames==44100,"real one-second stereo PCM export")
        local repeated,again=mm.importUserSampleFile(wav)
        ck(repeated==path and not again,"repeated file import is idempotent")
        ck(#project.audioClips==1 and project.audioClips[1].sample==path,
          "import source survives arranged preview")
        screen.project=project;screen.transport=mm.newTransport(project,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS";screen.approvedWorkspaceTools=false
        screen.approvedWorkspaceMenu=false;screen.proArrangeFocus=false
        screen.arrangeViewBars=4;screen.arrangeViewStart=0
        return{ok=true,checks=checks,frames=audio.frames,clipCount=#project.audioClips,
          format="DESKTOP_CONVERTED_PCM16_WAV",source="FLAC",directCompressed=false}
      end
      local ok,result=pcall(attempt)
      if ok then return result end
      return{ok=false,error=tostring(result)}
    end,
    -- Pass938: original Gen1Recomp test for THREE desktop-batch converted
    -- audio inputs, real arranger clips, real 4-stem PCM and cold receipt.
    -- No compressed decoder is installed inside the game host.
    pass938BatchImportFixture=function(screen)
      if type(screen)~="table" or screen.screenId~="PokeRaveMusicMaker" then
        return{ok=false,error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function run()
        local checks=0;local function ck(v,why)
          checks=checks+1;if not v then error("PASS938 native "..checks.." "..why,2)end
        end
        local names={"PASS938_DRUMS.wav","PASS938_BASS.wav","PASS938_MELODY.wav"}
        local items,e=mm.scanUserSampleFolder();ck(items and not e,"owned sample folder visible")
        local available={};for _,r in ipairs(items or{})do available[r.path]=true end
        for _,n in ipairs(names)do ck(available["imports/PokeRaveSamples/"..n],"batch WAV visible "..n)end
        local project=mm.newProject{title="PASS938 THREE BATCH WAV STEMS",template="Empty Project",bpm=240}
        local selected={mix=true};local unique={}
        for i,n in ipairs(names)do
          local path,why=mm.importUserSampleFile("imports/PokeRaveSamples/"..n)
          ck(type(path)=="string" and not why,"converted PCM import "..n)
          ck(not unique[path],"independent sample identity "..n);unique[path]=true
          local tr=mm.addTrack(project,"IMPORTED "..i,"sample","AUDIO")
          local clip,clipError=mm.addAudioClip(project,path,0,1,tr.id)
          ck(clip and not clipError and clip.sample==path,"real arranger track and clip "..n)
          selected["track:"..tr.id]=true
        end
        ck(#project.audioClips==3,"all three source clips in arrangement")
        local job,why=mm.newStemExportJob(project,{selected=selected,
          folder="exports/PokeRaveStems/Pass938Native",multipartExport=true,
          maxPartBytes=65536,sampleRate=44100,bitDepth=16,effectTail=0})
        ck(job,why or "4-stem export job allocated")
        for i=1,1800 do
          if job.state=="done" or job.state=="error" or job.state=="cancelled"then break end
          job:update(30)
        end
        ck(job.state=="done" and job.result and job.result.batchVerified,
          "real 4-stem export committed: "..tostring(job.error or job.result and job.result.batchError))
        local receipt,problem=mm.verifyStemBatchReceipt(job.result.batchManifest)
        ck(receipt and not problem and receipt.count==4 and receipt.partCount>=4,"cold rechecked 4-stem batch")
        ck(receipt.frames==44100 and receipt.sampleRate==44100,"one second WAV frames")
        ck(receipt.files[1].key=="mix" and #receipt.files==4,"one mix and three track stems")
        ck(#mm.listUserSamples()>=3,"in-game sample library registered all converted files")
        screen.project=project;screen.transport=mm.newTransport(project,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS";screen.approvedWorkspaceTools=false
        screen.approvedWorkspaceMenu=false;screen.proArrangeFocus=false
        screen.arrangeViewBars=4;screen.arrangeViewStart=0
        return{ok=true,checks=checks,stemCount=receipt.count,partCount=receipt.partCount,
          frames=receipt.frames,clipCount=#project.audioClips,
          compressedDecodeInGame=false,format="DESKTOP_BATCH_PCM16_WAV"}
      end
      local ok,result=pcall(run)
      if ok then return result end
      return{ok=false,stage="desktop_batch_native",error=tostring(result)}
    end,
    -- Pass939: genuine Yellow/Crystal project identity, portable transfer,
    -- safe re-save and mixed-stem verification. The deterministic clock-restart
    -- collision matrix lives in the SOURCE QA test; this fixture runs only in
    -- disposable real-game profiles and never edits the protected golden save.
    pass939PortableProjectIdFixture=function(screen)
      if type(screen)~="table"or screen.screenId~="PokeRaveMusicMaker"then
        return{ok=false,stage="screen",error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local checks=0;local function ck(value,why)
          checks=checks+1;if not value then error("PASS939 native "..checks.." "..why,2)end
        end
        local function le16(n)return string.char(n%256,math.floor(n/256)%256)end
        local function le32(n)return le16(n%65536)..le16(math.floor(n/65536))end
        local function audio(seed)
          local buf={};for i=1,1024 do
            buf[i]=le16((i*seed)%18000)..le16((i*(seed+9))%18000)
          end
          local pcm=table.concat(buf)
          return "RIFF"..le32(#pcm+36).."WAVEfmt "..le32(16)..le16(1)..le16(2)..le32(44100)..le32(176400)..le16(4)..le16(16).."data"..le32(#pcm)..pcm
        end
        local p=mm.newProject{title="PASS939 NATIVE PROJECT SAFE",template="Empty Project",bpm=240}
        ck(p and p.id,"allocated new song identity")
        local selected={mix=true};local oldIds={}
        for i=1,2 do
          local path,why=mm.importUserSample("PASS939_NATIVE_AUDIO_"..i..".wav",audio(39+i))
          ck(type(path)=="string",tostring(why or"native PCM import"))
          local track=mm.addTrack(p,"COLD AUDIO "..i,"sample","AUDIO")
          local clip=mm.addAudioClip(p,path,0,1,track.id)
          ck(clip and clip.trackId==track.id,"individual native audio row")
          oldIds[track.id]=true;selected["track:"..track.id]=true
        end
        ck(mm.save(p,true),"durable original project save")
        local primaryKey=mm.PROJECT_ROOT..p.id..".lua"
        local original=mod.cache:read(primaryKey)
        ck(type(original)=="string"and #original>100,"original project bytes persisted")
        local package,pe=mm.exportProjectPackage(p)
        ck(package,tostring(pe or"portable song export"))
        local imported,ie,report=mm.importProjectData(package,{copy=true})
        ck(imported and imported.id~=p.id and report and report.embeddedAssets==2,tostring(ie or"copy identity and audio"))
        ck(mm.save(imported,true),"ported project saved under distinct ID")
        ck(mod.cache:read(primaryKey)==original,"original song not overwritten")
        local q,loadError=mm.load(imported.id)
        ck(q and #q.audioClips==2 and #q.tracks==2,tostring(loadError or"cold reopened two audio rows"))
        local added=mm.addTrack(q,"NEW AFTER RELOAD","sample","AUDIO")
        ck(added and not oldIds[added.id] and mm.validate(q),"new track does not duplicate saved IDs")
        ck(mm.save(q,true),"edited duplicate saves separately")
        ck(mod.cache:read(primaryKey)==original,"original saved project still untouched")
        local job,je=mm.newStemExportJob(q,{folder="exports/PokeRaveStems/Pass939Native",
          selected=selected,multipartExport=true,maxPartBytes=65536,
          sampleRate=44100,bitDepth=16,effectTail=0})
        ck(job,tostring(je or"native three-stem job"))
        for i=1,1600 do
          if job.state=="done"or job.state=="error"then break end
          job:update(30)
        end
        ck(job.state=="done"and job.result and job.result.batchVerified,
          tostring(job.error or job.result and job.result.batchError or"native stems unfinished"))
        local proof,why=mm.verifyStemBatchReceipt(job.result.batchManifest)
        ck(proof and proof.count==3 and proof.frames==44100,tostring(why or"cold verified native PCM"))
        screen.project=q;screen.transport=mm.newTransport(q,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS"
        screen.approvedWorkspaceTools=false;screen.approvedWorkspaceMenu=false
        screen.proArrangeFocus=false;screen.arrangeViewBars=4;screen.arrangeViewStart=0
        return{ok=true,checks=checks,originalId=p.id,copyId=q.id,
          clipCount=#q.audioClips,trackCount=#q.tracks,
          stems=proof.count,parts=proof.partCount,frames=proof.frames}
      end
      local ok,result=pcall(attempt)
      if ok then return result end
      return{ok=false,stage="native_project_identity",error=tostring(result)}
    end,
    -- Pass941: original Gen1Recomp host automation stress using real imported
    -- PCM audio and cold-verified multipart stems. Developer-only and confined
    -- to the disposable QA profile, not a shipped demo or user's saved song.
    pass941NativeAutomationFixture=function(screen)
      if type(screen)~="table" or screen.screenId~="PokeRaveMusicMaker"then
        return {ok=false,error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local checks=0
        local function ck(v,msg)checks=checks+1;assert(v,"Pass941 native "..checks.." "..tostring(msg))end
        local function u16(n)return string.char(n%256,math.floor(n/256)%256)end
        local function u32(n)return u16(n%65536)..u16(math.floor(n/65536))end
        local function wav(seed)
          local x={};for i=1,44100 do x[i]=u16((i*seed)%39000-19500)..u16((i*(seed+3))%41000-20500)end
          local bytes=table.concat(x):rep(2)
          return"RIFF"..u32(#bytes+36).."WAVEfmt "..u32(16)..u16(1)..u16(2)..u32(44100)..u32(176400)..u16(4)..u16(16).."data"..u32(#bytes)..bytes
        end
        local function points(offset,lo,hi)
          local rows={};for i=0,15 do rows[#rows+1]={time=i/15*1.98,
            value=lo+(hi-lo)*(.5+.45*math.sin(i*.75+offset)),
            curve=i%3==0 and"hold"or(i%3==1 and"linear"or"ease_in")}end
          return rows
        end
        local p=mm.newProject{title="PASS941 NATIVE AUTOMATED STEMS",template="Empty Project",bpm=240}
        local selected={mix=true}
        for i=1,2 do
          local path,why=mm.importUserSample("PASS941_NATIVE_STEREO_"..i..".wav",wav(17+i*7))
          ck(path,tostring(why or"native audio import"))
          local tr=mm.addTrack(p,i==1 and"AUTOMATED BASS"or"AUTOMATED MELODY","sample","AUDIO")
          ck(tr and mm.addAudioClip(p,path,0,2,tr.id),"source arranger row")
          tr.automation={volume=points(i,.3,1.05),pan=points(i+2,-.65,.65),
            reverb=points(i+3,0,.24),delay=points(i+4,0,.17)}
          selected["track:"..tr.id]=true
        end
        p.master.automation={gain=points(5,.65,1.03)}
        ck(mm.validate(p),"automated project validator")
        local job,why=mm.newStemExportJob(p,{selected=selected,
          folder="exports/PokeRaveStems/Pass941Native",multipartExport=true,
          maxPartBytes=65536,bitDepth=16,sampleRate=44100,effectTail=0})
        ck(job,tostring(why or"native multipart export"))
        for n=1,1800 do
          if job.state=="done"or job.state=="error"or job.state=="cancelled"then break end
          job:update(32)
        end
        ck(job.state=="done"and job.result and job.result.batchVerified,
          tostring(job.error or"native render unfinished"))
        local v,e=mm.verifyStemBatchReceipt(job.result.batchManifest)
        ck(v and v.count==3 and v.frames==88200,tostring(e or"cold WAV verification"))
        ck(v.partCount>=12,"multiple real WAV parts")
        ck(#p.audioClips==2 and #p.tracks==2,"separate track-level audio clips")
        screen.project=p;screen.transport=mm.newTransport(p,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS";screen.approvedWorkspaceTools=false
        screen.approvedWorkspaceMenu=false;screen.proArrangeFocus=false
        screen.arrangeViewBars=4;screen.arrangeViewStart=0
        return{ok=true,checks=checks,stems=v.count,parts=v.partCount,
          frames=v.frames,tracks=#p.tracks,clips=#p.audioClips}
      end
      local ok,result=pcall(attempt)
      if ok then return result end
      return{ok=false,stage="native_automation",error=tostring(result)}
    end,
    -- Pass936: real game-host multi-stem recovery readback after the job
    -- object is discarded. All mutable QA bytes stay in disposable profiles.
    pass936StemColdVerifyFixture=function(screen)
      if type(screen)~="table"or screen.screenId~="PokeRaveMusicMaker"then
        return{ok=false,stage="screen",error="Beat Maker screen required"}
      end
      local mm=V.require("MusicMaker")
      local function attempt()
        local checks=0
        local function ck(v,why)
          checks=checks+1;if not v then error("PASS936 native "..checks.." "..why,2)end
        end
        local p=mm.newProject{title="PASS936 NATIVE COLD STEMS",template="Empty Project",bpm=240}
        local s=mm.addScene(p,"ONE BAR",1)
        local selected={mix=true}
        for i=1,2 do
          local tr=mm.addTrack(p,"COLD TRACK "..i,"synth","Synth")
          local pat=mm.addPattern(p,tr.id,"NATIVE TONE "..i,16)
          ck(mm.addNote(p,tr.id,pat.id,{pitch=59+i*6,start=0,length=.3,velocity=.7}),"native note")
          s.patterns[tr.id]=pat.id;selected["track:"..tr.id]=true
        end
        ck(mm.placeScene(p,s.id,0,1),"original arranged bar")
        local job,why=mm.newStemExportJob(p,{folder="exports/PokeRaveStems/Pass936NativeQB",
          selected=selected,multipartExport=true,maxPartBytes=65536,bitDepth=16,sampleRate=44100})
        ck(job,why or"stem job creation")
        for i=1,2200 do
          if job.state=="done"or job.state=="error"then break end
          job:update(30)
        end
        ck(job.state=="done",tostring(job.error or"native multipart not complete"))
        ck(job.result and job.result.batchVerified==true,"verified batch on original host")
        local receipt=job.result.batchManifest
        ck(type(receipt)=="string" and receipt:find("00_STEM_BATCH",1,true),"persisted receipt")
        job=nil;collectgarbage("collect")
        local verified,msg=mm.verifyStemBatchReceipt(receipt)
        ck(verified,msg or"cold-read receipt must verify")
        ck(verified.count==3 and verified.partCount>=6,"3 real stems and multipart audio")
        ck(verified.frames==44100 and verified.sampleRate==44100 and verified.bitDepth==16,"canonical frames")
        local manifest=mm._readableStemArtifact(verified.files[1].path)
        ck(type(manifest)=="string" and manifest:find("POKERAVE_MULTIPART_WAV_V1",1,true),"source part manifest")
        local storage,key=manifest:match("\t(file)\t(exports/[^\n]+%.wav)\n")
        if not key then storage,key=manifest:match("\t(cache)\t(exports/[^\n]+%.wav)\n") end
        ck(type(key)=="string","part lookup")
        local original=mm._readableStemArtifact(key)
        ck(type(original)=="string" and #original>44,"genuine native WAV part")
        local function writeQA(bytes)
          if storage=="file" then
            local ok,res=pcall(love.filesystem.write,key,bytes);return ok and res~=false and res~=nil
          end
          local ok,res=pcall(mod.cache.write,mod.cache,key,bytes);return ok and res~=false and res~=nil
        end
        local written=writeQA(original:sub(1,-2))
        local rejected=mm.verifyStemBatchReceipt(receipt)==nil
        -- Restore *before* asserting, so a failing diagnostic does not leave
        -- this disposable QA source with a deliberately truncated part.
        local restored=writeQA(original)
        ck(written and rejected,"truncated part detected in real host")
        ck(restored and mm._readableStemArtifact(key)==original,"restore original QA PCM")
        local again=mm.verifyStemBatchReceipt(receipt)
        ck(again and again.count==3 and again.partCount==verified.partCount,"cold reverify after restoration")
        screen.project=p;screen.transport=mm.newTransport(p,{fastPreview=true})
        screen.tab=7;screen.proArrangePanel="CANVAS";screen.approvedWorkspaceTools=false
        screen.proArrangeFocus=false;screen.arrangeViewStart=0;screen.arrangeViewBars=4
        return{ok=true,checks=checks,frames=verified.frames,stems=verified.count,
          parts=verified.partCount,verified=true}
      end
      local ok,result=pcall(attempt)
      if ok then return result end
      return{ok=false,stage="native_cold_stem_receipt",error=tostring(result)}
    end,
    -- Pass929: private, developer-only test of the ACTUAL Player Music native
    -- Source (not a synthetic audio mock). The supplied QA WAV exists only in
    -- a disposable host profile and is never included in the mod installer.
    playerMusicNativeLongSong929=function(raw,name)
      if type(raw)~="string" or #raw<44 or #raw>CustomMusic.MAX_FILE_BYTES then
        return {ok=false,reason="QA audio is outside the safe import size"}
      end
      if raw:sub(1,4)~="RIFF" or raw:sub(9,12)~="WAVE" then
        return {ok=false,reason="QA expects a WAV fixture"}
      end
      local n=CustomMusic._importEntriesForTest({{name="PrivateNative929.wav",title="Private Native QA 929",data=raw}})
      if n~=1 then return {ok=false,reason=CustomMusic.status()} end
      local track=CustomMusic.importedTracks()[CustomMusic.importedCount()]
      local src,lease=CustomMusic.newSource(track,"stream")
      if not src then return {ok=false,reason="Actual native Source unavailable",bytes=#raw} end
      local durationOk,duration=pcall(function()return src:getDuration("seconds")end)
      local seekOk=pcall(function()src:seek(150,"seconds")end)
      local toldOk,told=pcall(function()return src:tell("seconds")end)
      local playOk,started=pcall(function()return src:play()end)
      pcall(function()src:stop()end)
      CustomMusic.releaseLease(lease)
      return {ok=durationOk and seekOk and toldOk and playOk and started~=false,
        duration=duration,seekTell=told,bytes=#raw,sourceKind=track.sourceKind,
        playbackPath=track.cacheKey,streamAttempted=true}
    end,
    -- Pass795: developer-only dispatch through the EXACT same deferred
    -- queue as the HUD's Next/Previous buttons. No Source opens in draw.
    -- This is absent from normal player exports and does not alter timing.
    -- Pass857 read-only evidence from ACTUAL world-fixed aim evaluation,
    -- not a synthetic bank preview, source plan, rendered pixel or new motor.
    sourcePhysicalAimWitness857=function(enabled)
      local R=V.require('DirectorSourceConversations857')
      return R.qaAimCapture(enabled)
    end,
    -- Pass857: READ-ONLY source-qualified evidence of the live ORIGINAL
    -- conductor/plan and 8 world-bank mathematical outputs. This is a QA
    -- preview, NOT proof that eight physical fixture heads rendered or that
    -- the musical choices have been human-listened/visually approved.
    sourceConversation857=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local p=C and C._raveChoreoPlan619
      local q=p and p.sourceConversations857
      local music=RaveMusic.describe and RaveMusic.describe() or nil
      local now=music and tonumber(music.time)
      if not q or not now then return {ready=false,reason='NO_NATIVE_RENDERER_SOURCE_857',musicFile=music and music.file} end
      local R=V.require('DirectorSourceConversations857')
      local row,i=R.chapter(q,now)
      if not row then return {ready=false,reason='NO_CURRENT_SOURCE_CHAPTER',musicFile=music and music.file} end
      local bands={}
      for lane=0,7 do
        local x,y,rest=R.sample(q,now,lane,0,0)
        bands[lane+1]={bank=lane,x=x,y=y,restraint=rest}
      end
      return {ready=true,track=q.track,sha256=q.sha256,
        musicFile=music and music.file,sourceSeconds=now,
        sceneIndex=i,style=q.style,originalVisualTheme=row[3],
        sourceGesture=row[1],sourceStrength=row[2],
        sourceConfirmedByTwoPasses=row[5]==1,
        originalScoreTrack=p.motionScore850 and p.motionScore850.track or nil,
        originalContextTrack=p.motionContext852 and p.motionContext852.track or nil,
        banks=bands,noHumanMusicalTranscription=true,noNewMotor=true,
        originalThemePreserved=true,mathPreviewNotPhysicalFixtureCount=true}
    end,
    -- Pass863: the ACTUAL native Director plan's SHA-locked PCM narrative.
    -- Read-only; does not create events, force music roles, alter render paths,
    -- or pretend these computed events were human-reviewed.
    originalSongNarrative863=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local p=C and C._raveChoreoPlan619
      local q=p and p.sourceConversations857
      local music=RaveMusic.describe and RaveMusic.describe() or nil
      local now=music and tonumber(music.time)
      if not q or not q.narrative863 or not now then
        return {ready=false,reason='NO_QUALIFIED_SHA_MATCHED_ORIGINAL_NARRATIVE',
          musicFile=music and music.file} end
      local N=V.require('DirectorAudioNarrative863')
      local a=N.audit(q.narrative863,now)
      if not a then return {ready=false,reason='NOT_IN_SONG_CLOCK'} end
      a.ready=true
      a.musicFile=music.file
      a.sourceConversationPlanReady=true
      a.eightSubbanks=q.eightFixedWorldSubbanks
      return a
    end,
    -- Pass864: read-only original PCM-backed multi-chapter structural evidence.
    -- Candidate classification is never a human review or shutter override.
    originalSongStructuralArc864=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local p=C and C._raveChoreoPlan619
      local q=p and p.sourceConversations857
      local music=RaveMusic.describe and RaveMusic.describe() or nil
      local now=music and tonumber(music.time)
      if not q or not q.structuralArc864 or not now then
        return {ready=false,reason='NO_QUALIFIED_ORIGINAL_80_SONG_ARC',
          musicFile=music and music.file} end
      local N=V.require('DirectorMusicalArc864')
      local a=N.audit(q.structuralArc864,now)
      if not a then return {ready=false,reason='NOT_IN_ORIGINAL_SONG_CLOCK'} end
      a.ready=true;a.style=q.style;a.sourceConversationPlanReady=true
      a.originalAudioSource830=q.originalAudioContext863
      return a
    end,
    -- Pass865: live, read-only 128bar/32bar motif storyboard actually
    -- attached to the existing world-fixed motor. Not an audio classifier
    -- correctness claim or a user-visible control.
    originalSongMotifStory865=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local p=C and C._raveChoreoPlan619
      local q=p and p.sourceConversations857
      local music=RaveMusic.describe and RaveMusic.describe() or nil
      local now=music and tonumber(music.time)
      if not q or not q.motifStory865 or not now then
        return {ready=false,reason='NO_SHA_MATCHED_MOTIF_STORYBOARD',
          musicFile=music and music.file} end
      local R=V.require('DirectorSourceConversations857')
      local _,i=R.chapter(q,now)
      if not i then return {ready=false,reason='OUTSIDE_ORIGINAL_SONG_CLOCK'} end
      local M=V.require('DirectorMotifStory865')
      local a=M.audit(q.motifStory865,i)
      if not a then return {ready=false,reason='NO_PRECOMPILED_CHAPTER'} end
      a.ready=true;a.musicFile=music.file
      a.sourceSeconds=now;a.planIsLive=true
      return a
    end,
    -- Pass868 developer-only readback from the REAL WorldTour-to-voxel state.
    -- This records the chosen laser recipe, source sentence, prior source
    -- movement, machine-only role and original audio identity; it does not
    -- synthesize a fixture result or change the renderer's decisions.
    movementComposition868=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local f=C and C._raveFestivalScratch
      local out=f and f.directorLaserCatalog522
      local c=out and out.composition868
      local music=RaveMusic.describe and RaveMusic.describe() or {}
      if not c then return {ready=false,reason='NO_ORIGINAL_SOURCE_COMPOSITION',
        song=music.file,sourceSeconds=music.time,
        catalogReason=out and out.reason} end
      return {ready=true,version=publicExports.version,
        song=music.file,sourceSeconds=music.time,
        director=out.director,phase=out.phase,lead=out.lead,
        companion=out.companion,previous=c.sourcePreviousMovement,
        source32BarBlock=c.source32BarBlock,source32BarRole=c.source32BarRole,
        sourceSentence=c.sourceSentence,musicalRole=c.role,
        sourceSHA256=c.sourceSHA256,sourceTrack=c.originalAudioTrack,
        sourceConfidence=c.sourceConfidence,
        energy=c.energy,tension=c.tension,
        opticalOutputNotProven=true,humanReviewConfirmed=false,
        noNewMotor=true,noNewFlashAuthority=true}
    end,
    -- Pass869 true native frame readback. This is the actual named-grammar
    -- source-time retiming and opacity envelope used by voxel6's renderer,
    -- not a synthetic musical quality score or an extra physical controller.
    movementEnvelope869=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local f=C and C._raveFestivalScratch
      local o=C and C._raveMovementEnvelope869
      local music=RaveMusic.describe and RaveMusic.describe() or {}
      if not o then return {ready=false,reason='NO_RENDERED_SOURCE_MOVEMENT_ENVELOPE',
        sourceSeconds=music.time,sourceTrack=music.file} end
      local copy={}
      for k,v in pairs(o) do copy[k]=v end
      copy.sourceTrack=music.file
      copy.actualAudioClock=music.time
      copy.actualRendererReadback=true
      return copy
    end,
    -- Pass872 READ-ONLY native laser-gate evidence for diagnosing legitimate
    -- hard-off versus an unintended prolonged dark passage. Developer-only.
    -- No new brightness, shutter, motor or visual override is created here.
    nativeLaserGate872=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local f=C and C._raveFestivalScratch
      local music=RaveMusic.describe and RaveMusic.describe() or {}
      if type(f)~='table' then return {ready=false,reason='NO_ACTUAL_RENDERER_FESTIVAL_STATE',song=music.file,time=music.time} end
      local c=f.directorLaserCatalog522
      local out={ready=true,song=music.file,time=music.time,
        autoPattern=Settings.get('raveLaserPattern'),sourcePhase=f.phase,
        sourceLightingIntent=f.lightingIntent,sourceBlackout=f.blackout,
        preDropBlackout=f.lightingPreDropBlackout,busGate=f.laserBusGate,
        sourceBeam=f.beam,sourceEnergy=f.energy,sourceDimmer=f.lightingDimmer,
        sourceFixture=f.fixture,sourceRaveAmount=f.rave,sourceCueEnergy=f.cueEnergy,
        groupA=f.groupA,groupB=f.groupB,groupC=f.groupC,groupD=f.groupD,
        fixtureOpen=f.lightingFixtureOpen,sourceStrobeGate=f.strobeGate,
        hardDarkRenderer=C._raveAutoHardDarkQA,sourceCoreAlpha=C._raveAutoCoreAlphaQA,
        sourceFestivalBeam=C._raveFestivalBeamQA,sourceBlackoutHard=C._raveBlackoutHardQA,
        manualLaserOff=f.manualLaserOff,hardOff=f.livingHardOff,
        fakeDrop=f.fakeDrop,conductor=f.directorSharedConductor,
        sourceSongId=f.songId,sourceTime=f.time,
        selected=c and c.lead or nil,catalogReason=c and c.reason or nil,
        owner=c and c.manualAuthority or nil,
        chosenNamedPattern=f.laserProgram1,
        physicalMovementOwner=f.executionOwnerMovement,
        authoredOwnsMovement=f.authoredOwnsMovement,
        livingAuthoredPriority=f.livingAuthoredPriority,
        manualFixtureMovementLock=f.manualFixtureMovementLock,
        manualMovementLock=f.manualMovementLock,
        manualLaserPatternLock=f.manualLaserPatternLock,
        patternSegmentsEmitted=C._raveAutoLeadEmitted522 or 0,
        laserRenderedSegmentCount=C._raveLaserCount or 0,
        laserVisibleSegmentCount=C._raveLaserVisibleCount or 0,
        worldPhraseCount=C._raveWorldPhraseCount or 0,
        livingFakeDropHold=f.livingFakeDropHold,
        phraseStage=C._ravePhrasePlan672 and C._ravePhrasePlan672.stage or nil,
        choreoStage=C._raveChoreoPlan619 and C._raveChoreoPlan619.stage or nil,
        choreoBuild=C._raveChoreoPlan619 and C._raveChoreoPlan619.build or nil,
        executionPrepositionState=f.executionPrepositionState,
        laserDirectorMode=f.laserDirectorMode,
        motionEnvelopePresent=C._raveMovementEnvelope869~=nil,
        trackedWorld875=C._raveTracked875==true,
        trackedClock875=f._raveTrackedContext875 and f._raveTrackedContext875.time or nil,
        trackedChapter875=f._raveTrackedContext875 and f._raveTrackedContext875.current or nil,
        noLightingControlMutation=true}
      if C._rave497TraceEnabled==true then
        local tr={beforeShutter=0,afterShutter=0,afterWorld=0,sourceRows=0,
          maxBefore=0,maxAfter=0,maxWorld=0}
        for i=1,math.min(1000,tonumber(C._raveLaserCount) or 0) do
          local ss=C._raveLaserSegments and C._raveLaserSegments[i]
          if ss then
            tr.sourceRows=tr.sourceRows+1
            local before=tonumber(ss[31]) or 0
            local after=tonumber(ss[32]) or 0
            local world=tonumber(ss[10]) or 0
            if before>.001 then tr.beforeShutter=tr.beforeShutter+1 end
            if after>.001 then tr.afterShutter=tr.afterShutter+1 end
            if world>.001 then tr.afterWorld=tr.afterWorld+1 end
            tr.maxBefore=math.max(tr.maxBefore,before)
            tr.maxAfter=math.max(tr.maxAfter,after)
            tr.maxWorld=math.max(tr.maxWorld,world)
          end
        end
        out.opticalTrace=tr
      end
      return out
    end,
    -- Opt-in native QA tracer. Ordinary gameplay never enables this flag.
    -- It copies read-only alpha breakpoints; no shutter or lighting change.
    nativeOpticalTrace872=function(enabled)
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._rave497TraceEnabled=enabled==true
      return C._rave497TraceEnabled
    end,
    transportQueueClick795=function(action) return RaveMusic.requestTransport(action) end,
    transportQueueDiagnostics795=function() return RaveMusic.transportDiagnostics() end,
    -- Pass610 read-only native view evidence. Evaluates the host's actual
    -- completed camera projection with 15° NPC bounce margin; no simulated
    -- gameplay pose, forced NPC spawn or camera rewrite.
    npcCameraFrustumProbe610=function()
      local D=V.require('DramalessAtmos')
      local N=V.require('RaveNpcViewCull605')
      local Cam=V.require('RaveViewCulling556')
      local voxel=D and D.voxel3d and D.voxel3d()
      local ctx=voxel and N.view(voxel)
      if not ctx then return {ready=false,reason='no-certified-native-camera'} end
      local dist=180
      local function guest(x,y,z)
        return {1,0,0,x-8,0,1,0,y-9,0,0,1,z,0,0,0,1}
      end
      local fx,fy,fz=ctx.ex+ctx.fx*dist,ctx.ey+ctx.fy*dist,ctx.ez+ctx.fz*dist
      local bx,by,bz=ctx.ex-ctx.fx*dist,ctx.ey-ctx.fy*dist,ctx.ez-ctx.fz*dist
      local front=N.shouldBounceModel(voxel,guest(fx,fy,fz))
      local behind=N.shouldBounceModel(voxel,guest(bx,by,bz))
      return {ready=true,marginDegrees=ctx.marginDegrees,poseSource=ctx.poseSource,
        frontBounce=front,behindBounce=behind,
        viewForward=Cam.sphere(ctx,fx,fy,fz,24),viewBehind=Cam.sphere(ctx,bx,by,bz,24),
        up={ctx.ux,ctx.uy,ctx.uz},forward={ctx.fx,ctx.fy,ctx.fz},
        noArtificialNpc=true,noGameplayMutation=true}
    end,
    -- Pass878: READ-ONLY native witness of the cloud colours actually sent
    -- to the voxel shaders (not a theoretical source-score expectation).
    -- Does not expose ROM data, override colours, or alter the show clock.
    cloudPaletteNative878=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local q=C and C._cloudPalette878
      if type(q)~='table' then return {ready=false,reason='NO_RENDERED_CLOUD_PALETTE_YET'} end
      local f=C._raveFestivalScratch or {}
      local ret={ready=true,serial=q.serial,song=q.song,section=q.section,director=q.director,selectedDirector=Settings.get('raveDirector'),
        paletteA=q.paletteA,paletteB=q.paletteB,paletteMix=q.paletteMix,
        target=q.target and {q.target[1],q.target[2],q.target[3]},
        current=q.current and {q.current[1],q.current[2],q.current[3]},
        fadeStarted=q.fadeStarted,fadeSeconds=q.fadeSeconds,
        actualVoxelShaderReadback=true,
        mode=Settings.get('raveCloudPalette'),trance=Settings.get('raveTranceClouds')}
      return ret
    end,
    -- PASS879: read-only witness of the named multi-stop palette selected by
    -- the real cloud renderer (not a synthetic sky or per-frame rainbow).
    cloudPaletteNative879=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local q=C and C._cloudShowPalette879
      if type(q)~='table' then return {ready=false,reason='NO_RENDERED_MULTI_PALETTE_YET'} end
      return {ready=true,name=q.name,id=q.id,previousId=q.previousId,chapter=q.chapter,
        song=q.song,director=q.director,bank=q.bank,fadeStarted=q.fadeStarted,
        fadeSeconds=q.fadeSeconds,mode=Settings.get('raveCloudPalette'),
        strobeHitColour=Settings.get('raveDirectorStrobeColor'),
        fullScreenStrobe=Settings.get('raveFullScreenStrobe'),
        noGameplayMutation=true}
    end,
    musicalAuthority525=function()
      return SettingsAuthority882.musicalStatus(Settings)
    end,
    settingsAuthority882=function()
      return SettingsAuthority882.audit(Settings) -- READ ONLY: no preset changes
    end,
    npcBouncePermission882=function()
      local D=V.require('DramalessAtmos')
      local R=V.require('RaveNpcRender')
      return {userValue=Settings.get('raveNpcBounce'),
        ordinaryHostPose=not not (D and D._raveNpcBounceEnabled and D._raveNpcBounceEnabled()),
        raveGuestTwoAndThreeD=not not (R and R.bounceAllowed and R.bounceAllowed()),
        actualGuestLift=R and R.bouncePixels and R.bouncePixels() or 0}
    end,
    approvedShowSettings607=function()
      local keys={}
      for i,key in ipairs(Settings.APPROVED_ORDER607)do keys[i]=key end
      return keys
    end,
    settingsNavigation878=function()
      local basic,advanced=Settings.MENU_BASIC_GROUPS or {},Settings.MENU_ADVANCED_GROUPS or {}
      local out={basic={},advanced={},experimental={}}
      local function details(g)
        local keys={};for _,key in ipairs(g.keys or{})do keys[#keys+1]=key end
        return {id=g.id,label=g.label,keys=#keys,keyList=keys,parent=g.parent}
      end
      for _,g in ipairs(basic)do out.basic[#out.basic+1]=details(g) end
      for _,g in ipairs(advanced)do out.advanced[#out.advanced+1]=details(g);if g.experimental then out.experimental[#out.experimental+1]=details(g) end end
      return out
    end,
    setSetting=Settings.set, getSetting=Settings.get,
    -- Pass853 native-ONLY readback: enables a developer-only snapshot at
    -- the real crystal/yellow AUTO compiler gate.  No show control changes.
    choreographyAdmission853=function(enabled)
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false,reason='no_voxel_cinematic_owner'} end
      -- Pass854: a new probe must observe a NEW renderer sample rather than
      -- accidentally accepting the previous scene's cached Crystal/Y trace.
      if enabled==true then
        C._raveQAAdmission853=nil
        C._qaCaptureAdmission853=true
      end
      if enabled==false then C._qaCaptureAdmission853=false end
      local active=C._qaCaptureAdmission853==true
      local src=C._raveQAAdmission853
      local explanation=V.require('DirectorAdmissionExplain854')
      if type(src)~='table' then
        return {ready=false,enabled=active,reason854=explanation.explain(nil,active)}
      end
      local result={ready=active,enabled=active}
      for _,key in ipairs({'clock','track','laserPattern','conductor','decoder',
       'sectionProof','start','finish','stage','autoCoreLoaded','phrasePlan',
       'scene850','context852','manualOff','authoredPriority','busGate',
       'raveEnabled','hardOff','fakeDrop','sampleSerial854'}) do
        result[key]=src[key]
      end
      result.reason854=explanation.explain(src,active)
      return result
    end,
    -- Pass855 independent QA: distinguishes pre-source renderer early exits
    -- from failures inside the established AUTO/Pass850/852 source gates.
    -- No player setting or scene output is ever changed by this inspector.
    choreographyAdmission855=function(enabled)
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false,reason855='NO_VOXEL_CINEMATIC_OWNER'} end
      if enabled==true then
        C._raveQAAdmission855=nil
        C._raveQAAdmission855LastSource=nil -- Pass856: prevent prior scene/source carryover
        C._qaCaptureAdmission855=true
      elseif enabled==false then
        C._qaCaptureAdmission855=false
      end
      local active=C._qaCaptureAdmission855==true
      local src=C._raveQAAdmission855
      local E=V.require('DirectorAdmissionProbe855')
      local music=RaveMusic.describe and RaveMusic.describe() or nil
      local file=music and music.file or nil
      local result={ready=active and type(src)=='table' and (src.serial855 or 0)>0,
        enabled=active,musicFile855=file}
      if type(src)=='table' then
        -- Early exits must not expose last frame's source/scene values. Those
        -- fields have not been sampled on this entrance, even if the table is
        -- pooled from a successful older frame.
        for _,key in ipairs({'serial855','sourceSerial855','stage855','map855'}) do
          result[key]=src[key]
        end
        if src.stage855=='SOURCE_GATE_EVALUATED' and
           src.sourceSerial855==src.serial855 then
          for _,key in ipairs({'track','songId855','clock','laserPattern',
            'conductor','decoder','start','finish','sectionProof','autoCoreLoaded',
            'phrasePlan','scene850','context852','scoreTrack855',
            'contextTrack855','scoreSHA855','contextSHA855','manualOff',
            'authoredPriority','busGate','raveEnabled','hardOff','fakeDrop'}) do
            result[key]=src[key]
          end
        end
      end
      result.reason855=E.explain(src,active,file)
      -- Pass856: an ordinary cached second render may overwrite the most
      -- recent entrance classification. Report the last SOURCE-GATE sample
      -- separately, with its own exact serial, source age and QA reason;
      -- never mislabel a cache-hit entrance as a newly qualified source.
      local last=C._raveQAAdmission855LastSource
      if active and type(last)=='table' then
        local sample={}
        for _,k in ipairs({'serial855','sourceSerial855','stage855','map855',
          'clock','track','scoreTrack855','contextTrack855','scoreSHA855',
          'contextSHA855','laserPattern','conductor','decoder','start','finish',
          'sectionProof','autoCoreLoaded','phrasePlan','scene850','context852',
          'manualOff','authoredPriority','busGate','raveEnabled','hardOff',
          'fakeDrop','sampleSerial854'}) do
          sample[k]=last[k]
        end
        sample.reason855=E.explain(last,true,file)
        sample.observedRendererSerial855=type(src)=='table' and src.serial855 or nil
        sample.cacheEntrancesAfterSource855=
          type(sample.observedRendererSerial855)=='number' and
          math.max(0,sample.observedRendererSerial855-(last.serial855 or 0)) or nil
        local currentTime=music and tonumber(music.time)
        local previousTime=tonumber(last.clock)
        sample.sourceTimeAge855=currentTime and previousTime and
          math.abs(currentTime-previousTime) or nil
        -- A source once qualified does not remain a live proof after the
        -- playback clock has moved far beyond its actual sampled time.
        if sample.sourceTimeAge855 and sample.sourceTimeAge855>4.0 then
          sample.reason855='LAST_SOURCE_SAMPLE_EXPIRED_NOT_CURRENT_CLOCK'
        end
        result.lastSource855=sample
      end
      return result
    end,
    -- Pass782 experimental control is private and OFF on each launch.
    -- No user menu entry or persistence; all actual music/fixture authority
    -- still resolves through the existing final shutter.
    endpointLaserAA782=function(mode)
      if mode~=0 and mode~=1 and mode~=2 and mode~=3 and mode~=4 and mode~=5 and mode~=6 and mode~=7 and mode~=8 and mode~=9 and mode~=10 and mode~=11 then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaEndpointLaserAA782=mode
      return true
    end,
    endpointLaserAAWitness782=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      return {ready=true,mode=C._qaEndpointLaserAA782 or 0,
        admittedCoreRibbons=C._raveAAExpanded782 or 0,
        reconstructedCores788=C._qaCoherentAccepted788 or 0,
        compositedCores790=C._qaContrastAccepted790 or 0,
        prefilteredCores793=C._qaPrefilterCores793 or 0,
        minOriginalPhysicalPx793=C._qaPrefilterMinPhysical793,
        minConservativeRasterPx793=C._qaPrefilterMinRaster793,
        prefilterMode793=(C._qaEndpointLaserAA782==9)and 'exact_physical_box'
          or ((C._qaEndpointLaserAA782==10)and 'bounded_perceptual_box'
          or ((C._qaEndpointLaserAA782==11)and 'prefiltered_additive_balanced' or 'disabled')),
        contrastPass790=(C._qaEndpointLaserAA782==8)
             and 'hybrid_split_existing_two_passes'
             or ((C._qaEndpointLaserAA782==7)
             and 'existing_alpha_haze_draw_no_new_pass' or 'disabled'),
        contrastMaxPerFragment790=(C._qaEndpointLaserAA782==8)and .28 or .40,
        contrastCombinedEnvelope792=(C._qaEndpointLaserAA782==8)and .386 or .40,
        minReconstructedPx788=C._qaCoherentMinReconstructed788,
        minimumOriginalEndpointPx=C._raveAAMinOriginalPx782,
        minimumAAEndpointPx=C._raveAAMinProjectedPx782,
        depthPolicy='lequal',newFixtureCount=0,worldRayMutation=false}
    end,
    -- Pass786: developer-only below-deck cloud opacity proof. A cloud whose
    -- entire volume is ABOVE the source ray cannot attenuate its air column.
    -- Off on boot and not a public menu setting or director authority.
    cloudBelowDeckGuard786=function(enable)
      if type(enable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaCloudBelowDeckGuard786=enable
      return true
    end,
    cloudBeamWitness786=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      return {ready=true,enabled=C._qaCloudBelowDeckGuard786==true,
        cloudLowestBottom=C._qaCloudMinimumY786,
        skippedAttenuations=C._qaCloudBelowDeckSkipped786 or 0,
        cloudCandidates=C._qaCloudGuardDescriptors786 or 0}
    end,
    cloudLocalAltitude787=function(enable)
      if type(enable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaCloudLocalAltitude787=enable
      return true
    end,
    cloudLocalWitness787=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      return {ready=true,enabled=C._qaCloudLocalAltitude787==true,
        excludedCloudVolumes=C._qaCloudVolumesExcluded787 or 0,
        correctedBeamAttenuations=C._qaCloudBeamsCorrected787 or 0,
        dataFallbacks=C._qaCloudDataFallbacks787 or 0}
    end,
    -- Pass804 PRIVATE: read-only evidence of who owns this show's aim,
    -- actual map-site leases and qualified timecoded impacts.  A song with
    -- no author-confirmed timestamps legitimately reports no impact.
    pass804WorldImpactWitness=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local f=C._raveFestivalScratch or {}
      local state=C._raveVenuePatchStore512 or {}
      local n,siteList=0,{}
      for _,site in pairs(state.byKey or {}) do
        if type(site)=='table' and site.stage=='WORLD_SCULPTURE' then
          n=n+1
          if #siteList<12 then
            siteList[#siteList+1]={map=site.map,cue=site.siteId,
              x=site.x,z=site.z,radius=site.radius,session=site.songSession}
          end
        end
      end
      local placement=C._raveStructurePlacementLast
      return {ready=true,recording=f.songId,sourceTime=f.time,
        director=f.directorPersonality,siteReservations=n,sites=siteList,
        placementStatus=C._raveVenuePatchStatus512,
        placementReason=placement and placement.blocked or nil,
        occupiedRejects=placement and placement.excludedOccupied or 0,
        impact=f.directorEventImpact804,
        impactSourceTime=f.directorEventImpactSourceTime804,
        impactProof=f.directorEventImpactProof804,
        futureEvent=f.directorEventPrepare804,
        futureSourceTime=f.directorEventNextSourceTime804,
        userHardOff=f.livingHardOff==true,
        laserBusGate=f.laserBusGate,
        opticsPrivateMode=C._qaEndpointLaserAA782Mode or 0,
        singleAimWriter=(C._raveAimPhraseUsed803 or 0)==0 or
           (C._raveAimMeasuredUsed803 or 0)==0}
    end,
    -- Pass777: read-only in-game witness for the *actual* Pass771 source
    -- phasing gate and Pass776 core shader uniform. Unlike source regressions,
    -- this tells us whether an original Yellow/Crystal frame reached that
    -- branch, whether a physical 32-bar lease exists, and whether real GPU
    -- draw requests succeeded. Never adds a fixture or controls the show.
    pass777RendererWitness=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local f=C._raveFestivalScratch or {}
      local p=C._ravePhrasePlan672
      local v=f.directorSourceVoiceInfo530
      local q=f.directorSongThesis529
      local tr=f.track
      local cue=f.directorCueScore484
      return {ready=true,songId=f.songId,sourceTime=f.time,
        trackFile=tr and tr.file,proofId=v and v.id,
        sourceVoiceSHA=v and v.verification~=nil,
        thesisId=q and q.id,thesisSHA=q and q.shaVerification~=nil,
        sourceCueClock=cue and cue.sourceClock,
        sourceCueConfidence=cue and cue.confidence,
        provisionalForm=f.directorProvisionalForm745==true,
        localPlanPresent=p~=nil,
        spatial771=p and p.spatialPhasing771==true or false,
        spatialProof771=p and p.spatialPhasingProof771,
        localRows=p and p.rows and #p.rows or 0,
        localBars=p and p.horizonBars or 0,
        selectedMotif=f.directorFestival50Scene755 and f.directorFestival50Scene755.motifId,
        spatialMotorPattern778=C._raveFestivalMotorPattern778,
        spatialMotorApplied778=C._raveFestivalMotorApplied778 or 0,
        soleAimPhraseHeads803=C._raveAimPhraseUsed803 or 0,
        soleAimMeasuredHeads803=C._raveAimMeasuredUsed803 or 0,
        soleAimSoloHeads805=C._raveAimSoloUsed805 or 0,
        soleAimSoloMeasuredHeads805=C._raveAimSoloMeasuredUsed805 or 0,
        soleAimSingleWriter803=(
            ((C._raveAimPhraseUsed803 or 0)>0 and 1 or 0)+
            ((C._raveAimMeasuredUsed803 or 0)>0 and 1 or 0)+
            ((C._raveAimSoloUsed805 or 0)>0 and 1 or 0)+
            ((C._raveAimSoloMeasuredUsed805 or 0)>0 and 1 or 0))<=1,
        spatialMotorNoFixtureAuthority778=C._raveFestivalMotorPlan778 and
          C._raveFestivalMotorPlan778.cannotSelectOrDim==true or false,
        currentMotor=C._ravePhysicalMotorConsumed755,
        meshUpload=C._raveLaserUploadOk==true,
        compositeRows=C._raveLaserCompositeRows or 0,
        beginEffect=C._raveLaserBeginEffectOk==true,
        gpuCoreDraw=C._raveLaserCoreDrawOk==true,
        gpuHazeDraw=C._raveLaserHazeDrawOk==true,
        gpuComplete=C._raveLaserDrawOk==true,
        autoAxisSent777=C._raveLaserAutoAxisUniformSent777==true,
        autoAxisValue777=C._raveLaserAutoAxisUniformValue777,
        shaderCoreCoverageTrial774=C._qaEnableProjectedCore767==true,
        originalMediaUnaffected=true}
    end,
    -- Developer-only A/B for the Pass778 movement offset on EXACT existing
    -- source heads. Does not toggle the actual laser power or user settings.
    disableFestivalSpatialMotor778=function(disable)
      if type(disable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaDisableFestivalSpatialMotor778=disable
      C._raveLaserCacheT=nil
      return true
    end,
    -- Pass770 developer-only view of the actual HUD layout and transport.
    -- No synthetic input, action dispatch or playback side effects here.
    playbackHudProbe770=function()
      local p=PlaybackOverlay._lastRect
      local rect=nil
      if type(p)=='table' then
        rect={}
        for _,name in ipairs({'prev','pause','next','shuffle','repeat'}) do
          local q=p[name]
          if type(q)=='table' then rect[name]={x=q.x,y=q.y,w=q.w,h=q.h} end
        end
      end
      return {ready=rect~=nil,rect=rect,pressed=PlaybackOverlay._lastPressed,
        eventBridge=PlaybackOverlay._eventBridgeInstalled==true,
        buttonHeld=PlaybackOverlay._mouseDown,
        inputPath=PlaybackOverlay._lastPressPath,
        inputEventCount=PlaybackOverlay._eventPressCount or 0,
        inputPollCount=PlaybackOverlay._polledPressCount or 0,
        transport=RaveMusic.transportDiagnostics(),
        music=RaveMusic.describe(),renderStage=Scene and Scene.now and Scene.now.visible}
    end,
    gcReuseAudit583=WorldTour.gcRecycleAudit582,
    gcReuseAB583=function(enabled)
      if type(enabled)~='boolean' then return false end
      WorldTour._qaDisableGC582=not enabled
      return true
    end,
    -- Pass592: QA-only native multi-map registry probe. Source-stable inert
    -- entries live ONLY during a synchronous driver step, never in a normal
    -- game frame. This tests true host-observed maps and real WorldTour state;
    -- it does not invent voxel origins or install a player-facing effect.
    denseMapStress592=(function()
      local injected={}
      local function purge()
        local state=WorldTour._state
        local n=0
        for _,id in ipairs(injected) do
          local e=state.events[id]
          if e then
            if state.byKey[e.eventKey]==id then state.byKey[e.eventKey]=nil end
            state.events[id]=nil;n=n+1
          end
        end
        local kept=0
        for i=1,#state.order do
          local id=state.order[i]
          if state.events[id] then kept=kept+1;state.order[kept]=id end
        end
        for i=#state.order,kept+1,-1 do state.order[i]=nil end
        for i=#injected,1,-1 do injected[i]=nil end
        return n
      end
      local function digest(rows)
        -- All scalar visual/spatial fields, lexically ordered, retaining the
        -- exact presentation order and detecting even subtle state divergence.
        local pieces={};local n=0
        for _,e in ipairs(rows) do
          if e.eventType=='qa_gc_fixture_592' then
            local fields={}
            for k,v in pairs(e) do
              if type(v)=='string' or type(v)=='number' or type(v)=='boolean' then
                fields[#fields+1]=tostring(k)..'='..tostring(v)
              end
            end
            table.sort(fields);n=n+1
            pieces[#pieces+1]=table.concat(fields,'|')
          end
        end
        return n,table.concat(pieces,'\n')
      end
      return function(action,count)
        if action=='clear' then
          return {removed=purge(),remaining=0}
        elseif action=='seed' then
          purge()
          local worldSpace=V.require('WeatherWorldSpace')
          local observed=worldSpace.renderedMaps and worldSpace.renderedMaps() or {}
          local maps={}
          for _,item in ipairs(observed) do
            local ox,oz=worldSpace.knownOrigin(item.id)
            if type(ox)=='number' and type(oz)=='number' then
              maps[#maps+1]=item.id
            end
          end
          if #maps<3 then return {ready=false,observed=#maps,seeded=0} end
          count=math.max(96,math.min(240,math.floor(tonumber(count)or 120)))
          for i=1,count do
            local id=maps[(i-1)%#maps+1]
            local e,created=WorldTour.createEvent{
              eventKey='__qa_stress592_'..tostring(i),eventType='qa_gc_fixture_592',
              originatingMap=id,localX=16+(i%7)*8,localZ=16+(i%11)*8,
              duration=600,fadeIn=0,fadeOut=0,intensity=0,
              fixtureRole='qa_inert',effectFamily='qa_inert',spectacle='AMBIENT',
              performancePriority=0,renderPriority=0,
              musicalTrigger='developer_only_inert',movementProgram='hold',
              reasonFired='developer-only dense-index verification'
            }
            if created and e then injected[#injected+1]=e.id end
          end
          return {ready=true,observed=#maps,seeded=#injected}
        elseif action=='sample' then
          local enabled=count==true
          local previous=WorldTour._qaDisableGC582
          WorldTour._qaDisableGC582=not enabled
          local rows=WorldTour.visibleRenderedWorldEvents()
          WorldTour._qaDisableGC582=previous
          local n,signature=digest(rows)
          return {count=n,signature=signature,
            recycle=enabled,audit=WorldTour.gcRecycleAudit582()}
        end
        return {ready=false,error='unsupported QA action'}
      end
    end)(),
    perfAudit578=function(mode)
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      if mode=="reset" or mode=="on" or mode=="off" then C._perfAuditControl578(mode) end
      local p=C._perfAudit578
      local ms={};for k,v in pairs(p.drawPassMs or {})do ms[k]=v end
      local calls={};for k,v in pairs(p.drawPassCalls or {})do calls[k]=v end
      return {ready=true,enabled=p.enabled,cloudBuilds=p.cloudBuilds,cloudReuses=p.cloudReuses,
        worldEventScans=p.worldEventScans,localEventScans=p.localEventScans,
        eventsFromSnapshot=p.eventsFromSnapshot,drawPassMs=ms,drawPassCalls=calls}
    end,
    perfAB578=function(cloudReuse,eventSnapshot)
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      if type(cloudReuse)~="boolean" or type(eventSnapshot)~="boolean" then return false end
      C._qaDisableCloudReuse578=not cloudReuse
      C._qaDisableEventSnapshot578=not eventSnapshot
      return true
    end,
    forceSection=WorldTour.forceSection, triggerHeadline=WorldTour.triggerHeadline,
    -- Read-only true last native show output and existing persistent player
    -- song annotations. Developer test seam; never a player cheat or new cue.
    directorAudit521=WorldTour.directorAudit521,
    sourceVoiceAudit530=WorldTour.sourceVoiceAudit530,
    -- Pass755 native-only: real post-128-plan and post-score renderer state.
    -- WorldTour's score readback is earlier in the frame and CANNOT prove
    -- that a later shader/motor actually consumed the scene grammar.
    festival50RenderAudit755=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false,reason='no_original_renderer'} end
      local f=C._raveFestivalScratch or {}
      local sc=f.directorFestival50Scene755
      local future=f.directorFestival50Horizon756
      local settings=V.require('Settings')
      return {ready=sc~=nil,scene=sc and {
         originalId=sc.originalId,sceneIndex=sc.sceneIndex,
         chapter=sc.chapter,act=sc.act,motifId=sc.motifId,
         grammar=sc.grammar,motor=sc.motor,sourceTime=f.time,
         sourceVerifiedOriginal=sc.sourceVerifiedOriginal,
         sourceTimeResynchronized759=sc.sourceTimeResynchronized759,
         worldTourScoreTime759=sc.worldTourScoreTime759,
         longHorizonBars=sc.longHorizonBars,
         noNewFixtures=sc.noNewFixtures,noShutterAuthority=sc.noShutterAuthority,
         noBlackoutAuthority=sc.noBlackoutAuthority,noStrobeAuthority=sc.noStrobeAuthority},
       future=future and {futureScenes=future.futureScenes,
         horizonBars=future.horizonBars,finishTime=future.finishTime,
         nextSceneAct=future.nextSceneAct} or nil,
       sourceTime=f.time,songId=f.songId,worldTourTime=f.worldTourTime,
       oldEnsembleTime=f.directorSourceVoiceCue530 and
         f.directorSourceVoiceCue530.fullSongEnsembleScore533 and
         f.directorSourceVoiceCue530.fullSongEnsembleScore533.sourceTime or nil,
       decoderQualified=f.decoderQualified577==true,
       loadedSource=f.directorSongThesis529 and f.directorSongThesis529.id,
       matchingEnsemble=f.directorSourceVoiceCue530 and
         f.directorSourceVoiceCue530.fullSongEnsembleScore533 and
         f.directorSourceVoiceCue530.fullSongEnsembleScore533.visualAct or nil,
       skip=f.directorFestival50SkipReason755,
       currentMotor=f.lightingMotionProgram,
       consumedPhysicalMotor=C._ravePhysicalMotorConsumed755,
       manualLaserOff=settings.get('raveLasers')=='off',
       sourceQualified128=f.directorLongHorizonPlan714 and
         f.directorLongHorizonPlan714.horizonBars==128,
       authoredMovementLock=f.authoredOwnsMovement==true or
         f.manualFixtureMovementLock==true}
    end,
    -- Pass761: developer-only same-song A/B for the real renderer, never a
    -- player setting. Switching here keeps 128-bar source plan, manual OFF,
    -- head identity, safety, and original sound unchanged. It invalidates only
    -- the cached view, never reuses the preceding frame's scene proposal.
    -- Pass764: one read-only renderer witness. Previous QA compared the
    -- source-cohort counter (ordinary beams) to a total which also contains
    -- premium structure rays; make that distinction explicit. Returned values
    -- are sampled together from one renderer state, no simulated GPU output.
    laserFrameAudit764=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local f=C._raveFestivalScratch or {}
      local segs=C._raveLaserSegments or {}
      local n=math.min(#segs,tonumber(C._raveLaserCount) or 0)
      local ordinary,ordinaryOver10,premium,leaseHeads=0,0,0,0
      local ordinaryPeak,premiumPeak=0,0
      for i=1,n do
        local row=segs[i]
        if row then
          local a=math.max(0,tonumber(row[10]) or 0)
          local tagged=C._raveStructurePremiumTag and
            C._raveStructurePremiumTag(row[12]) or false
          if tagged then
            if a>.001 then premium=premium+1;premiumPeak=math.max(premiumPeak,a) end
          else
            if a>.001 then
              ordinary=ordinary+1;ordinaryPeak=math.max(ordinaryPeak,a)
              if a>=.10 then ordinaryOver10=ordinaryOver10+1 end
            end
            if row[34]==C._raveLaserBuildEpoch680 then leaseHeads=leaseHeads+1 end
          end
        end
      end
      local g=C._qaAutoGateTrace or {}
      local music=RaveMusic.transportDiagnostics and RaveMusic.transportDiagnostics() or {}
      return {ready=true,sourceTime=f.time,worldTourTime=f.worldTourTime,
        currentAudioTime=music.songTime or music.time,
        originalId=f.directorSongThesis529 and f.directorSongThesis529.id,
        sceneIndex=f.directorFestival50Scene755 and f.directorFestival50Scene755.sceneIndex,
        sceneResynced=f.directorFestival50Scene755 and
          f.directorFestival50Scene755.sourceTimeResynchronized759==true or false,
        scoreTime=f.directorSourceVoiceCue530 and
          f.directorSourceVoiceCue530.fullSongEnsembleScore533 and
          f.directorSourceVoiceCue530.fullSongEnsembleScore533.sourceTime,
        decoderQualified=f.decoderQualified577==true,
        frameSerial=C._raveFestivalFrameSerial,
        sourceEpoch=C._raveLaserBuildEpoch680,
        laserBuildSourceTime=C._raveLaserCacheT,
        director=f.directorPersonality,motor=C._ravePhysicalMotorConsumed755,
        bus=f.laserBusGate,blackout=f.blackout,
        ordinary=ordinary,ordinaryOver10=ordinaryOver10,ordinaryPeak=ordinaryPeak,
        premium=premium,premiumPeak=premiumPeak,leaseTagged=leaseHeads,
        selectedCore=g.coreOpen,selectedGroup=g.groupOpen,
        postFinalOrdinary=g.afterFinalLit,
        sourceShutterApprovals=g.sourceScoreLit,
        laserCount=n}
    end,
    -- Pass840: read-only ORIGINAL native host camera/beam intersection audit.
    -- Unlike a raw geometry counter, this reports only already-authorized
    -- nonzero world rays whose physical centerline enters the host view with
    -- the same 15-degree safety/culling margin. No draw or fixture mutation.
    nativeVisibleBeamAudit840=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local Cam=V.require('RaveViewCulling556')
      local voxel=D and D.voxel3d and D.voxel3d()
      if not(C and Cam and voxel) then return {ready=false,reason='no_native_camera'} end
      local ctx=Cam.update(voxel,{},15)
      if not ctx or not ctx.valid then return {ready=false,reason='uncertified_camera'} end
      local segs=C._raveLaserSegments or {}
      local total=math.min(tonumber(C._raveLaserCount) or 0,#segs)
      local allLit,worldLit,seen,seenOver10,seenOver25,seenAlphaSum,peak=0,0,0,0,0,0,0
      local outside,unlitInside=0,0
      for i=1,total do
        local row=segs[i]
        if row then
          local a=math.max(0,tonumber(row[10])or 0)
          local premium=C._raveStructurePremiumTag and C._raveStructurePremiumTag(row[12])
          if a>.001 then allLit=allLit+1 end
          if not premium then
            if a>.001 then worldLit=worldLit+1 end
            local ok=Cam.segment(ctx,tonumber(row[1])or 0,tonumber(row[2])or 0,
              tonumber(row[3])or 0,tonumber(row[4])or 0,tonumber(row[5])or 0,
              tonumber(row[6])or 0,tonumber(row[11])or 0)
            if ok then
              if a>.001 then
                seen=seen+1;seenAlphaSum=seenAlphaSum+a;peak=math.max(peak,a)
                if a>=.10 then seenOver10=seenOver10+1 end
                if a>=.25 then seenOver25=seenOver25+1 end
              else unlitInside=unlitInside+1 end
            elseif a>.001 then outside=outside+1 end
          end
        end
      end
      return {ready=true,camera=ctx.poseSource,marginDegrees=ctx.marginDegrees,
        total=total,allLit=allLit,ordinaryLit=worldLit,
        ordinaryInPaddedView=seen,ordinaryOutsidePaddedView=outside,
        ordinaryOver10InView=seenOver10,ordinaryOver25InView=seenOver25,
        visibleMeanAlpha=seen>0 and seenAlphaSum/seen or 0,
        visiblePeakAlpha=peak,unlitInView=unlitInside,
        blackout=(C._raveFestivalScratch or {}).blackout,
        sourceClock=(C._raveFestivalScratch or {}).time,
        noCameraAttachedLight=true,noShutterOrFixtureAuthority=true}
    end,
    -- Pass766 diagnostic only, gated behind original native developer bridge.
    opticalWitness766=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local w=C._qaOpticalWitness766 or {}
      local v={ready=C._qaOpticalWitnessEnabled766==true,
        sourceTime=w.sourceTime,ordinary=w.ordinary,nonzero=w.nonzero,
        afterOptical=w.afterOptical,afterCore=w.afterCore,
        sourceMax=w.sourceMax,sourceSum=w.sourceSum,
        beamMax=w.beamMax,beamSum=w.beamSum,coreMax=w.coreMax,coreSum=w.coreSum,
        cloudMin=w.cloudMin,cloudMax=w.cloudMax,overlapMin=w.overlapMin,
        overlapMax=w.overlapMax,projectedCorePxMin=w.projectedCorePxMin,
        projectedCorePxMax=w.projectedCorePxMax,projectedCorePxCount=w.projectedCorePxCount,
        pixelUnderQuarter=w.pixelUnderQuarter,pixelUnderThreeQuarters=w.pixelUnderThreeQuarters,
        pixelUnderOne=w.pixelUnderOne,pixelSum=w.pixelSum,
        opticalLimiter=w.opticalLimiter,viewLimiter=w.viewLimiter}
      return v
    end,
    -- Pass821: optional read-only health classification of actual world rays.
    -- Inactive unless QA explicitly enables the Pass766 witness. Never an
    -- opacity/shutter/culling/Director input; safe to call while manual OFF.
    opticalHealth821=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local M=V.require('DirectorOpticalHealth821')
      if not C or C._qaOpticalWitnessEnabled766~=true then
        return M.inspect(nil,false)
      end
      return M.inspect(C._qaOpticalWitness766,Settings.get('raveLasers')=='off')
    end,
    -- Pass820 live renderer readback. No scene or music mutation.
    opticsWitness820=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local f=C._raveFestivalScratch or {}
      return {ready=true,codedVersion=publicExports.version,
        director=f.directorPersonality,decoderQualified=f.decoderQualified577==true,
        opticsModule=C._raveFixtureOptics820 and C._raveFixtureOptics820.VERSION,
        fixtureAttributesApplied=C._raveFixtureAttributesApplied820 or 0,
        legibilityModule=C._raveCoreLegibility820 and C._raveCoreLegibility820.VERSION,
        coreCoverageApplied=C._raveCoreLegibilityCount820 or 0,
        coreCoverageMaxRatio=C._raveCoreLegibilityMaxRatio820 or 1,
        noSecondMotor=true,noFixtureBirth=true,noShutterAuthority=true}
    end,
    -- Pass767: developer-only coherent world-ray coverage A/B, OFF by default.
    enableProjectedCore767=function(enable)
      if type(enable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaEnableProjectedCore767=enable
      C._raveLaserCacheT=nil
      return true
    end,
    -- Pass768 developer-only original-source score latency rehearsal.
    injectSourceScoreLatency768=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaTriggerResync768=true
      C._raveFestivalFrameSerial=nil
      C._raveLaserCacheT=nil
      return true
    end,
    sourceResyncWitness768=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local f=C._raveFestivalScratch or {}
      return {ready=true,injectedCount=C._qaInjectedResyncCount768 or 0,
        proposed=f.directorFestival50Scene755~=nil,
        resynchronized=f.directorFestival50Scene755 and
          f.directorFestival50Scene755.sourceTimeResynchronized759==true or false,
        scoreTime=f.directorSourceVoiceCue530 and
          f.directorSourceVoiceCue530.fullSongEnsembleScore533 and
          f.directorSourceVoiceCue530.fullSongEnsembleScore533.sourceTime,
        clock=f.time,originalId=f.directorSourceVoiceInfo530 and f.directorSourceVoiceInfo530.id,
        reason=f.directorFestival50SkipReason755}
    end,
    enableOpticalWitness766=function(enable)
      if type(enable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaOpticalWitnessEnabled766=enable
      C._raveLaserCacheT=nil
      return true
    end,
    disableProvisionalCore765=function(disable)
      if type(disable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaDisableProvisionalCore765=disable
      C._raveLaserCacheT=nil
      C._raveFestivalFrameSerial=nil
      return true
    end,
    festival50ScoreTrial761=function(enable)
      if type(enable)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaDisableFestival50Score755=not enable
      C._raveFestivalFrameSerial=nil
      C._raveLaserCacheT=nil
      return true
    end,
    -- Developer-gated controlled A/B with exactly the same song, world, and
    -- Director. Disabling is never a player setting and changes no fixture or
    -- shutter ownership. Used to measure actual rendered GPU row savings.
    setViewCullEnabled556=function(enabled)
      if type(enabled)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaDisableViewCull556=not enabled
      C._qaSameFrameBaseline556=enabled
      return true
    end,
    -- Pass556 post-render-only 15 degree padded frustum audit.
    viewCullAudit556=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      return (C and C._raveViewCullAudit556 and C._raveViewCullAudit556())or{ready=false}
    end,
    -- Pass575: compare a new independent Source:tell sample to the LAST
    -- renderer frame and its verified music score (read-only, QA-gated).
    sourceDecoderAudit575=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local Clock=V.require('DirectorSourceClockWitness575')
      if not C or not Clock then return {ready=false} end
      return Clock.evaluate(RaveMusic.decoderWitness575 and RaveMusic.decoderWitness575(),
        C._raveFestivalScratch)
    end,
    -- Pass577: read-only per-render decoder-vs-emitter rare room gate.
    roomFlashDecoderAudit577=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      return (C and C._raveRoomFlashClockAudit577) or {qualified=false,sourceStatus='not_rendered'}
    end,
    -- PASS559 developer-only AB and actual LAST-RENDERER accent inventory.
    -- Never a player control; reset only the frame cache, not song or motors.
    setAccentDisciplineEnabled559=function(enabled)
      if type(enabled)~='boolean' then return false end
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return false end
      C._qaDisableAccent559=not enabled
      C._raveFestivalFrameSerial=nil
      C._raveLaserCacheT=nil
      return true
    end,
    accentDisciplineAudit559=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local e=C._raveFestivalScratch and C._raveFestivalScratch.directorAccent560
      local st=C._raveAccentStats559 or {}
      return {ready=type(e)=='table',sourceTime=e and e.sourceTime,
        director=C._raveFestivalScratch and C._raveFestivalScratch.directorPersonality,
        selected=st.activeHead or 0,tested=st.tested or 0,
        share=e and e.share or nil,active=e and e.active or false,
        eventIndex=e and e.eventIndex,sourceClock=e and e.sourceClock,
        eventEnvelope=e and e.envelope or 0,rootModuleAvailable=type(e)=='table',
        roomActive=e and e.roomActive or false,roomEnvelope=e and e.roomEnvelope or 0,
        roomProof=e and e.roomProof,roomIndex=e and e.roomIndex,
        roomSafetyAllowed=C._raveRoomFlashSafety560==true,
        countCapped=true,
        skippedByQA=C._qaDisableAccent559==true,
        hasOpticalPermission=false}
    end,
    -- Pass548 native READ-ONLY last-writer check. This is developer-gated and
    -- observes the exact CinematicAtmos state consumed by the live renderer,
    -- never another simulated settings object or separate show engine.
    directorResponseAudit548=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false} end
      local live=C._raveFestivalScratch or {}
      local actual=(C._raveShowTypeSetting and C._raveShowTypeSetting())or nil
      local rootOk,rootFollow=false,nil
      if D._ns and type(D._ns.require)=='function' then
        rootOk,rootFollow=pcall(D._ns.require,'DirectorPhysicalFollow544')
      end
      return {ready=true,requested=Settings.get('raveShowType'),
        resolved=actual,rendererDirectorOwned=(live.directorControlsResponse==true),
        liveShowVariant=live.showVariant,
        rootPhysicalFollower= (rootOk and type(rootFollow)=='table')or false,
        selectedDirector=WorldTour.effectiveDirector(Settings.get('raveDirector')),
        livePaletteA=live.paletteA,livePaletteB=live.paletteB,
        baselineOnly=live.directorControlsResponse~=true}
    end,
    -- Pass549: read the ACTUAL CinematicAtmos post-Director stage and renderer
    -- helpers. This is test-only instrumentation, not a second show writer.
    productionAuthorityAudit549=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false} end
      local f=C._raveFestivalState and C._raveFestivalState(0) or {}
      local b=f.directorProduction549
      local a=C._cloudBankConfig and C._cloudBankConfig(1) or {}
      local z=C._cloudBankConfig and C._cloudBankConfig(2) or {}
      return {ready=type(b)=='table',chosen=Settings.get('raveDirector'),
       liveDirector=f.directorPersonality,sceneTime=f.time,
       sourceVerified=b and b.sourceVerified,version=b and b.version,
       sourceClock=b and b.sourceClock,sceneIndex=b and b.sceneIndex,
       sourceFrameBass=f.bassVisualScale,bass=C._raveBassVisualScale and C._raveBassVisualScale(f),
       fog=C._raveReactiveFogScale and C._raveReactiveFogScale(f),
       gobo=C._raveGoboAnimationScale and C._raveGoboAnimationScale(f),
       eq1Response=a.eqResponse,eq1Height=a.eqHeight,
       eq2Response=z.eqResponse,eq2Height=z.eqHeight,
       owners=b and {bass=b.bassOwner,fog=b.fogOwner,gobo=b.goboOwner,
         eq1=b.eqBank1Owner,eq2=b.eqBank2Owner} or nil,
       manuallyOffLaser=Settings.get('raveLasers')=='off',
       noShutterAuthority=b and b.noShutterAuthority,
       noCloudShapeChanges=b and b.noCloudShapeOrColorChanges}
    end,
    -- Pass699: native-only readback of the ACTUAL original LÖVE projection
    -- shader, world receiver count and source-clock gobo contour transition.
    -- No cue injection, no shader replacement, no fixture creation.
    goboMorphAudit699=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local Morph=V.require('DirectorGoboMorph696')
      if not C then return {ready=false} end
      local shader=C._raveBounceShader and C._raveBounceShader() or nil
      local f=C._raveFestivalScratch or {}
      local a,b,m=0,0,0
      if Morph and Morph.state then
        a,b,m=Morph.state(f,tonumber(f.time),
          (tonumber(C._raveGoboMotionRate)or 0)>.0001)
      end
      return {ready=true,version=Morph and Morph.VERSION,
        shaderCompiled=shader~=nil,
        shaderQuarantined=C._raveBounceShaderState==false,
        worldHorizontalReceivers=C._raveGoboHorizontalReceiverCount or 0,
        worldFaceReceivers=C._raveGoboFaceReceiverCount or 0,
        projectionQuads=C._raveProjectionQuadCount or 0,
        nativeBaseOffset=C._raveGoboMorphBaseOffset or 0,
        nativeNextStep=C._raveGoboMorphStep or 0,
        nativeMorphBlend=C._raveGoboMorphBlend or 0,
        sourceComputedOffset=a,sourceComputedStep=b,sourceComputedBlend=m,
        originalSongTime=f.time,originalSongId=f.songId,
        sourceClockQualified=f.decoderQualified577==true,
        -- Native read-only evaluation of source-gating predicates. These
        -- fields help distinguish a frozen transport from a renderer fault.
        shared=f.directorSharedConductor==true, authorized=not f.livingAuthoredPriority,
        clockAuthority=f.decoderAuthority576, scoreClock=f.directorCueScore484 and f.directorCueScore484.sourceClock,
        scoreConfidence=f.directorCueScore484 and f.directorCueScore484.confidence,
        scoreId=f.directorCueScore484 and f.directorCueScore484.id,
        cueId=f.directorCueId484, sectionStart=f.directorSharedSectionStart,
        sectionFinish=f.directorSharedSectionFinish, timeWorld=f.worldTourTime,
        bpm=f.bpm, identity=f.songId or f.trackId or f.signatureName,
        motionRate=C._raveGoboMotionRate,
        goboOpticalTime=C._raveGoboOpticalTime,
        projectionLocalAlpha=C._raveProjectionLocalAlpha,
        projectionMapStrength=C._raveProjectionMapStrength,
        sourceEnvironment=f.environment,
        wallContactTraceCount=C._raveWallTraceHitCount or 0,
        groundHitCount=C._raveLaserContactStats and C._raveLaserContactStats.ground or 0,
        wallHitCount=C._raveLaserContactStats and C._raveLaserContactStats.wall or 0,
        animationSetting=Settings.get('raveGoboAnimation')}
    end,
    -- Native-game source-time A/B candidate motor test, not a player
    -- preference. This exists ONLY inside the developer-audit gate.
    renderedCandidate541=function(gain)
      local M=V.require('DirectorRenderedRehearsal541')
      return M and M.setQACandidate and M.setQACandidate(gain) or false
    end,
    motorSourceTrace542=function(enable)
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false} end
      if enable==true then C._qa542MotorSourceTrace={};return {ready=true} end
      if enable==false then C._qa542MotorSourceTrace=nil;return {ready=true} end
      local out={ready=true}
      for k,v in pairs(C._qa542MotorSourceTrace or {}) do out[k]=v end
      return out
    end,
    motorSnapshot541=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false} end
      local count,speed,peak,angle,tilt,changes,micro=0,0,0,0,0,0,0
      local src=C._raveFixtureState or {}
      for _,col in pairs(src)do
        if type(col)=='table' then for _,head in pairs(col)do
          if type(head)=='table' and type(head.ang)=='number' then
            count=count+1
            local v=math.abs(tonumber(head.panVelocity) or 0)
            local h=math.abs(tonumber(head.tiltVelocity) or 0)
            speed=speed+v+h;peak=math.max(peak,v,h)
            angle=angle+head.ang;tilt=tilt+(tonumber(head.y)or 0)
            changes=changes+(tonumber(head.poseChangeCount)or 0)
            micro=micro+(tonumber(head.sourceMicroFollowSamples542)or 0)
          end
        end end
      end
      local trace=C._rave497OutputTrace
      local sample=trace and trace.samples or {}
      local after,before,n=0,0,0
      -- This trace counts only sampled post-clipping/shutter genuine rays.
      for _,v in ipairs(sample)do
        after=after+math.max(0,tonumber(v.after)or 0)
        before=before+math.max(0,tonumber(v.before)or 0)
        n=n+1
      end
      return {ready=true,heads=count,avgMotorSpeed=count>0 and speed/count or 0,
       peakMotorSpeed=peak,meanPan=count>0 and angle/count or 0,
       meanHeadY=count>0 and tilt/count or 0,
       poseChangeTotal=changes,microFollowSamples542=micro,postOpticRaySamples=n,
       postOpticRayEnergy=after,preOpticRayEnergy=before}
    end,
    -- Pass554: capture the exact CURRENT native voxel camera VP / eye / focus
    -- together with the actual WorldTour original-song clock. QA-only and
    -- strictly read-only: no transport mutation, no camera positioning, no
    -- independent visual renderer, and no silent winner promotion.
    nativeFrameProof554=function()
      local D=V.require('DramalessAtmos')
      local M=V.require('DirectorNativeFrameProof554')
      if not(M and M.capture) then return {cameraValid=false,sourceVerified=false} end
      local src=WorldTour.sourceVoiceAudit530()
      local selected=WorldTour.effectiveDirector(Settings.get('raveDirector'))
      return M.capture(D and D._Voxel3D,src,selected,
        type(os)=='table' and os.getenv and os.getenv('POKEPORT_VERSION') or '')
    end,
    -- Pass545: immutable world-head identities and POST-physical poses for
    -- original-game candidate attribution. Audit ONLY, never a motor writer.
    motorFingerprint545=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false} end
      local found={}
      for ix,col in pairs(C._raveFixtureState or {})do
        if type(col)=='table' then for iz,head in pairs(col)do
          if type(head)=='table' and type(head.ang)=='number' and
             type(head.y)=='number' and type(head.reach)=='number' then
            found[#found+1]={worldHead=tostring(ix)..':'..tostring(iz),
              pan=head.ang,y=head.y,reach=head.reach,
              posePan=tonumber(head.poseAng)or head.ang,
              follow544=tonumber(head.concertFollowSamples544)or 0,
              speed=tonumber(head.panVelocity)or 0}
          end
        end end
      end
      table.sort(found,function(a,b)return a.worldHead<b.worldHead end)
      return {ready=true,worldAnchored=true,realPhysicalMotor=true,
        count=#found,heads=found,noNewFixtures=true}
    end,
    tracePhysical541=function(enable)
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return false end
      C._rave497TraceEnabled=(enable==true)
      C._rave497OutputTrace=nil
      return true
    end,
    directorMusicReview521=WorldTour.reviewMusicalAnnotations,
    regenerateShow=WorldTour.regenerateCurrentShow, resetShow=WorldTour.resetCurrentShow,
    historyCurrent=WorldTour.historyCurrent, historyStep=WorldTour.historyStep,
    historyFilter=WorldTour.setHistoryFilter, toggleFavorite=WorldTour.toggleHistoryFavorite,
    replayHistory=WorldTour.replayHistoryCurrent, historyStats=WorldTour.historyStats,
    cycleDirector=WorldTour.cycleDirector, cycleVenue=WorldTour.cycleVenue,
    setQADebug=WorldTour.setQADebug, inspectEvent=WorldTour.inspect,
    -- Deterministic real-host receiver audit helpers. These remain developer-only
    -- and do not synthesize renderer geometry: surfaceAt reads the production
    -- FlatWorldInteraction classification, while auditLightAt creates a normal
    -- World Tour light event that is consumed by the same receiver/water path
    -- used by authored shows.
    surfaceAt=function(x,z)
      local F=V.require("FlatWorldInteraction");if not(F and F.surfaceAt) then return nil end
      local q=F.surfaceAt(tonumber(x)or 0,tonumber(z)or 0,{});local o={};for k,v in pairs(q or{})do o[k]=v end;return o
    end,
    auditLightAt=function(x,z,family)
      x,z=tonumber(x)or 0,tonumber(z)or 0;family=tostring(family or "water_lighting")
      local key=table.concat({"qa_receiver",family,string.format("%.1f",x),string.format("%.1f",z),tostring(math.floor((WorldTour.currentTime and WorldTour.currentTime()or 0)*10))},":")
      return WorldTour.createEvent{eventKey=key,eventType="qa_receiver",fixtureRole="wash",effectFamily=family,localX=x,localZ=z,duration=12,fadeIn=.04,fadeOut=1.0,intensity=1.0,musicalTrigger="developer receiver audit",spectacle="PEAK",renderPriority=1,performancePriority=1,lightRadius=68,lightHeight=22,lightReceiverBudget=24,reflectionStrength=1.0,cloudLightStrength=.8,reasonFired="developer-only real receiver audit"}
    end,
    forceProLightingFamily=function(name)
      -- Developer QA must target the live Battle Art bridge renderer, not a
      -- second, falsely initialised root CinematicAtmos instance.
      local D=V.require("DramalessAtmos")
      local C=D and D._cin
      if not C then return false end
      local id=tostring(name or "")
      if id~="" then
        local P=V.require("ProfessionalLighting454")
        local found=false;for _,v in ipairs(P.CATEGORIES) do if v==id then found=true end end
        if not found then return false end
      end
      C._raveProTestFamily=(id~="" and id) or nil
      return true
    end,
    projectionZone515=function()
      local D=V.require("DramalessAtmos")
      local C=D and D._cin
      local z=C and C._raveProjectorZone515
      if not z then return {certified=false,status=C and C._raveProjectorZoneStatus515 or "unmounted"} end
      return {certified=z.certified==true,map=z.map,x=z.x,y=z.y,z=z.z,
        faceX=z.faceX,faceZ=z.faceZ,status=C._raveProjectorZoneStatus515,
        maxTransmission=z.maxTransmission,manualLock=z.manualLock,zoneId=z.id}
    end,
    probeCloudSharedDepth515=function(enable)
      local D=V.require("DramalessAtmos")
      D._qaCloudDepthProbe515=(enable==true)
      return D._cloudDepthProbe515
    end,
    proLightingState=function()
      local D=V.require("DramalessAtmos")
      local C=D and D._cin
      return C and C._raveProReport or nil
    end,
    monumentOptics523=function(enable)
      -- Developer-only matched A/B switch. Never changes user preferences,
      -- laser safety authority, structure venue, cloud art, or source audio.
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return false end
      C._qaMonumentLens523=(enable==true)
      C._raveLaserCacheT=nil
      return true
    end,
    monumentSnapshot523=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false} end
      local plan=C._raveMonumentBudgetPlan523 or {}
      local budgets={};for i=1,#plan do budgets[i]=plan[i] end
      return {ready=true,program=C._raveResolvedStructureProgram,
       anchorX=C._raveStructureAnchorX,anchorZ=C._raveStructureAnchorZ,
       rigX=C._raveStructureRigX,rigZ=C._raveStructureRigZ,
       segments=C._ravePremiumSegmentCount or 0,
       submittedVertices=C._raveLaserPremiumSubmittedVertices or 0,
       layerCount=C._raveStructureLayerCount or 0,budgets=budgets,
       lens=C._qaMonumentLens523==true,
       siteStatus=C._raveVenuePatchStatus512,
       mapVisible=C._raveStructureMapVisible~=false,
       zoneGain=C._raveProjectorOutputGain516 or 1,
       -- Pass524 read-only actual native beam-row settings; no QA override.
       monumentCore=C._raveMonumentControls524 and C._raveMonumentControls524.core,
       monumentHalo=C._raveMonumentControls524 and C._raveMonumentControls524.halo,
       monumentBrightness=C._raveMonumentControls524 and C._raveMonumentControls524.brightness,
       premiumMinWidth=C._ravePremiumWidthMin,premiumMaxWidth=C._ravePremiumWidthMax}
    end,
    -- Pass714.128 developer-only readback of the real composed *strategic*
    -- score AND the existing physical 32-bar execution lease. Read-only:
    -- it never rewrites any fixture/flash/shutter or fabricates song data.
    longHorizonAudit714=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local Long=V.require('DirectorLongHorizon714')
      if not C then return {ready=false,reason='no_native_renderer'} end
      local p=C._raveLongHorizon714
      local q=C._ravePhrasePlan672
      local f=C._raveFestivalScratch or {}
      local now=tonumber(f.time)
      local current=p and Long and Long.sliceAt and Long.sliceAt(p,now) or nil
      local tactile=p and Long and Long.tacticAt and Long.tacticAt(p,now) or nil
      local stats=Long and Long.report and Long.report() or {}
      local debug=Long and Long.diagnose and Long.diagnose(f,now) or {}
      local cue=f.directorCueScore484
      local Composer=V.require('DirectorPhraseComposer672')
      local admission=Composer and Composer.admission800 and
        Composer.admission800(f,now) or nil
      return {ready=p~=nil,sourceQualified=p and p.sourceQualified or false,
        diagnostic=debug,
        codedVersion=publicExports.version, sourceTime=now,songId=f.songId,
        decoderQualified=f.decoderQualified577==true,
        sourceClock=cue and cue.sourceClock,sourceConfidence=cue and cue.confidence,
        sharedConductor=f.directorSharedConductor==true,
        strategyVersion=p and p.version,horizonBars=p and p.horizonBars or 0,
        actualHorizonBars=p and p.actualHorizonBars or 0,
        rollingStrideBars=Long and Long.STRIDE_BARS or nil,
        windowStartBar=p and p.startBar,windowFinishBar=p and p.finishBar,
        horizonEndBar=p and p.horizonEndBar,
        sourceSections=p and p.sectionCount,sourceEvents=p and p.sourceCueCount,
        provisionalSlices=p and p.provisionalCount,
        futureReprise=p and p.futureReprise and p.futureReprise.motifId,
        futureRepriseBar=p and p.futureReprise and p.futureReprise.bar,
        activeGoal=current and current.objective,
        sourceTactic=tactile and tactile.objective,
        sourceTacticBank=tactile and tactile.focusBank,
        activeSourceSection=tactile and tactile.sectionStart,
        localExecutionBars=q and q.horizonBars or 0,
        localAdmission800=admission,
        localMacroBars=q and q.macroHorizonBars or 0,
        localMacroGoal=q and q.macroObjective,
        localMacroBank=q and q.macroFocusBank,
        actualControlOwnedByStrategy=p and p.fixtureBirthAuthority or false,
        plannerBuilds=stats.builds,plannerCacheHits=stats.cacheHits,
        manualLaserOff=Settings.get('raveLasers')=='off',
        measuredPulseCandidate808=q and q.measuredPulse808~=nil or false,
        measuredPulseCandidateConfidence808=q and q.measuredPulse808 and q.measuredPulse808.candidateConfidence,
        humanDownbeatQualified808=q and q.downbeatHumanConfirmed808 or false,
        humanDownbeatProof808=q and q.downbeatEvidence808,
        polyphonicModuleLoaded809=C._ravePhraseModule672 and C._ravePhraseModule672.polyphonicModuleLoaded809,
        polyphonicModuleLoadError809=C._ravePhraseModule672 and C._ravePhraseModule672.polyphonicModuleLoadError809,
        polyphonicDirectorID809=q and q.director,
        polyphonicRowCount809=q and #(q.rows or {}) or 0,
        polyphonicExistingBanks809=q and q.polyphonic809 or false,
        polyphonicPersonality809=q and q.polyphonicPersonality809,
        polyphonicRoleRows809=q and q.polyphonicVoiceRows809 or 0,
        polyphonicNoMotorAuthority809=q and q.polyphonic809==true and q.polyphonicNoMotorAuthority809==true or false}
    end,
    measuredSourceAudit811=function()
      local W=V.require('WorldTour');local M=V.require('DirectorMultiscale811')
      local r=W and W.reviewMusicalAnnotations and W.reviewMusicalAnnotations()
      local sourceSHA=r and r.waveformOriginalSha256
      if type(r and r.audioSha256)=='string' and r.audioSha256~='' and
        r.audioSha256~=sourceSHA then sourceSHA=nil end
      local p=r and r.sourceSignature and r.waveformTrackFile and sourceSHA and M and M.plan and
        M.plan({audioSha256=sourceSHA,duration=r.duration},r.waveformTrackFile)
      return M and M.audit and M.audit(p, W and W.currentTime and W.currentTime() or 0) or {ready=false}
    end,
    startAuditionPreview812=function(at,duration,rate)
      local W=V.require('WorldTour');local A=V.require('DirectorAudition812')
      local r=W and W.reviewMusicalAnnotations and W.reviewMusicalAnnotations()
      if not(r and r.waveformTrackFile and r.waveformOriginalSha256) then return false,'missing_original_audio_review' end
      return A.start(r,at,duration,rate)
    end,
    stopAuditionPreview812=function()
      local A=V.require('DirectorAudition812')
      return A.stop()
    end,
    auditionPreviewAudit812=function()
      local M=V.require('DirectorAudition812')
      return M and M.status and M.status() or {active=false}
    end,
    waveformReviewAudit808=function()
      local W=V.require('WorldTour');local Wave=V.require('DirectorWaveform808')
      local r=W and W.reviewMusicalAnnotations and W.reviewMusicalAnnotations()
      return Wave and Wave.audit and Wave.audit(Wave.plan(r)) or {ready=false}
    end,
    boundedShowCriticAudit714=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local M=V.require('DirectorBoundedCritic714')
      if not(C and M and M.report) then return {ready=false} end
      return M.report(C._raveBoundedCritic714)
    end,
    directorPhraseReadback718=function()
      -- Real shared song-state / physical motor data: never creates an effect.
      local D=V.require('DramalessAtmos');local C=D and D._cin
      if not C then return {ready=false,reason='no_renderer'} end
      local f=C._raveFestivalScratch or {}
      local pre=f.directorDarkPrepositionIntent717
      local advice=f.directorCriticAdvice718
      local p=C._ravePhrasePlan672
      return {ready=true,codedVersion=publicExports.version,
        sourceSong=f.songId,sourceTime=f.time,decoderQualified=f.decoderQualified577==true,
        strategicHorizon=f.directorLongHorizonPlan714 and
          f.directorLongHorizonPlan714.horizonBars or 0,
        prepositionIntent=pre~=nil,prepositionEvent=pre and pre.id,
        prepositionEventTime=pre and pre.time,prepositionBank=pre and pre.bank,
        prepositionProof=pre and pre.proof,prepositionKind=pre and pre.kind,
        prepositionAllowsLight=pre and pre.allowLight or false,
        prepositionAllowsFlash=pre and pre.allowFlash or false,
        quietMotorTicks=C._raveDarkPrepositionQuietTicks717 or 0,
        quietMotorHeads=C._raveDarkPrepositionQuietHeads717 or 0,
        quietMotorActualMotion=C._raveDarkPrepositionActualMotion726 or 0,
        visibleHeadPreaims=C._raveDarkPrepositionAimCount717 or 0,
        criticLeaseStats=(function()
          local holder=C._raveCriticSchedule725
          return holder and {pending=holder.pending~=nil,accepted=holder.accepted,
            held=holder.held,expired=holder.expired,resets=holder.resets} or nil
        end)(),
        criticReady=advice~=nil,criticSuggestion=advice and advice.suggestion,
        criticDelta=advice and advice.delta,
        criticFutureStart=advice and advice.applyFrom,
        criticTargetKind=advice and advice.targetKind,
        criticSourceSectionStart=f.directorSharedSectionStart,
        criticSourceSectionFinish=f.directorSharedSectionFinish,
        criticObserverVersion=(C._raveBoundedCritic714 or {}).version,
        criticObserverReports=(C._raveBoundedCritic714 or {}).phraseReports or 0,
        criticObserverSamples=(C._raveBoundedCritic714 or {}).aggregates or 0,
        quietSeekResets=C._raveDarkPrepositionSeekResets722 or 0,
        localExecutionBars=p and p.horizonBars or 0,
        -- Pass808-810: field-provenance from the SAME physical 32-bar plan
        -- that actually feeds the four post-shutter world banks.
        multiscaleCandidate811=p and p.multiscale811~=nil or false,
        multiscaleOriginalSHA811=p and p.multiscale811 and p.multiscale811.sourceSHA256,
        multiscaleNoFixtureAuthority811=p and p.multiscaleSourceOnly811==true,
        composition813=p and p.composition813==true or false,
        compositionRows813=p and p.compositionRows813 or 0,
        compositionNoMotor813=p and p.compositionNoMotor813==true or false,
        compositionNoFlash813=p and p.compositionNoFlash813==true or false,
        rehearsalCandidateCount823=p and p.rehearsal823 and p.rehearsal823.candidateCount or 0,
        rehearsalWinner823=p and p.rehearsal823 and p.rehearsal823.winner or nil,
        rehearsalScoreBefore823=p and p.rehearsal823 and p.rehearsal823.scoreBefore or nil,
        rehearsalScoreAfter823=p and p.rehearsal823 and p.rehearsal823.scoreAfter or nil,
        rehearsalProtectedRows823=p and p.rehearsal823 and p.rehearsal823.protectedRows or 0,
        rehearsalNoFlash823=p and p.rehearsal823 and p.rehearsal823.noFlashAuthority==true or false,
        showCraft828=p and p.showCraft828 and p.showCraft828.ready or false,
        showCraftWinner828=p and p.showCraft828 and p.showCraft828.chosen,
        showCraftChangedGoals828=p and p.showCraft828 and p.showCraft828.modifiedScalars or 0,
        showCraftScoreBefore828=p and p.showCraft828 and p.showCraft828.scoreBefore,
        showCraftScoreAfter828=p and p.showCraft828 and p.showCraft828.scoreAfter,
        showCraftProtectedRows828=p and p.showCraft828 and p.showCraft828.protectedRows or 0,
        showCraftNoMotor828=p and p.showCraft828 and p.showCraft828.noMotorAuthority==true or false,
        arrangementCritic815=p and p.compositionAudit815 and p.compositionAudit815.ready or false,
        arrangementCriticSuggestions815=p and p.compositionAudit815 and
          #(p.compositionAudit815.recommendations or {}) or 0,
        measuredPulseCandidate808=p and p.measuredPulse808~=nil or false,
        measuredPulseCandidateConfidence808=p and p.measuredPulse808 and p.measuredPulse808.candidateConfidence,
        humanDownbeatQualified808=p and p.downbeatHumanConfirmed808 or false,
        humanDownbeatProof808=p and p.downbeatEvidence808,
        polyphonicModuleLoaded809=C._ravePhraseModule672 and C._ravePhraseModule672.polyphonicModuleLoaded809,
        polyphonicModuleLoadError809=C._ravePhraseModule672 and C._ravePhraseModule672.polyphonicModuleLoadError809,
        polyphonicDirectorID809=p and p.director,
        polyphonicRowCount809=p and #(p.rows or {}) or 0,
        polyphonicExistingBanks809=p and p.polyphonic809 or false,
        polyphonicPersonality809=p and p.polyphonicPersonality809,
        polyphonicRoleRows809=p and p.polyphonicVoiceRows809 or 0,
        polyphonicNoMotorAuthority809=p and p.polyphonic809==true and p.polyphonicNoMotorAuthority809==true or false,
        -- Pass806 developer-only readback of the actual rendered phrase plan.
        -- This does not alter the Director, fixture leases or song clock.
        measuredNarrative806=p and p.measuredNarrative806~=nil or false,
        measuredNarrativeHorizonBars806=p and p.measuredNarrativeHorizonBars806 or 0,
        measuredNarrativeSong806=p and p.measuredNarrative806 and p.measuredNarrative806.song,
        measuredNarrativeDirector806=p and p.measuredNarrative806 and p.measuredNarrative806.director,
        measuredNarrativeSourceProof806=p and p.measuredNarrativeProof806,
        measuredNarrativeShape806=p and p.measuredNarrative806 and p.measuredNarrative806.shape,
        measuredNarrativeReturns806=p and p.measuredNarrative806 and p.measuredNarrative806.measuredReturns or 0,
        measuredNarrativeContrasts806=p and p.measuredNarrative806 and p.measuredNarrative806.measuredContrasts or 0,
        measuredNarrativeCurrentAction806=(function()
          local M=p and p.measuredNarrative806 and V.require('DirectorMeasuredNarrative806')
          local q=M and M.at and M.at(p.measuredNarrative806,f.time)
          return q and q.objective or nil
        end)(),
        measuredNarrativeSemanticSection806=false,
        -- Pass807 native readback is READ-ONLY evidence from the live compiled
        -- 32-bar Director plan. It never edits a song, fixture, or effect.
        verifiedFutureCount807=p and #(p.verifiedFutureEvents807 or {}) or 0,
        verifiedFutureRevision807=p and p.verifiedFutureRevision807,
        verifiedFutureFirstKind807=p and (p.verifiedFutureEvents807 or {})[1] and
          p.verifiedFutureEvents807[1].kind,
        verifiedNewFixtureAuthority807=p and p.verifiedNewFixtureAuthority807 or false,
        verifiedFlashAuthority807=p and p.verifiedFlashAuthority807 or false,
        verifiedImpactKind807=f.directorEventImpact804,
        verifiedImpactProof807=f.directorEventImpactProof804,
        verifiedImpactSourceTime807=f.directorEventImpactSourceTime804,
        localSectionProof799=f.directorSharedSectionProof799,
        localCriticApplied=p and p.criticFeedback718 or 0,
        localCriticMode=p and p.criticFeedbackMode718,
        controller='original_final_shutter_and_manual_priority_unchanged'}
    end,
    disableAutoCoreCalibration734=function(disable)
      -- Developer QA only. Public exports have no 'qa' table.
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return false end
      C._qaDisableAutoCore734=(disable==true)
      return true
    end,
    -- PASS740: paired GPU shader A/B. No source time, fixture lease, rows,
    -- opacity, user widths, or world intersections are modified.
    disableAutoAxisProfile739=function(disable)
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return false end
      C._qaDisableAutoAxis739=(disable==true)
      return true
    end,
    opticsSnapshot517=function()
      -- Read-only REAL voxel renderer statistics for native QA. No emitters,
      -- synthetic fixtures, hidden user controls or cue overrides are created.
      local D=V.require("DramalessAtmos")
      local C=D and D._cin
      if not C then return {ready=false} end
      local hits=C._raveLaserContactStats or {}
      -- PASS733: on-demand final-output visibility audit. Scan only when the
      -- developer explicitly requests QA; never run this in the frame loop.
      -- Segment counters alone can mistake faint (.01 alpha) geometry for
      -- an impressive visible laser show. This readback does NOT modify light.
      local laserRows=C._raveLaserSegments or {}
      local laserN=math.min(tonumber(C._raveLaserCount) or 0, #laserRows)
      local alphaSum, maxAlpha, widthSum, numericRows=0,0,0,0
      local alpha10,alpha25,alpha50, ordinaryAlpha25=0,0,0,0
      for ri=1,laserN do
        local seg=laserRows[ri]
        if seg then
          local a=math.max(0,tonumber(seg[10]) or 0)
          alphaSum=alphaSum+a
          maxAlpha=math.max(maxAlpha,a)
          widthSum=widthSum+math.max(0,tonumber(seg[11]) or 0)
          numericRows=numericRows+1
          if a>=.10 then alpha10=alpha10+1 end
          if a>=.25 then alpha25=alpha25+1 end
          if a>=.50 then alpha50=alpha50+1 end
          if a>=.25 and not (C._raveStructurePremiumTag and C._raveStructurePremiumTag(seg[12])) then ordinaryAlpha25=ordinaryAlpha25+1 end
        end
      end
      return {ready=true,laserCount=C._raveLaserCount or 0,
        finalAlphaMean=numericRows>0 and alphaSum/numericRows or 0,
        finalAlphaMax=maxAlpha,finalWidthMean=numericRows>0 and widthSum/numericRows or 0,
        finalAlphaAbove10=alpha10,finalAlphaAbove25=alpha25,
        finalAlphaAbove50=alpha50,finalOrdinaryAbove25=ordinaryAlpha25,
        autoCore734Total=C._raveAutoCore734Total or 0,
        autoCore734Lifted=C._raveAutoCore734Lifted or 0,
        autoCore734Max=C._raveAutoCore734Max or 0,
        autoCore735WidthExpanded=C._raveAutoCore735WidthExpanded or 0,
        autoAxisTagged739=C._raveAutoAxisTagged739 or 0,
        autoAxisProfileEnabled739=C._qaDisableAutoAxis739~=true,
        autoCore734GateStage=C._raveAutoCore734GateStage,
        autoCore734GateIntent=C._raveAutoCore734GateIntent,
        autoCore734GateBus=C._raveAutoCore734GateBus,
        autoCore734GateDecoder=C._raveAutoCore734GateDecoder,
        autoCore734GateConductor=C._raveAutoCore734GateConductor,
        autoCore734GateBlackout=C._raveAutoCore734GateBlackout,
        autoCore734GateAuthored=C._raveAutoCore734GateAuthored,
        autoCore734GateColorLock=C._raveAutoCore734GateColorLock,
        autoCore734GateFake=C._raveAutoCore734GateFake,
        autoCore734GatePreDark=C._raveAutoCore734GatePreDark,
        visibleLasers=C._raveLaserVisibleCount or 0,
        premiumSegments=C._ravePremiumSegmentCount or 0,
        floorAims=C._raveFloorAimCandidates517 or 0,
        rayExtensions=C._raveVerifiedGroundExtension518 or 0,
        continuedWorldRays=C._raveContinuedWorldRays522 or 0,
        requestedDirectorPattern=C._raveDirectorRequestedLaser522,
        requestedSupportPattern=C._raveDirectorRequestedSupport522,
        emittedLeadRecipeRows=C._raveAutoLeadEmitted522 or 0,
        mapBoundaryClipped=C._raveMapBoundaryClipped or 0,
        laserMode=C._raveLaserPatternMode and C._raveLaserPatternMode() or "unknown",
        ordinaryVisible=hits.ordinaryVisible or 0,ordinaryTraced=hits.ordinaryTraced or 0,
        ordinaryGround=hits.ordinaryGround or 0,ordinaryWall=hits.ordinaryWall or 0,
        firstActualHitClass=hits.firstActualHitClass,
        firstActualHitX=hits.firstActualHitX,firstActualHitY=hits.firstActualHitY,firstActualHitZ=hits.firstActualHitZ,
        virtualOptics713=C._raveVirtualOptics713,
        groundContacts=hits.ground or 0,waterContacts=hits.water or 0,roofContacts=hits.roof or 0,wallContacts=hits.wall or 0,
        fogVolumes=C._raveFogVolumeCount or 0,
        fogShaderCompiled=C._raveFogShaderState and true or false,
        skyBirthDirection=C._raveStructureBirthHeadingSource,
        structureSiteStatus=C._raveVenuePatchStatus512,
        zoneControlStatus=C._raveProjectorZoneStatus515}
    end,
    -- Pass618 native read-only instrumentation: the physical AUTO head
    -- identity bank, actual sparse solo and continuous NPC pose. This is
    -- developer-only; it cannot turn fixtures on, override a Director or move
    -- a map-owned source. Manual modes remain separate.
    showContinuitySnapshot618=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return {ready=false} end
      local lease=V.require('DirectorLaserContinuity613')
      local bounce=V.require('RaveNpcBounce616')
      local h,sh=lease and lease.debugCounts and lease.debugCounts() or 0,0
      if lease and lease.debugCounts then h,sh=lease.debugCounts() end
      local solo=C._raveSoloPlan617
      local p=bounce and bounce.debug and bounce.debug()
      return {ready=true,laserMode=C._raveLaserPatternMode and C._raveLaserPatternMode(),
        leaseHeads=h,leasedShutters=sh,
        nominatedSoloHeads=solo and solo.count or 0,
        soloStage=solo and solo.section or 'none',
        soloBeat=solo and solo.beat or -1,
        worldPhraseSegments=C._raveWorldPhraseCount or 0,
        choreoVersion619=C._raveChoreoModule619 and C._raveChoreoModule619.VERSION or nil,
        choreoPhrase619=C._raveChoreoPlan619 and C._raveChoreoPlan619.phrase or nil,
        choreoMovement619=C._raveChoreoPlan619 and C._raveChoreoPlan619.motion or nil,
        -- Pass849: read-only actual runtime proof of installed full-song deep atlas.
        -- No cues, motors, colour or lighting authorization is created here.
        -- Pass850 read-only verified source scene/visual theme engagement.
        -- Pass852: protected original audio -> verified context ledger;
        -- readback ONLY. No extra lamps, shutters, BPM owner or cues.
        choreoContext852=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionContext852 and
          C._raveChoreoPlan619.motionContext852.active or false,
        choreoContextTrack852=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionContext852 and
          C._raveChoreoPlan619.motionContext852.track or nil,
        choreoContextProof852=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionContext852 and
          C._raveChoreoPlan619.motionContext852.proof or nil,
        choreoScene850=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionScore850 and
          C._raveChoreoPlan619.motionScore850.active or false,
        choreoSceneTrack850=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionScore850 and
          C._raveChoreoPlan619.motionScore850.track or nil,
        choreoVisualTheme850=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionScore850 and
          C._raveChoreoPlan619.motionScore850.firstVisualTheme or nil,
        choreoDeepMusic849=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionDeep849 and
          C._raveChoreoPlan619.motionDeep849.active or false,
        choreoDeepTrack849=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionDeep849 and
          C._raveChoreoPlan619.motionDeep849.track or nil,
        choreoDeepHoldHalfBars849=C._raveChoreoPlan619 and C._raveChoreoPlan619.motionDeep849 and
          C._raveChoreoPlan619.motionDeep849.quietHalfBars or nil,
        choreoGroup619=C._raveChoreoPlan619 and C._raveChoreoPlan619.group or nil,
        choreoPalette619=C._raveChoreoPlan619 and C._raveChoreoPlan619.color or nil,
        choreoStage619=C._raveChoreoPlan619 and C._raveChoreoPlan619.stage or nil,
        choreoBuild627=C._raveChoreoPlan619 and C._raveChoreoPlan619.build or nil,
        choreoSolo628=C._raveChoreoPlan619 and C._raveChoreoPlan619.solo or nil,
        choreoStory631=C._raveChoreoPlan619 and C._raveChoreoPlan619.story or nil,
        choreoMatrix638=C._raveChoreoPlan619 and C._raveChoreoPlan619.matrix or nil,
        choreoMatrixVersion638=C._raveChoreoModule619 and C._raveChoreoModule619.Matrix and C._raveChoreoModule619.Matrix.VERSION or nil,
        choreoStoryScope631=C._raveChoreoPlan619 and C._raveChoreoPlan619.storyScope or nil,
        choreoHasLayer630=C._raveChoreoModule619 and
          type(C._raveChoreoModule619.buildState)=='function' and
          type(C._raveChoreoModule619.voiceSample)=='function' or false,
        npcBounceHeight=p and p.height or 0,
        npcBeat=p and p.beat or 0,
        activePhysicalLasers=C._raveLaserCount or 0}
    end,
    -- Pass635: read-only native asset/geometry registry confirmation; this
    -- does NOT schedule an event or claim that a monument is on screen.
    skyMonumentRegistry635=function()
      local A=V.require('LaserSpectacleArchitectures')
      local D=V.require('LaserStructureDirector')
      local names={'meteor_harp','crescent_observatory','solar_orrery','comet_staircase',
       'horizon_galleon','sundial_spires','crystal_butterfly','celestial_abacus'}
      local qualified=0;local signatures={}
      for i=1,#names do
        local k=names[i]
        if A and A.has and A.has(k) and D and D.CATALOG and D.CATALOG[k] then
          local segs,info=A.build(k,{budget=64,ax=20,ay=40,az=60,t=15,
            forwardX=0,forwardZ=1,span=68,high=78})
          if info and info.name==k and #segs>=24 then qualified=qualified+1 end
        end
      end
      return {authoredNew=qualified,expected=8,registered=qualified==8,
        visualApproval=false,actuallyOnScreen=false}
    end,
    -- Pass647: developer-only read-only evidence for newly authored sky
    -- silhouettes and frame admission. Does not trigger a monumental event.
    developmentAudit647=function()
      local A=V.require('LaserSpectacleArchitectures')
      local D=V.require('LaserStructureDirector')
      local B=V.require('RaveNpcWorldBeat644')
      local C=V.require('RaveContactAdmission645')
      local R=V.require('DramalessAtmos')
      local names={'sky_chandelier','eclipse_hourglass','nebula_fountain','gravity_well',
       'pendulum_colonnade','stellar_kites','luminous_key','aurora_organ'}
      local matched=0
      for i=1,#names do
        local k=names[i]
        if A.has(k) and D.CATALOG[k] then
          local segs,info=A.build(k,{budget=65,ax=20,ay=40,az=60,t=15,
            forwardX=0,forwardZ=1,span=68,high=78})
          if info and info.name==k and info.core and info.core>0 and info.core<=65 and #segs>=info.core then matched=matched+1 end
        end
      end
      local c=R and R._cin
      local counts=c and c._raveLaserContactStats or {}
      return {codedVersion='2.0.54-dev.179-wip.1',
        newSkyQualified=matched,totalNewSkyQualified=matched+8,
        collisionCullVersion=C.VERSION,worldBeatVersion=B.VERSION,
        worldBeat=B.debug and B.debug() or nil,
        physicalTraces=counts.traced or 0,viewRejected=counts.viewRejected or 0,
        pixelArtAccepted=false,monumentsVisibleOnScreen=false,
        noAdditionalShutterOrMotor=true}
    end,
    -- Pass653 real-host read-only audit of source-owned motion, musical
    -- cohort leases and eight new sky silhouettes. No special effects fired.
    developmentAudit653=function()
      local A=V.require('LaserSpectacleArchitectures')
      local L=V.require('LaserStructureDirector')
      local B=V.require('RaveNpcWorldBeat644')
      local Lease=V.require('DirectorLaserContinuity613')
      local Motor=V.require('DirectorWorldRayMotor615')
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local names={'celestial_manta','sky_origami_crane','chromatic_bonsai','prismatic_mobius',
        'constellation_whale','aurora_suspension','seraphic_eye','lantern_procession'}
      local count=0
      for i=1,#names do
        local name=names[i]
        if A.has(name) and L.CATALOG[name] then
          local segs,info=A.build(name,{budget=68,ax=30,ay=40,az=100,t=15,
             forwardX=0,forwardZ=1,span=80,high=80})
          if info and info.name==name and info.core>0 and
            info.core<=68 and #segs>=info.core then count=count+1 end
        end
      end
      local heads,shutters=Lease.debugCounts()
      return {codedVersion='2.0.54-dev.179-wip.1',
        eightNewSkyQualified=count,addedDistinctMonuments=24,
        cohortVersion=Lease.VERSION,worldRayMotorVersion=Motor.VERSION,
        npcBeatVersion=B.VERSION,physicalLeaseHeads=heads,physicalShutters=shutters,
        physicalVisible=C and C._raveLaserVisibleCount or 0,
        sparseCount=C and C._raveSoloPlan617 and C._raveSoloPlan617.count or 0,
        cameraIndependentWorldStructures=true,hardLaserOffProtected=true,
        frameTimeFPSMeasured=false,userApprovedVisuals=false}
    end,
    -- Pass662: read-only native validation, never a forced light effect.
    developmentAudit662=function()
      local A=V.require('LaserSpectacleArchitectures')
      local L=V.require('LaserStructureDirector')
      local Clock=V.require('MonumentSourceClock660')
      local Bridge=V.require('MonumentSourceCue659')
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local names={'luminous_nautilus','echo_pagoda','solar_dandelion','crystal_violin',
       'aurora_dragon','hexascope_gate','halo_raindrop','light_feather'}
      local qualified=0
      for i=1,#names do
        local name=names[i]
        if A.has(name) and L.CATALOG[name] then
          local segs,info=A.build(name,{budget=90,ax=35,ay=76,az=110,t=25,
             forwardX=0,forwardZ=1,span=80,high=80})
          if info and info.core>0 and info.core<=90 and #segs>=info.core then
            qualified=qualified+1
          end
        end
      end
      local report=C and C._raveProReport or {}
      return {codedVersion='2.0.54-dev.179-wip.1',
        additionalSkyQualified=qualified,additionalSkyDesigned=32,
        musicBridgeVersion=Bridge.VERSION,postConductorClockVersion=Clock.VERSION,
        nativeClockStatus=report.sourceMonumentStatus660,
        nativeClock=report.sourceMonumentClock660,
        nativeMajorEvent=report.sourceMajorEvent640==true,
        nativeMajorCount=report.sourceMajorCount640 or 0,
        nativeStage=report.sourceStage659,
        nativeMonumentSubmittedVertices=report.vertices or 0,
        manualOffAuthorityPreserved=true,renderingVisuallyApproved=false}
    end,
    disableWorldBed749=function(disable)
      -- Developer-only controlled source-state A/B: same song, same world
      -- geometry, no seek, no additional real lighting permissions.
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return false end
      C._qaDisableWorldBed749=(disable==true)
      C._raveLaserCacheT=nil
      return true
    end,
    opticalGateTraceEnabled529=function(enable)
      -- QA-only read-only post-optical statistics; never changes emission.
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      if not C then return false end
      C._qaAutoGateTelemetryEnabled=(enable==true)
      if enable~=true then C._qaAutoGateTrace=nil end
      C._raveLaserCacheT=nil
      return true
    end,
    opticalGateTrace529=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local trace=C and C._qaAutoGateTrace
      local out={}
      for k,v in pairs(trace or {}) do if type(v)=='number' or type(v)=='string' then out[k]=v end end
      for k,v in pairs(C and C._rave529StageTrace or {}) do out['stage_'..k]=v end
      return out
    end,
    setAuditStructure=function(name) return VoxelAtmos.setAuditStructure and VoxelAtmos.setAuditStructure(name) end,
    dismissStartupWarning=function() if StartupWarning and StartupWarning._resetForTest then StartupWarning._resetForTest();return true end return false end,
    performance=function() return PerformanceGovernor.sample and PerformanceGovernor.sample() or nil end,
    qualityPlan=function() return PerformanceGovernor.qualityPlan and PerformanceGovernor.qualityPlan() or nil end,
    performanceReset=function() if PerformanceGovernor.reset then PerformanceGovernor.reset();return true end return false end,
    resetSettingsCategory=resetSettingsCategory,
    performanceInject=function(dt,steps)
      dt=math.max(1/1000,tonumber(dt) or 1/60);steps=math.max(1,math.min(10000,math.floor(tonumber(steps) or 1)))
      if not PerformanceGovernor.update then return false end
      for _=1,steps do PerformanceGovernor.update(dt) end
      return PerformanceGovernor.sample and PerformanceGovernor.sample() or true
    end,
    performanceEventLod=function(priority,spectacle) if PerformanceGovernor.eventLod then return PerformanceGovernor.eventLod(priority,spectacle) end return true,"FULL",1 end,
    dropAudit568=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local q=C and C._raveStoryFrame556;local f=C and C._raveFestivalScratch or {};local a=C and C._raveDropAudit568 or {};local p=C and C._raveProReport or {};local m=C and C._raveDropMotionAudit569 or {}
      local ds=C and C._raveDropState568 or {};local story=C and C._raveStoryModule556
      return {reservation571=f.directorDropReservation571 and f.directorDropReservation571.arrival,pub571=ds.publishReason571,pubAge571=ds.publishAge571,tail571=story and story.tailAudit571 and story.tailAudit571(),pulse571=p.blinderPulse571,proMap571=p.mapRejected,proAlpha571=p.alphaRejected,proBudget571=p.budgetRejected,proView571=p.viewRejected,worldTime571=f.worldTourTime,frameTime571=f.time,motionHeads=m.heads,motionVisible=m.visible,motionPlanned=m.planned,motionAdaptive=m.adaptive,motionNear=m.near,motionCore=m.core,motionWide=m.wide,motionFans=m.cloudfan,time=q and q.t,phase=q and q.phase,cue=q and q.cue and q.cue.id,arrival=q and q.cue and q.cue.arrival,followCue=q and q.followCue and q.followCue.id,followFinish=q and (q.followCue or q.cue) and (q.followCue or q.cue).followFinish,points=q and q.focuses and #q.focuses or 0,reason=C and C._raveStoryReason556,stage=f.directorSharedStage,blackout=f.blackout,preDark=f.lightingPreDropBlackout,claims=C and C._raveStoryCount556,visible=C and C._raveLaserVisibleCount,participants=a.participants,near=a.near,meanDistance=a.meanDistance,blinderProof=a.blinderProof,proofReason=a.reason,invalidReason572=ds.invalidReason572,proReason=p.reason,proSystems=p.systems and #p.systems,blinderSubmitted=p.dropBlinderSubmitted568,blinderFront=p.dropBlinderFront570,blinderReason=p.blinderReason,blinderImpact=p.blinderSourceImpact,decoder=f.decoderQualified577,moveOwner=f.executionOwnerMovement,errors=C and C._drawErrors and #C._drawErrors or 0}
    end,
    spectacleAudit566=function()
      local D=V.require('DramalessAtmos');local C=D and D._cin
      local s=C and C._raveSteamState561 or {};local a=s.active or s.arm
      local w=s.lastWitness566
      return {arm=s.arm and s.arm.id,active=s.active and s.active.id,admission572=s.admissionReason572,sites572=s.siteCount572,waveRadius573=a and a.wave and a.wave.maxRadius,waveAnchor573=a and a.wave and a.wave.anchorKind573,waveProbes573=a and a.wave and a.wave.probes573,waveShape574=a and a.wave and a.wave.shape574,waveFrontCount574=a and a.wave and a.wave.frontCount574,wavePlanReason574=s.planDiagnostic574 and s.planDiagnostic574.reason,wavePlanQueries574=s.planDiagnostic574 and s.planDiagnostic574.probes,contrastGain572=C and C._raveContrastGain563,contrastSupport572=C and C._raveContrastSupport563,contrastReason572=C and C._raveContrastState563 and C._raveContrastState563.reason572,
        p=C and C._spectacleParticleCount564 or 0,v=C and C._spectacleVolumeCount564 or 0,
        fireReceivers=C and C._fireReceiverCount567 or 0,steam=C and C._raveSteamVolumeCount561 or 0,wave=C and C._raveWaveVolumeCount562 or 0,
        clock=s.clockReason566,sourceTime=s.lastT,decoderTime=w and w.t,
        decoderWall=w and w.wall,epoch=w and w.epoch,serial=w and w.serial,
        arrival=a and a.arrival,duration=a and a.duration,prewarm=C and C._spectaclePrewarmCount566 or 0,
        errors=C and C._drawErrors and #C._drawErrors or 0}
    end,
    seekSong=function(seconds)
      local src=RaveMusic._src;seconds=math.max(0,tonumber(seconds) or 0)
      if not(src and type(src.seek)=="function") then return false end
      if RaveMusic.resetContinuity550 then RaveMusic.resetContinuity550() end
      local ok=pcall(function() src:seek(seconds,"seconds") end)
      if ok then RaveMusic._playAge=seconds;RaveMusic._syncTime=seconds end
      return ok
    end,
    -- Pass748 native read-only audit: final source-phrased Director decisions
    -- and actual transport state. Requires developer QA; no emission or
    -- response to camera/HUD clicks is fabricated by this readback.
    directorTransportAudit748=function()
      local D=V.require('DramalessAtmos')
      local C=D and D._cin
      local f=C and C._raveFestivalScratch or {}
      local a=RaveMusic.transportDiagnostics and RaveMusic.transportDiagnostics() or {}
      local song=RaveMusic.describe and RaveMusic.describe() or {}
      return {ready=C~=nil,version=publicExports.version,
        director=f.director or f.directorPersonality,
        sourceTime=tonumber(f.time),section=f.directorSharedSection,
        gate=f.laserBusGate,stage=f.directorSharedStage,
        blackout=f.blackout,plannedPreDark=f.lightingPreDropBlackout,
        intent=f.lightingIntent,fixtureOpen=f.lightingFixtureOpen,
        lightingDimmer=f.lightingDimmer,
        provisional=f.directorProvisionalForm745,
        grammar=f.directorTechniqueGrammar745,
        motion=f.directorTechniqueMotion751,
        role=f.directorTechniqueRole745,
        phrase=f.directorTechniquePhrase745,
        songTitle=song and song.title,
        songSerial=song and song.serial,
        songTime=song and song.time,
        paused=song and song.paused,
        pendingTransport=a.pending,transportAction=a.action,
        shuffle=a.shuffle,repeatTrack=a.repeatTrack,
        repeatCycles=a.repeatCycles}
    end,
    -- Developer-only real player controls; same public code paths as HUD.
    pressTransport748=function(action)
      if action=='next' or action=='previous' then
        return RaveMusic.requestTransport and RaveMusic.requestTransport(action)
      elseif action=='pause' then return RaveMusic.togglePause()
      elseif action=='shuffle' then return RaveMusic.toggleShuffle()
      elseif action=='repeat' then return RaveMusic.toggleRepeat()
      end
      return false
    end,
    songDuration=function()
      local src=RaveMusic._src
      if src and type(src.getDuration)=="function" then local ok,v=pcall(function() return src:getDuration("seconds") end);if ok then return tonumber(v) end end
      return nil
    end,
  }
end
-- Current Gen1/Gen2 loaders publish mod.exports, not the entry chunk return value.
-- Publish the same read-only diagnostics there so dependent mods and live audit
-- drivers see the real running deck rather than a nil export table.
mod.exports=publicExports
return publicExports
