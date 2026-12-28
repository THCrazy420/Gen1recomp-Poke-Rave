-- Poke Rave 1.1.31 instrument/event analysis generated offline from exact Festival 50 masters.
-- 50 Hz, 13 unsigned-byte channels. Runtime does no FFT/DSP.
local V=...
local I={rate=50,channels=13,order={"kick","bass","snare","hat","lead","vocal","riser","impact","fill","drop","pan","melody","density"},tracks={}}
I.tracks['festival50/a_road_to_elsewhere.ogg']={offset=1138826,count=7254,duration=145.110204}
I.tracks['festival50/acid_edm.ogg']={offset=2052804,count=5686,duration=113.763265}
I.tracks['festival50/aggressive_cyberpunk_techno.ogg']={offset=5670782,count=7527,duration=150.576009}
I.tracks['festival50/amaranta_edm.ogg']={offset=4134832,count=13400,duration=268.032018}
I.tracks['festival50/ashika_edm.ogg']={offset=2250365,count=9376,duration=187.560000}
I.tracks['festival50/aurectheme_electro_house.ogg']={offset=1545102,count=7688,duration=153.792018}
I.tracks['festival50/aurectheme_electro_swing.ogg']={offset=3595904,count=8297,duration=165.984036}
I.tracks['festival50/bigroom_festival_edm.ogg']={offset=4309032,count=10502,duration=210.076735}
I.tracks['festival50/bones_dance.ogg']={offset=3484793,count=8547,duration=170.971429}
I.tracks['festival50/celtic_edm.ogg']={offset=2518373,count=8291,duration=165.864036}
I.tracks['festival50/charming_phonk.ogg']={offset=5044832,count=7875,duration=157.536009}
I.tracks['festival50/club_house.ogg']={offset=1645046,count=7246,duration=144.960000}
I.tracks['festival50/come_alive.ogg']={offset=769132,count=8973,duration=179.487347}
I.tracks['festival50/cyber_gaming_pulse.ogg']={offset=0,count=10730,duration=214.632018}
I.tracks['festival50/dark_engine.ogg']={offset=4969042,count=5830,duration=116.633469}
I.tracks['festival50/djdoblina_hardstyle.ogg']={offset=4005235,count=9969,duration=199.418776}
I.tracks['festival50/dubstep_music.ogg']={offset=3703765,count=4307,duration=86.177959}
I.tracks['festival50/edm_club_music.ogg']={offset=3001960,count=9044,duration=180.924082}
I.tracks['festival50/edm_gaming_music.ogg']={offset=3119532,count=8036,duration=160.752018}
I.tracks['festival50/electro_swing_party.ogg']={offset=3366246,count=9119,duration=182.424036}
I.tracks['festival50/epic_drum_and_bass.ogg']={offset=1739244,count=7271,duration=145.449796}
I.tracks['festival50/epic_fast_bitwise_edm.ogg']={offset=2626156,count=10250,duration=205.032018}
I.tracks['festival50/falling_into_you.ogg']={offset=3224000,count=10942,duration=218.880000}
I.tracks['festival50/feel_the_energy.ogg']={offset=139490,count=6667,duration=133.381224}
I.tracks['festival50/forever_trance_vibes.ogg']={offset=2126722,count=9511,duration=190.249796}
I.tracks['festival50/friday_vibes_hardstyle.ogg']={offset=3855527,count=11516,duration=230.347755}
I.tracks['festival50/hard_industrial_techno_pulse.ogg']={offset=4533061,count=8181,duration=163.656009}
I.tracks['festival50/high_energy_dance_fitness.ogg']={offset=703950,count=5014,duration=100.320000}
I.tracks['festival50/high_energy_edm_synthesizer.ogg']={offset=1005615,count=10247,duration=204.984036}
I.tracks['festival50/high_energy_rock_edm.ogg']={offset=226161,count=7199,duration=144.024036}
I.tracks['festival50/i_will_take_you_to_the_moon.ogg']={offset=4846712,count=9410,duration=188.238367}
I.tracks['festival50/ibiza_nights.ogg']={offset=564226,count=10748,duration=214.987755}
I.tracks['festival50/inferno_rave.ogg']={offset=5525403,count=11183,duration=223.704036}
I.tracks['festival50/iron_velocity.ogg']={offset=5396755,count=9896,duration=197.952018}
I.tracks['festival50/lightning_over_the_city.ogg']={offset=390364,count=13374,duration=267.520000}
I.tracks['festival50/melodic_symbiose.ogg']={offset=4639414,count=15946,duration=318.955102}
I.tracks['festival50/miami_beach_edm.ogg']={offset=4445558,count=6731,duration=134.661224}
I.tracks['festival50/neon_overdrive.ogg']={offset=885781,count=9218,duration=184.392018}
I.tracks['festival50/neon_skies.ogg']={offset=2759406,count=9215,duration=184.344036}
I.tracks['festival50/nightclub_vibe.ogg']={offset=1233128,count=7228,duration=144.600000}
I.tracks['festival50/party_music.ogg']={offset=1473316,count=5522,duration=110.472018}
I.tracks['festival50/punchy_kicks.ogg']={offset=319748,count=5432,duration=108.672018}
I.tracks['festival50/rawphoric_hardstyle.ogg']={offset=3759756,count=7367,duration=147.384036}
I.tracks['festival50/runaway_lights.ogg']={offset=2879201,count=9443,duration=188.904036}
I.tracks['festival50/swinging_electro_swing.ogg']={offset=5147207,count=7324,duration=146.520816}
I.tracks['festival50/techno_warehouse.ogg']={offset=5242419,count=11872,duration=237.480000}
I.tracks['festival50/the_sitar_drop.ogg']={offset=1327092,count=11248,duration=225.000000}
I.tracks['festival50/trance_euphoria.ogg']={offset=1913990,count=10678,duration=213.600000}
I.tracks['festival50/vibe_song.ogg']={offset=1833767,count=6171,duration=123.454694}
I.tracks['festival50/we_own_the_night.ogg']={offset=2372253,count=11240,duration=224.832018}
-- Pass1162. Offline slices are exact ranges from the original bank.
-- Never concatenate user filenames into paths or write an analysis cache.
local unpackAny=table.unpack or unpack
local original="assets/data/rave_instrument_analysis.bin"
local prefix="assets/data/stream10/instrument/"
local index={
  ["festival50/cyber_gaming_pulse.ogg"]={0,10730,"f707015e25e2c4d8fc933250761bc7f85e25e2ff91afbf5dfaadcd5dff73edf6"},
  ["festival50/feel_the_energy.ogg"]={139490,6667,"73809ae996a8e719eadea0df265cf2cddddc694eb194a037ec8b7f281731f3b3"},
  ["festival50/high_energy_rock_edm.ogg"]={226161,7199,"bb43bd4e86914157b98202e649d44552458eea1ffaf6ab74be84391df192b0b8"},
  ["festival50/punchy_kicks.ogg"]={319748,5432,"d2a12ef23a0f86426e43a25cc87e28b5c2dc5099b26b6a2551c1fedd7927accf"},
  ["festival50/lightning_over_the_city.ogg"]={390364,13374,"5140ca09a28a13918d85ef4e301e80d9dc1b3df8c893b9b91ce3639374acad86"},
  ["festival50/ibiza_nights.ogg"]={564226,10748,"180a2205feca74c4c3e24021f549304a38b001dd6de568bbf32d627596cdaecf"},
  ["festival50/high_energy_dance_fitness.ogg"]={703950,5014,"5f25c79876d4f3ee67ce91a30082248f66be8d7ae2d8bef45e044696b947d3b9"},
  ["festival50/come_alive.ogg"]={769132,8973,"57435a10f0b39013bc310624f7deaef1b57066820e7d5e237edef52e6f52d528"},
  ["festival50/neon_overdrive.ogg"]={885781,9218,"34b28d034d393160bf010e9c8c77481cebf72b3c6bb34d3aa81de4724eac615b"},
  ["festival50/high_energy_edm_synthesizer.ogg"]={1005615,10247,"375f8f937da3ba0f1fdc6ea7f9a83a4c97c18e22e4bc7fc008203cd43eaba6ea"},
  ["festival50/a_road_to_elsewhere.ogg"]={1138826,7254,"2baa2fc953695a021ef354a84d540c713b79bf600bcd35d373e248959ef03d3a"},
  ["festival50/nightclub_vibe.ogg"]={1233128,7228,"b4de3e0aba82acf56de1e1afcf4f7e1d28202a814689900e57a7d2a03b806e15"},
  ["festival50/the_sitar_drop.ogg"]={1327092,11248,"e0bdf32a751b7e8353bf85cfe870a1730c105b5b228f0b18c5090e0f596cb7f2"},
  ["festival50/party_music.ogg"]={1473316,5522,"1dc23414e98927ab2ad91791ea5f7536b07bcb3653c7bb9bf974b69d74bc4457"},
  ["festival50/aurectheme_electro_house.ogg"]={1545102,7688,"5509a6f80f436538d8f84995dee7ca5d1d66cfd7a3e5e74009b8ebab813932be"},
  ["festival50/club_house.ogg"]={1645046,7246,"8964d4eb218c94fbfc4b16e3c2274dce270e60bbb72afd2a27c2e962c89db571"},
  ["festival50/epic_drum_and_bass.ogg"]={1739244,7271,"7d561c61f2b683541c46d425e1cf483195b48291ea2c83e3900f62cca40f7c41"},
  ["festival50/vibe_song.ogg"]={1833767,6171,"2810b2b7d97bae42e6cfbd75130d0ee7a1a938a3b7773fb0ff598f249a4d0821"},
  ["festival50/trance_euphoria.ogg"]={1913990,10678,"33f06470fd6d532fbafce18e06df52f53523e56f74ce225711ced45114c879a6"},
  ["festival50/acid_edm.ogg"]={2052804,5686,"dda3346a2c5824f8e45b61fabc0ea69dd09dbb2e819f577d19f856bba339a222"},
  ["festival50/forever_trance_vibes.ogg"]={2126722,9511,"d7abafbdce8d1d6e75a1078af3a4da869ef356cf26aae0432d20b6b3afbea5ed"},
  ["festival50/ashika_edm.ogg"]={2250365,9376,"4bf27f932acad5617dea7501ee8ff70bef1f66692d5c1e343d59b18de16f09a7"},
  ["festival50/we_own_the_night.ogg"]={2372253,11240,"4aac9552b8374c2bc59f5607fed9ce35ff85c6a0ce99e961eaecabd3b3b2d5be"},
  ["festival50/celtic_edm.ogg"]={2518373,8291,"15796524f401b6e198e7ced36cd8f912260b80bd29b6e186168b9b17b1f21995"},
  ["festival50/epic_fast_bitwise_edm.ogg"]={2626156,10250,"7d22c6c7a08148299a5060465fe043be5f116ef4e574e734b890341ed5979c9a"},
  ["festival50/neon_skies.ogg"]={2759406,9215,"57ee85288077c8f062f931a224dabe8ad7fff57f3f3b065fc0893185c1a0b82a"},
  ["festival50/runaway_lights.ogg"]={2879201,9443,"a8d422568dbbc128c5fcf60ebea61de8e65e63f277c22254651bf0552b2dc7b7"},
  ["festival50/edm_club_music.ogg"]={3001960,9044,"e92a8835ac544461a1c4657ed5f89870f0a7475e7469784dfdb49cb4577d8663"},
  ["festival50/edm_gaming_music.ogg"]={3119532,8036,"902767110ab7736a2fdfb71832e593272ee94af14413a802a0c941088e57e68e"},
  ["festival50/falling_into_you.ogg"]={3224000,10942,"7f6acdedc5869e7d4f6defddc60378e318d12a77554f51ff4d91e3153f1d2bd0"},
  ["festival50/electro_swing_party.ogg"]={3366246,9119,"8b4fe07aab41be3b1920de34656626657ffda41d9d26e266a60f4c7fdf7b0cb8"},
  ["festival50/bones_dance.ogg"]={3484793,8547,"11d45cf324e3650e450e53980dc7f4fb9216371146ec8d8b979c0cbc725dd8c8"},
  ["festival50/aurectheme_electro_swing.ogg"]={3595904,8297,"72804616265b27282e99871b6b59c8067f8dc96b7c6172c020e67a72c958bd96"},
  ["festival50/dubstep_music.ogg"]={3703765,4307,"82c82d40e54c9ce688b0e6af087c5207ae443d2555af54f6f5efe368065b3a7b"},
  ["festival50/rawphoric_hardstyle.ogg"]={3759756,7367,"d56ae7f82036b14033014c492f8f52474395fdb3b6099ba08dc90793ede06485"},
  ["festival50/friday_vibes_hardstyle.ogg"]={3855527,11516,"e266f0eb28dc7f7aefc36094409d1cc73d71fe233e860e43d421d3b7b04ec60e"},
  ["festival50/djdoblina_hardstyle.ogg"]={4005235,9969,"9614d6ae2fa30883c77c19da752b212cb3447d3536f6af8b79771f24ad89c8a8"},
  ["festival50/amaranta_edm.ogg"]={4134832,13400,"677d1c5294c0a9b4c0f833ab4c50e4f129f744f1e4ffcabbf68b4035e5cae77b"},
  ["festival50/bigroom_festival_edm.ogg"]={4309032,10502,"a0fe9fb28367b06f200fa04bfbca813dc85a7a1e5afe33f6c704727de384cb34"},
  ["festival50/miami_beach_edm.ogg"]={4445558,6731,"549d5ca4615a70d3974f287cf0f23a891b13f004bca510ae4d2acb03688d22c9"},
  ["festival50/hard_industrial_techno_pulse.ogg"]={4533061,8181,"dc5f3720ecda69bd531cfe5f349217d9f7abc5af0d696550c6bdaf436ab3487b"},
  ["festival50/melodic_symbiose.ogg"]={4639414,15946,"cae2188ccc96d07067a48e8d41bcdacd2d9cc1fcec616b6c7d43ea2ee94c5586"},
  ["festival50/i_will_take_you_to_the_moon.ogg"]={4846712,9410,"59b2c8b335166c137b25b0c6b9b3c2f20b723a43b1cbfda865890354964d7fb0"},
  ["festival50/dark_engine.ogg"]={4969042,5830,"ee98e8db0772e9784ff508faecb27180480c02f99c45c82064ef3d8581c3e400"},
  ["festival50/charming_phonk.ogg"]={5044832,7875,"4c10f3bf9d6ca7b9a94e89e9222f185707b4ff91d850d07dcdd2666960828541"},
  ["festival50/swinging_electro_swing.ogg"]={5147207,7324,"a662e5775d7324c0ed8a7f40b0f8f1333224197c25eb44d79dcd95138727cf7a"},
  ["festival50/techno_warehouse.ogg"]={5242419,11872,"cf90d3df548190ca829ec6c493b07101a938b10933b620dcab75511738b20c13"},
  ["festival50/iron_velocity.ogg"]={5396755,9896,"a48170f4d510128d5c79009fda30adb89ed1b956e3f01d5bc63cf11b898ddfed"},
  ["festival50/inferno_rave.ogg"]={5525403,11183,"dd2a1fa61c8a91195e444865939d2a53ee1b802508a0fe31ad792c4e121ed80b"},
  ["festival50/aggressive_cyberpunk_techno.ogg"]={5670782,7527,"e3a4e7245211002351337ed8248367f0fb6988116c85d2e69cb3e9d252e71e3f"},
}
local current,bytes,previous,other,bank
local function slice(file,row)
  local meta=index[file]
  if not meta or row.offset~=meta[1] or row.count~=meta[2] then return end
  local mod=V and V.mod
  local data=love and love.data
  if not (mod and data and data.hash and data.encode) then return end
  local path=prefix..meta[1]..".bin"
  local length=meta[2]*13
  if mod.info then
    local source=mod:info(original)
    if not source or source.size~=5768633 then return end
    local info=mod:info(path)
    if not info or info.size~=length then return end
  end
  local raw=mod:read(path)
  if type(raw)=="string" and #raw==length and
      data.encode("string","hex",data.hash("sha256",raw))==meta[3] then return raw end
