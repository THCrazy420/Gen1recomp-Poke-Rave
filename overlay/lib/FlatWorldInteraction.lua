local V = ...

-- Flat-world interaction field.
--
-- Weather FX does not have mountain terrain. What matters in this voxel world
-- is the 2D footprint of roofs/buildings/trees/water/open ground. This module
-- observes the live voxel render state and cheaply classifies those footprints
-- so weather systems can share one answer about shelter and water without
-- building another world grid.
local F = {}

local TILE = 16
local SUBTILE = 8
local regions = {}
local regionCount = 0
local shapeCache = setmetatable({}, {__mode="k"})
local sampleCache = setmetatable({}, {__mode="k"})
local READY = false
local ZERO = {class="open",water=false,solid=false,canopy=false,roof=false,shelter=0,drag=1,groundY=0,built=0,canopyFraction=0,waterFraction=0,openFraction=1,windShadow=0,windExposure=1,humidityBias=0,tempBias=0,fogAffinity=0}

local SOLID = {
  wall=true,building=true,house=true,roof=true,raised=true,block=true,
  sign=true,signpost=true,post=true,billboard=true,prop=true,
}
local CANOPY = {tree=true,canopy=true,bush=true,shrub=true,stump=true,planter=true}

local function mapDims(map)
  if not map then return 0,0 end
  local w,h=tonumber(map.widthCells),tonumber(map.heightCells)
  if (not w or w<=0) and map.def then local q=tonumber(map.def.width); if q and q>0 then w=q*2 end end
  if (not h or h<=0) and map.def then local q=tonumber(map.def.height); if q and q>0 then h=q*2 end end
  return math.max(0,math.floor(w or 0)),math.max(0,math.floor(h or 0))
end

local function clearRegion(r)
  r.cell = {}
  r.builtLightCells = nil
  -- Static footprint/shelter profiles are derived only from the same cached
  -- voxel cell descriptors above. Drop them whenever that descriptor cache is
  -- invalidated so there is one exact terrain authority.
  sampleCache[r] = nil
end

local function addRegion(map,ox,oz,TS,VS)
  local w,h=mapDims(map); if not map or w<=0 or h<=0 then return end
  regionCount=regionCount+1
  local r=regions[regionCount]
  if not r then r={cell={}}; regions[regionCount]=r end
  -- Rebuild geometry when the host TileShape authority becomes available or
  -- changes. A prior null/compatibility observation must never poison the
  -- world-space surface cache for the whole map lifetime.
  local shapeChanged=(r.TS~=TS)
  if r.map~=map or r.w~=w or r.h~=h or shapeChanged then clearRegion(r) end
  r.map,r.ox,r.oz,r.w,r.h,r.VS,r.TS=map,tonumber(ox) or 0,tonumber(oz) or 0,w,h,VS,TS
  if shapeChanged then shapeCache[map]=nil end
  local shapes=shapeCache[map]
  if shapes==nil and TS and type(TS.forMap)=="function" then
    local ok,v=pcall(TS.forMap,map); shapes=(ok and type(v)=="table") and v or false; shapeCache[map]=shapes
  end
  r.shapes=shapes~=false and shapes or nil
end

function F.observeVoxel(state, voxelScene, tileShape)
  if type(state)~="table" or not state.map then F.invalidate(); return false end
  local old=regionCount; regionCount=0
  addRegion(state.map,0,0,tileShape,voxelScene)
  for _,nb in ipairs(state.neighbors or {}) do
    if nb and nb.map then addRegion(nb.map,nb.ox or 0,nb.oy or nb.oz or 0,tileShape,voxelScene) end
  end
  for i=old,regionCount+1,-1 do regions[i]=nil end
  READY=regionCount>0
  return READY
end

local function regionAt(x,z)
  for i=1,regionCount do
    local r=regions[i]; local lx,lz=x-r.ox,z-r.oz
    if lx>=0 and lz>=0 and lx<r.w*TILE and lz<r.h*TILE then
      return r,math.floor(lx/TILE),math.floor(lz/TILE)
    end
  end
