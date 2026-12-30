-- Poke Rave 2.0 -- venue classification and choreography layout hints.
local V=...
local W={}
local function lower(v)return tostring(v or""):lower()end
local function has(s,... )for i=1,select('#',...)do if s:find(lower(select(i,...)),1,true)then return true end end;return false end
local L={
 dense_town={horizontal=.72,vertical=1.18,symmetry=.72,environment=1.25,fog=.90,water=.30,scale=.82,roles={"uplight","moving_spot","beam","accent"}},
 town_plaza={horizontal=1.08,vertical=1.05,symmetry=1.20,environment=1.16,fog=.94,water=.35,scale=1.08,roles={"beam","wash","moving_spot","uplight","laser"}},
 open_route={horizontal=1.36,vertical=.94,symmetry=.82,environment=.92,fog=.86,water=.32,scale=1.20,roles={"searchlight","beam","laser","floor","wash"}},
 open_field={horizontal=1.48,vertical=.90,symmetry=.92,environment=.88,fog=.82,water=.30,scale=1.28,roles={"searchlight","beam","laser","floor"}},
 forest={horizontal=.72,vertical=1.38,symmetry=.62,environment=1.34,fog=1.20,water=.28,scale=.88,roles={"moving_spot","uplight","beam","wash","accent"}},
 shoreline={horizontal=1.30,vertical=.86,symmetry=.86,environment=1.06,fog=1.04,water=1.45,scale=1.16,roles={"searchlight","beam","wash","laser","floor"}},
 water={horizontal=1.42,vertical=.82,symmetry=.92,environment=1.02,fog=1.06,water=1.65,scale=1.20,roles={"searchlight","beam","laser","wash"}},
 pokemon_center={horizontal=.72,vertical=1.05,symmetry=1.12,environment=1.20,fog=.54,water=.10,scale=.72,roles={"wash","accent","uplight","moving_spot"}},
 gym={horizontal=1.02,vertical=1.06,symmetry=1.28,environment=1.16,fog=.78,water=.10,scale=.96,roles={"beam","moving_spot","wash","laser"}},
 stadium={horizontal=1.34,vertical=1.20,symmetry=1.45,environment=1.24,fog=1.05,water=.10,scale=1.35,roles={"beam","searchlight","laser","wash","strobe","blinder"}},
 bridge={horizontal=1.34,vertical=.94,symmetry=1.15,environment=.98,fog=1.02,water=1.16,scale=1.08,roles={"beam","searchlight","laser","floor"}},
 mountain={horizontal=1.32,vertical=1.09,symmetry=.89,environment=1.18,fog=.90,water=.18,scale=1.12,roles={"searchlight","moving_spot","laser","wash"}},
 cave={horizontal=.68,vertical=1.12,symmetry=.58,environment=1.30,fog=.96,water=.28,scale=.76,roles={"uplight","accent","moving_spot","wash"}},
 generic_indoor={horizontal=.66,vertical=.82,symmetry=.92,environment=1.12,fog=.40,water=.05,scale=.68,roles={"wash","accent","moving_spot","uplight"}},
 battle={horizontal=.92,vertical=1.08,symmetry=1.35,environment=1.15,fog=.70,water=.15,scale=.92,roles={"beam","wash","moving_spot","uplight","accent"}},
}
function W.classify(scene)
  scene=scene or{};local text=table.concat({lower(scene.mapId),lower(scene.mapName),lower(scene.environment),lower(scene.area),lower(scene.biome),lower(scene.locationName)}," ")
  local kind,confidence,reason
  -- battleOpaque describes HOW an already-identified battle is composited.
  -- Scene initializes that flag true as a fail-closed default even in the
  -- overworld, so it can never be used as independent evidence that a battle
  -- exists. Live Yellow exposed this as Red's House being programmed with a
  -- battle rig. The visible mode is the authoritative presentation state.
  if lower(scene.visible)=="battle" then kind,confidence,reason="battle",1,"battle presentation"
  elseif has(text,"stadium","colosseum","coliseum")then kind,confidence,reason="stadium",.95,"stadium metadata"
  elseif has(text,"gym")then kind,confidence,reason="gym",.94,"gym metadata"
  elseif has(text,"pokémon center","pokemon center","pokecenter","poke center")then kind,confidence,reason="pokemon_center",.95,"center metadata"
  elseif has(text,"bridge")then kind,confidence,reason="bridge",.90,"bridge metadata"
  elseif has(text,"forest","woods","grove")then kind,confidence,reason="forest",.90,"forest metadata"
  elseif has(text,"shore","beach","coast","harbor","harbour")then kind,confidence,reason="shoreline",.90,"shore metadata"
  elseif has(text,"ocean","sea","lake","water")then kind,confidence,reason="water",.82,"water metadata"
  elseif has(text,"cave","tunnel","rock tunnel")then kind,confidence,reason="cave",.90,"cave metadata"
  elseif scene.indoors==true or scene.outdoor==false then kind,confidence,reason="generic_indoor",.72,"indoor host flag"
  elseif has(text,"summit","mountain","peak","mountaintop","ridge trail")then kind,confidence,reason="mountain",.83,"outdoor highland metadata"
  elseif scene.isTown==true then
    if has(text,"plaza","square","market","park")then kind,confidence,reason="town_plaza",.86,"town open-space metadata"else kind,confidence,reason="dense_town",.76,"town host flag"end
  elseif has(text,"route","road","path")then kind,confidence,reason="open_route",.78,"route metadata"
  else kind,confidence,reason="open_field",.46,"outdoor fallback"end
  local base=L[kind]or L.open_field;local layout={};for k,v in pairs(base)do if k=="roles"then local r={};for i,x in ipairs(v)do r[i]=x end;layout.roles=r else layout[k]=v end end
  return{kind=kind,confidence=confidence,reason=reason,layout=layout}
end
function W.layout(kind)return L[kind]or L.open_field end
return W
