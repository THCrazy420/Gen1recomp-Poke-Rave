-- Pass 1180. Shared score rows for the existing composition, release
-- candidate search and five-head cloud fans. No new rays or clock.
local M={}
local abs,min,max=math.abs,math.min,math.max
-- As in Composition1177, each line is entrance, turn, cadence in percent
-- of world X, depth and height. The lead continues on its original figure.
-- The final number assigns a single continuous fan dimmer pass. A returning
-- phrase reverses the existing support relationship, never the whole rig.
-- Within each Director: bass, upper line, offbeat answer, pickup, opening,
-- and callback. These are additive choices alongside the original 32.
local passages={
 { -- Headliner
  {'drive the apron', 2,-5,-2, 15,-12,-7, 16,6,1, 3},
  {'lift the back row', -7,-4,0, -6,8,9, 12,13,15, 1},
  {'throw across the pit', 13,6,7, 2,-11,4, -14,-9,1, 5},
  {'draw a rising V', 15,-6,-3, 9,5,5, 3,11,15, 4},
  {'split the terraces', 2,3,-2, 14,12,9, 16,-8,13, 3},
  {'bring the arch home', -6,10,10, 9,13,15, 15,-8,3, 2}},
 { -- Laser Architect
  {'slide under a lintel', -11,-8,-8, 12,-8,-8, 12,9,4, 1},
  {'tip a glass plane', -6,10,12, -6,12,-4, 10,-6,-9, 7},
  {'reverse a diagonal', -12,12,7, 4,3,-8, 13,-11,7, 5},
  {'tilt an iris', 14,4,12, 7,12,0, 2,-7,-8, 4},
  {'telescope a tunnel', 6,15,4, 11,3,8, 16,-15,12, 3},
  {'swing the far gate', 14,10,-6, 0,16,4, -14,9,12, 8}},
 { -- Cinematic
  {'move a low horizon', 0,15,-4, 6,5,-7, 11,-10,-6, 6},
  {'raise distant silhouettes', -5,12,-5, 1,15,4, 8,15,16, 2},
  {'pass a long shadow', -13,-3,0, -7,12,2, 14,8,-3, 1},
  {'leave the foreground', 13,-14,-6, 8,2,4, 1,16,11, 4},
  {'draw back the curtains', 1,-10,7, 14,-7,2, 16,12,-3, 3},
  {'lower the old skyline', 9,16,14, 5,8,4, -4,-11,-5, 7}},
 { -- Bass Destroyer
  {'land two shelves', 11,7,8, 13,0,-12, 15,-11,-8, 6},
  {'pull off the floor', -11,-8,-10, 3,-4,11, 14,10,2, 2},
  {'return a rim shot', 12,-9,-4, -9,6,8, -14,7,-6, 5},
  {'wind a spring', 15,12,8, 11,-4,-2, 5,-12,-10, 4},
  {'drive through the aisle', 4,11,-10, 14,-8,1, 10,-14,13, 1},
  {'answer from below', 13,4,9, -3,12,1, -12,6,-12, 8}},
 { -- Trance Dream
  {'roll beneath the pad', -13,4,-7, 0,13,-10, 13,6,-4, 8},
  {'arc over the chord', -12,-7,1, 0,4,16, 13,10,5, 1},
  {'turn a silk loop', 13,-5,3, 0,12,14, -10,-6,6, 7},
  {'raise a spiral', -9,9,-6, -11,-6,5, 4,-12,15, 2},
  {'unfold the outer petals', 2,-11,-2, 10,-7,11, 15,9,13, 3},
  {'float the answer back', 14,10,7, 0,2,15, -12,-11,2, 6}},
 { -- Underground
  {'sink the crossing', 5,-10,-2, 5,6,-8, 5,12,-8, 6},
  {'frame a thin upper line', -4,5,2, 0,12,9, 7,12,9, 7},
  {'move a single slit', -9,3,1, -8,3,1, 12,-4,1, 2},
  {'close a low window', 12,7,-5, 7,0,-4, 4,-8,-4, 4},
  {'clear a side lane', 1,2,-1, -10,3,-1, -13,11,-1, 5},
  {'trace a second floor', -11,7,-6, 4,7,-6, 11,7,-6, 1}},
 { -- Chaos
  {'invert a broken stair', -11,11,12, 11,9,-7, 14,-8,-10, 7},
  {'tip the opposite corner', 12,-11,-4, -14,-7,9, -5,11,15, 8},
  {'thread a displaced pair', -12,4,11, 11,12,-7, 6,-12,6, 5},
  {'assemble a skew arch', 16,8,-8, 4,-10,3, -8,-7,14, 4},
  {'peel a prism', 2,11,11, 14,-5,-3, -11,-13,9, 1},
  {'turn the fracture inside out', 9,-12,-8, -12,2,11, 12,13,8, 3}}
}
M.passages=passages
-- Resolve the written role before considering a second staging. Establish
-- the original subject first. On a close repetition leave the figure alone.
function M.phrase(b,i,s,k,last,p,part)
 if not last or not s.drive606 or s.take1175 or s.fold604 or k<2 or k>7
    or s.finish-s.start<3.5 or s.action=='establish' or s.energy<.24 then return p end
 local change=abs(s.energy-last.energy)
 local returning=s.action=='reprise' or s.root~=s.index
 local linked=part=='lead' or part=='voice' or part=='bass' or part=='drums'
 if not linked and change<.055 and not (returning and s.reply606==-1) then return p end
 -- A scored answer can play through the dominant band. Bass and Trance
 -- otherwise hold their preferred register even on a strong exchange.
 if (k==2 or k==3) and not linked and b.style1178==1
    and not (b.import612 and not b.import612.verified)
    and s.action=='develop' and (s.reply606==-1 or (s.press606 or 0)>.54) then k=4 end
 local alt=passages[i][k-1]
 if alt==last.staging1177 then return p end
 return alt