end

local function shapeText(shape)
  if type(shape)~="table" then return "" end
  -- Pass1099: identical byte sequence, no temporary five-element table on
  -- every optical surface query. Keep dynamic shape resolution and fields live.
  return (tostring(shape.class or "").." "..tostring(shape.kind or "").." "..
    tostring(shape.art or "").." "..tostring(shape.name or "").." "..tostring(shape.tag or "")):lower()
end

local function cellInfo(r,cx,cz)
  if not r or cx<0 or cz<0 or cx>=r.w or cz>=r.h then return nil end
  local k=cx*(r.h+1)+cz+1; local got=r.cell[k]; if got then return got end
  local water=false
  if type(r.map.isWaterCell)=="function" then local ok,v=pcall(r.map.isWaterCell,r.map,cx,cz); water=ok and v==true end
  local shape=nil
  if r.shapes then
    -- Pass329: Battle Art Gen II identifies the physical 16x16 cell by a
    -- collision class, not by a tile index. These integer namespaces overlap;
    -- using shape[t] in Crystal can report visible TREE WALLS as open ground.
    -- The host renderer owns the collision -> voxel-shape table `coll`.
    if type(r.shapes.coll)=="table" and type(r.map.cellTile)=="function" then
      local ok,c=pcall(r.map.cellTile,r.map,cx,cz)
      if ok then shape=r.shapes.coll[c] end
    end
    -- Match the actual Battle Art resolver for an otherwise unclassified
    -- cell. Never use the collision number as a fallback tile ID in Gen II.
    if not shape and r.TS and type(r.TS.at)=="function"
        and type(r.map.tileAt)=="function" then
      local tx,tz=cx*2,cz*2
      local ok,t=pcall(r.map.tileAt,r.map,tx,tz)
      if ok then
        local resolved,s=pcall(r.TS.at,r.map,r.shapes,t,tx,tz)
        if resolved and type(s)=="table" then shape=s end
      end
    end
    if not shape and type(r.shapes.coll)~="table" and type(r.map.cellTile)=="function" then
      local ok,t=pcall(r.map.cellTile,r.map,cx,cz)
      if ok then shape=r.shapes[t] end
    end
  end
  local class=tostring(type(shape)=="table" and (shape.class or shape.kind) or "open"):lower()
  local art=tostring(type(shape)=="table" and shape.art or ""):lower()
  local text=shapeText(shape)
  if class=="water" or art=="water" or text:find("water",1,true) then water=true end
  local canopy=CANOPY[class] or text:find("tree",1,true)~=nil or text:find("canopy",1,true)~=nil or text:find("bush",1,true)~=nil
  local roof=class=="roof" or text:find("roof",1,true)~=nil or text:find("building",1,true)~=nil or text:find("house",1,true)~=nil
  local h=type(shape)=="table" and tonumber(shape.h) or 0
  -- Tall trees/canopies have height, but they are permeable shelter rather
  -- than buildings. Do not let the generic height fallback classify them as
  -- solid roofs, or forests become acoustically/weather-sealed rooms.
  local solid=(not water) and (not canopy) and (SOLID[class] or roof or (h and h>1.5)) or false
  local gy=0
  if r.VS and type(r.VS.groundAt)=="function" then local ok,v=pcall(r.VS.groundAt,r.map,cx,cz); if ok and type(v)=="number" then gy=v end end
  -- Light pollution follows actual building/roof footprint, not every raised
  -- solid. Gen-1 cliffs/ledges are solid weather obstacles but must not behave
  -- like electrically lit buildings in the constellation dimmer. Door/warp
  -- metadata remains a second source in BuildingLight for building styles whose
  -- tileset semantics do not expose a roof class.
  local builtLight=roof or class=="building" or class=="house"
  got={class=water and "water" or (canopy and "canopy" or (roof and "roof" or (solid and "solid" or class))),water=water,solid=solid,canopy=canopy,roof=roof,builtLight=builtLight,groundY=gy,shapeHeight=tonumber(h) or 0}
  r.cell[k]=got; return got
