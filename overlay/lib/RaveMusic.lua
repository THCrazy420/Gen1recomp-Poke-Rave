-- Poke Rave 2.0.1 World Tour soundtrack / continuous DJ-set owner.
-- Presentation-only. Owns a private RNG, smart set construction, continuous
-- crossfades and linked-folder custom audio without ever touching gameplay RNG.
local V=...
local mod=V.mod
local R={}
R.DIR="assets/sounds/rave/";R.GAIN=.82;R.FADE_IN=.55;R.FADE_OUT=.40
-- 1.1.45 playback-only loudness matching. Factors were measured from the exact
-- 1.1.44 masters and only ATTENUATE tracks above the conservative -15.5 dB
-- mean target. Quiet masters are never boosted, custom music is untouched, and
-- the 80 bundled OGG files remain byte-identical to 1.1.44.
R.PLAYBACK_GAIN={
 ["classic_original/dubstep_subspace_drop.ogg"]=0.543250, -- measured mean -10.2 dB
 ["classic_original/dubstep_voxel_wobble.ogg"]=0.543250, -- measured mean -10.2 dB
 ["classic_original/house_moonlit_club.ogg"]=0.555904, -- measured mean -10.4 dB
 ["classic_original/house_route4_am.ogg"]=0.555904, -- measured mean -10.4 dB
 ["classic_original/rave_pixel_rush.ogg"]=0.473151, -- measured mean -9.0 dB
 ["classic_original/techno_neon_conveyor.ogg"]=0.555904, -- measured mean -10.4 dB
 ["classic_original/rave_laser_floor.ogg"]=0.457088, -- measured mean -8.7 dB
 ["classic_original/techno_steel_pulse.ogg"]=0.562341, -- measured mean -10.5 dB
 ["festival50/acid_edm.ogg"]=0.881049, -- measured mean -14.4 dB
 ["festival50/a_road_to_elsewhere.ogg"]=0.912011, -- measured mean -14.7 dB
 ["festival50/ashika_edm.ogg"]=0.785236, -- measured mean -13.4 dB
 ["festival50/aurectheme_electro_swing.ogg"]=0.812831, -- measured mean -13.7 dB
 ["festival50/aurectheme_electro_house.ogg"]=0.794328, -- measured mean -13.5 dB
 ["festival50/aggressive_cyberpunk_techno.ogg"]=0.812831, -- measured mean -13.7 dB
 ["festival50/club_house.ogg"]=0.794328, -- measured mean -13.5 dB
 ["festival50/bones_dance.ogg"]=0.901571, -- measured mean -14.6 dB
 ["festival50/bigroom_festival_edm.ogg"]=0.901571, -- measured mean -14.6 dB
 ["festival50/charming_phonk.ogg"]=0.699842, -- measured mean -12.4 dB
 ["festival50/celtic_edm.ogg"]=0.758578, -- measured mean -13.1 dB
 ["festival50/amaranta_edm.ogg"]=0.741310, -- measured mean -12.9 dB
 ["festival50/cyber_gaming_pulse.ogg"]=0.851138, -- measured mean -14.1 dB
 ["festival50/dubstep_music.ogg"]=0.881049, -- measured mean -14.4 dB
 ["festival50/come_alive.ogg"]=0.954993, -- measured mean -15.1 dB
 ["festival50/dark_engine.ogg"]=0.716143, -- measured mean -12.6 dB
 ["festival50/electro_swing_party.ogg"]=0.812831, -- measured mean -13.7 dB
 ["festival50/djdoblina_hardstyle.ogg"]=0.841395, -- measured mean -14.0 dB
 ["festival50/edm_gaming_music.ogg"]=0.724436, -- measured mean -12.7 dB
 ["festival50/epic_drum_and_bass.ogg"]=0.851138, -- measured mean -14.1 dB
 ["festival50/friday_vibes_hardstyle.ogg"]=0.841395, -- measured mean -14.0 dB
 ["festival50/feel_the_energy.ogg"]=0.822243, -- measured mean -13.8 dB
 ["festival50/epic_fast_bitwise_edm.ogg"]=0.776247, -- measured mean -13.3 dB
 ["festival50/forever_trance_vibes.ogg"]=0.785236, -- measured mean -13.4 dB
 ["festival50/falling_into_you.ogg"]=0.803526, -- measured mean -13.6 dB
 ["festival50/high_energy_dance_fitness.ogg"]=0.767361, -- measured mean -13.2 dB
 ["festival50/hard_industrial_techno_pulse.ogg"]=0.803526, -- measured mean -13.6 dB
 ["festival50/ibiza_nights.ogg"]=0.988553, -- measured mean -15.4 dB
 ["festival50/high_energy_rock_edm.ogg"]=0.699842, -- measured mean -12.4 dB
 ["festival50/iron_velocity.ogg"]=0.749894, -- measured mean -13.0 dB
 ["festival50/i_will_take_you_to_the_moon.ogg"]=0.803526, -- measured mean -13.6 dB
 ["festival50/high_energy_edm_synthesizer.ogg"]=0.758578, -- measured mean -13.1 dB
 ["festival50/inferno_rave.ogg"]=0.741310, -- measured mean -12.9 dB
 ["festival50/miami_beach_edm.ogg"]=0.741310, -- measured mean -12.9 dB
 ["festival50/neon_skies.ogg"]=0.822243, -- measured mean -13.8 dB
 ["festival50/neon_overdrive.ogg"]=0.812831, -- measured mean -13.7 dB
 ["festival50/party_music.ogg"]=0.803526, -- measured mean -13.6 dB
 ["festival50/nightclub_vibe.ogg"]=0.812831, -- measured mean -13.7 dB
 ["festival50/lightning_over_the_city.ogg"]=0.870964, -- measured mean -14.3 dB
 ["festival50/punchy_kicks.ogg"]=0.767361, -- measured mean -13.2 dB
 ["festival50/runaway_lights.ogg"]=0.803526, -- measured mean -13.6 dB
 ["festival50/melodic_symbiose.ogg"]=0.851138, -- measured mean -14.1 dB
 ["festival50/rawphoric_hardstyle.ogg"]=0.758578, -- measured mean -13.1 dB
 ["festival50/vibe_song.ogg"]=0.794328, -- measured mean -13.5 dB
 ["festival50/swinging_electro_swing.ogg"]=0.901571, -- measured mean -14.6 dB
 ["festival50/trance_euphoria.ogg"]=0.794328, -- measured mean -13.5 dB
 ["festival50/the_sitar_drop.ogg"]=0.851138, -- measured mean -14.1 dB
 ["festival50/techno_warehouse.ogg"]=0.758578, -- measured mean -13.1 dB
 ["festival50/we_own_the_night.ogg"]=0.822243, -- measured mean -13.8 dB
}
R.TRACKS={
 {file="festival50/hard_industrial_techno_pulse.ogg",title="Hard Industrial Techno & Electro Pop Pulse",artist="PWLPL",style="INDUSTRIAL TECHNO",bpm=136,show="hard_industrial_techno_pulse",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:580207"},
 {file="festival50/epic_fast_bitwise_edm.ogg",title="Epic Fast Bitwise EDM",artist="AllWorldMusic",style="BITWISE EDM",bpm=129,show="epic_fast_bitwise_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:276879"},
 {file="festival50/cyber_gaming_pulse.ogg",title="Cyber Gaming Pulse",artist="Restum-Anoush",style="HARD RAVE",bpm=152,show="cyber_gaming_pulse",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:561786"},
 {file="festival50/techno_warehouse.ogg",title="Techno Warehouse",artist="Alex Morgan",style="WAREHOUSE TECHNO",bpm=136,show="techno_warehouse",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:537487"},
 {file="festival50/iron_velocity.ogg",title="Iron Velocity",artist="MrOneILoveAlot",style="INDUSTRIAL TECHNO",bpm=136,show="iron_velocity",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:518642"},
 {file="festival50/dubstep_music.ogg",title="Dubstep Music",artist="The_Mountain",style="DUBSTEP",bpm=144,show="dubstep_music",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:492803"},
 {file="festival50/party_music.ogg",title="Party Music",artist="AurecTheme",style="FESTIVAL HOUSE",bpm=129,show="party_music",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:591808"},
 {file="festival50/club_house.ogg",title="Club House",artist="AurecTheme",style="CLUB HOUSE",bpm=129,show="club_house",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:583399"},
 {file="festival50/i_will_take_you_to_the_moon.ogg",title="I Will Take You To The Moon",artist="JuniorSoundays",style="MELODIC HOUSE",bpm=123,show="i_will_take_you_to_the_moon",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:187771"},
 {file="festival50/melodic_symbiose.ogg",title="Melodic Symbiose",artist="Rizzlas",style="MELODIC TECHNO",bpm=129,show="melodic_symbiose",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:224650"},
 {file="festival50/punchy_kicks.ogg",title="High-Energy EDM With Punchy Kicks",artist="DesiFreeMusic",style="BIG ROOM",bpm=123,show="punchy_kicks",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:370629"},
 {file="festival50/nightclub_vibe.ogg",title="EDM Nightclub Vibe",artist="DesiFreeMusic",style="ELECTRO HOUSE",bpm=136,show="nightclub_vibe",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:347125"},
 {file="festival50/neon_overdrive.ogg",title="Neon Overdrive",artist="MrOneILoveAlot",style="FUTURE RAVE",bpm=136,show="neon_overdrive",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:415723"},
 {file="festival50/ashika_edm.ogg",title="EDM",artist="Ashika006",style="FESTIVAL EDM",bpm=129,show="ashika_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:512189"},
 {file="festival50/high_energy_rock_edm.ogg",title="High-Energy Rock EDM",artist="NickPanek",style="ROCK EDM",bpm=96,show="high_energy_rock_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:307525"},
 {file="festival50/high_energy_edm_synthesizer.ogg",title="High-Energy EDM Synthesizer",artist="AllWorldMusic",style="ELECTRO HOUSE",bpm=136,show="high_energy_edm_synthesizer",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:259761"},
 {file="festival50/swinging_electro_swing.ogg",title="Swinging Electro Swing",artist="Music For Videos",style="ELECTRO SWING",bpm=123,show="swinging_electro_swing",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:151280"},
 {file="festival50/forever_trance_vibes.ogg",title="Forever EDM Trance Vibes",artist="Diogo da Silva Simoes",style="TRANCE",bpm=136,show="forever_trance_vibes",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:489439"},
 {file="festival50/celtic_edm.ogg",title="EDM Celtic Music 01",artist="VJGalaxy",style="CELTIC EDM",bpm=123,show="celtic_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:482037"},
 {file="festival50/the_sitar_drop.ogg",title="The Sitar Drop",artist="kaazoom",style="GLOBAL BASS",bpm=100,show="the_sitar_drop",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:565261"},
 {file="festival50/inferno_rave.ogg",title="Inferno Rave",artist="ChrisDJYogi",style="DARK INDUSTRIAL TECHNO",bpm=144,show="inferno_rave",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:421469"},
 {file="festival50/edm_club_music.ogg",title="EDM Club Music",artist="LudoSoundX",style="CLUB EDM",bpm=99,show="edm_club_music",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:265781"},
 {file="festival50/high_energy_dance_fitness.ogg",title="High Energy Dance Track For Fitness",artist="InfiniteNCSMusic",style="DANCE",bpm=123,show="high_energy_dance_fitness",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:363205"},
 {file="festival50/charming_phonk.ogg",title="Charming Phonk",artist="Free Music Lab",style="PHONK HOUSE",bpm=129,show="charming_phonk",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:513626"},
 {file="festival50/a_road_to_elsewhere.ogg",title="A Road To Elsewhere",artist="PinLabs",style="DRUM & BASS",bpm=172,show="a_road_to_elsewhere",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:544795"},
 {file="festival50/vibe_song.ogg",title="Vibe Song",artist="The_Mountain",style="BASS GROOVE",bpm=89,show="vibe_song",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:593086"},
 {file="festival50/come_alive.ogg",title="Come Alive",artist="PinLabs",style="DRUM & BASS",bpm=172,show="come_alive",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:544815"},
 {file="festival50/falling_into_you.ogg",title="Falling Into You (After The Drop)",artist="Jakob Welik",style="MELODIC EDM",bpm=129,show="falling_into_you",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:463854"},
 {file="festival50/dark_engine.ogg",title="Dark Engine",artist="Alex Kizenkov",style="DARK ELECTRO",bpm=103,show="dark_engine",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:141041"},
 {file="festival50/feel_the_energy.ogg",title="Feel The Energy",artist="PinLabs",style="DRUM & BASS",bpm=172,show="feel_the_energy",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:544801"},
 {file="festival50/epic_drum_and_bass.ogg",title="Epic Drum And Bass",artist="MrClaps",style="DRUM & BASS",bpm=172,show="epic_drum_and_bass",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:487138"},
 {file="festival50/bones_dance.ogg",title="Bones Dance",artist="EvolvingVibes",style="ELECTRO SWING",bpm=123,show="bones_dance",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:598903"},
 {file="festival50/neon_skies.ogg",title="Neon Skies",artist="Jakob Welik",style="PROGRESSIVE EDM",bpm=129,show="neon_skies",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:463849"},
 {file="festival50/acid_edm.ogg",title="Acid EDM",artist="Kulakovka",style="ACID TECHNO",bpm=144,show="acid_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:281151"},
 {file="festival50/edm_gaming_music.ogg",title="EDM Gaming Music",artist="Sapan4",style="GAMING EDM",bpm=99,show="edm_gaming_music",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:335408"},
 {file="festival50/runaway_lights.ogg",title="Runaway Lights",artist="Jakob Welik",style="FESTIVAL EDM",bpm=129,show="runaway_lights",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:463852"},
 {file="festival50/we_own_the_night.ogg",title="We Own The Night",artist="Jakob Welik",style="VOCAL EDM",bpm=129,show="we_own_the_night",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:463855"},
 {file="festival50/djdoblina_hardstyle.ogg",title="Hardstyle",artist="DJDoblina",style="HARDSTYLE",bpm=152,show="djdoblina_hardstyle",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:496563"},
 {file="festival50/lightning_over_the_city.ogg",title="Lightning Over The City",artist="kaazoom",style="DRUM & BASS",bpm=172,show="lightning_over_city",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:353056"},
 {file="festival50/amaranta_edm.ogg",title="EDM",artist="AmarantaMusic",style="DANCE EDM",bpm=118,show="amaranta_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:140530"},
 {file="festival50/trance_euphoria.ogg",title="Trance Euphoria",artist="Alex Morgan",style="TRANCE",bpm=136,show="trance_euphoria",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:537480"},
 {file="festival50/rawphoric_hardstyle.ogg",title="Rawphoric Hardstyle",artist="Elisaveta Stoycheva",style="RAWPHORIC HARDSTYLE",bpm=152,show="rawphoric_hardstyle",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:367094"},
 {file="festival50/friday_vibes_hardstyle.ogg",title="Friday Vibes EDM",artist="SoundUniverseStudio",style="EUPHORIC HARDSTYLE",bpm=152,show="friday_vibes_hardstyle",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:203329"},
 {file="festival50/bigroom_festival_edm.ogg",title="Bigroom Festival EDM Music",artist="SoulfulJamTracks",style="BIG ROOM",bpm=129,show="bigroom_festival_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:266118"},
 {file="festival50/aurectheme_electro_house.ogg",title="Electro House",artist="AurecTheme",style="ELECTRO HOUSE",bpm=129,show="aurectheme_electro_house",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:583400"},
 {file="festival50/aggressive_cyberpunk_techno.ogg",title="Aggressive Cyberpunk Techno",artist="TuneTank",style="CYBERPUNK TECHNO",bpm=112,show="aggressive_cyberpunk_techno",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:347244"},
 {file="festival50/aurectheme_electro_swing.ogg",title="Electro Swing",artist="AurecTheme",style="ELECTRO SWING",bpm=129,show="aurectheme_electro_swing",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:596999"},
 {file="festival50/electro_swing_party.ogg",title="Electro Swing Party",artist="Alex Morgan",style="ELECTRO SWING",bpm=123,show="electro_swing_party",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:537456"},
 {file="festival50/miami_beach_edm.ogg",title="Miami Beach EDM",artist="AlexGrohl",style="MIAMI HOUSE",bpm=123,show="miami_beach_edm",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:454166"},
 {file="festival50/ibiza_nights.ogg",title="Ibiza Nights",artist="kaazoom",style="DRUM & BASS",bpm=172,show="ibiza_nights",catalog="festival",licensed=true,license="User-supplied Pixabay Content License",source="Pixabay:353042"},
}
R.ORIGINAL30={
 {file="classic_original/techno_neon_conveyor.ogg",title="Neon Conveyor",style="TECHNO",bpm=134,show="neon_conveyor",classicOriginal=true,catalog="original"},
 {file="classic_original/techno_steel_pulse.ogg",title="Steel Pulse",style="TECHNO",bpm=142,show="steel_pulse",classicOriginal=true,catalog="original"},
 {file="classic_original/rave_pixel_rush.ogg",title="Pixel Rush",style="RAVE",bpm=150,show="pixel_rush",classicOriginal=true,catalog="original"},
 {file="classic_original/rave_laser_floor.ogg",title="Laser Floor",style="RAVE",bpm=160,show="laser_floor",classicOriginal=true,catalog="original"},
 {file="classic_original/dubstep_voxel_wobble.ogg",title="Voxel Wobble",style="DUBSTEP",bpm=140,show="voxel_wobble",classicOriginal=true,catalog="original"},
 {file="classic_original/dubstep_subspace_drop.ogg",title="Subspace Drop",style="DUBSTEP",bpm=150,show="subspace_drop",classicOriginal=true,catalog="original"},
 {file="classic_original/house_route4_am.ogg",title="Route 4 AM",style="HOUSE",bpm=124,show="route4_am",classicOriginal=true,catalog="original"},
 {file="classic_original/house_moonlit_club.ogg",title="Moonlit Club",style="HOUSE",bpm=128,show="moonlit_club",classicOriginal=true,catalog="original"},
 {file="classic_original/festival_skybreaker.ogg",title="Skybreaker",style="FESTIVAL HOUSE",bpm=128,show="skybreaker",classicOriginal=true,catalog="original"},
 {file="classic_original/progressive_neon_summit.ogg",title="Neon Summit",style="PROGRESSIVE HOUSE",bpm=126,show="neon_summit",classicOriginal=true,catalog="original"},
 {file="classic_original/bigroom_crown_drop.ogg",title="Crown Drop",style="BIG ROOM",bpm=130,show="crown_drop",classicOriginal=true,catalog="original"},
 {file="classic_original/bigroom_thunder_grid.ogg",title="Thunder Grid",style="BIG ROOM",bpm=132,show="thunder_grid",classicOriginal=true,catalog="original"},
 {file="classic_original/future_rave_night_drive.ogg",title="Night Drive",style="FUTURE RAVE",bpm=126,show="night_drive",classicOriginal=true,catalog="original"},
 {file="classic_original/future_rave_void_signal.ogg",title="Void Signal",style="FUTURE RAVE",bpm=128,show="void_signal",classicOriginal=true,catalog="original"},
 {file="classic_original/electro_voltage_arcade.ogg",title="Voltage Arcade",style="ELECTRO HOUSE",bpm=128,show="voltage_arcade",classicOriginal=true,catalog="original"},
 {file="classic_original/electro_prism_circuit.ogg",title="Prism Circuit",style="ELECTRO HOUSE",bpm=130,show="prism_circuit",classicOriginal=true,catalog="original"},
 {file="classic_original/trance_aurora_gate.ogg",title="Aurora Gate",style="TRANCE",bpm=138,show="aurora_gate",classicOriginal=true,catalog="original"},
 {file="classic_original/trance_starlight_run.ogg",title="Starlight Run",style="TRANCE",bpm=140,show="starlight_run",classicOriginal=true,catalog="original"},
 {file="classic_original/psytrance_psionic_tunnel.ogg",title="Psionic Tunnel",style="PSYTRANCE",bpm=145,show="psionic_tunnel",classicOriginal=true,catalog="original"},
 {file="classic_original/psytrance_cosmic_route.ogg",title="Cosmic Route",style="PSYTRANCE",bpm=146,show="cosmic_route",classicOriginal=true,catalog="original"},
 {file="classic_original/bass_house_shadow_step.ogg",title="Shadow Step",style="BASS HOUSE",bpm=126,show="shadow_step",classicOriginal=true,catalog="original"},
 {file="classic_original/bass_house_subway_heat.ogg",title="Subway Heat",style="BASS HOUSE",bpm=128,show="subway_heat",classicOriginal=true,catalog="original"},
 {file="classic_original/future_house_chroma_bounce.ogg",title="Chroma Bounce",style="FUTURE HOUSE",bpm=126,show="chroma_bounce",classicOriginal=true,catalog="original"},
 {file="classic_original/future_house_sunrise_protocol.ogg",title="Sunrise Protocol",style="FUTURE HOUSE",bpm=128,show="sunrise_protocol",classicOriginal=true,catalog="original"},
 {file="classic_original/melodic_edm_dream_route.ogg",title="Dream Route",style="MELODIC EDM",bpm=124,show="dream_route",classicOriginal=true,catalog="original"},
 {file="classic_original/melodic_edm_afterglow.ogg",title="Afterglow",style="MELODIC EDM",bpm=126,show="afterglow",classicOriginal=true,catalog="original"},
 {file="classic_original/hard_dance_overdrive.ogg",title="Overdrive",style="HARD DANCE",bpm=150,show="overdrive",classicOriginal=true,catalog="original"},
 {file="classic_original/hard_dance_ultra_charge.ogg",title="Ultra Charge",style="HARD DANCE",bpm=155,show="ultra_charge",classicOriginal=true,catalog="original"},
 {file="classic_original/future_bass_crystal_bloom.ogg",title="Crystal Bloom",style="FUTURE BASS",bpm=150,show="crystal_bloom",classicOriginal=true,catalog="original"},
 {file="classic_original/dnb_hyper_route.ogg",title="Hyper Route",style="DRUM & BASS",bpm=174,show="hyper_route",classicOriginal=true,catalog="original"},
}
R.CLASSIC30={}
for _,t in ipairs(R.ORIGINAL30) do R.CLASSIC30[#R.CLASSIC30+1]=t end
-- Legacy internal alias retained so older integrations that inspect CLASSIC50 do not crash.
-- It now resolves to the exact Original 30 because the added Classic 20 were removed in 1.1.37.
R.CLASSIC50=R.CLASSIC30
R.CLASSIC20={}
R.ALL_TRACKS={}
for _,t in ipairs(R.TRACKS) do R.ALL_TRACKS[#R.ALL_TRACKS+1]=t end
for _,t in ipairs(R.ORIGINAL30) do R.ALL_TRACKS[#R.ALL_TRACKS+1]=t end
-- Pass801: immutable identity *of the bundled catalog object*, not a hash
-- calculated on a render frame and not permission for a copied/custom track.
-- The matching PCM atlas was generated from SHA-256 audited package audio;
-- this witness does NOT claim to rehash the installed OGG at runtime.
local canonicalOriginal801=setmetatable({},{__mode='k'})
for _,t in ipairs(R.ALL_TRACKS) do canonicalOriginal801[t]=t.file end
function R.canonicalOriginal801(t)
 -- Retain the original catalog object's filename at construction, so a
 -- mutated object cannot borrow another bundled track's PCM evidence.
 return type(t)=='table' and canonicalOriginal801[t]~=nil and
  t.file==canonicalOriginal801[t] and
  t.custom~=true and t.imported~=true and t.myBeat~=true and
  t.externalPath==nil and t.relativePath==nil and t.folderToken==nil
end

local function localRequire(name)
  if V and type(V.require)=="function" then local ok,m=pcall(V.require,name);if ok then return m end end
  return nil
end
local Director=localRequire("RaveShowDirector")
local Custom=localRequire("CustomMusic")
local Sync1177=localRequire("DirectorSync1177")
local function alignedTime1177(t,track)
 return Sync1177 and Sync1177.time and Sync1177.time(t,track) or t
end
local MyBeats=localRequire("MyBeats")
local Bass=localRequire("RaveBassAnalysis")
if Custom and Custom.registerOriginalCatalog then
 Custom.registerOriginalCatalog(R.ALL_TRACKS)
 Custom.publishedScore=MyBeats and MyBeats.findRecording
end
local function visualTrack(track)
 return Custom and Custom.verifiedScore and Custom.verifiedScore(track) or track
end

R._bag={};R._catalog=R.TRACKS;R._src=nil;R._track=nil;R._index=nil;R._lastIndex=nil
R._nextSrc=nil;R._nextTrack=nil;R._nextIndex=nil;R._nextAge=0;R._nextSync=0;R._transitionMix=0;R._transitionPlan=nil
R._level=0;R._desired=false;R._lastMaster=0;R._playAge=0;R._syncTime=0;R._serial=0;R._sessionId=0
R._trackChoice="shuffle";R._forcedIndex=nil;R._setMode="smart";R._journey="balanced";R._genreFocus="all";R._catalogSet="current";R._transitionMode="club"
R._nativeMusicGuard=0;R._nativeMusicGuardReason=nil
R._sourceRetryCooldown=0
R._reviewDuckGain=1;R._reviewAuditionTick=nil;R._reviewAuditionStop=nil
R._paused=false;R._beatMakerOpen=false;R._menuPause529=false;R._beatMakerAudioStates=nil;R._history={};R._forward={};R._shuffleEnabled=true;R._repeatEnabled=false
-- Pass746: transport commands from HUD are acknowledged immediately, then
-- dispatched in the next normal audio tick, outside the renderer's draw call.
R._pendingTransport=nil;R._repeatCycles=0
-- Pass795: bounded ring buffer for separate rapid PREV/NEXT taps. A one-slot
-- latch silently overwrote earlier inputs between audio ticks. Keep all
-- streaming-source work OUT of the HUD draw callback.
local TRANSPORT_LIMIT=6
-- Pass822: a source-open failure must not silently consume a queued HUD tap.
-- Retry only on normal AUDIO ticks, at most three attempts per command, with
-- bounded spacing. This is not a background decoder or an unbounded replay.
local TRANSPORT_MAX_ATTEMPTS=3
local transportQueue={head=1,tail=0,count=0,retryAttempts=0,retryWait=0}
R._transportRetryTotal=0;R._transportRetryDrops=0
local function clearTransportQueue()
 for i=1,TRANSPORT_LIMIT do transportQueue[i]=nil end
 transportQueue.head,transportQueue.tail,transportQueue.count=1,0,0
 transportQueue.retryAttempts,transportQueue.retryWait=0,0
 R._pendingTransport=nil
end
local function enqueueTransport(action)
 local q=transportQueue
 if q.count>=TRANSPORT_LIMIT then return false end
 q.tail=q.tail%TRANSPORT_LIMIT+1;q[q.tail]=action;q.count=q.count+1
 R._pendingTransport=q[q.head]
 return true
end
local function dequeueTransport()
 local q=transportQueue
 if q.count<=0 then R._pendingTransport=nil;return nil end
 local action=q[q.head];q[q.head]=nil
 q.head=q.head%TRANSPORT_LIMIT+1;q.count=q.count-1
 q.retryAttempts,q.retryWait=0,0
 R._pendingTransport=q.count>0 and q[q.head] or nil
 return action
end
R._manualChoicePinned=nil
local RNG_MOD,RNG_MUL=2147483647,48271
R._rngState=1;R._shuffleSession=0;R._lastBagSignature=nil;R._sessionReason="boot";R._coldBootPrepared=false
R._lastTransportAction="boot";R._lastTransportActionSerial=0
R._bootCounter=0;R._bootStateNeedsOpener=false
R._setPosition=0;R._setTotal=0;R._setChapter="arrival";R._setIntensity=.40
local BOOT_STATE_FILE="shuffle/cold_boot_state.txt"

local function hashInto(seed,value)
 local h=math.floor(tonumber(seed) or 1)%(RNG_MOD-1);if h<1 then h=1 end
 local s=tostring(value or "");for i=1,#s do h=(h*131+s:byte(i))%(RNG_MOD-1) end;return h+1
end
local function timerEntropy()
 if love and love.timer and type(love.timer.getTime)=="function" then local ok,v=pcall(love.timer.getTime);if ok and tonumber(v) then return string.format("%.9f",tonumber(v)) end end
 return "0"
end
local function reseedPrivate(reason)
 local h=R._rngState or 1;h=hashInto(h,(os.time and os.time()) or 0);h=hashInto(h,string.format("%.9f",(os.clock and os.clock()) or 0));h=hashInto(h,timerEntropy());h=hashInto(h,tostring({}));h=hashInto(h,tostring(reason or "shuffle"));h=hashInto(h,(R._shuffleSession or 0)+1);R._rngState=h;return h
end
local function rnd(n)
 n=math.max(1,math.floor(tonumber(n) or 1));if n<=1 then return 1 end
 local s=(tonumber(R._rngState) or 1)%RNG_MOD;if s<=0 then s=1 end;s=(s*RNG_MUL)%RNG_MOD;if s<=0 then s=1 end;R._rngState=s
 return math.max(1,math.min(n,math.floor((s/RNG_MOD)*n)+1))
end
local function jitter() return rnd(100000)/100000 end

local function readColdBootState()
 local out={counter=0,opener=nil,signature=nil};local c=mod and mod.cache;if not(c and type(c.read)=="function") then return out end
 local ok,raw=pcall(function() return c:read(BOOT_STATE_FILE) end);if not ok or type(raw)~="string" then return out end
 local counter,opener,sig=raw:match("^v1|(%d+)|(%d+)|([%d,]*)");counter,opener=tonumber(counter),tonumber(opener)
 if counter and counter>=0 then out.counter=math.floor(counter) end;if opener and opener>=1 and opener<=#R.ALL_TRACKS then out.opener=math.floor(opener) end;if sig and sig~="" then out.signature=sig end;return out
end
local function writeColdBootState(counter,opener,signature)
 local c=mod and mod.cache;if not(c and type(c.write)=="function") then return false end
 local body=("v1|%d|%d|%s\n"):format(math.max(0,math.floor(tonumber(counter) or 0)),math.max(0,math.floor(tonumber(opener) or 0)),tostring(signature or ""))
 local ok,w=pcall(function() return c:write(BOOT_STATE_FILE,body) end);return ok and w~=false and w~=nil
end

local function trackFamily(t) return Director and Director.family and Director.family(t) or tostring(t and t.style or "custom"):lower() end
local function trackEnergy(t) return Director and Director.energy and Director.energy(t) or 3 end
local KEY_PC={C=0,["C#"]=1,DB=1,D=2,["D#"]=3,EB=3,E=4,F=5,["F#"]=6,GB=6,G=7,["G#"]=8,AB=8,A=9,["A#"]=10,BB=10,B=11}
local function trackKey(t)
 if type(t)~="table" then return nil,nil,0 end
 local pc=tonumber(t.keyPc);local mode=tostring(t.keyMode or""):lower();local confidence=tonumber(t.keyConfidence)or 0
 if pc and pc>=0 and pc<12 then return math.floor(pc+.5)%12,(mode=="minor")and"minor"or"major",confidence end
 local raw=tostring(t.musicalKey or t.key or""):upper():gsub("%s+","")
 if raw=="" then return nil,nil,0 end
 local minor=raw:find("MINOR",1,true)or raw:sub(-1)=="M" and not raw:find("MAJOR",1,true)
 raw=raw:gsub("MINOR",""):gsub("MAJOR",""):gsub("M$","")
 pc=KEY_PC[raw]
 if pc==nil then return nil,nil,0 end
 return pc,minor and"minor"or"major",math.max(confidence,.85)
end
local function harmonicPenalty(a,b)
 local ap,am,ac=trackKey(a);local bp,bm,bc=trackKey(b)
 if ap==nil or bp==nil then return 0,"unknown" end
 local d=(bp-ap)%12;local md=math.min(d,12-d)
 local penalty,label
 if ap==bp and am==bm then penalty,label=0,"same_key"
 elseif am~=bm and ((am=="major" and bp==(ap+9)%12) or (am=="minor" and bp==(ap+3)%12)) then penalty,label=.08,"relative"
 elseif am==bm and (d==5 or d==7) then penalty,label=.16,"fifth"
 elseif ap==bp then penalty,label=.24,"parallel"
 elseif md<=2 then penalty,label=.34,"near"
 elseif d==5 or d==7 then penalty,label=.38,"fifth_mode"
 else penalty,label=.78,"clash" end
 local conf=math.max(.35,math.min(1,(ac+bc)*.5))
 return penalty*conf,label
end
local PARTY_ARC={
 {chapter="arrival",target=2.0},{chapter="arrival",target=2.2},
 {chapter="warmup",target=2.5},{chapter="warmup",target=2.8},
 {chapter="lift",target=3.2},{chapter="lift",target=3.5},
 {chapter="build",target=3.8},{chapter="build",target=4.1},
 {chapter="pressure",target=4.4},{chapter="pressure",target=4.7},
 {chapter="peak",target=5.0},{chapter="sustained_peak",target=4.8},
 {chapter="release",target=4.1},{chapter="release",target=3.7},
 {chapter="cooldown",target=3.3},{chapter="reentry",target=3.8},
 {chapter="build",target=4.2},{chapter="pressure",target=4.6},
 {chapter="peak",target=5.0},{chapter="sustained_peak",target=4.7},
 {chapter="release",target=4.4},{chapter="release",target=4.0},
 {chapter="cooldown",target=3.6},{chapter="reentry",target=4.1},
 {chapter="build",target=4.5},{chapter="pressure",target=4.9},
 {chapter="peak",target=5.0},{chapter="sustained_peak",target=4.6},
 {chapter="release",target=4.0},{chapter="cooldown",target=3.2},
}
local CHAPTER_LABEL={arrival="ARRIVAL",warmup="WARM-UP",lift="LIFT",build="BUILD",pressure="PRESSURE",peak="PEAK",sustained_peak="FULL SEND",release="RELEASE",cooldown="COOLDOWN",reentry="RE-ENTRY",manual="MANUAL",random="RANDOM"}
local function balancedStep(pos)
 pos=math.max(1,math.floor(tonumber(pos) or 1));return PARTY_ARC[((pos-1)%#PARTY_ARC)+1]
end
local function journeyChapter(pos,total)
 local mode=tostring(R._journey or "balanced"):lower();pos=math.max(1,tonumber(pos) or 1);total=math.max(2,tonumber(total) or 2)
 local x=math.max(0,math.min(1,(pos-1)/(total-1)))
 if mode=="build" then
  if x<.14 then return "arrival",2.0+2.0*x elseif x<.36 then return "warmup",2.25+2.5*(x-.14) elseif x<.60 then return "lift",2.8+3.3*(x-.36) elseif x<.82 then return "build",3.6+4.0*(x-.60) elseif x<.94 then return "pressure",4.5+2.5*(x-.82) end
  return "peak",5.0
 end
 if mode=="peak" then local q=4.45+.50*math.sin((x*3.0+.15)*math.pi)^2;return (q>4.78 and "peak" or "pressure"),q end
 if mode=="late" then local q=3.35+.80*math.sin((x*2.2+.20)*math.pi)^2;return (q>3.9 and "pressure" or "release"),q end
 local step=balancedStep(pos);return step.chapter,step.target
end
local function journeyTarget(pos,total) local _,v=journeyChapter(pos,total);return v end
local function stampSetTrack(track,pos,total)
 if type(track)~="table" then return end
 local chapter,target=journeyChapter(pos,total)
 track.setPosition=pos;track.setTotal=total;track.setChapter=chapter;track.setChapterLabel=CHAPTER_LABEL[chapter] or tostring(chapter):upper();track.setIntensity=math.max(.35,math.min(1,tonumber(target)/5))
 R._setPosition,R._setTotal,R._setChapter,R._setIntensity=pos,total,chapter,track.setIntensity
end
local function trackIdentity(t)
 if type(t)~="table"then return tostring(t)end
 return tostring(t.id or t.projectId or t.externalPath or t.relativePath or t.cacheKey or t.file or t.title or"")
end
local function recentHistoryPenalty(t)
 if not(t and t.custom)then return 0 end
 local id=trackIdentity(t);if id==""then return 0 end
 local h=R._history or{};local pen=0;local depth=math.min(16,#h)
 for age=0,depth-1 do local prev=h[#h-age];if prev and trackIdentity(prev)==id then pen=math.max(pen,9.0-age*.55) end end
 return math.max(0,pen)
end
local function smartOrder(catalog,initialPrev,excludeIndex)
 -- A direct-song jump or collection change can leave the previous numeric index
 -- pointing at a different catalog. Treat that stale index as context-free instead
 -- of indexing a missing track while rebuilding the DJ deck.
 if initialPrev and not catalog[initialPrev] then initialPrev=nil end
 -- Built-in / small catalogs get a strict musical-path builder. It preserves
 -- Smart DJ variety and the energy arc while refusing avoidable same-family
 -- adjacency and >=50 BPM cliffs. A bounded backtracking budget prevents a
 -- greedy late-deck choice from stranding one of the 174-176 BPM DnB tracks
 -- against a 124-126 BPM house/melodic track.
 if #catalog<=64 then
  local pool={};for i=1,#catalog do if i~=excludeIndex then pool[#pool+1]=i end end
  for i=#pool,2,-1 do local j=rnd(i);pool[i],pool[j]=pool[j],pool[i] end
  local total=#pool
  -- Build several bounded complete-path attempts before recursive search.  The
  -- Festival 50 can contain clusters such as six 172-BPM DnB records, three
  -- electro-swing records and several low-BPM release tracks.  A single greedy
  -- pass can strand one cluster at the end even though a clean path exists.
  local function familyFeasible(candidatePi)
   local chosen=pool[candidatePi];local chosenFamily=trackFamily(catalog[chosen]);local counts={};local remain=#pool-1
   for pi=1,#pool do if pi~=candidatePi then local f=trackFamily(catalog[pool[pi]]);counts[f]=(counts[f] or 0)+1 end end
   for f,n in pairs(counts) do local others=remain-n;local limit=others+((f==chosenFamily) and 0 or 1);if n>limit then return false end end
   return true
  end
  local function strictGreedy()
   local original={};for i=1,#pool do original[i]=pool[i] end
   for attempt=1,128 do
    for i=1,#original do pool[i]=original[i] end
    for i=#pool,2,-1 do local j=rnd(i);pool[i],pool[j]=pool[j],pool[i] end
    local out={};local prev=initialPrev;local ok=true
    while #pool>0 do
     local pos=#out+1;local target=journeyTarget(pos,total);local scored={}
     for pi=1,#pool do
      local idx=pool[pi];local t=catalog[idx];local valid=true;local db=0
      if prev then local q=catalog[prev];db=math.abs((tonumber(q.bpm) or 128)-(tonumber(t.bpm) or 128));if trackFamily(q)==trackFamily(t) or db>=50 then valid=false end end
      if valid and not familyFeasible(pi) then valid=false end
      local exits=0
      if valid and #pool>1 then for pj=1,#pool do if pj~=pi then local u=catalog[pool[pj]];if trackFamily(t)~=trackFamily(u) and math.abs((tonumber(t.bpm) or 128)-(tonumber(u.bpm) or 128))<50 then exits=exits+1 end end end;if exits==0 then valid=false end end
      if valid then
       local continuous=R._setMode=="continuous"
       local score=math.abs(trackEnergy(t)-target)*1.35+jitter()*.42+math.max(0,db-(continuous and 5 or 8))*(continuous and .13 or .075)+recentHistoryPenalty(t)
       if db>(continuous and 20 or 28) then score=score+(continuous and 4.2 or 2.4) end
       if prev then local hp=harmonicPenalty(catalog[prev],t);score=score+hp*(continuous and 2.35 or 1.35) end
       -- Pull scarce bridge/end-point records forward before their compatible
       -- neighbours disappear, without flattening the requested energy arc.
       if #pool>1 then score=score+exits*.035 end
       scored[#scored+1]={pi=pi,idx=idx,score=score}
      end
     end
     if #scored==0 then ok=false;break end
     table.sort(scored,function(a,b)return a.score<b.score end)
     local pick=scored[rnd(math.min(3,#scored))];out[#out+1]=pick.idx;prev=pick.idx;pool[pick.pi]=pool[#pool];pool[#pool]=nil
    end
    if ok and #out==total then return out end
   end
   for i=1,#original do pool[i]=original[i] end
   return nil
  end
  local greedy=strictGreedy();if greedy then return greedy end
  local out={};local nodes=0;local NODE_BUDGET=1000000
  local function build(pos,prev)
   nodes=nodes+1;if nodes>NODE_BUDGET then return false end
   if #pool==0 then return true end
   local target=journeyTarget(pos,total);local scored={}
   for pi=1,#pool do
    local idx=pool[pi];local t=catalog[idx];local valid=true;local db=0
    if prev then
     local q=catalog[prev]
     db=math.abs((tonumber(q.bpm) or 128)-(tonumber(t.bpm) or 128))
     if trackFamily(q)==trackFamily(t) or db>=50 then valid=false end
    end
    if valid then
     local continuous=R._setMode=="continuous"
     local score=math.abs(trackEnergy(t)-target)*1.35+jitter()*.70+recentHistoryPenalty(t)
     if prev then score=score+math.max(0,db-(continuous and 5 or 8))*(continuous and .14 or .08);if db>(continuous and 20 or 28) then score=score+(continuous and 5.0 or 3.0) end;local hp=harmonicPenalty(catalog[prev],t);score=score+hp*(continuous and 2.45 or 1.45) end
     -- Prefer nodes with fewer compatible exits slightly earlier. This small
     -- look-ahead protects the end of the deck without flattening the arc.
     if #pool>1 then
      local exits=0
      for pj=1,#pool do if pj~=pi then
       local u=catalog[pool[pj]]
       if trackFamily(t)~=trackFamily(u) and math.abs((tonumber(t.bpm) or 128)-(tonumber(u.bpm) or 128))<50 then exits=exits+1 end
      end end
      score=score+exits*.05
     end
     scored[#scored+1]={pi=pi,idx=idx,score=score}
    end
   end
   table.sort(scored,function(a,b)return a.score<b.score end)
   for si=1,#scored do
    local pick=scored[si];local n=#pool;local chosen=pool[pick.pi];local last=pool[n]
    pool[pick.pi]=last;pool[n]=nil;out[pos]=chosen
    if build(pos+1,chosen) then return true end
    out[pos]=nil;pool[n]=last;pool[pick.pi]=chosen
   end
   return false
  end
  if build(1,initialPrev) then return out end
  -- If unusual custom metadata makes the strict path impossible, fall through
  -- to the scalable soft scorer rather than dropping or duplicating tracks.
 end
 -- Linked libraries can contain thousands of songs. Start with one unbiased
 -- Fisher-Yates pool, then score only a bounded candidate window at each slot.
 -- This stays O(N*32) and keeps the large-library path responsive.
 local pool={};for i=1,#catalog do if i~=excludeIndex then pool[#pool+1]=i end end
 for i=#pool,2,-1 do local j=rnd(i);pool[i],pool[j]=pool[j],pool[i] end
 local out={};local prev=initialPrev;local total=#pool
 while #pool>0 do
  local pos=#out+1;local target=journeyTarget(pos,total)
  local window=math.min(#pool,32);local first=#pool-window+1;local scored={}
  for pi=first,#pool do
   local idx=pool[pi];local t=catalog[idx];local score=math.abs(trackEnergy(t)-target)*1.35+jitter()*.70+recentHistoryPenalty(t)
   if prev then
    local q=catalog[prev];if trackFamily(q)==trackFamily(t) and #pool>1 then score=score+5.2 end
    local db=math.abs((tonumber(q.bpm) or 128)-(tonumber(t.bpm) or 128));local continuous=R._setMode=="continuous"
    score=score+math.max(0,db-(continuous and 5 or 8))*(continuous and .14 or .08)
    if db>(continuous and 20 or 28) and #pool>2 then score=score+(continuous and 4.8 or 3.0) end
    local hp=harmonicPenalty(q,t);score=score+hp*(continuous and 2.45 or 1.45)
   end
   scored[#scored+1]={pi=pi,idx=idx,score=score}
  end
  table.sort(scored,function(a,b)return a.score<b.score end)
  local pick=scored[rnd(math.min(3,#scored))];out[#out+1]=pick.idx;prev=pick.idx
  pool[pick.pi]=pool[#pool];pool[#pool]=nil
 end
 return out
end
local function randomOrder(catalog,excludeIndex)
 local o={};for i=1,#catalog do if i~=excludeIndex then o[#o+1]=i end end;for i=#o,2,-1 do local j=rnd(i);o[i],o[j]=o[j],o[i] end
 -- 2.0.42 Player Music shuffle history: recent custom songs are not deleted
 -- from the deck; they are simply deferred behind fresh choices when possible.
 if #o>2 then table.sort(o,function(a,b)local pa,pb=recentHistoryPenalty(catalog[a]),recentHistoryPenalty(catalog[b]);if pa==pb then return false end;return pa<pb end)end
 return o
end
local function sequentialOrder(catalog,previous,excludeIndex)
 local o={};local n=#catalog;if n<=0 then return o end
 local start=(tonumber(previous) or 0)+1;if start<1 or start>n then start=1 end
 for step=0,n-1 do local idx=((start-1+step)%n)+1;if idx~=excludeIndex then o[#o+1]=idx end end
 return o
end
local function bagSignature(order,catalog)
 if catalog==R.TRACKS then local s={};for i=1,#order do s[i]=tostring(order[i]) end;return table.concat(s,",") end
 -- Do not build a megabyte-scale filename string for an unlimited linked library.
 local h=1;for i=1,#order do local t=catalog[order[i]];h=hashInto(h,(t and (t.folderToken or t.externalPath or t.file)) or order[i]);h=hashInto(h,t and (t.relativePath or t.showSeed) or i) end
 return ("h%d:%d"):format(h,#order)
end
local function genreMatch(t,focus)
 focus=tostring(focus or "all"):lower();if focus=="all" then return true end
 if t and (t.custom or t.myBeat) then return true end
 local s=tostring(t and t.style or ""):upper()
 if focus=="house" then return s=="HOUSE" or s=="PROGRESSIVE HOUSE" or s=="FESTIVAL HOUSE" or s=="FUTURE HOUSE" or s=="BASS HOUSE" or s=="ELECTRO HOUSE" or s=="TECH HOUSE" or s=="BIG ROOM" end
 if focus=="techno" then return s:find("TECHNO",1,true)~=nil or s=="TECH HOUSE" end
 if focus=="trance" then return s:find("TRANCE",1,true)~=nil end
 if focus=="bass" then return s:find("DUBSTEP",1,true)~=nil or s=="BASS HOUSE" or s=="BASS MUSIC" or s=="ELECTRO HOUSE" end
 if focus=="hard" then return s=="HARD DANCE" or s=="RAVE" or s=="FUTURE RAVE" or s=="BIG ROOM" or s=="FESTIVAL HOUSE" end
 if focus=="dnb" then return s=="DRUM & BASS" end
 if focus=="melodic" then return s:find("MELODIC",1,true)~=nil or s=="PROGRESSIVE HOUSE" or s=="FUTURE HOUSE" or s=="TRANCE" end
 return true
end
local function baseBuiltins()
 local set=tostring(R._catalogSet or "current"):lower()
 -- 1.1.37 exposes exactly two built-in collections: Festival 50 and Original 30.
 -- Old saves that stored the former classic collection remain accepted, but now
 -- resolve only to the exact Original 30. Retired ALL values migrate to Festival 50.
 if set=="classic" or set=="original" then return R.ORIGINAL30 end
 if set=="player" then return (Custom and Custom.tracks and Custom.tracks()) or {} end
 if set=="mybeats" then return (MyBeats and MyBeats.tracks and MyBeats.tracks()) or {} end
 return R.TRACKS
end
local function filteredBuiltins()
 local base=baseBuiltins()
 if tostring(R._genreFocus or "all"):lower()=="all" then return base end
 local c={};for _,t in ipairs(base) do if genreMatch(t,R._genreFocus) then c[#c+1]=t end end
 return (#c>0) and c or base
end
local function activeCatalog(choice)
 choice=tostring(choice or "shuffle"):lower();local custom=(Custom and Custom.tracks) and Custom.tracks() or {};local builtin=filteredBuiltins()
 if choice=="custom_shuffle" then if #custom>0 then return custom end;return builtin end
 -- PLAYER MUSIC already supplies the entire personal deck.
 if choice=="mixed_shuffle" and R._catalogSet=="player" then return custom end
 if choice=="mixed_shuffle" then local c={};for _,t in ipairs(builtin) do c[#c+1]=t end;for _,t in ipairs(custom) do c[#c+1]=t end;return c end
 return builtin
end
local function trackIdentity(t)
 if type(t)~="table" then return nil end
 if t.custom then
  return table.concat({"custom",tostring(t.folderToken or t.externalPath or t.cacheKey or ""),tostring(t.relativePath or t.file or ""),tostring(t.showSeed or "")},"|")
 end
 if t.myBeat then return "mybeat:"..tostring(t.id or t.projectId or t.file or "") end
 return "built:"..tostring(t.file or t.show or t.title or "")
end
local function findTrackIndex(catalog,track)
 local want=trackIdentity(track);if not want then return nil end
 for i,t in ipairs(catalog or {}) do if trackIdentity(t)==want then return i end end
 return nil
end
local function removeBagIndex(idx)
 if not idx then return false end
 for i=#R._bag,1,-1 do if R._bag[i]==idx then table.remove(R._bag,i);return true end end
 return false
end
-- A linked relative path, source token and imported cache entry can share
-- a display name. Rehearsal uses the same identity as the playback deck.
function R.concertIndex1176(catalog,track)
 return findTrackIndex(catalog,track)
end
local function rebuildBag(opts)
 opts=opts or {}
 local catalog=R._catalog or R.TRACKS
 -- Feed the current/previous song into the smart scorer so a new deck begins
 -- like a DJ continuation instead of treating its first track as context-free.
 -- preserveCurrent can also exclude the opener entirely because it has already
 -- been consumed by this set.
 local previous=opts.noPrior and nil or (opts.previous or R._lastIndex)
 local order
 if R._shuffleEnabled==false then order=sequentialOrder(catalog,previous,opts.exclude)
 else order=(R._setMode=="random") and randomOrder(catalog,opts.exclude) or smartOrder(catalog,previous,opts.exclude) end
 -- playback is popped from the end, so reverse authored order into the bag.
 local b=R._bag;for i=#b,1,-1 do b[i]=nil end;for i=#order,1,-1 do b[#b+1]=order[i] end
 R._setPosition=opts.exclude and 1 or 0;R._setTotal=#order+R._setPosition
 if #b>1 and R._lastIndex and not opts.exclude and R._catalog==catalog and b[#b]==R._lastIndex then b[#b],b[#b-1]=b[#b-1],b[#b] end
 local sig=bagSignature(order,catalog);if R._lastBagSignature and sig==R._lastBagSignature and #b>3 then b[1],b[2]=b[2],b[1];sig=bagSignature((function() local x={};for i=#b,1,-1 do x[#x+1]=b[i] end;return x end)(),catalog) end
 R._lastBagSignature=sig
end
local function prepareColdBootShuffle()
 if R._coldBootPrepared then return false end;R._coldBootPrepared=true
 local prior=readColdBootState();local counter=((tonumber(prior.counter) or 0)%(RNG_MOD-2))+1;R._bootCounter=counter;if prior.signature then R._lastBagSignature=prior.signature end
 reseedPrivate("cold_boot:"..counter);R._rngState=hashInto(R._rngState,counter*104729);local catalog=activeCatalog("shuffle");R._catalog=catalog
 local priorTrack=prior.opener and R.ALL_TRACKS[prior.opener] or nil;local priorIndex=findTrackIndex(catalog,priorTrack);R._lastIndex=priorIndex

 -- 1.1.16 keeps the uniform randomized opener but applies GENRE FOCUS before
 -- selecting it.  The durable cache stores the original built-in identity so
 -- changing filters cannot turn an old catalog index into the wrong song.
 local count=#catalog
 local opener=nil
 if count>0 then
  if priorIndex and count>1 then
   local pick=rnd(count-1);if pick>=priorIndex then pick=pick+1 end;opener=pick
  else opener=rnd(count) end
 end
 local order={}
 if opener then
  order=(R._setMode=="random") and randomOrder(catalog,opener) or smartOrder(catalog,opener,opener)
 end
 local b=R._bag;for i=#b,1,-1 do b[i]=nil end
 for i=#order,1,-1 do b[#b+1]=order[i] end
 if opener then b[#b+1]=opener end
 R._setPosition=0;R._setTotal=#order+(opener and 1 or 0)
 local full={};if opener then full[1]=opener end;for i=1,#order do full[#full+1]=order[i] end
 local sig=bagSignature(full,catalog)
 -- Counter/entropy should already produce a fresh deck, but keep the old
 -- anti-repeat deck safeguard as a deterministic last line of defence.
 if prior.signature and sig==prior.signature and #order>2 then
  b[1],b[2]=b[2],b[1]
  full={};for i=#b,1,-1 do full[#full+1]=b[i] end;sig=bagSignature(full,catalog)
 end
 R._lastBagSignature=sig
 local openerBuiltin=opener and findTrackIndex(R.ALL_TRACKS,catalog[opener]) or 0
 R._bootStateNeedsOpener=true;writeColdBootState(counter,openerBuiltin or 0,R._lastBagSignature);return true
end
local function nextIndex()
 if R._forcedIndex then local t=(R._catalog or R.TRACKS)[R._forcedIndex];if t then t.setChapter="manual";t.setChapterLabel=CHAPTER_LABEL.manual;t.setIntensity=.78 end;return R._forcedIndex end
 if #R._bag==0 then rebuildBag() end
 local idx=table.remove(R._bag);R._setPosition=math.min(math.max(1,R._setTotal),R._setPosition+1)
 local t=(R._catalog or R.TRACKS)[idx];if R._setMode=="random" then t.setChapter="random";t.setChapterLabel=CHAPTER_LABEL.random;t.setIntensity=.78 else stampSetTrack(t,R._setPosition,R._setTotal) end
 return idx
end
local function assetPath(rel)
 if mod.assets and type(mod.assets.path)=="function" then local ok,p=pcall(function() return mod.assets:path(rel) end);if ok and type(p)=="string" and p~="" then return p end end
 if type(mod.path)=="string" and mod.path~="" then return mod.path.."/"..rel end;return rel
end
R._sourceLeases=setmetatable({}, {__mode="k"})
-- World decks and silent DJ lookahead still belong to the transport while
-- the editor is open. A host that returns an existing handle cannot lend it
-- to an independent audition or replace its lease.
local retired1179=setmetatable({},{__mode='k'})
local function available1179(src)
 return src and src~=R._src and src~=R._nextSrc and src~=R._preparedSource and not retired1179[src]
end
local function rememberDuration(track,src)
 if not(track and (track.custom or track.myBeat) and src and type(src.getDuration)=="function") then return end
 local ok,v=pcall(function() return src:getDuration("seconds") end)
 v=ok and tonumber(v) or nil
 if v and v==v and v>0 then track.duration=v end
end
local function newSource(track,streamOnly)
 if not(love and love.audio and love.audio.newSource) then return nil end
 if track and track.myBeat then
  if MyBeats and MyBeats.newSource then local ok,src=pcall(MyBeats.newSource,track,"stream");if ok and available1179(src) then rememberDuration(track,src);return src end end
  return nil
 end
 if track and track.custom then
  if Custom and Custom.newSource then
   local ok,src,lease=pcall(Custom.newSource,track,"stream")
   if ok and available1179(src) then if lease then R._sourceLeases[src]=lease end;rememberDuration(track,src);if Custom.ensureAnalysis then pcall(Custom.ensureAnalysis,track) end;return src end
  end
  -- A personal file is never a bundled asset. If its linked/imported source
  -- cannot be opened, remain silent and let PLAYER MUSIC ownership suppress
  -- native BGM rather than falling through to assets/sounds/rave/<filename>.
  return nil
 end
 local input=assetPath(R.DIR..tostring(track.file))
 local ok,src=pcall(love.audio.newSource,input,"stream");if ok and src then return available1179(src) and src or nil end
 if streamOnly then return nil end
 ok,src=pcall(love.audio.newSource,input,"static");if ok and available1179(src) then return src end;return nil
end
local function stopSource(src)
 if not src or retired1179[src] then return end
 if src.setVolume then pcall(src.setVolume,src,0) end
 if src.setLooping then pcall(src.setLooping,src,false) end
 if src.stop then pcall(src.stop,src) end
 -- Close native streams before removing a transient backing file. GC only
 -- sees the small Lua wrapper, even for a large resident decoder.
 if src.release then
  retired1179[src]=true
  pcall(src.release,src)
 end
 if R._visualNextSource==src then R._visualNextSource,R._visualReservedSerial=nil,nil end
 local lease=R._sourceLeases[src];R._sourceLeases[src]=nil;if lease and Custom and Custom.releaseLease then pcall(Custom.releaseLease,lease) end
end
-- One leased audition stream. Reuse the personal-file path and its
-- decoder cleanup without modifying the paused world source or queue.
-- A successful linked open retires previous analysis and media leases in
-- CustomMusic. Only do that on a private descriptor, never the paused deck.
local concertFields1176={'file','title','bpm','style','show','custom','sourceKind',
 'cacheKey','externalPath','folderToken','relativePath','showSeed','signatureName',
 'family','energy','size'}
function R.prepareConcert1176(track)
 if not R._beatMakerOpen or not track or not track.custom or track.myBeat then return end
 local tr={}
 for _,k in ipairs(concertFields1176)do tr[k]=track[k] end
 local src=newSource(tr,true)
 if src and src~=R._src and src~=R._nextSrc and Custom.measured612(tr) then return src,tr end
 R.closeConcert1175(src)
end
function R.openConcert1175(track,t,volume,prepared)
 -- Personal recordings must have been verified against the actual open
 -- stream. Never silently replace its source after compiling the score.
 if not R._beatMakerOpen or not track or (track.custom and not prepared) then
  R.closeConcert1175(prepared);return nil
 end
 local src=prepared or newSource(track,true)
 if not available1179(src) then return nil end
 local ok,playing=pcall(function()
  src:setLooping(false)
  src:setVolume(math.min(.58,math.max(0,tonumber(volume) or .82)*.7)*R.playbackGainForTest(track))
  src:seek(t,'seconds')
  return src:play()
 end)
 if ok and playing~=false then return src end
 R.closeConcert1175(src)
end
function R.closeConcert1175(src)
 if not available1179(src) then return end
 stopSource(src)
end
-- PASS201: bounded DJ lookahead. Hold at most ONE silent, unplayed built-in
-- streaming Source, with no world-map, render-thread, or gameplay ownership.
-- The shuffled bag remains authoritative: anticipation NEVER calls nextIndex().
R._preparedSource=nil;R._preparedTrack=nil;R._preparedIndex=nil;R._preparedCatalog=nil
R._prepareFailedSerial=nil
R._prepareStats={made=0,used=0,evicted=0,failed=0}
local function releasePrepared(keep1177)
 if Custom and Custom.cancelNext1177 and not keep1177 then Custom.cancelNext1177() end
 if R._preparedSource then
  stopSource(R._preparedSource)
  R._prepareStats.evicted=R._prepareStats.evicted+1
 end
 R._preparedSource,R._preparedTrack,R._preparedIndex,R._preparedCatalog=nil,nil,nil,nil
end
local function prepareFollowingSource(duration,tstart)
 if R._nextSrc or R._forcedIndex or R._repeatEnabled or R._paused or R.presentationHeld529() or not R._src then return end
 if not duration or not tstart or duration<=0 then return end
 -- 20 seconds before the real transition; avoid work during the outgoing drop.
 -- No whole-track decoding, no static caching and no additional audio playback.
 if R._syncTime < math.max(0,tstart-20) or R._syncTime >= tstart then return end
 local bag=R._bag;local catalog=R._catalog or R.TRACKS
 local idx=bag[#bag];local track=idx and catalog[idx] or nil
 if not track or track.custom or track.myBeat then return end
 if R._preparedSource and R._preparedTrack==track and R._preparedIndex==idx and R._preparedCatalog==catalog then return end
 if R._preparedSource then releasePrepared() end
 if R._prepareFailedSerial==R._serial then return end
 local src=newSource(track)
 if not src then R._prepareFailedSerial=R._serial;R._prepareStats.failed=R._prepareStats.failed+1;return end
 R._preparedSource,R._preparedTrack,R._preparedIndex,R._preparedCatalog=src,track,idx,catalog
 R._prepareStats.made=R._prepareStats.made+1
end
function R.preparationStats()
 local s=R._prepareStats
 return {made=s.made,used=s.used,evicted=s.evicted,failed=s.failed,ready=R._preparedSource~=nil}
end
-- Pass829: a constructed Source is not necessarily a PLAYING Source.
-- Verify start before retiring an audible outgoing track; return false for
-- exceptions and an explicit Source:play()==false. nil means success on the
-- older LÖVE builds whose play() method returns no status.
local function startSource(src)
 if not src or type(src.play)~='function' then return false end
 local ok,played=pcall(function()
  if src.setLooping then src:setLooping(R._repeatEnabled==true) end
  if src.setVolume then src:setVolume(0) end
  return src:play()
 end)
 return ok and played~=false
end
-- Pass412: music-visible cues must follow the audio decoder's actual playback
-- cursor, never the frame-dt estimate while Source:tell is temporarily invalid.
-- Predictive fixture preparation may use lookahead; this clock cannot.
local function sourceTime(src,previous,estimated)
 if src and type(src.tell)=="function" then
  local ok,v=pcall(function() return src:tell("seconds") end)
  v=ok and tonumber(v) or nil
  if v and v==v and v>=0 and v<math.huge then return v,"source" end
  -- A callback error/NaN is NOT permission to advance into the next drop.
  return math.max(0,tonumber(previous) or 0),"held_invalid_tell"
 end
 -- Legacy/mocked sources without an audio clock cannot certify synchrony.
 return math.max(0,tonumber(estimated) or tonumber(previous) or 0),"no_source_clock"
end
local function trackDuration(track,src)
 if track and track.myBeat and tonumber(track.duration) then return tonumber(track.duration) end
 if track and not track.custom and not track.myBeat and Bass and Bass.tracks and Bass.tracks[track.file] then return tonumber(Bass.tracks[track.file].duration) end
 if src and type(src.getDuration)=="function" then local ok,v=pcall(function() return src:getDuration("seconds") end);if ok and tonumber(v) and tonumber(v)>0 then return tonumber(v) end end
 return nil
end
-- Track the last directly observed playing cursor on the outgoing decoder.
-- A stopped stream commonly reports zero at both natural EOF and interruption.
local playingCursors=setmetatable({},{__mode='k'})
local function wallTime()
 return love and love.timer and love.timer.getTime and love.timer.getTime() or nil
end
local function outgoingClock(src,previous,estimated)
 local seconds,authority=sourceTime(src,previous,estimated)
 if type(src.isPlaying)~='function' then return seconds,authority end
 local ok,playing=pcall(src.isPlaying,src)
 if not ok then return seconds,authority end
 local cursor=playingCursors[src]
 local now=wallTime()
 if playing==true then
  if authority~='source' then return seconds,authority,playing end
  -- Either a renderer poll or the transport update can observe the native
  -- hardware loop first. Consume it with the first shared outgoing sample.
  -- An explicit seek replaces the published position and cannot reuse the
  -- former end observation. A stopped source follows the distinct EOF path.
  if cursor and R._repeatEnabled and seconds<2 and cursor.seconds-seconds>1 then
   local duration=trackDuration(R._track,src)
   if duration and duration>2 and cursor.seconds>=duration-1.25
      and (tonumber(previous) or 0)>=duration-1.25 then
    R._playAge=seconds
    R._serial=math.max(tonumber(R._serial) or 0,tonumber(R._visualHighestSerial) or 0)+1
    R._repeatCycles=(R._repeatCycles or 0)+1
    R._lastTransportAction='repeat_restart';R._lastTransportActionSerial=R._serial
   end
  end
  if not cursor then cursor={};playingCursors[src]=cursor end
  cursor.seconds,cursor.wall=seconds,now
  if cursor.recoveredAt and seconds>=cursor.recoveredAt+1 then cursor.recoveredAt=nil end
 elseif playing==false and cursor and not R._nextSrc and type(src.seek)=='function' then
  local duration=trackDuration(R._track,src)
  local elapsed=(now and cursor.wall) and math.max(0,now-cursor.wall) or 0
  -- Allow ordinary EOF through when the last audible sample or a long frame
  -- could have reached it. An explicit seek also supersedes the old cursor.
  if duration and duration>2 and seconds<duration-1.25 and cursor.seconds>.30
     and cursor.seconds+elapsed<duration-1.25
     and math.abs((tonumber(previous) or cursor.seconds)-cursor.seconds)<.50 then
   return cursor.seconds,'held_source_interruption',playing
  end
 end
 return seconds,authority,playing
end
local function resumeInterruptedSource(src,cursor,manual)
 if R.resetContinuity550 then R.resetContinuity550() end
 local target=cursor.seconds
 local recovered=false
 if manual or not cursor.recoveredAt then
  recovered=pcall(function()
   -- Native streamed sources may apply a pre-play seek twice. Start first,
   -- then seek once and verify the actual playing decoder before publishing.
   assert(src:play()~=false)
   src:seek(target,'seconds')
   local actual,authority=sourceTime(src,target,target)
   assert(src:isPlaying()==true and authority=='source' and math.abs(actual-target)<.25)
   R._syncTime,R._clockAuthority=actual,authority
   cursor.seconds,cursor.wall,cursor.recoveredAt=actual,wallTime(),actual
  end)
 end
 if recovered then
  cursor.resumePending=nil;R._lastSourceInterruption='resumed'
 else
  -- A failed recovery stays paused on the certified cursor. One explicit
  -- Play request can retry; successive ticks cannot rotate or restart decks.
  pcall(src.stop,src)
  cursor.resumePending=true;R._paused=true
  R._syncTime,R._clockAuthority=target,'held_source_interruption'
  R._lastSourceInterruption='paused_after_failed_resume'
 end
 return recovered
end
local TRANSITION={off=0,short=3.0,club=7.0,extended=12.0,dj_auto=-1}
local function bpmOf(track)return math.max(40,math.min(260,tonumber(track and track.bpm)or 128))end
local function energyOf(track)
 if Director and type(Director.energy)=="function"then local ok,v=pcall(Director.energy,track);if ok and tonumber(v)then return tonumber(v)end end
 return tonumber(track and track.energy)or 3
end
local function transitionStyle(outgoing,incoming)
 local db=math.abs(bpmOf(outgoing)-bpmOf(incoming));local de=math.abs(energyOf(outgoing)-energyOf(incoming));local hp,harmonic=harmonicPenalty(outgoing,incoming)
 if db>28 or de>2.15 or hp>.64 then return"slam",db,de,harmonic,hp end
 if db>14 or de>1.35 or hp>.30 then return"handoff",db,de,harmonic,hp end
 if db<=6 and de<=.85 and hp<=.16 then return"long_blend",db,de,harmonic,hp end
 return"blend",db,de,harmonic,hp
end
local function autoTransitionSeconds(outgoing,incoming)
 local style=transitionStyle(outgoing,incoming);local bar=4*60/bpmOf(outgoing);local bars=(style=="long_blend"and 8)or(style=="blend"and 4)or(style=="handoff"and 2)or 1
 return math.max(3.0,math.min(16.0,bar*bars))
end
local function transitionSeconds(outgoing,incoming)
 local configured=TRANSITION[R._transitionMode]
 if configured==0 then return 0 end
 if configured==-1 then return autoTransitionSeconds(outgoing,incoming)end
 return configured or 7
end
local function transitionStart(track,duration,requested)
 duration=tonumber(duration)or 0;requested=math.max(0,tonumber(requested)or 0);if duration<=0 or requested<=0 then return duration end
 local base=math.max(0,duration-requested)
 if Director and type(Director.transitionStart)=="function" then
  local ok,v=pcall(Director.transitionStart,track,duration,requested)
  if ok and tonumber(v) then base=math.max(base,math.max(0,math.min(duration,tonumber(v)))) end
 end
 -- World Tour DJ transitions begin on a musical phrase boundary whenever the
 -- outgoing master leaves enough room. This never lengthens the requested
 -- transition and therefore cannot unexpectedly cut into an authored section.
 if R._transitionMode=="dj_auto" then
  local bar=4*60/bpmOf(track);local phrase=bar*4;local aligned=math.ceil((base-.0001)/phrase)*phrase
  local minTail=math.min(requested,math.max(1.5,bar*.75))
  if aligned<duration and duration-aligned>=minTail then base=aligned end
 end
 return math.max(0,math.min(duration,base))
end
local function buildTransitionPlan(outgoing,incoming,duration,requested,startAt)
 local style,db,de,harmonic,harmonicPenaltyValue=transitionStyle(outgoing,incoming);local adaptive=(R._transitionMode=="dj_auto")
 if not adaptive then style="blend" end
 local span=math.max(.001,(tonumber(duration)or 0)-(tonumber(startAt)or 0))
 return{style=style,bpmDelta=db,energyDelta=de,harmonicCompatibility=harmonic,harmonicPenalty=harmonicPenaltyValue or 0,phraseAligned=adaptive,span=span,requested=tonumber(requested)or span,outgoingStart=tonumber(startAt)or 0,incomingStart=0,setMode=R._setMode,transitionMode=R._transitionMode}
end
local function transitionCurves(mix,style)
 mix=math.max(0,math.min(1,tonumber(mix)or 0));style=tostring(style or"blend")
 if style=="slam"then
  local out=(mix<.62)and 1 or math.max(0,1-(mix-.62)/.38);local inn=(mix<.42)and 0 or math.min(1,(mix-.42)/.40);return out,inn
 elseif style=="handoff"then
  local out=math.cos(math.min(1,mix/.84)*math.pi*.5);local inn=math.sin(math.max(0,(mix-.14)/.86)*math.pi*.5);return out,inn
 end
 return math.cos(mix*math.pi*.5),math.sin(mix*math.pi*.5)
end

local function chooseNextSource()
 -- Pass829: Source construction is a transaction over the unplayed DJ bag.
 -- Exhausting a temporarily unavailable decoder must never consume the
 -- future deck, roll the song-position counter, or silently reshuffle a retry.
 -- The normal path still skips an individually corrupt file when another
 -- source ACTUALLY opens, and does not copy any large-library bag per tick.
 local forced=R._forcedIndex~=nil
 local catalog=R._catalog or R.TRACKS
 if not forced and #R._bag==0 and #catalog>0 then rebuildBag() end
 -- Never cross into a second shuffle cycle during one failed Source open.
 local tries=forced and 1 or math.min(#catalog,#R._bag)
 local initialPosition=R._setPosition
 local exhausted={}
 while tries>0 do
  local idx=nextIndex()
  if not idx then releasePrepared();break end
  if not forced then exhausted[#exhausted+1]=idx end
  local tr=catalog[idx];local src
  if R._preparedSource and R._preparedTrack==tr and R._preparedIndex==idx and R._preparedCatalog==R._catalog then
   src=R._preparedSource;R._preparedSource,R._preparedTrack,R._preparedIndex,R._preparedCatalog=nil,nil,nil,nil
   R._prepareStats.used=R._prepareStats.used+1
  else
   releasePrepared(tr);src=newSource(tr)
  end
  if src then
   -- Starting muted is safe and does not switch world/song ownership. A
   -- failure here is treated exactly like an unavailable decoder; the old
   -- audible Source remains undisturbed, and failed attempts are released.
   if startSource(src) then return src,tr,idx end
   stopSource(src)
  end
  tries=tries-1
 end
 if not forced then
  -- nextIndex() pops from the end. Undo in reverse order to restore the
  -- exact sequence, not merely the same track count. Existing Source and
  -- ownership are untouched; a later user retry sees the same next song.
  for i=#exhausted,1,-1 do R._bag[#R._bag+1]=exhausted[i] end
  R._setPosition=initialPosition
 end
 return nil
end
-- Pass802: a hard deck switch must retire every incoming-song witness,
-- not only its Source. A stale _nextTrack otherwise contaminates the next
-- transition's timing and falsely appears in transport diagnostics. This
-- reset creates no tables and runs only when deck ownership changes.
local function clearIncomingDeck()
 R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil
 R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,nil
 R._nextClockAuthority=nil
 R._visualNextSource,R._visualReservedSerial=nil,nil
end
local function rememberPrevious(track)
 if not track then return end
 local h=R._history;h[#h+1]=track;if #h>64 then table.remove(h,1) end
end
local function clearTransportHistory() R._history={};R._forward={} end
local function promoteNext()
 if not R._nextSrc then return false end
 -- Pass1141: a slow frame can skip the visual crossover entirely. Reuse
 -- the serial only if this exact decoder already owns the visible show.
 local reserved=R._visualNextSource==R._nextSrc and R._visualReservedSerial
 local serial=reserved or math.max(R._serial or 0,R._visualHighestSerial or 0)+1
 rememberPrevious(R._track);stopSource(R._src)
 R._src,R._track,R._index=R._nextSrc,R._nextTrack,R._nextIndex
 R._playAge,R._syncTime,R._clockAuthority=R._nextAge,R._nextSync,R._nextClockAuthority
 R._lastIndex=R._index
 clearIncomingDeck()
 R._serial,R._visualOwner=serial,"outgoing"
 R._lastTransportAction="natural_transition";R._lastTransportActionSerial=serial
 return true
end
local function startNext(immediate)
 local src,tr,idx=chooseNextSource();if not src then return false end
 if immediate~=false then
  rememberPrevious(R._track);R._forward={};stopSource(R._src);stopSource(R._nextSrc);clearIncomingDeck();R._src,R._track,R._index=src,tr,idx;R._lastIndex=idx;R._level=0;R._playAge,R._syncTime=0,0;R._serial=math.max(tonumber(R._serial) or 0,tonumber(R._visualHighestSerial) or 0)+1
  if (tonumber(R._lastTransportActionSerial)or-1)~=R._serial then R._lastTransportAction="automatic_start";R._lastTransportActionSerial=R._serial end
  if R._bootStateNeedsOpener then local builtin=findTrackIndex(R.ALL_TRACKS,tr);if builtin then writeColdBootState(R._bootCounter,builtin,R._lastBagSignature) end;R._bootStateNeedsOpener=false end;return true
 end
 R._nextSrc,R._nextTrack,R._nextIndex=src,tr,idx;R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,nil;return true
end

function R.stop(resetBag)
 if R.resetContinuity550 then R.resetContinuity550() end
 R._pendingMyBeat529=nil;R._beatMakerAudioStates=nil
 if R._reviewAuditionStop then R._reviewAuditionStop() end
 R._sessionId=(R._sessionId or 0)+1 -- explicit concert stop, not natural DJ deck promotion
 releasePrepared();stopSource(R._src);stopSource(R._nextSrc);clearIncomingDeck();R._src,R._track,R._index=nil,nil,nil
 R._level,R._desired,R._lastMaster,R._playAge,R._syncTime=0,false,0,0,0
 R._nativeMusicGuard,R._nativeMusicGuardReason=0,nil;R._sourceRetryCooldown=0;R._paused=false
 clearTransportQueue() -- stop/disabled audio invalidates all pending user skips
 if resetBag then for i=#R._bag,1,-1 do R._bag[i]=nil end;R._lastIndex=nil end
end

local function personalCatalogSelected()
 local set=tostring(R._catalogSet or "current"):lower()
 return set=="player" or set=="mybeats"
end
local function normalizeChoiceForCatalog(choice)
 choice=tostring(choice or "shuffle"):lower()
 -- MUSIC COLLECTION is authoritative. A persisted direct Festival/Original
 -- song from a previous session must never pin playback to a built-in master
 -- after the player chooses PLAYER MUSIC. That personal collection exposes
 -- shuffled/DJ playback only; any incompatible named
 -- built-in choice is normalized back to AUTO/DJ MODE immediately.
 if personalCatalogSelected() and choice~="shuffle" and choice~="auto" and choice~="mixed_shuffle" and choice~="custom_shuffle" then
  return "shuffle"
 end
 return choice
end
local function applyTrackChoice(choice)
 choice=normalizeChoiceForCatalog(choice);local forced=nil;local forcedCatalog=nil;local explicitFile=nil;local explicitPrefix=nil
 if choice:sub(1,9)=="festival:" then explicitPrefix="festival";explicitFile=choice:sub(10);forcedCatalog=R.TRACKS
 elseif choice:sub(1,8)=="classic:" then explicitPrefix="classic";explicitFile=choice:sub(9);forcedCatalog=R.ORIGINAL30
 -- Legacy direct tokens remain accepted so existing saves never break.
 elseif choice:sub(1,9)=="extended:" then explicitPrefix="festival";explicitFile=choice:sub(10);forcedCatalog=R.TRACKS
 elseif choice:sub(1,9)=="original:" then explicitPrefix="original";explicitFile=choice:sub(10);forcedCatalog=R.ORIGINAL30
 end
 if explicitFile and explicitFile~="" then
  for i,t in ipairs(forcedCatalog or {}) do
   if tostring(t.file):lower()==explicitFile or tostring(t.show):lower()==explicitFile or tostring(t.title):lower()==explicitFile then forced=i;break end
  end
 elseif choice~="shuffle" and choice~="auto" and choice~="mixed_shuffle" and choice~="custom_shuffle" then
  local preferred=baseBuiltins()
  for i,t in ipairs(preferred) do if tostring(t.show):lower()==choice or tostring(t.file):lower()==choice or tostring(t.title):lower()==choice then forced=i;forcedCatalog=preferred;break end end
  if not forced then for i,t in ipairs(R.ALL_TRACKS) do if tostring(t.show):lower()==choice or tostring(t.file):lower()==choice or tostring(t.title):lower()==choice then forced=i;forcedCatalog=R.ALL_TRACKS;break end end end
 end
 local forcedTrack=forced and forcedCatalog and forcedCatalog[forced] or nil
 local canonical=forcedTrack and ((explicitPrefix and (explicitPrefix..":"..tostring(forcedTrack.file):lower())) or tostring(forcedTrack.show)) or ((choice=="mixed_shuffle" or choice=="custom_shuffle") and choice or "shuffle")
 if canonical==R._trackChoice and ((not forcedTrack) or R._track==forcedTrack) then return false end
 clearTransportQueue() -- explicit song selection invalidates queued taps
 releasePrepared();R._trackChoice=canonical;R._forcedIndex=forced;R._catalog=forced and forcedCatalog or activeCatalog(canonical);for i=#R._bag,1,-1 do R._bag[i]=nil end;if not forced then rebuildBag() end
 stopSource(R._src);stopSource(R._nextSrc);R._src,R._track,R._index,R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil,nil,nil,nil;R._level,R._playAge,R._syncTime,R._transitionPlan=0,0,0,nil;return true
end
function R.configure(opts)
 if R._menuPause529 then return false,"menu_hold" end
 opts=opts or {};local set=tostring(opts.setBuilder or opts.set or R._setMode):lower();if set~="random" and set~="continuous" then set="smart" end
 local journey=tostring(opts.journey or R._journey or "balanced"):lower();if journey~="build" and journey~="peak" and journey~="late" then journey="balanced" end
 local catalog=tostring(opts.catalogSet or opts.catalog or R._catalogSet or "current"):lower();if catalog=="all" then catalog="current" elseif catalog=="imported" then catalog="player" elseif catalog~="classic" and catalog~="original" and catalog~="player" and catalog~="mybeats" then catalog="current" end
 local focus=tostring(opts.genreFocus or opts.genre or R._genreFocus or "all"):lower();if focus~="all" and focus~="house" and focus~="techno" and focus~="trance" and focus~="bass" and focus~="hard" and focus~="dnb" and focus~="melodic" then focus="all" end
 local trans=tostring(opts.transitions or opts.transition or R._transitionMode):lower();if TRANSITION[trans]==nil then trans="club" end
 local changed=(set~=R._setMode) or (journey~=R._journey) or (focus~=R._genreFocus) or (catalog~=R._catalogSet)
 R._setMode,R._journey,R._genreFocus,R._catalogSet=set,journey,focus,catalog;R._transitionMode=trans
 if changed then clearTransportQueue();releasePrepared() end
 if changed and not R._forcedIndex then
  local current=R._track;R._catalog=activeCatalog(R._trackChoice);local currentIndex=findTrackIndex(R._catalog,current);R._lastIndex=currentIndex or R._lastIndex
  for i=#R._bag,1,-1 do R._bag[i]=nil end;rebuildBag({exclude=currentIndex,previous=currentIndex})
  -- A user changing SOUNDTRACK SET / GENRE FOCUS expects the audible result to
  -- change now. 1.1.25 rebuilt the next deck but allowed an excluded old-catalog
  -- master to keep playing for minutes. Keep a current Source only when the new
  -- catalog actually contains that exact master; otherwise release it and let
  -- this update start the first valid track immediately.
  if current and not currentIndex then
   stopSource(R._src);stopSource(R._nextSrc)
   R._src,R._track,R._index,R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil,nil,nil,nil
   R._level,R._playAge,R._syncTime,R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,0,0,0,nil
  end
 end
end
function R.beginShuffleSession(choice,reason,opts)
 if R._menuPause529 then return false,"menu_hold" end
 opts=opts or {};clearTransportQueue();R.configure(opts);applyTrackChoice(choice);if R._forcedIndex then return false end
 releasePrepared()
 local previous=R._index or R._lastIndex
 local keepCurrent=opts.preserveCurrent==true and R._src~=nil and R._track~=nil
 local preservedTrack=keepCurrent and R._track or nil
 R._shuffleSession=(R._shuffleSession or 0)+1;R._sessionReason=tostring(reason or "session");reseedPrivate(R._sessionReason)
 R._lastIndex=previous;R._catalog=activeCatalog(R._trackChoice);for i=#R._bag,1,-1 do R._bag[i]=nil end
 local preservedIndex=keepCurrent and findTrackIndex(R._catalog,preservedTrack) or nil
 if keepCurrent then
  -- Count the already-playing opener as consumed AND use it as musical context
  -- for the first song that follows. The smart DJ therefore avoids an ugly
  -- same-family repetition / large BPM jump at the title->game set boundary.
  rebuildBag({exclude=preservedIndex,previous=preservedIndex})
  R._index=preservedIndex or R._index;R._lastIndex=preservedIndex or R._lastIndex
  -- The opening-video/title song is already part of the player's set. Entering
  -- gameplay reshuffles only what comes NEXT: keep the exact Source, playhead,
  -- show serial, fade level and current show identity alive. Any pre-started
  -- crossfade target belonged to the old deck, so release only that target.
  stopSource(R._nextSrc);R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil;R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,nil
  return true
 end
 rebuildBag()
 stopSource(R._src);stopSource(R._nextSrc);R._src,R._track,R._index,R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil,nil,nil,nil;R._level,R._playAge,R._syncTime,R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,0,0,0,nil;return true
end

local function trackPlaybackGain(track)
 local g=track and R.PLAYBACK_GAIN[tostring(track.file or "")] or nil
 g=tonumber(g) or 1
 return math.max(.05,math.min(1,g))
end
R.playbackGainForTest=trackPlaybackGain

-- Apply both decks' original normalization and curve, including while
-- paused or leaving Rave. Do not restore the outgoing song to full gain
-- over an already-audible incoming song on the first fade or resume tick.
local function mixDecks(master,closing)
 local outCurve,inCurve=1,0
 if R._nextSrc then
  outCurve,inCurve=transitionCurves(R._transitionMix,R._transitionPlan and R._transitionPlan.style)
 end
 if R._src.setVolume then
  local gain=R._level*master*R.GAIN*(R._reviewDuckGain or 1)*trackPlaybackGain(R._track)*outCurve
  pcall(R._src.setVolume,R._src,math.min(1,gain))
 end
 if R._nextSrc and R._nextSrc.setVolume then
  local gain=master*R.GAIN*(R._reviewDuckGain or 1)*trackPlaybackGain(R._nextTrack)*inCurve
  if closing then gain=gain*R._level end
  pcall(R._nextSrc.setVolume,R._nextSrc,math.min(1,gain))
 end
end

-- Editor audio owns the output while Beat Maker is open. This independent
-- suspension never toggles the player's Pause preference or releases either
-- active DJ source. In particular it protects an in-progress crossfade.
-- A single transport hold shared by the editor and opt-in menu pause.
-- Only the first owner pauses the decks; only the final owner can resume.
function R.isMenuPause529() return R._menuPause529==true end
function R.presentationHeld529() return R._beatMakerOpen==true or R._menuPause529==true end
local function setPresentationOwner529(key,open,discard)
 open=open==true
 if R[key]==open then return true end
 if R.resetContinuity550 then R.resetContinuity550() end
 local held=R.presentationHeld529()
 if not open and discard then R.stop(false) end
 R[key]=open
 if open and not held then
  clearTransportQueue()
  if key=='_menuPause529' and R._reviewAuditionStop then R._reviewAuditionStop() end
  local states={}
  for _,src in ipairs({R._src,R._nextSrc}) do
   local wasPlaying=not R._paused
   if src.isPlaying then local ok,v=pcall(src.isPlaying,src);if ok then wasPlaying=v==true end end
   states[src]=wasPlaying
   if src.pause then pcall(src.pause,src)end
  end
  R._beatMakerAudioStates=states
 elseif not open and not R.presentationHeld529() then
  local states=R._beatMakerAudioStates or{}
  R._beatMakerAudioStates=nil
  -- Reconcile once before resuming either deck. A deleted recording must
  -- never briefly play between leaving a held menu and the next audio tick.
  if R._pendingLibraryRefresh then
   R._pendingLibraryRefresh=nil
   R.reloadCustomMusic()
  end
  if not R._paused then
   for _,src in ipairs({R._src,R._nextSrc}) do
    if states[src] and src.play then pcall(src.play,src)end
   end
  end
 end
 if open and key=='_menuPause529' then
  -- Sample actual held decoders once, after pause. A stopped/failed decoder
  -- is not certified as a playing deck and cannot invent a held source time.
  local states=R._beatMakerAudioStates or{}
  for i,src in ipairs({R._src,R._nextSrc}) do
   if type(src.isPlaying)~='function' then R.stop(false);return false end
   local ok,playing=pcall(src.isPlaying,src)
   if not ok or playing then R.stop(false);return false end
   if states[src] and not R._paused then
    local prev=i==1 and R._syncTime or R._nextSync
    local t,authority=sourceTime(src,prev,prev)
    if authority=='source' then
     if i==1 then R._syncTime=t else R._nextSync=t end
    end
   end
  end
 end
 return true
end
function R.setBeatMakerOpen(open) return setPresentationOwner529('_beatMakerOpen',open) end
function R.isBeatMakerOpen()return R._beatMakerOpen==true end
function R.setMenuPause529(open,discard) return setPresentationOwner529('_menuPause529',open,discard) end
-- The native music source may report isPlaying()==true after the expected
-- end time (observed in actual Gen1Recomp with looping enabled). Restart the
-- SAME song on a certified overrun, not a shuffle-bag successor. Never use
-- an invalid/held song clock as proof that another performance began.
local function restartCurrentRepeat(reason)
 if not(R._src and R._track) then return false end
 local src=R._src;local restarted=false
 if R.resetContinuity550 then R.resetContinuity550() end
 local ok=pcall(function()
   if src.seek then src:seek(0,'seconds') end
   if src.setLooping then src:setLooping(true) end
   if src.play then src:play() end
 end)
 if ok and type(src.tell)=='function' then
   local q,v=pcall(src.tell,src,'seconds')
   restarted=q and tonumber(v)~=nil and v>=0 and v<2
 end
 -- A decoder that ignores seek() gets a fresh copy of the original audio,
 -- preserving artist/song identity, normal audio source ownership and volume.
 if not restarted then
   local fresh=newSource(R._track)
   if fresh then
    if startSource(fresh) then stopSource(src);R._src=fresh;restarted=true
    else stopSource(fresh) end
   end
 end
 if not restarted then return false end
 R._syncTime=0;R._playAge=0;R._level=1
 R._serial=math.max(tonumber(R._serial) or 0,tonumber(R._visualHighestSerial) or 0)+1
 R._repeatCycles=(R._repeatCycles or 0)+1
 R._lastTransportAction=reason or 'repeat_restart';R._lastTransportActionSerial=R._serial
 return true
end
function R.update(dt,wxId,master,enabled,trackChoice,opts)
 if R._menuPause529 then
  if enabled==false or tostring(wxId or ''):upper()~='RAVE' then
   if R._src or R._nextSrc or R._desired then R.stop(false) end
  end
  return
 end
 if R._reviewAuditionTick then R._reviewAuditionTick(dt) end
 -- Do not advance song age, retry cooldowns, fades, or DJ crossfades. Avoid
 -- reconfiguring the catalog while the editor has the presentation lease.
 if R._beatMakerOpen then return end
 dt=math.max(0,math.min(.25,tonumber(dt) or 0));master=math.max(0,tonumber(master) or 0);R.configure(opts)
 -- An explicit skip exits NAMED-SONG lock for the current session. Keep the
 -- user's saved dropdown value intact, but do not let the very next audio
 -- tick reopen that same forced track. A newly selected value clears this
 -- private transport override immediately.
 local selected=tostring(trackChoice or 'shuffle'):lower()
 if R._manualChoicePinned and selected==R._manualChoicePinned then
   trackChoice='shuffle'
 else R._manualChoicePinned=nil end
 applyTrackChoice(trackChoice)
 -- Process at most ONE pending click per source tick. Streaming source
 -- construction is never attempted during HUD painting or a touch callback.
 -- This also avoids an immediate play and second skip in the same frame.
 if transportQueue.count>0 then
   if enabled~=false and tostring(wxId or ''):upper()=='RAVE' then
     local q=transportQueue
     if q.retryWait>0 then
       -- Hold the same FIFO head; do not open a Source, consume another tap,
       -- or change the Director's original audio clock during the wait.
       q.retryWait=math.max(0,q.retryWait-dt)
     else
       local action=q[q.head]
       local ok=false
       if action=='next' then ok=R.next()==true
       elseif action=='previous' then ok=R.previous()==true end
       if ok then
         dequeueTransport()
       else
         -- No tracks or no previous history is a terminal empty action,
         -- not an audio decoder outage. A history entry whose decoder fails
         -- remains at the tail (Pass796) and is safe to retry.
         local retryable=(action=='next' and #(R._catalog or {})>0)
           or (action=='previous' and #R._history>0)
         q.retryAttempts=q.retryAttempts+1
         if retryable and q.retryAttempts<TRANSPORT_MAX_ATTEMPTS then
           R._transportRetryTotal=R._transportRetryTotal+1
           q.retryWait=.25*q.retryAttempts
           R._lastTransportAction='decoder_retry_'..action
         else
           if retryable then
             R._transportRetryDrops=R._transportRetryDrops+1
             R._lastTransportAction='decoder_failed_'..action
           else
             R._lastTransportAction='unavailable_'..tostring(action)
           end
           dequeueTransport()
         end
       end
     end
   else
     clearTransportQueue() -- disabled/foreign game music cannot replay stale taps
   end
 end
 R._nativeMusicGuard=math.max(0,(tonumber(R._nativeMusicGuard) or 0)-dt)
 if not R._forcedIndex and not R._coldBootPrepared then prepareColdBootShuffle();if R._trackChoice~="shuffle" then R._catalog=activeCatalog(R._trackChoice);for i=#R._bag,1,-1 do R._bag[i]=nil end;rebuildBag() end end
 if enabled==false then R._desired=false;R._lastMaster=0;if R._src or R._nextSrc then R.stop(false) end;return end
 local desired=tostring(wxId or ""):upper()=="RAVE";R._desired=desired;R._lastMaster=master
 if desired then
  R._sourceRetryCooldown=math.max(0,(tonumber(R._sourceRetryCooldown) or 0)-dt)
  if not R._src and not R._paused and R._sourceRetryCooldown<=0 then
   if not startNext(true) then R._sourceRetryCooldown=.75 else R._sourceRetryCooldown=0 end
  end
  if R._src and R._paused then
   mixDecks(master)
   return
  end
  if R._src then
   R._playAge=(R._playAge or 0)+dt
   -- Classify one observation of this outgoing decoder. A stream can stop
   -- while mixer gains are being applied. Its next clock reading can then
   -- distinguish an interruption from natural EOF without changing decks early.
   local outgoing=R._src
   local playing
   R._syncTime,R._clockAuthority,playing=outgoingClock(outgoing,R._syncTime,R._playAge)
   if R._clockAuthority=='held_source_interruption' then
    R._sourceInterruptionCount=(R._sourceInterruptionCount or 0)+1
    if not resumeInterruptedSource(outgoing,playingCursors[outgoing],false) then return end
    playing=true
   end
   if R._clockAuthority=="held_invalid_tell" then R._clockFaultCount=(R._clockFaultCount or 0)+1 end
   local d=trackDuration(R._track,R._src)
   if R._repeatEnabled and R._clockAuthority=='source' and d and d>2
        and R._syncTime>=d+.075 then
     -- The source did not signal an ordinary loop or EOF. This is distinct
     -- from user seeks and avoids silently sitting beyond the track length.
     restartCurrentRepeat('repeat_overrun_restart')
   end
   local step=dt/math.max(.05,R.FADE_IN);R._level=math.min(1,(R._level or 0)+step)
   -- A self-pair always predicts a long blend. Starting a real shorter
   -- handoff there silently plays through the next song's opening bars.
   -- Peek without consuming the queue. If the next cycle is unknown,
   -- build it only when the old self-pair would have started playback.
   local queued=R._nextTrack or (R._catalog and R._catalog[R._bag[#R._bag]])
   local tsec=(R._forcedIndex or R._repeatEnabled) and 0 or transitionSeconds(R._track,queued or R._track)
   local duration=trackDuration(R._track,R._src)
   local tstart=(tsec>0 and duration) and transitionStart(R._track,duration,tsec) or nil
   if tstart and not queued and R._transitionMode=="dj_auto" and #R._bag==0
       and R._playAge>.5 and R._syncTime>=tstart and R._catalog and #R._catalog>0 then
    rebuildBag()
    queued=R._catalog[R._bag[#R._bag]]
    tsec=transitionSeconds(R._track,queued or R._track)
    tstart=transitionStart(R._track,duration,tsec)
   end
   prepareFollowingSource(duration,tstart)
   if Custom and Custom.prepareNext1177 then
    local look=queued~=R._track and not R._nextSrc and not R._forcedIndex and not R._repeatEnabled and queued
    Custom.prepareNext1177(look or nil,duration and ((tstart or duration)-R._syncTime))
   end
   if tstart and not R._nextSrc and R._playAge>.5 and R._syncTime>=tstart then
    if startNext(false) then
     tsec=transitionSeconds(R._track,R._nextTrack);tstart=transitionStart(R._track,duration,tsec);R._transitionPlan=buildTransitionPlan(R._track,R._nextTrack,duration,tsec,tstart)
    end
   end
   if R._nextSrc then
    if not R._transitionPlan then R._transitionPlan=buildTransitionPlan(R._track,R._nextTrack,duration,tsec,tstart)end
    tstart=R._transitionPlan.outgoingStart or tstart;tsec=R._transitionPlan.requested or tsec
    R._nextAge=R._nextAge+dt
    R._nextSync,R._nextClockAuthority=sourceTime(R._nextSrc,R._nextSync,R._nextAge)
    local span=R._transitionPlan.span or ((duration and tstart) and math.max(.001,duration-tstart) or tsec)
    local mix=span>0 and math.max(0,math.min(1,(R._syncTime-(tstart or math.max(0,(duration or R._syncTime)-span)))/span)) or 1
    -- A stopped retiring decoder can report zero, a stale time or a tell
    -- error. Finish the existing EOF handoff before applying mixer gains,
    -- otherwise its replacement stays muted until the next update.
    if playing==false and R._playAge>.30 and not R._repeatEnabled then mix=1 end
    R._transitionMix=mix
    mixDecks(master)
    if mix>=.999 then promoteNext() end
   else mixDecks(master) end
   if R._playAge>.30 and R._src==outgoing and playing==false then
    if R._repeatEnabled and R._track then
     -- Streaming formats may not honor Source:setLooping(). A repeat
     -- must replay THIS SONG, not pull a random track from the shuffle bag.
     if not restartCurrentRepeat('repeat_eof_restart') then startNext(true) end
    elseif R._nextSrc then promoteNext() else startNext(true) end
   end
  end
 elseif R._src then
  local step=dt/math.max(.05,R.FADE_OUT);R._level=math.max(0,(R._level or 0)-step)
  mixDecks(master,true)
  if R._level<=.001 then R.stop(false) end
 end
 -- Sample actual transport on the update path, not just during geometry.
 if R._continuity550 and R.continuityWitness550 then R.continuityWitness550() end
end
function R.switchCatalogImmediate(catalogSet,choice,opts)
 if R._menuPause529 then return false,"menu_hold" end
 clearTransportQueue() -- new library invalidates the old song's pending skips
 releasePrepared();opts=opts or {};opts.catalogSet=catalogSet or opts.catalogSet
 local before=R._catalogSet;R.configure(opts);choice=normalizeChoiceForCatalog(choice or R._trackChoice or "shuffle")
 if before==R._catalogSet then return false end
 applyTrackChoice(choice)
 -- A set change is an explicit DJ command: always leave the old song now, even
 -- even if a historical combined catalog would have contained it. This is intentionally
 -- stronger than normal configure() reconciliation.
 stopSource(R._src);stopSource(R._nextSrc);R._src,R._track,R._index,R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil,nil,nil,nil
 R._level,R._playAge,R._syncTime,R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,0,0,0,nil;R._paused=false;clearTransportHistory()
 R._catalog=R._forcedIndex and R._catalog or activeCatalog(R._trackChoice);for i=#R._bag,1,-1 do R._bag[i]=nil end;rebuildBag({noPrior=true})
 if R._desired==true and (tonumber(R._lastMaster) or 0)>.001 then return startNext(true) end
 return true
end
function R.selectMyBeat(id,opts)
 if R._menuPause529 then
  R._pendingMyBeat529={id=id,opts=opts};return true,"queued_until_menu_exit"
 end
 clearTransportQueue() -- explicit personal track choice replaces old skip intent
 releasePrepared();opts=opts or {};opts.catalogSet="mybeats";R.configure(opts)
 local catalog=activeCatalog("shuffle");local forced=nil
 for i,t in ipairs(catalog) do if tostring(t.id or t.projectId)==tostring(id) then forced=i;break end end
 if not forced then return false end
 stopSource(R._src);stopSource(R._nextSrc)
 R._src,R._track,R._index,R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil,nil,nil,nil
 R._level,R._playAge,R._syncTime,R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,0,0,0,nil
 R._trackChoice="shuffle";R._catalog=catalog;R._forcedIndex=forced;R._paused=false
 for i=#R._bag,1,-1 do R._bag[i]=nil end
 if MyBeats and MyBeats.select then pcall(MyBeats.select,id) end
 if R._desired==true and (tonumber(R._lastMaster) or 0)>.001 then
  local ok=startNext(true);if ok then R._lastTransportAction="manual_select";R._lastTransportActionSerial=R._serial end;return ok
 end
 return true
end
function R.selectImmediate(choice,opts)
 if R._menuPause529 then return false,"menu_hold" end
 R.configure(opts or {});choice=normalizeChoiceForCatalog(choice);local changed=applyTrackChoice(choice)
 if changed and R._desired==true and (tonumber(R._lastMaster) or 0)>.001 then R._paused=false;R._lastTransportAction="manual_select";R._lastTransportActionSerial=(R._serial or 0)+1;return startNext(true) end
 return changed
end
-- Fast UI acknowledgement. Source construction is deferred to R.update,
-- avoiding expensive file opens while the renderer is displaying the panel.
function R.requestTransport(action)
 if action~='next' and action~='previous' then return false end
 if R.presentationHeld529() or R._desired~=true then return false end
 if not enqueueTransport(action) then return false end
 R._lastTransportAction='requested_'..action
 R._lastTransportActionSerial=(tonumber(R._serial) or 0)+1
 return true
end
-- Exits a forced named-song lock only on an explicit PREV/NEXT request;
-- Repeat remains a separate, correctly scoped current-song mode.
local function exitNamedSongForTransport()
 if not R._forcedIndex then return false end
 local external=tostring(R._trackChoice or 'shuffle'):lower()
 local current=R._track
 R._manualChoicePinned=external
 R._forcedIndex=nil;R._trackChoice='shuffle';R._catalog=activeCatalog('shuffle')
 R._lastIndex=findTrackIndex(R._catalog,current) or R._lastIndex
 rebuildBag({exclude=R._lastIndex,previous=R._lastIndex})
 return true
end
function R.next()
 if R._menuPause529 then return false,"menu_hold" end
 if R._forcedIndex then exitNamedSongForTransport() end
 R._lastTransportAction="manual_skip";R._lastTransportActionSerial=(R._serial or 0)+1
 local advanced=startNext(true)
 -- Pass829: a failed Source open cannot unpause a still-playing/paused old
 -- source. A successful explicit NEXT opens a fresh active source as usual.
 if advanced then R._paused=false end
 return advanced
end
function R.previous()
 if R._menuPause529 then return false,"menu_hold" end
 releasePrepared();R._lastTransportAction="manual_previous";R._lastTransportActionSerial=(R._serial or 0)+1
 local current=R._track
 local wasForced=R._forcedIndex~=nil
 if wasForced then exitNamedSongForTransport() end
 if #R._history==0 and wasForced then
   -- No previous playback history yet: use the immediately preceding song
   -- in the active catalog instead of an unresponsive button.
   local catalog=R._catalog or R.TRACKS
   if #catalog<2 then return false end
   local idx=findTrackIndex(catalog,current) or 1
   idx=idx>1 and idx-1 or #catalog
   R._history[#R._history+1]=catalog[idx]
 end
 while #R._history>0 do
  -- Keep the history tail retryable until its replacement Source opens.
  local tr=R._history[#R._history];local idx=findTrackIndex(R._catalog,tr)
  if idx then
   local src=newSource(tr);if not src then return false end
   -- Previous history, outgoing song, and world-visual serial must not move
   -- until the replacement track has actually started at zero volume.
   if not startSource(src) then stopSource(src);return false end
   table.remove(R._history) -- commit only after successful playback acquisition
   if current then R._forward[#R._forward+1]=current end
   stopSource(R._src);stopSource(R._nextSrc);clearIncomingDeck()
   R._src,R._track,R._index=src,tr,idx;R._lastIndex=idx;R._playAge,R._syncTime=0,0;R._level=1;R._paused=false;R._serial=math.max(tonumber(R._serial) or 0,tonumber(R._visualHighestSerial) or 0)+1;removeBagIndex(idx);return true
  else
   -- A genuinely vanished catalog entry is stale; keep searching older songs.
   table.remove(R._history)
  end
 end
 return false
end
function R.toggleShuffle()
 if R._menuPause529 then return false,"menu_hold" end
 releasePrepared();R._shuffleEnabled=not (R._shuffleEnabled==true)
 R._lastTransportAction='shuffle_toggle'
 R._lastTransportActionSerial=(tonumber(R._serial) or 0)+1
 -- A pre-started crossfade target belongs to the old ordering mode. Release it
 -- immediately so the next audible track obeys the newly selected mode.
 stopSource(R._nextSrc);R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil;R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,nil
 local currentIndex=findTrackIndex(R._catalog,R._track)
 for i=#R._bag,1,-1 do R._bag[i]=nil end
 rebuildBag({exclude=currentIndex,previous=currentIndex})
 return R._shuffleEnabled
end
function R.isShuffleEnabled() return R._shuffleEnabled==true end
function R.toggleRepeat()
 if R._menuPause529 then return false,"menu_hold" end
 releasePrepared();R._repeatEnabled=not (R._repeatEnabled==true)
 R._lastTransportAction='repeat_toggle'
 R._lastTransportActionSerial=(tonumber(R._serial) or 0)+1
 if R._repeatEnabled and R._nextSrc then stopSource(R._nextSrc);R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil;R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,nil end
 pcall(function() if R._src and R._src.setLooping then R._src:setLooping(R._repeatEnabled==true) end end)
 return R._repeatEnabled
end
function R.isRepeatEnabled() return R._repeatEnabled==true end
function R.togglePause()
 if R._menuPause529 then return false,"menu_hold" end
 if R.resetContinuity550 then R.resetContinuity550() end
 -- Clicking PLAY in the active RAVE session should start a track even if the
 -- previous decoder ended or has not been constructed yet.
 if not R._src then
   if R._desired==true and (tonumber(R._lastMaster) or 0)>.001 then
     if not startNext(true) then return false end
     R._paused=false
     return false -- PLAY succeeded; don't immediately pause the new source.
   else return false end
 end
 local cursor=playingCursors[R._src]
 if R._paused and cursor and cursor.resumePending then
  -- An explicit seek can select a new resume point while the track is held.
  cursor.seconds=tonumber(R._syncTime) or cursor.seconds
  if not R._beatMakerOpen and resumeInterruptedSource(R._src,cursor,true) then R._paused=false end
  return R._paused
 end
 if not R._paused and not R.presentationHeld529() and cursor then
  -- A user can pause after the stream stops but before the next audio tick.
  -- Keep that deliberate pause and let Play resume the saved/edited cursor.
  local seconds,authority=outgoingClock(R._src,R._syncTime,R._playAge)
  if authority=='held_source_interruption' then
   cursor.resumePending=true
   R._syncTime,R._clockAuthority=seconds,authority
   R._sourceInterruptionCount=(R._sourceInterruptionCount or 0)+1
   R._lastSourceInterruption='held_on_user_pause'
  end
 end
 R._paused=not R._paused
 if R._paused then releasePrepared() end
 if R._paused then
  if R._src.pause then pcall(R._src.pause,R._src) end
  if R._nextSrc and R._nextSrc.pause then pcall(R._nextSrc.pause,R._nextSrc) end
  -- Keep the same decoder positions between the last render and Pause.
  -- A stopped, interrupted deck may return zero and must keep its saved cursor.
  if not (cursor and cursor.resumePending) and not R.presentationHeld529() then
   R._syncTime,R._clockAuthority=sourceTime(R._src,R._syncTime,R._syncTime)
   if R._nextSrc then R._nextSync,R._nextClockAuthority=sourceTime(R._nextSrc,R._nextSync,R._nextSync) end
  end
 elseif not R._beatMakerOpen then pcall(function() if R._src.play then R._src:play() end;if R._nextSrc and R._nextSrc.play then R._nextSrc:play() end end) end
 return R._paused
end
function R.isPaused() return R._paused==true or R.presentationHeld529() end
function R.guardNativeMusic(reason,seconds)
 if R._desired~=true or (tonumber(R._lastMaster) or 0)<=.001 then return false end
 local span=math.max(.10,math.min(3.0,tonumber(seconds) or 1.25))
 R._nativeMusicGuard=math.max(tonumber(R._nativeMusicGuard) or 0,span)
 R._nativeMusicGuardReason=tostring(reason or "native-music-transition")
 return true
end
function R.ownsGameMusic()
 if R._desired~=true or (tonumber(R._lastMaster) or 0)<=.001 then return false end
 -- PLAYER MUSIC is authoritative even while its catalog is empty, refreshing,
 -- or a user file fails to decode. Falling back to native Pokemon BGM in those
 -- moments makes a failed personal track look like a library switch and is the
 -- opposite of the user's explicit MUSIC LIBRARY selection. Stay silent until
 -- a valid Player Music Source starts instead.
 if personalCatalogSelected() then return true end
 return R._src~=nil or (tonumber(R._nativeMusicGuard) or 0)>.001
end
function R.playHistoryEntry(row,opts)
 if R._menuPause529 then return false,"menu_hold" end
 clearTransportQueue() -- explicit history selection supersedes queued taps
 if type(row)~="table"then return false end;opts=opts or{}
 local function mark(ok)if ok then R._lastTransportAction="history_replay";R._lastTransportActionSerial=R._serial end;return ok end
 if row.id and (row.myBeat==true or row.catalog=="mybeats" or tostring(row.file or""):find("mybeat",1,true)) then return mark(R.selectMyBeat(row.id,opts)) end
 -- Player Music rows retain their folder-relative file/title. Rebuild the live
 -- folder catalog, find that concrete song, and force only this replay without
 -- changing or copying the user's linked music file.
 if row.catalog=="player" or row.custom==true then
  opts.catalogSet="player";R.configure(opts);if Custom and Custom.reload then pcall(Custom.reload)end
  local catalog=activeCatalog("shuffle");local forced=nil
  for i,t in ipairs(catalog)do if tostring(t.file or"")==tostring(row.file or"") or tostring(t.relativePath or"")==tostring(row.file or"") or tostring(t.title or"")==tostring(row.title or"")then forced=i;break end end
  if not forced then return false end
  stopSource(R._src);stopSource(R._nextSrc);R._src,R._track,R._index,R._nextSrc,R._nextTrack,R._nextIndex=nil,nil,nil,nil,nil,nil
  R._level,R._playAge,R._syncTime,R._nextAge,R._nextSync,R._transitionMix,R._transitionPlan=0,0,0,0,0,0,nil;R._trackChoice="shuffle";R._catalog=catalog;R._forcedIndex=forced;R._paused=false;for i=#R._bag,1,-1 do R._bag[i]=nil end
  if R._desired==true and (tonumber(R._lastMaster)or 0)>.001 then return mark(startNext(true))end;return true
 end
 local token=row.show or row.file or row.title;if not token then return false end
 local found=nil;for _,t in ipairs(R.ALL_TRACKS or{})do if tostring(t.show or"")==tostring(token)or tostring(t.file or"")==tostring(token)or tostring(t.title or"")==tostring(token)or tostring(t.file or"")==tostring(row.file or"")then found=t;break end end
 if found then token=found.show or found.file or found.title;opts.catalogSet="current" end
 local ok=R.selectImmediate(tostring(token):lower(),opts);return mark(ok)
end
function R.describe()
 local t=R._track;if not t then return nil end;return {title=t.title,artist=t.artist or "Poke Rave",displayTitle=((t.artist and tostring(t.artist).." - " or "")..tostring(t.title or "")),style=t.style,bpm=t.bpm,file=t.file,show=t.show,catalog=t.catalog,myBeat=t.myBeat==true,id=t.id or t.projectId,time=tonumber(R._syncTime) or 0,duration=trackDuration(t,R._src),level=tonumber(R._level) or 0,serial=tonumber(R._serial) or 0,active=R._desired==true,selection=R._trackChoice,transition=R._transitionMix,setBuilder=R._setMode,setJourney=R._journey,genreFocus=R._genreFocus,catalogSet=R._catalogSet,setChapter=t.setChapter or R._setChapter,setChapterLabel=t.setChapterLabel or CHAPTER_LABEL[R._setChapter],setPosition=t.setPosition or R._setPosition,setTotal=t.setTotal or R._setTotal,setIntensity=t.setIntensity or R._setIntensity,paused=(R._paused==true or R.presentationHeld529()),shuffle=R._shuffleEnabled==true,repeatTrack=R._repeatEnabled==true,transportAction=R._lastTransportAction,transportActionSerial=R._lastTransportActionSerial}
end
function R.transportDiagnostics()
 return {pending=R._pendingTransport,pendingCount=transportQueue.count,
   pendingLimit=TRANSPORT_LIMIT,retryAttempts=transportQueue.retryAttempts,
   retryWait=transportQueue.retryWait,retryTotal=R._transportRetryTotal or 0,
   retryDrops=R._transportRetryDrops or 0,
   sourceInterruptions=R._sourceInterruptionCount or 0,lastSourceInterruption=R._lastSourceInterruption,
   shuffle=R._shuffleEnabled==true,
   repeatTrack=R._repeatEnabled==true,repeatCycles=R._repeatCycles or 0,
   action=R._lastTransportAction,serial=R._lastTransportActionSerial}
end
function R.currentLabel()
 local t=R._track;if not t then return "POKE RAVE" end
 if t.artist and tostring(t.artist)~="" then return tostring(t.artist).." - "..tostring(t.title or "") end
 return tostring(t.title or "POKE RAVE")
end
function R.showSync() if R._desired~=true or not R._src or not R._track then return nil,0,tonumber(R._serial) or 0 end;return visualTrack(R._track),math.max(0,tonumber(R._syncTime) or 0),tonumber(R._serial) or 0 end

-- PASS414 reconstructed from protected Pass412, with Pass413 handoff behavior.
-- Source:tell is the authoritative *current recording* position, not elapsed
-- frame time. Source:getVolume measures the gain applied by our own mixer,
-- including each master recording's playback normalization and crossfade curve.
-- A started but inaudible next decoder never takes visible control; visible
-- Directors switch only once the real incoming deck is louder. The latch is
-- one-way until the *audio transport* cancels or promotes that exact Source.
-- Reserved serials cannot be reused by manual skip/cancel after an incoming
-- show has already appeared; that would reuse fixture/song event ownership.
local function authoritativeLiveClock(src,previous)
 if not src or type(src.tell)~="function" then return math.max(0,tonumber(previous) or 0),"no_source_clock" end
 return sourceTime(src,previous,previous)
end
local function appliedSourceGain(src,fallback)
 if src and type(src.getVolume)=="function" then
  local ok,v=pcall(src.getVolume,src);v=ok and tonumber(v) or nil
  if v and v==v and v>=0 and v<math.huge then return v end
 end
 return math.max(0,tonumber(fallback) or 0)
end
local function sourceIsPlaying(src)
 if not src or type(src.isPlaying)~="function" then return false end
 local ok,playing=pcall(src.isPlaying,src);return ok and playing==true
end
function R.showVisualSync()
 local base=tonumber(R._serial) or 0
 -- The next deck vanished. Distinguish a normal promotion from an actual
 -- cancellation before returning the still-audible outgoing song.
 if R._visualNextSource and R._visualNextSource~=R._nextSrc then
  if R._src and R._src~=R._visualNextSource and R._desired==true then
   R._serial=math.max(base,tonumber(R._visualHighestSerial) or 0)+1
   R._lastTransportAction="cancelled_visual_handoff"
   R._lastTransportActionSerial=R._serial
  end
  R._visualNextSource=nil;R._visualReservedSerial=nil
 end
 if R._desired~=true or not R._src or not R._track then
  R._visualOwner="none"
  return nil,0,tonumber(R._serial) or 0,"not_playing"
 end
 if R._nextSrc and R._nextTrack and not R._visualNextSource
     and not R._paused and not R.presentationHeld529()
     and (tonumber(R._lastMaster) or 0)>.001 then
  local outCurve,inCurve=transitionCurves(R._transitionMix,R._transitionPlan and R._transitionPlan.style)
  local common=math.max(0,tonumber(R._lastMaster) or 0)*R.GAIN
  local outgoing=appliedSourceGain(R._src,common*math.max(0,tonumber(R._level) or 0)*trackPlaybackGain(R._track)*outCurve)
  local incoming=appliedSourceGain(R._nextSrc,common*trackPlaybackGain(R._nextTrack)*inCurve)
  -- Do not switch at an inaudible fade's opening or within tiny gain jitter.
  if incoming>.002 and incoming>outgoing*1.03 and sourceIsPlaying(R._nextSrc) then
   local t,authority=authoritativeLiveClock(R._nextSrc,R._nextSync)
   if authority=="source" then
    R._nextSync=t;R._nextClockAuthority=authority
    R._visualNextSource=R._nextSrc
    R._visualReservedSerial=math.max(base,tonumber(R._visualHighestSerial) or 0)+1
    R._visualHighestSerial=R._visualReservedSerial
   end
  end
 end
 if R._visualNextSource and R._visualNextSource==R._nextSrc then
  if not R._paused and not R.presentationHeld529() then
   R._nextSync,R._nextClockAuthority=authoritativeLiveClock(R._nextSrc,R._nextSync)
  end
  R._visualOwner="incoming"
  return visualTrack(R._nextTrack),alignedTime1177(math.max(0,tonumber(R._nextSync) or 0),R._nextTrack),R._visualReservedSerial or(base+1),R._nextClockAuthority or"held"
 end
 -- Sample again immediately before the Director makes a visible decision:
 -- software GL and audio mixer scheduling can happen at different times.
 if not R._paused and not R.presentationHeld529() then
  R._syncTime,R._clockAuthority=outgoingClock(R._src,R._syncTime,R._syncTime)
 end
 R._visualOwner="outgoing"
 return visualTrack(R._track),alignedTime1177(math.max(0,tonumber(R._syncTime) or 0),R._track),tonumber(R._serial) or 0,R._clockAuthority or"held"
end

-- Pass575: independent READ-ONLY decoder witness. Unlike describe() and
-- showClockEvidence(), this samples Source:tell on the actual audible source
-- at the time of the audit. It never assigns _syncTime, seeks, plays, fades
-- or advances any music clock. Unknown/invalid readings fail closed.
function R.decoderWitness575()
 local visualIncoming=R._visualNextSource~=nil and R._visualNextSource==R._nextSrc
 local source=visualIncoming and R._nextSrc or R._src
 local track=visualIncoming and R._nextTrack or R._track
 local owner=visualIncoming and 'incoming' or 'outgoing'
 local serial=visualIncoming and (R._visualReservedSerial or ((tonumber(R._serial)or 0)+1)) or R._serial
 local t,reason=nil,'no_audio_decoder'
 if source and type(source.tell)=='function' then
   local ok,v=pcall(source.tell,source,'seconds');v=ok and tonumber(v) or nil
   if v and v==v and v>=0 and v<math.huge then t=v;reason='source'
   else reason='invalid_decoder_tell' end
 end
 local playing=false
 if source and type(source.isPlaying)=='function' then
   local ok,v=pcall(source.isPlaying,source);playing=ok and v==true
 end
 if R._desired~=true or not track then reason='not_playing';t=nil end
 return {authority=reason,decoderSeconds=t,presentation1177=alignedTime1177(t,track),visualOwner=owner,
   serial=tonumber(serial)or 0,showId=track and (visualTrack(track).show or visualTrack(track).file or track.id),
   playing=playing,paused=R._paused==true or R.presentationHeld529(),
   outgoingSerial=tonumber(R._serial)or 0,
   worldTourClockSource=visualIncoming and R._nextClockAuthority or R._clockAuthority}
end

-- Private opt-in decoder chain. Keep the legacy decoder witness read-only.
function R.resetContinuity550()
 -- Invalidate even if the older optional continuity sampler was never enabled.
 R._arrivalTransportEpoch566=(R._arrivalTransportEpoch566 or 0)+1
 if R._continuity550 then R._continuity550.module.invalidate(R._continuity550.state) end
end
function R.disableContinuity550()
 -- This presentation-trial cleanup can be called every draw. It does not
 -- indicate a transport action and must not invalidate a separate lease.
 if R._continuity550 then R._continuity550.module.invalidate(R._continuity550.state) end
 R._continuity550=nil
end
function R.continuityWitness550()
 local d=R.decoderWitness575()
 if not R._continuity550 then
  local module=V.require('DirectorTransportContinuity550')
  R._continuity550={module=module,state=module.new()}
 end
 local c=R._continuity550
 local incoming=R._visualNextSource~=nil and R._visualNextSource==R._nextSrc
 local source=incoming and R._nextSrc or R._src
 d.continuity550=c.module.sample(c.state,source,d.serial,d.showId,d.presentation1177 or d.decoderSeconds,wallTime(),d.authority=='source' and d.playing and not d.paused)
 return d
end

-- Reserved arrival witness: sample the actual audible decoder, identity, and
-- monotonic wall clock. The transport epoch changes on seek, pause, hold,
-- stop, interruption recovery; source/serial change also retires the lease.
-- This only certifies elapsed source time, never synthesizes source events.
function R.majorArrivalWitness566()
 local d=R.decoderWitness575()
 local source=d.visualOwner=='incoming' and R._nextSrc or R._src
 if not source or d.authority~='source' or not d.playing or d.paused then return false end
 return {source=source,serial=d.serial,recording=d.showId,t=d.presentation1177 or d.decoderSeconds,
  wall=wallTime(),epoch=R._arrivalTransportEpoch566 or 0}
end

-- Read-only native QA introspection, not a control and never used to guess an
-- audiovisual offset. Accurate DAC latency still needs audible loopback QA.
function R.showClockEvidence()
 return {authority=R._clockAuthority or "unmeasured",songTime=tonumber(R._syncTime)or 0,
  frameEstimatedTime=tonumber(R._playAge)or 0,invalidTellCount=tonumber(R._clockFaultCount)or 0,
  serial=tonumber(R._serial)or 0,visualOwner=R._visualOwner or "unmeasured",visualReservedSerial=R._visualReservedSerial,visualHighestSerial=R._visualHighestSerial}
end
function R.transitionState()
 local p=R._transitionPlan or{};local active=R._nextSrc~=nil;local mix=tonumber(R._transitionMix)or 0
 return {active=active,mix=mix,outgoing=visualTrack(R._track),outgoingTime=tonumber(R._syncTime)or 0,incoming=visualTrack(R._nextTrack),incomingTime=tonumber(R._nextSync)or 0,mode=R._transitionMode,style=p.style,bpmDelta=p.bpmDelta,energyDelta=p.energyDelta,phraseAligned=p.phraseAligned==true,span=p.span,remaining=active and math.max(0,(tonumber(p.span)or 0)*(1-mix))or 0,setMode=R._setMode,visualOwner=R._visualOwner or "outgoing",outgoingSerial=tonumber(R._serial) or 0,visualSerial=R._visualReservedSerial}
end
function R.customTracks() return (Custom and Custom.tracks and Custom.tracks()) or {} end
function R.reloadCustomMusic()
 if R.presentationHeld529() then
  R._pendingLibraryRefresh=true
  return false,R._menuPause529 and "menu_hold" or "editor_hold"
 end
 releasePrepared();local rows=(Custom and Custom.reload and Custom.reload()) or {}
 if R._trackChoice=="mixed_shuffle" or R._trackChoice=="custom_shuffle" or R._catalogSet=="player" then
  if personalCatalogSelected() then
   -- A folder can finish linking after PLAYER MUSIC was already selected.
   -- Normalize stale direct built-in song choices before rebuilding, then
   -- evict any currently-playing source that does not belong to the selected
   -- personal library. This makes the chosen folder audibly take over now.
   R._trackChoice=normalizeChoiceForCatalog(R._trackChoice)
   R._forcedIndex=nil
  end
  local current=R._track
  R._catalog=activeCatalog(R._trackChoice)
  local currentIndex=findTrackIndex(R._catalog,current)
  -- The same file name can occur in many folders. Keep both decoder
  -- objects and their verified analysis only where their identities survive.
  local incomingIndex=findTrackIndex(R._catalog,R._nextTrack)
  R._index,R._lastIndex=currentIndex,currentIndex
  rebuildBag({exclude=currentIndex,previous=currentIndex})
  if current and not currentIndex and (personalCatalogSelected() or current.custom) then
   stopSource(R._src);stopSource(R._nextSrc);clearIncomingDeck()
   R._src,R._track,R._index=nil,nil,nil
   R._level,R._playAge,R._syncTime=0,0,0
  elseif R._nextSrc then
   if not incomingIndex then
    -- Returning from an already visible incoming song is a distinct
    -- performance. Retire its serial even if another transition begins now.
    if R._visualNextSource==R._nextSrc then
     R._serial=math.max(R._serial or 0,R._visualHighestSerial or 0)+1
     R._lastTransportAction="cancelled_visual_handoff"
     R._lastTransportActionSerial=R._serial
     R._visualOwner="outgoing"
    end
    stopSource(R._nextSrc);clearIncomingDeck()
   else
    R._nextIndex=incomingIndex
    if removeBagIndex(incomingIndex) then
     R._setPosition=math.min(R._setTotal,R._setPosition+1)
    end
   end
  end
  if personalCatalogSelected() and not R._paused and not R._src and R._desired==true and (tonumber(R._lastMaster) or 0)>.001 and #R._catalog>0 then R._sourceRetryCooldown=0;startNext(true) end
 end
 return rows
end
function R._bagSnapshot() local out={};for i=1,#R._bag do out[i]=R._bag[i] end;return out end
function R._forceNextForTest() return startNext(true) end
function R._setShuffleSeedForTest(seed) local n=math.floor(tonumber(seed) or 1)%(RNG_MOD-1);R._rngState=(n<1) and 1 or n end
function R._shuffleSessionCountForTest() return tonumber(R._shuffleSession) or 0 end
function R._bootCounterForTest() return tonumber(R._bootCounter) or 0 end
function R._smartOrderForTest(catalog,previous,exclude) return smartOrder(catalog or R.TRACKS,previous,exclude) end
function R._harmonicPenaltyForTest(a,b)return harmonicPenalty(a,b)end
function R._setTransitionModeForTest(mode)R._transitionMode=tostring(mode or "club")end
function R._transitionStartForTest(track,duration,requested) return transitionStart(track,duration,requested) end
function R._transitionSecondsForTest(outgoing,incoming) return transitionSeconds(outgoing,incoming) end
function R._transitionPlanForTest(outgoing,incoming,duration,requested)
 local span=tonumber(requested)or transitionSeconds(outgoing,incoming);local start=transitionStart(outgoing,tonumber(duration)or 0,span);return buildTransitionPlan(outgoing,incoming,tonumber(duration)or 0,span,start)
end
function R._transitionCurvesForTest(mix,style)return transitionCurves(mix,style)end
function R._findTrackIndexForTest(catalog,track) return findTrackIndex(catalog,track) end
function R._activeCatalogForTest(choice) return activeCatalog(choice or "shuffle") end
function R._baseCatalogForTest() return baseBuiltins() end
function R._journeyTargetForTest(pos,total) return journeyTarget(pos,total) end
function R._journeyChapterForTest(pos,total) return journeyChapter(pos,total) end
function R.currentSetChapter() return R._setChapter,CHAPTER_LABEL[R._setChapter] or tostring(R._setChapter),R._setIntensity,R._setPosition,R._setTotal end
function R._genreMatchForTest(track,focus) return genreMatch(track,focus) end
return R