end
local function packed()
  return V.mod:read(original)
end
local function data(file,row)
  if not row then return nil end
  if bank~=nil then return bank or nil,row.offset end
  if file==current then return bytes,0 end
  if file==previous then
    current,bytes,previous,other=previous,other,current,bytes
    return bytes,0
  end
  local ok,chunk=pcall(slice,file,row)
  if ok and chunk then
    current,bytes,previous,other=file,chunk,current,bytes
    return chunk,0
  end
  -- The original packed path also supports legacy installs and isolated
  -- tests without love.data. Avoid repeated reads after a failed load.
  local read,raw=pcall(packed)
  current,bytes,previous,other=nil,nil,nil,nil
  bank=read and type(raw)=="string" and #raw>0 and raw or false
  return bank or nil,row.offset
end
-- No table escapes this module. Each read fills all channels before unpack.
local out={}
function I.at(file,t)
  file=tostring(file or "")
  local row=I.tracks[file]
  local d,offset=data(file,row)
  if not d then return nil end
  local p=math.max(0,tonumber(t) or 0)*I.rate+1
  local i=math.max(1,math.min(row.count,math.floor(p)))
  local j=math.min(row.count,i+1)
  local f=p-math.floor(p)
  local base,base2=offset+(i-1)*I.channels,offset+(j-1)*I.channels
  for k=1,I.channels do
    local a=d:byte(base+k) or 0
    local b=d:byte(base2+k) or a
    out[k]=(a*(1-f)+b*f)/255
  end
  return unpackAny(out,1,I.channels)
end
function I.available(file) return I.tracks[tostring(file or "")]~=nil end
return I