end

local function rawAt(x,z)
  local r,cx,cz=regionAt(x,z); if not r then return nil end
  return cellInfo(r,cx,cz),r,cx,cz
end

local function footprintFractions(r,cx,cz)
  local seen,built,canopy,water=0,0,0,0
  -- Five-by-five is still only 25 cached cell lookups and gives towns, forests
  -- and shorelines a footprint large enough to matter without creating a new
  -- simulation grid. This is intentionally horizontal: the game has no
  -- mountain/orographic weather.
  for dz=-2,2 do for dx=-2,2 do
    local q=cellInfo(r,cx+dx,cz+dz)
    if q then
      seen=seen+1
      if q.solid or q.roof then built=built+1 end
      if q.canopy then canopy=canopy+1 end
      if q.water then water=water+1 end
    end
  end end
  if seen<=0 then return 0,0,0,1 end
  local bf,cf,wf=built/seen,canopy/seen,water/seen
  return bf,cf,wf,math.max(0,1-math.min(1,bf+cf+wf))
end

-- Static half of sampleAt(). 8.1.47 caches this once per stable voxel cell.
-- Previously every WindFlow/Hydrology sample rescanned the same 3x3 and 5x5
-- neighbourhood even though map geometry had not changed. Directional wind
-- shadow remains live below, so the output is byte-for-formula identical while
-- the expensive footprint classification becomes O(1) after first touch.
local function staticProfile(r,cx,cz)
  if not r or cx<0 or cz<0 or cx>=r.w or cz>=r.h then return nil end
  local cache=sampleCache[r]
  if not cache then cache={}; sampleCache[r]=cache end
  local k=cx*(r.h+1)+cz+1
  local got=cache[k]
  if got then return got end
  local c=cellInfo(r,cx,cz)
  if not c then return nil end
  local neighbours,solidN,canopyN=0,0,0
  for dz=-1,1 do for dx=-1,1 do
    if dx~=0 or dz~=0 then
      local q=cellInfo(r,cx+dx,cz+dz)
      if q then
        neighbours=neighbours+1
        if q.solid then solidN=solidN+1 end
        if q.canopy then canopyN=canopyN+1 end
      end
    end
  end end
  local shelter=0
  if c.solid or c.roof then shelter=.96
  elseif c.canopy then shelter=.62
  elseif neighbours>0 then shelter=math.min(.72,solidN/neighbours*.62+canopyN/neighbours*.28) end
  local builtF,canopyF,waterF,openF=footprintFractions(r,cx,cz)
  got={cell=c,baseShelter=shelter,built=builtF,canopy=canopyF,water=waterF,open=openF}
  cache[k]=got
  return got
end

local function directionalShadow(r,cx,cz,windX,windZ)
  windX,windZ=tonumber(windX) or 0,tonumber(windZ) or 0
  local l=math.sqrt(windX*windX+windZ*windZ)
  if l<1e-5 then return 0 end
  -- Weather travels WITH the wind, therefore shelter is upwind of the sample.
  local ux,uz=-windX/l,-windZ/l
  local shadow=0
  for step=1,4 do
    local sx=math.floor(cx+ux*step+0.5)
    local sz=math.floor(cz+uz*step+0.5)
    local q=cellInfo(r,sx,sz)
    if q then
      local w=(5-step)/4
      if q.solid or q.roof then shadow=math.max(shadow,.38+.50*w)
      elseif q.canopy then shadow=math.max(shadow,.20+.34*w) end
    end
  end
  return math.min(.94,shadow)
end

