-- Light-only floor projections. These are draw data for the current frame.
-- No simulated beam, game object, player-relative phase or terrain operation.
local M={}
local floor,min,max,abs,cos,sin=math.floor,math.min,math.max,math.abs,math.cos,math.sin
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e7 end
local function unit(x)return min(1,max(0,x)) end
local function ease(x)x=unit(x);return x*x*(3-2*x) end
local owners={manual=true,user=true,safety=true,authored=true}
local function admitted(s)
 return s and s.bankOnly1180==true and s.bankScore12 and (s.bankFloor12 or 0)>0 and
  finite(s.bankFloorPhase12) and s.decoderQualified577 and s.decoderAuthority576=='source' and
  s.directorSharedConductor and s.track and s.track.file==s.bankPath12 and
  finite(s.time) and finite(s.bankTime12) and abs(s.time-s.bankTime12)<=.08 and
  not (s.manualFloorLock or s.authoredOwnsFloor or owners[s.executionOwnerFloor] or s.manualDimmerLock or
  s.manualFixtureDimmerLock or s.authoredOwnsIntensity or s.livingHardOff or s.livingAuthoredPriority or
  s.raveEnabled==false or s.battleShowSuppressLasers or s.fakeDrop or s.playerMusicSilence or
  s.raveBlackout==true or s.raveBlackout=='on' or (tonumber(s.raveBlackout) or 0)>=.20 or
  (tonumber(s.blackout) or 0)>=.20 or (tonumber(s.lightingPreDropBlackout) or 0)>=.20 or
  s.directorSharedStage=='blackout' or s.directorSharedStage=='finale_blackout' or
  s.executionPrepositionState=='dark_move' or (tonumber(s.executionSafetyPriority) or 0)>=100)
end
M.admitted=admitted

-- Use the render tile class and elevation for each quadrant. The full
-- footprint must be clear, even on the far side of an 8-unit tile boundary.
local function ground(F,x,z,out)
 local o,y
 if F.floorColumn1181 then o,y=F.floorColumn1181(x,z,out)
 else o=F.visualSurfaceAt(x,z,out) end
 if y~=nil then
  if (o=='ground' or o=='path' or o=='road' or o=='grass' or o=='floor' or o=='open' or o=='sand')
     and finite(y) then return y end
 -- Preserve descriptor reads for host overrides and surfaceAt fallbacks.
 elseif o and o.valid and not(o.solid or o.roof or o.canopy or o.water) and
    (o.class=='ground' or o.class=='path' or o.class=='road' or o.class=='grass' or
     o.class=='floor' or o.class=='open' or o.class=='sand') and finite(o.groundY) then
  return o.groundY
 end
end
local function contact(F,x,z,out)
 local a=ground(F,x-4,z-4,out)
 if a and a==ground(F,x+4,z-4,out) and a==ground(F,x-4,z+4,out) and a==ground(F,x+4,z+4,out) then
  return a+.07
 end
end
M.contact=contact
-- Profiles correspond to the existing floor shader's optional lens mask.
M.names={'Halo','Twin shutters','Petals','Compass','Braid','Lozenge','Orbit pair',
 'Mirror flecks','Prism seams','Eclipse','Fan fold','Dial'}
local lenses={
 gentle={1,6,10,3},release={4,9,11,1},open={10,6,1,3},space={10,2,7,1},
 flow={3,5,12,7},recall={7,12,8,3},pressure={11,4,6,2},answer={8,2,12,11},
 solo={7,10,3,4},dialogue={5,7,2,9},groove={9,8,12,5},['break']={10,2,6,1}}