end

-- Opposing front and rear diagonals on a *confirmed* large impact. Their
-- opening uses the same shared focus and the original arrival instant.
-- No secondary attack or extra flash. On a repeat, leave the prior gesture
-- visible by picking a complementary layout. Columns match ensemble1178.
local scissors={
 {'Scissor crown', -.86,.34, .86,-.21, -.58,-.22, .58,.32, 0,.01,.14,.14,true},
 {'Crossed blades', -.85,.40, .85,-.30, .85,.40, -.85,-.30, 0,.01,.12,.12,true},
 {'Diagonal reveal', -.88,.28, .88,-.14, -.42,-.21, .42,.36, 0,.02,.25,.25,true},
 {'Low scissor strike', -.89,-.31, .89,.18, -.65,.19, .65,-.31, 0,.01,.04,.04,true},
 {'Ribbon scissors', -.82,.36, .82,-.15, -.43,-.27, .43,.40, 0,.05,.14,.24,true},
 {'Split slit', -.87,-.10, .87,.10, -.51,.13, .51,-.14, 0,.03,.28,.28,true},
 {'Offset blades', -.86,.31, .61,-.29, .88,.14, -.43,-.11, 0,.04,.19,.07,true}}
local tunnels={
 {'Opening aisle', -.87,-.14, .87,-.14, -.40,.35, .40,.35, 0,.01,.14,.14,false},
 {'Nested portal', -.87,.36, .87,.36, -.38,-.28, .38,-.28, 0,.01,.12,.12,false},
 {'Vanishing theatre', -.31,.42, .31,.42, -.88,-.24, .88,-.24, 0,.04,.24,.24,false},
 {'Recoil channel', -.40,-.31, .40,-.31, -.84,.07, .84,.07, 0,.01,.05,.08,false},
 {'Ascending corridor', -.43,.12, .43,.12, -.76,.42, .76,.42, 0,.07,.16,.26,false},
 {'One sided passage', -.80,-.11, -.42,.14, .42,.14, .80,-.11, 0,.14,.17,.32,false},
 {'Skew tunnel', -.78,.32, .88,.01, -.54,-.14, .46,.39, 0,.22,.07,.16,false}}