function F.sampleAt(x,z,out,windX,windZ)
  x,z=tonumber(x) or 0,tonumber(z) or 0; out=out or {}
  local r,cx,cz=regionAt(x,z)
  local p=staticProfile(r,cx,cz)
  if not p then for k,v in pairs(ZERO) do out[k]=v end; return out end
  local c=p.cell
  local windShadow=directionalShadow(r,cx,cz,windX,windZ)
  local shelter=math.max(p.baseShelter,windShadow*.82)
  local builtF,canopyF,waterF,openF=p.built,p.canopy,p.water,p.open
  local drag=c.water and 1.08 or math.max(.18,1-shelter*.76)
  local windExposure=math.max(.05,math.min(1.18,openF*1.08+waterF*1.12+(1-windShadow)*.18-shelter*.22))
  out.class,out.water,out.solid,out.canopy,out.roof=c.class,c.water,c.solid,c.canopy,c.roof
  out.shelter,out.drag,out.groundY=shelter,drag,c.groundY or 0
  out.built,out.canopyFraction,out.waterFraction,out.openFraction=builtF,canopyF,waterF,openF
  out.windShadow,out.windExposure=windShadow,windExposure
  -- Small bounded physical biases for the microclimate layer. Town footprints
  -- retain heat; canopy cools/humidifies; water humidifies and encourages fog.
  out.tempBias=builtF*1.35-canopyF*1.65-waterF*.55
  out.humidityBias=waterF*.18+canopyF*.12-builtF*.035
  out.fogAffinity=math.min(1,waterF*.92+canopyF*.28+shelter*.12)
  return out
end

function F.directionalShelter(x,z,windX,windZ)
  local r,cx,cz=regionAt(tonumber(x) or 0,tonumber(z) or 0)
  if not r then return 0 end
  return directionalShadow(r,cx,cz,windX,windZ)
end

function F.exposureAt(x,z)
  local c=rawAt(tonumber(x) or 0,tonumber(z) or 0)
  if not c then return 1 end
  if c.roof or c.solid then return .04 end
  if c.canopy then return .42 end
  return 1
end