local style={headliner=0,laser_architect=1,cinematic=2,bass_destroyer=3,trance_dream=4,underground=5,chaos=6}
function M.lens(s)
 local p=s.bankScore12
 local rank=style[s.directorPersonality] or 0
 local choices=lenses[s.bankIntent1180] or lenses.flow
 local id=s.lightLens1181 or choices[1+(rank+(p.column or 1)-1)%4]
 -- A single quarter-turn per phrase. Hold the approach until a scored
 -- arrival, then open gently or more quickly according to the cue.
 local u=s.bankFloorPhase12
 local v=u
 if s.bankArrival1180 then
  v=.5*(1-ease(u*2))+ease((u-.5)/(s.bankIntent1180=='gentle' and .36 or .21))
 end
 local theta=(rank*.125+(s.bankAxis12 or 1)*u*.5)*math.pi
 return id,cos(theta),sin(theta),v
end

function M.build(C,F,B,s,anchor,rows,limit,level,animate,color)
 if not admitted(s) or not finite(level) or level<=0 or not anchor or not B or not B.siteBank or
    not F or not F.visualSurfaceAt or not F.geometryReady or not F.geometryReady() then return 0 end
 local ax,az=anchor[1],anchor[3]
 if not finite(ax) or not finite(az) then return 0 end
 local depth=unit(s.bankFloor12*7)
 local drive=min(.45,level*unit(s.floor or 0)*unit(s.lightingDimmer or 1)*.44)*depth
 if drive<.003 then return 0 end
 local id,co,si,v=M.lens(s)
 if not animate then id=0;co,si=1,0 end
 local p=s.bankScore12
 local hueA,hueB=s.paletteA,s.paletteB
 if not finite(hueA) or not finite(hueB) then return 0 end
 local r,g,b=C._raveRgb(C._ravePaletteHue(s,.25,hueA))
 local rr,gg,bb=C._raveRgb(C._ravePaletteHue(s,.62,hueB))
 if color=='primary' then rr,gg,bb=r,g,b
 elseif color=='secondary' then r,g,b=rr,gg,bb end
 local ox,oz=floor(ax/16),floor(az/16)
 local n=0
 -- The 5 x 5 admission window only fades the edge of a fixed world lattice.
 -- Clip before material probes, never move a site to face a camera.
 local side=limit>=25 and 2 or 1
 for iz=oz-side,oz+side do
  for ix=ox-side,ox+side do
   local x,z=ix*16+8,iz*16+8
   local edge=ease(side+.5-max(abs(x-ax),abs(z-az))/16)
   if edge>0 and n<limit*4 and C._raveAnchorWithinMap(x,z,C._raveCurrentMapRef) and
      C._raveVisibleSphere556(x,anchor[2] or 0,z,32,'floorPoolsCulled') then
    local y=contact(F,x,z,C._raveFloorContactScratch639)
    if y then
     local bank=B.siteBank(x,z)
     -- Same field and source phase as haze and projection, on a shorter
     -- repeat so that even a small street can show a complete answer.
     local a=x*s.bankAxis12/80+s.bankOrigin12-s.bankOffsetX1180
     local d=z/80+s.bankOrigin12*.5-s.bankOffsetZ1180
     local field=unit(1-p[2](a,d,s.bankFloorPhase12,bank,false))
     local alpha=drive*edge*(.21+.79*field)
     local radius=7.82*(.55+.25*field+.2*v)
     local mix=unit((bank-1)*.16+.43*field+.08*v)
     local cr,cg,cb=r+(rr-r)*mix,g+(gg-g)*mix,b+(bb-b)*mix
     for j=1,4 do
      n=n+1
      local row=rows[n]
      if not row then row=C._takeReceiverRow618(C._floorSpare618,true);rows[n]=row end
      row[1],row[2],row[3]=x,y,z
      row[4],row[5],row[6],row[7]=(j==1 or j==4) and -1 or 1,j<=2 and -1 or 1,alpha,bank*.25
      row[8],row[9],row[10],row[11]=cr,cg,cb,id
      row[12],row[13],row[14],row[15]=radius,radius,co,si
     end
    end
   end
  end
 end
 return n
end
return M