M.scissors,M.tunnels=scissors,tunnels
function M.release(c,b,i,soft,prev,original)
 if soft or c.gentle607 or c.manual1175 or c.take1175 or not c.aggressive607
    or c.phase~='drop' or c.kind~='lift' or c.delivery608=='delayed'
    or c.delivery608=='restrained' or b.style1178==4
    or b.import612 and not b.import612.verified then return original end
 local wide=c.delivery608=='euphoric' or c.delivery608=='secondary_drop' or c.delivery608=='finale'
 local a=wide and tunnels[i] or scissors[i]
 if prev and prev.ensemble1178==a then return wide and scissors[i] or tunnels[i] end
 return a
end

-- A single soft dip on each existing cloud fan ray, with an ordered
-- return. Relative time of maximum attenuation in each of five positions.
-- Opposite banks read these same five values in reverse. No shuttering.
local gaps={
 { .20,.35,.50,.65,.80,'Moving gap' },
 { .80,.65,.50,.35,.20,'Back sweep' },
 { .78,.49,.20,.49,.78,'Open from centre' },
 { .20,.49,.78,.49,.20,'Fold toward centre' },
 { .20,.65,.36,.80,.52,'Skipping step' },
 { .28,.28,.52,.76,.76,'Two wings and a seam' },
 { .36,.20,.52,.80,.68,'Rail exchange' },
 { .20,.34,.77,.65,.49,'Interrupted wave' }}
M.gaps=gaps
local locked={manual=true,user=true,authored=true,safety=true}
-- Five bounded numeric slots, consumed synchronously by _raveCloudPhraseFan.
-- Never store song, fixture, map or camera references across calls.
local mask={1,1,1,1,1}
function M.fanMask(q,f,t)
 local s=q and q.score
 local p=s and s.staging1177
 local row=p and gaps[p[11]]
 if not row or not q.exchange1175 or not q.phrasing606 or q.t~=t or q.amount~=1
    or q.cue or q.gentle607 or q.followCue or q.solo607 or q.withdrawal or q.focuses
    or q.book.import612 and not q.book.import612.verified then return end
 if q.book.builds1177 then
  for _,r in ipairs(q.book.builds1177)do
   if r.start>t then break end
   if t<r.finish then return end
  end
 end
 local frame=f and f.directorProduction488
 if not frame or frame.blocked or frame.preparation489 or type(frame.time)~='number' or abs(frame.time-t)>.08
    or not f.decoderQualified577 or f.decoderAuthority576~='source'
    or not f.directorSharedConductor or not f.laserDirectorAuthority
    or f.manualLaserOff or f.manualLaserPatternLock or f.manualFixtureLock
    or f.manualDimmerLock or f.manualFixtureDimmerLock or f.authoredOwnsBrightness
    or f.authoredOwnsIntensity or f.authoredOwnsLaserBrightness or f.authoredOwnsFixture
    or locked[f.executionOwnerIntensity] or locked[f.executionOwnerFixture]
    or f.livingAuthoredPriority or f.livingHardOff or f.userEventOverride
    or f.playerMusicSilence or f.fakeDrop or f.raveFocalMotors861 or f.directorSparseSolo617
    or f.directorDarkPrepositionIntent717 or f.directorSharedStage=='pre_drop'
    or (tonumber(f.blackout) or 0)>.001 or (tonumber(f.lightingPreDropBlackout) or 0)>.001
    or (tonumber(f.laserBusGate) or 0)<=.001 then return end
 local span=s.finish-s.start
 if span<5 or t<=s.start or t>=s.finish then return end
 local u=(t-s.start)/span
 local gain=.81*min(1,abs(q.exchange1175))
 for j=1,5 do
  local x=max(0,1-abs(u-row[j])/.20)
  mask[j]=1-gain*x*x*(3-2*x)
 end
 return mask
end
return M