local function builtLightCells(r)
  if not r then return nil end
  if r.builtLightCells then return r.builtLightCells end
  local out={}
  -- Build once per stable map/TileShape observation, then distance queries are
  -- O(number of building cells) rather than rescanning the map every frame.
  for cz=0,r.h-1 do
    for cx=0,r.w-1 do
      local q=cellInfo(r,cx,cz)
      if q and q.builtLight then
        out[#out+1]={x=r.ox+(cx+.5)*TILE,z=r.oz+(cz+.5)*TILE}
      end
    end
  end
  r.builtLightCells=out
  return out
end

-- Distance in movement cells to the nearest *visible building footprint* in the
-- connected voxel neighborhood. This is intentionally separate from shelter:
-- trees, cliffs and other solid weather blockers do not emit town light.
function F.nearestBuiltDistance(x,z,maxCells)
  if not READY then return nil end
  x,z=tonumber(x) or 0,tonumber(z) or 0
  maxCells=math.max(1,tonumber(maxCells) or 48)
  local maxPx=maxCells*TILE;local best2=maxPx*maxPx
  local found=false
  for i=1,regionCount do
    local cells=builtLightCells(regions[i])
    for j=1,#cells do
      local q=cells[j];local dx,dz=q.x-x,q.z-z
      local d2=dx*dx+dz*dz
      if d2<best2 then best2=d2;found=true end
    end
  end
  if not found then return nil end
  return math.sqrt(best2)/TILE
end

-- Keep classification only. Neighboring rays and terrain transitions often
-- alternate several materials, so one previous entry thrashes. At most 16
-- plain string signatures, no shape/map/height/coordinate or resolver state.
-- The first field is a lookup hint only. Every field must match.
local materials,slots,cursor
local function recordMaterial(key)
  if not materials then materials,slots,cursor={},{},1 end
  local memo=materials[key]
  if memo then return memo end
  memo=slots[cursor]
  if memo then materials[memo.key]=nil
  else memo={};slots[cursor]=memo end
  cursor=cursor%16+1
  memo.key=key
  materials[key]=memo
  return memo
end
local function material601(shape,c)
  -- Table proxies can expose a changing value on every access. Keep
  -- the original access order for them and for non-string fields.
  local a,b,d,e,f,key,fallback
  if getmetatable(shape)==nil then
    a,b,d,e,f=shape.class,shape.kind,shape.art,shape.name,shape.tag
    if (not a or type(a)=='string') and (not b or type(b)=='string')
      and (not d or type(d)=='string') and (not e or type(e)=='string')
      and (not f or type(f)=='string') then
      key=a or b or d or e or f
      fallback=not (a or b) and c.class or nil
      local old=materials and materials[key]
      if old and old.a==a and old.b==b and old.d==d and old.e==e and
          old.f==f and old.fallback==fallback then
        return old.class,old.art,old.absent,old.water,old.canopy,old.roof
      end
    else a=nil;b=nil;d=nil;e=nil;f=nil end
  end
  local class=tostring(shape.class or shape.kind or c.class or "open"):lower()
  local art=tostring(shape.art or ""):lower()
  local text=shapeText(shape)
  local noOpticalSurface=(class=="void" or class=="invisible" or class=="hidden" or
     art=="none" or art=="hidden" or art=="invisible" or art=="void" or
     (art=="" and (class=="block" or class=="collision")))
  local water,canopy,roof
  if not noOpticalSurface then
    water=class=="water" or art=="water" or text:find("water",1,true)~=nil
    canopy=CANOPY[class] or text:find("tree",1,true)~=nil or text:find("canopy",1,true)~=nil or text:find("bush",1,true)~=nil
    roof=class=="roof" or text:find("roof",1,true)~=nil or text:find("building",1,true)~=nil or text:find("house",1,true)~=nil
  end
  -- Do not pin large labels from unrelated user content.
  if key and #(a or "")+#(b or "")+#(d or "")+#(e or "")+#(f or "")+#(fallback or "")<=192 then
    local memo=recordMaterial(key)
    memo.a,memo.b,memo.d,memo.e,memo.f,memo.fallback=a,b,d,e,f,fallback
    memo.class,memo.art,memo.absent=class,art,noOpticalSurface
    memo.water,memo.canopy,memo.roof=water,canopy,roof
  end
  return class,art,noOpticalSurface,water,canopy,roof
end

-- 1.1.29 fast presentation-only surface query. Laser collision needs the exact
-- voxel column that was already classified above, not sampleAt()'s 5x5 weather
-- neighbourhood. This path performs no wind/shelter scan and allocates nothing
-- when the caller supplies an output scratch table.
-- Presentation-accurate surface query for effects that must touch the visible
-- voxel mesh rather than the engine's 16x16 actor-collision support.  The Game
-- Boy collision model intentionally lets the bottom-left 8x8 tile define an
-- entire movement cell.  That is correct for actors, but it can leave an
-- invisible raised collision slab over one of the other three rendered tiles.
-- Lasers use this exact 8x8 TileShape answer so their endpoint lands on the
-- surface the player can actually see.
local column618,floor1181,standardSurface618={},{},nil
function F.visualSurfaceAt(x,z,out,mode618)
  x,z=tonumber(x) or 0,tonumber(z) or 0; out=out or {}
  local c,r,cx,cz=rawAt(x,z)
  if not c or not r then
    -- Only this exact world lookup can certify a missing region. No tile
    -- reader, renderer or custom surface provider may be skipped.
    if not r and mode618==column618 and F.surfaceAt==standardSurface618 then return nil,true end
    return F.surfaceAt(x,z,out)
  end
  local lx,lz=x-r.ox,z-r.oz
  local tx,tz=math.floor(lx/SUBTILE),math.floor(lz/SUBTILE)
  local tile=nil
  if type(r.map.tileAt)=="function" then local ok,v=pcall(r.map.tileAt,r.map,tx,tz);if ok then tile=v end end
  if tile==nil then return F.surfaceAt(x,z,out) end
  local shape=nil
  if r.shapes then
    if r.TS and type(r.TS.at)=="function" then local ok,v=pcall(r.TS.at,r.map,r.shapes,tile,tx,tz);if ok then shape=v end end
    if not shape then shape=r.shapes[tile] end
  end
  if type(shape)~="table" then return F.surfaceAt(x,z,out) end

  -- Pass522: height from gameplay collision alone is NOT a rendered solid.
  -- The mesher's TileShape (including Gen2 collision-class pins resolved by
  -- TileShape.at) is the only valid optical obstruction. No "invisible box".
  local class,art,noOpticalSurface,water,canopy,roof=material601(shape,c)
  if noOpticalSurface then
    if mode618==column618 then
      out.valid=false
      out.minX=r.ox+tx*SUBTILE;out.maxX=out.minX+SUBTILE
      out.minZ=r.oz+tz*SUBTILE;out.maxZ=out.minZ+SUBTILE
      return out
    end
    if mode618==floor1181 then return false,nil end
    out.valid=false;out.class="unrendered";out.water=false;out.solid=false;out.canopy=false;out.roof=false
    out.groundY=0;out.shapeHeight=0;out.projectableFacade=false;out.renderArt=art
    -- A non-rendered tile owns bounds, but no material or previous hit.
    -- Empty hidden-surface scratch rows often have none of these keys.
    -- Preserve writes through proxy tables with observable __newindex.
    if getmetatable(out)~=nil or out.renderClass~=nil or out.cellX~=nil
        or out.cellZ~=nil or out.tileX~=nil or out.tileZ~=nil
        or out.reflectivity~=nil or out.roughness~=nil then
      out.renderClass=nil;out.cellX=nil;out.cellZ=nil;out.tileX=nil;out.tileZ=nil
      out.reflectivity=nil;out.roughness=nil
    end
    out.minX=r.ox+tx*SUBTILE;out.maxX=out.minX+SUBTILE
    out.minZ=r.oz+tz*SUBTILE;out.maxZ=out.minZ+SUBTILE
    return out
  end
  local h=tonumber(shape.h)
  local solid=(not water) and (not canopy) and (SOLID[class] or roof or (h and h>1.5)) or false
  local gy,rayTread
  if art=="stair" and h then
    -- Structures.lua renders four real treads across the full 16px cell. Match
    -- those tread planes exactly instead of using the stair class's tall end.
    local cellX=lx-cx*TILE
    local steps=4;local run=TILE/steps;local rise=h/steps
    local east=(class=="stair_e" or class=="stair_down_e")
    local down=(class=="stair_down_e" or class=="stair_down_w")
    -- Use the same half-open tread interval for either orientation. The
    -- old subtractive epsilon shifted west-facing risers off their bounds.
    local tread=math.max(0,math.min(steps-1,math.floor(cellX/run)))
    rayTread=tread
    local i=east and tread or (steps-1-tread)
    gy=(down and -1 or 1)*(i+1)*rise
  elseif h~=nil then
    gy=h
  else
    gy=tonumber(c.groundY) or 0
  end

  -- The centerline tracer reads only bounds, top and contact material.
  -- Preserve live TileShape.at, height and half-open stair treads. Avoid
  -- writing projection, art, cell and tile descriptors at every crossing.
  if mode618==column618 then
    if rayTread then
      local run=TILE/4
      out.minX=r.ox+cx*TILE+rayTread*run;out.maxX=out.minX+run
    else
      out.minX=r.ox+tx*SUBTILE;out.maxX=out.minX+SUBTILE
    end
    out.minZ=r.oz+tz*SUBTILE;out.maxZ=out.minZ+SUBTILE
    out.valid=true;out.water=water;out.groundY=gy
    if water then out.class="water";out.reflectivity=.82;out.roughness=.18
    elseif canopy then out.class="canopy";out.reflectivity=.26;out.roughness=.88
    elseif roof then out.class="roof";out.reflectivity=.58;out.roughness=.55
    elseif solid then out.class="solid";out.reflectivity=.50;out.roughness=.64
    else out.class=class;out.reflectivity=.40;out.roughness=.78 end
    return out
  end

  -- Light-only floor admission needs just the visible material and height.
  -- Keep every live tile, conditional shape, fallback and tread lookup, but
  -- skip the descriptor writes and facade test on ordinary terrain. Keep
  -- a two-value return for blocked tiles as well as clear ones.
  if mode618==floor1181 then
    if not (water or canopy or roof or solid) then return class,gy end
    return false,nil
  end

  -- Pass429: collision solidity is NOT proof of a full rendered wall. Gen2
  -- billboards/signposts are thin alpha-cutout decorations at full collision
  -- height; lighting an 8x8x16 imaginary cube gives enormous floating gobos.
  -- Carry the actual TileShape art authority without changing physics or
  -- existing laser endpoint elevation. Only genuine opaque box/fold facades
  -- qualify for face projection (not billboard/post/cylinder/grass sprites).
  local projectableFacade=(art=="upright" or art=="top") and
    (class=="wall" or class=="fence" or class=="building" or class=="house" or
     class=="roof" or class=="cliff" or class=="shell" or class=="ledge" or
     class=="raised" or class=="terrace") or false
  out.renderArt=art;out.renderClass=class;out.projectableFacade=projectableFacade
  out.valid=true;out.class=water and "water" or (canopy and "canopy" or (roof and "roof" or (solid and "solid" or class)))
  out.water=water;out.solid=solid;out.canopy=canopy;out.roof=roof
  out.groundY=gy;out.shapeHeight=h or 0;out.cellX=cx;out.cellZ=cz;out.tileX=tx;out.tileZ=tz
  out.minX=r.ox+tx*SUBTILE;out.maxX=out.minX+SUBTILE;out.minZ=r.oz+tz*SUBTILE;out.maxZ=out.minZ+SUBTILE
  -- Dev521: a rendered four-tread stair varies in X every four units.
  -- Report the actual optical tread interval rather than its 8-unit tile.
  if art=="stair" and h then
    local run=TILE/4
    local tread=math.max(0,math.min(3,math.floor((lx-cx*TILE)/run)))
    out.minX=r.ox+cx*TILE+tread*run;out.maxX=out.minX+run
  end
  if out.water then out.reflectivity=.82;out.roughness=.18
  elseif out.canopy then out.reflectivity=.26;out.roughness=.88
  elseif out.roof then out.reflectivity=.58;out.roughness=.55
  elseif out.solid then out.reflectivity=.50;out.roughness=.64
  else out.reflectivity=.40;out.roughness=.78 end
  return out
end

function F.surfaceAt(x,z,out)
  x,z=tonumber(x) or 0,tonumber(z) or 0; out=out or {}
  -- A reused scratch result must not carry a previous tile's opaque facade tag.
  out.renderArt=nil;out.renderClass=nil;out.projectableFacade=false
  out.tileX=nil;out.tileZ=nil
  local c,r,cx,cz=rawAt(x,z)
  if not c then
    out.valid=false;out.class="open";out.water=false;out.solid=false;out.canopy=false;out.roof=false
    out.groundY=0;out.shapeHeight=0;out.cellX=nil;out.cellZ=nil;out.minX=nil;out.maxX=nil;out.minZ=nil;out.maxZ=nil
    out.reflectivity=.42;out.roughness=.74
    return out
  end
  out.valid=true;out.class=c.class;out.water=c.water==true;out.solid=c.solid==true;out.canopy=c.canopy==true;out.roof=c.roof==true
  out.groundY=tonumber(c.groundY) or 0;out.shapeHeight=tonumber(c.shapeHeight) or 0;out.cellX=cx;out.cellZ=cz
  out.minX=r.ox+cx*TILE;out.maxX=out.minX+TILE;out.minZ=r.oz+cz*TILE;out.maxZ=out.minZ+TILE
  -- Bounded optical response used only by Poke Rave contact lighting. Water is
  -- reflective and smooth, foliage is diffuse/absorbing, built surfaces land in
  -- the middle. These are not material replacements for the host voxel renderer.
  if out.water then out.reflectivity=.82;out.roughness=.18
  elseif out.canopy then out.reflectivity=.26;out.roughness=.88
  elseif out.roof then out.reflectivity=.58;out.roughness=.55
  elseif out.solid then out.reflectivity=.50;out.roughness=.64
  else out.reflectivity=.40;out.roughness=.78 end
  return out
end

-- Private traversal contract. A missing region returns nil,true. A bounded
-- hidden tile returns valid=false with all four bounds. No public accessor
-- uses the compact scratch layout, including any host-supplied override.
standardSurface618=F.surfaceAt
local standardVisual618=F.visualSurfaceAt
function F.laserColumn618(_,x,z,out)
  local visual=F.visualSurfaceAt
  if visual==standardVisual618 and F.surfaceAt==standardSurface618 then return visual(x,z,out,column618) end
  if type(visual)=="function" then return (visual(x,z,out)) end
  if type(F.surfaceAt)=="function" then return (F.surfaceAt(x,z,out)) end
end
-- The compact query can also return a full surface descriptor when shape
-- authority is missing. Overrides and proxy scratch tables keep their normal
-- three-argument API, observable writes and veto flags.
function F.floorColumn1181(x,z,out)
  local visual=F.visualSurfaceAt
  if visual==standardVisual618 and F.surfaceAt==standardSurface618 and getmetatable(out)==nil then
    return visual(x,z,out,floor1181)
  end
  return (visual(x,z,out))
end
-- A ray may leave one observed map and return via a neighbour. Only
-- retire the remaining tail when every region is disjoint on at least
-- one axis. Use the same subtractions as regionAt, including neighbours.
function F.outsideLaserTail618(x,z,ex,ez)
  for i=1,regionCount do
    local r=regions[i]
    local x0,x1=x-r.ox,ex-r.ox
    if not ((x0<0 and x1<0) or (x0>=r.w*TILE and x1>=r.w*TILE)) then
      local z0,z1=z-r.oz,ez-r.oz
      if not ((z0<0 and z1<0) or (z0>=r.h*TILE and z1>=r.h*TILE)) then return false end
    end
  end
  return true
end
function F.outsideLaserWorld618(x,z)
  return F.visualSurfaceAt==standardVisual618 and F.surfaceAt==standardSurface618 and not regionAt(x,z)
end

function F.waterAt(x,z) local c=rawAt(tonumber(x) or 0,tonumber(z) or 0); return c and c.water==true or false end
function F.ready() return READY end
-- F.ready() means a voxel map was observed, NOT that terrain classes exist.
-- Only the geometry-qualified state can be used as evidence of an unobstructed
-- premium laser installation. Without this, standalone TileShape's {} stub
-- silently turns even solid Crystal tree walls into apparently open space.
function F.geometryReady()
  if not READY or regionCount<1 then return false end
  local r=regions[1]
  return r and type(r.TS)=="table" and type(r.TS.at)=="function"
       and type(r.shapes)=="table" and type(r.shapes.classes)=="table"
       and (type(r.shapes.coll)=="table" or type(r.shapes[0])=="table") or false
end
function F.stats() return {ready=READY,regions=regionCount} end
function F.invalidate() materials,slots,cursor=nil,nil,nil; READY=false; regionCount=0; for i=#regions,1,-1 do regions[i]=nil end end

return F
