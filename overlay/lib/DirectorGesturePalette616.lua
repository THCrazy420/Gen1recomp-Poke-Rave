-- Shared immutable local-plane Bezier controls for the three support ranks.
-- Per rank: across, depth, lift at call, bend, reply in hundredths of radius/height.
-- Score once per Director scene. The existing handoff applies per-rank rubato.
-- Ten contexts in order: soft, air, pulse, answer, pressure, exchange, open,
-- high energy, change in texture, sustained movement. See DirectorPhrasing610.
return {
 headliner={
  -- Two low wings lean apart as a lone back rail glides under the lead.
  {name="balcony hush",-6,3,3,-11,-2,3,-15,3,-1, 7,3,3,11,-2,3,15,3,-1, -7,13,-5,0,16,-1,8,12,-4},
  -- Three separated heights float upward. A wide middle pair frames the late crest.
  {name="sky lanterns",-14,6,2,-21,4,13,-14,1,18, 14,6,2,21,4,13,14,1,18, 0,-15,-7,2,7,7,0,16,23},
  -- Successive longitudinal lanes pass downstage before the third breaks sideways.
  {name="runway chase",-19,13,4,-17,0,2,-12,-15,-8, 0,20,1,0,12,0,2,-19,-5, 11,18,5,18,21,1,23,2,3},
  -- The right shoulder leads a diagonal to the left. The high seam moves the other way.
  {name="return address",21,-7,9,2,-18,-8,-17,-6,-4, 12,8,13,22,15,6,-8,16,7, -17,4,9,-5,1,21,19,0,16},
  -- Flank towers tighten at different depths beneath one rising central line.
  {name="lift cables",-22,-8,-6,-5,6,16,-9,9,21, 22,8,-6,5,-6,16,9,-9,21, 0,13,-12,0,20,-9,0,-6,19},
  -- A low left accent crests, transfers across centre, then lands on the far right.
  {name="grandstand wave",-21,2,-7,-20,0,23,-12,-4,4, -7,6,1,0,13,22,12,7,11, 7,-8,-9,17,-4,-5,23,4,17},
  -- Side ranks unfold from the near aisle while a high arch recedes.
  {name="victory arch",-3,-19,-9,-24,-7,1,-22,11,15, 3,-19,-9,24,-7,1,22,11,15, 0,0,17,0,19,23,0,23,8},
  -- Low edges surge forward together beneath a backward-sweeping crest.
  {name="stadium rollers",-23,6,-9,-18,-21,-17,-8,-17,13, 23,6,-9,18,-21,-17,8,-17,13, -17,-7,13,0,23,22,18,10,14},
  -- A diagonal roof tips down at one side as a separate front edge cuts across.
  {name="tilted marquee",-19,8,19,-7,17,15,-16,12,-6, 17,8,-6,22,12,11,15,9,21, 19,-9,6,0,-22,3,-19,-10,9},
  -- A narrow centre perspective widens toward the audience below a sliding canopy.
  {name="aisle procession",-6,15,3,-7,-1,2,-20,-9,0, 6,15,3,7,-1,2,20,-9,0, -10,9,15,6,4,16,14,6,9},
 },
 laser_architect={
  -- Shallow rails exchange depth behind a short vertical brace.
  {name="inner truss",-10,6,1,-11,2,1,-11,-10,0, 10,-9,1,10,1,1,10,10,0, 0,8,-7,1,8,1,0,8,10},
  -- Unequal triangular faces hinge upward over one fixed-depth transom.
  {name="glass apex",-22,-6,1,-21,13,18,-3,14,21, 20,7,1,20,-12,16,4,-9,19, -16,-8,-5,2,-7,-4,17,-8,-5},
  -- Two louvres shear in opposite directions as a third rail drops at right angles.
  {name="rack drive",-17,-8,9,0,-8,13,19,-8,10, 17,8,-6,1,8,-7,-19,8,-5, 2,-19,16,0,0,-2,2,18,-14},
  -- An outside corner closes around a second corner opening from below.
  {name="inverse bracket",-22,9,12,-23,-14,13,-5,-14,12, 7,15,-9,22,14,-8,22,-7,-10, 1,7,13,0,-3,10,1,-8,-12},
  -- Parallel towers narrow into staggered bars above a forward-moving threshold.
  {name="slot tension",-21,-10,-4,-13,-12,8,-6,-14,16, 21,10,-4,13,12,8,6,14,16, 0,16,-7,0,1,-12,0,-20,-8},
  -- Opposite corners trade altitude while the third rank passes overhead in depth.
  {name="corner exchange",-16,9,-12,-16,9,1,-16,9,19, 16,-9,19,16,-9,2,16,-9,-12, 9,-17,11,-7,7,23,9,18,11},
  -- Near pillars unfold around a lintel that tilts from the near right to the far left.
  {name="folding portal",-9,-13,-9,-24,8,-7,-19,11,13, 9,-13,-9,24,8,-7,19,11,13, 16,-11,12,4,-2,19,-18,16,18},
  -- Three different blade tips rotate a partial turn around the open core.
  {name="axial turbine",-21,0,3,-24,21,11,1,20,15, 20,8,0,24,-21,-9,2,-19,-11, 0,20,-8,21,18,9,22,-1,11},
  -- A raised corner retracts behind two diagonals that cross in projection.
  {name="vanishing vertex",-20,-13,16,-1,-13,2,17,-9,-11, 19,12,14,-2,12,1,-21,7,-9, -8,-1,17,-4,16,14,1,24,1},
  -- A widening trapezoid slides through a perpendicular dividing plane.
  {name="perspective grid",-8,16,1,-14,0,2,-19,-12,2, 8,16,1,14,0,2,19,-12,2, -13,0,-8,-2,1,1,14,0,12},
 },
 cinematic={
  -- Hold the foreground still and raise a low horizon from behind it.
  {name="distant tide",0,0,0,0,0,0,0,0,0, -12,8,-5,-8,13,2,-7,15,8, 12,8,-5,10,15,-2,9,17,7},
  -- A slow ceiling lifts over an asymmetric curtain of rising light.
  {name="morning mist",-21,3,6,-14,10,16,-6,12,20, -2,-14,-7,0,-8,5,12,3,17, 16,5,0,23,8,17,17,4,12},
  -- A near horizontal streak draws ahead of two slower distant rows.
  {name="passing train",-22,-11,-4,2,-13,-5,21,-11,-4, -17,7,5,-3,10,4,11,8,5, -8,18,12,-7,20,13,5,17,14},
  -- Two ranks sink out of the foreground as the far rank traces a distant skyline.
  {name="rear silhouette",-16,-7,7,-21,-13,-5,-9,-14,-9, 9,-7,7,17,-15,-8,15,-12,-9, 18,9,3,2,17,12,-19,13,9},
  -- Low flanks retreat inward while a diagonal high avenue becomes visible.
  {name="narrow escape",-22,0,-6,-18,18,-9,-9,14,8, 22,0,-6,18,18,-9,9,14,8, 14,-12,8,-8,1,11,-17,18,22},
  -- Exchange depth and elevation without crossing the centreline of the lead.
  {name="rack focus",-18,-15,12,-10,0,18,-19,18,1, 18,15,1,10,0,17,19,-18,12, -6,6,-9,1,10,-7,7,-6,-8},
  -- Wings slide aside at floor height and one full rear sheet lifts between them.
  {name="rising screen",-3,1,-7,-15,0,-8,-23,5,-6, 3,1,-7,15,0,-8,23,5,-6, 1,20,-11,0,21,5,0,15,23},
  -- High distant ranks roll down toward the spectator as the middle line ascends.
  {name="storm front",-18,15,20,-23,-11,17,-20,-12,-8, 18,15,20,23,-11,17,20,-12,-8, -7,-17,-9,4,0,-2,8,19,19},
  -- A fast diagonal across the near plane reveals a slow vertical counterline.
  {name="parallax cut",-20,-13,14,14,-20,6,21,-8,-11, 12,17,-6,14,19,5,12,17,16, -13,11,10,-16,14,5,-12,17,2},
  -- Two low shadows lengthen as a third glides upward along their shared side.
  {name="long shadow",-17,-3,-7,-14,10,-7,-5,19,-9, 3,-3,-7,10,10,-7,15,19,-9, -16,2,1,-20,7,14,-21,13,18},
 },
 bass_destroyer={
  -- Two sparse low flanks drift inward, held beneath a near silent centre.
  {name="half weight",-16,2,-5,-12,6,-7,-8,9,-8, 16,2,-5,12,6,-7,8,9,-8, 0,0,0,0,0,0,0,0,0},
  -- A snapping upper rim lifts clear while the low edge remains grounded.
  {name="rim lift",-19,-7,-8,-21,3,-10,-15,10,-8, 19,-7,-8,21,3,-10,15,10,-8, -14,-7,0,12,-13,21,19,-1,13},
  -- A low thrust from the left is answered by a staggered downward punch on the right.
  {name="double kick",-17,13,5,-19,-23,-17,-7,-16,3, 12,14,4,19,11,6,19,-18,-17, 6,-8,-7,0,12,-10,-5,20,-7},
  -- The low shelf slides from right to left behind a raised diagonal rebound.
  {name="sub drag",21,-7,-13,1,-12,-14,-19,-8,-12, 20,11,-8,-4,17,-9,-22,11,-8, -16,5,-3,-9,-17,13,16,-12,7},
  -- Two high uprights sink and a rear bar presses through their narrowing gap.
  {name="spring load",-16,-6,15,-11,-13,-6,-7,-14,-15, 16,-6,15,11,-13,-6,7,-14,-15, 0,23,-3,0,14,-7,0,-8,-13},
  -- A low left elbow pivots to centre while a right upper arm swings out.
  {name="breakbeat elbows",-20,6,-14,-21,-17,-12,-3,-17,-12, 5,15,4,22,14,6,23,-4,12, 14,-6,-14,3,6,-12,-17,5,-9},
  -- A floor shelf splits evenly above a heavy central downward sweep.
  {name="kick fan",-6,11,-13,-22,12,-12,-23,-9,8, 6,11,-13,22,12,-12,23,-9,8, 0,-16,13,0,-2,-15,0,18,-17},
  -- Two shoulders punch down in unison. A centre rail surges toward the front.
  {name="pile driver",-19,16,16,-22,0,-17,-17,-14,-15, 19,16,16,22,0,-17,17,-14,-15, 0,13,-16,0,-23,-14,0,-19,11},
  -- Slash two diagonal lines through opposed levels and recoil the third sideways.
  {name="cross strike",-23,3,13,3,14,-10,19,8,-15, 22,-5,9,2,-13,-12,-20,-7,-15, -4,-17,-7,21,-10,7,15,13,5},
  -- Pressure transfers from a descending flank through a low centre to the other side.
  {name="weight transfer",-21,8,4,-18,6,-17,-11,4,-10, -9,-4,-6,0,-3,-16,11,-6,-11, 9,8,3,20,10,-6,22,7,-13},
 },
 trance_dream={
  -- Two slowly widening petals rise as one counterline retreats below.
  {name="water lilies",-4,4,-4,-16,1,6,-10,8,11, 4,4,-4,16,1,6,10,8,11, 4,-9,3,0,4,-6,-4,14,-6},
  -- Unequal long arcs carry a ribbon across three altitude bands.
  {name="aurora drift",-22,0,7,-10,8,23,9,12,19, -7,-14,2,14,-6,21,22,7,10, -15,11,-8,-2,21,6,14,14,4},
  -- Steady bottom current draws a high opposing curl toward the near edge.
  {name="undertow",-17,-11,-5,-19,8,-7,-6,16,1, 17,-11,-5,19,8,-7,6,16,1, 15,9,10,-6,4,23,-12,-17,6},
  -- An upper arc passes behind two slowly sinking forearms.
  {name="lunar return",18,10,8,0,20,23,-20,11,6, -16,-2,9,-23,-8,3,-6,-13,-4, 18,-3,15,13,-10,8,7,-17,-8},
  -- Adjacent streams turn toward one another while the middle current recedes.
  {name="twin currents",-22,-9,-5,-17,14,8,-4,12,15, 22,9,2,17,-14,12,4,-12,19, 2,-16,11,-6,7,3,0,20,-4},
  -- An ascending wave passes diagonally from the left rear to the right front.
  {name="three plumes",-17,14,-4,-22,17,21,-9,6,15, -5,1,1,0,11,22,9,0,8, 7,-14,-8,13,-3,1,20,-8,21},
  -- The wings unfurl outward, curl upward and expose a descending stamen.
  {name="blossom",-4,-9,2,-25,0,5,-14,12,22, 4,-9,2,25,0,5,14,12,22, 0,16,16,0,9,0,1,-12,-11},
  -- A broad half twist lifts the near pair and carries the rear strand below.
  {name="tidal spiral",-21,-7,-7,4,-24,13,21,-2,19, 21,7,3,-4,24,15,-21,2,19, -7,14,14,-21,-4,-6,6,-16,-10},
  -- The far crest bends overhead as two staggered tails trail into depth.
  {name="comet wake",-21,4,3,0,-2,23,20,8,15, -17,-17,-6,-6,-8,8,11,5,4, -11,14,-8,-7,20,13,7,18,12},
  -- Three stacked strands turn the same long bend at different radii.
  {name="river bend",-19,1,-6,-21,16,0,2,19,-1, -11,1,4,-9,11,8,0,13,6, -4,-5,11,-4,7,17,5,7,13},
 },
 underground={
  -- One low strip crosses a quiet foreground. Both other ranks stay in place.
  {name="dark aisle",-13,-4,-5,-1,-6,-5,13,-4,-5, 0,0,0,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0},
  -- Two narrow rails separate at height above an unoccupied lower band.
  {name="high slit",-3,8,5,-4,8,11,-10,8,12, 3,8,5,4,8,11,10,8,12, 0,0,0,0,0,0,0,0,0},
  -- Low strips travel opposite ways at a constant spacing in depth.
  {name="low counter",-16,-7,-8,1,-7,-8,16,-7,-8, 16,7,-8,1,7,-8,-16,7,-8, 0,0,0,0,0,0,0,0,0},
  -- The near strip retreats, then a far strip takes over without crossing.
  {name="after hours",0,0,0,0,0,0,0,0,0, 11,-11,-2,9,3,-4,2,7,-5, -2,7,3,-4,8,4,-17,11,7},
  -- Two vertical strips slowly narrow, stopping short of the centre.
  {name="tight shutter",-17,1,-8,-10,-5,-6,-5,-6,2, 17,1,8,10,5,6,5,6,-2, 0,0,0,0,0,0,0,0,0},
  -- One outer rail pivots into a rear line while a near edge swings away.
  {name="side door",-14,-7,1,-14,11,1,2,11,1, 0,0,0,0,0,0,0,0,0, 1,-9,-7,14,-8,-7,17,5,-7},
  -- Parallel low lines separate and reveal one narrow high centre.
  {name="open seam",-5,1,-8,-11,1,-8,-18,1,-8, 5,1,-8,11,1,-8,18,1,-8, 0,4,0,0,4,4,0,4,12},
  -- Inward-facing rails pass in depth over an anchored lower bank.
  {name="double depth",-11,-18,-8,-11,3,-4,-11,16,4, 11,18,4,11,-3,-4,11,-16,-8, 0,0,0,0,0,0,0,0,0},
  -- One corner and its shadow drift across an otherwise empty plane.
  {name="negative corner",0,0,0,0,0,0,0,0,0, -18,8,5,13,10,4,15,-11,4, -12,12,-6,8,16,-6,11,-5,-6},
  -- Two rails drift together across a narrow horizontal band.
  {name="passing lane",-13,-1,-2,-7,2,-3,6,6,-4, 0,0,0,0,0,0,0,0,0, -6,7,4,1,11,3,14,13,2},
 },
 chaos={
  -- The higher handle folds inward. A bottom corner drifts away.
  {name="loose hinge",-16,3,11,-9,14,11,-3,6,3, 0,0,0,0,0,0,0,0,0, 1,-4,-4,8,-10,-6,16,-7,-9},
  -- Two high prongs tilt to the right, exposing a descending left diagonal.
  {name="sideways crown",-14,6,7,-4,-8,23,12,-4,19, 12,10,5,22,1,17,23,14,13, 4,16,3,-19,12,-1,-17,-6,-10},
  -- Three uneven depths buckle toward the floor in staggered directions.
  {name="broken piston",-16,-7,12,-15,11,-17,3,19,-12, 21,3,2,3,-4,-13,13,-16,-4, 1,12,12,9,14,1,-12,7,-14},
  -- The descending near diagonal is answered from the floor and then overhead.
  {name="reverse gravity",-17,-12,16,14,-9,-14,21,-14,-12, 14,8,-12,3,12,18,-18,4,16, 0,16,-10,1,20,0,14,18,18},
  -- A tilted cradle narrows while the lowest corner rushes behind it.
  {name="off axis",-23,-9,14,-9,7,7,-8,6,11, 20,8,-9,11,-2,-9,9,-12,7, -9,-16,-14,12,8,-7,-2,23,-9},
  -- A mid-height stroke hands off to a rising hook and a low outgoing slice.
  {name="three way split",-18,2,7,13,16,15,17,6,3, 21,2,-9,24,-9,15,5,-11,19, 1,-15,1,-5,-17,-16,-21,-3,-8},
  -- An asymmetric opening parts in depth and lifts one late diagonal.
  {name="torn aperture",-3,6,-9,-24,-6,8,-20,-9,13, 8,-6,13,16,12,-9,22,4,-7, 0,-12,-6,-7,2,-5,-11,17,18},
  -- A broad three-corner rotation passes above, behind and below the lead.
  {name="tilted rotor",-21,-10,-13,5,-21,16,23,-2,14, 17,15,9,-18,23,13,-22,3,-6, 9,-18,11,16,14,-11,-8,20,-14},
  -- One high slice collides in projection with two counter-rotating lower edges.
  {name="cut glass",-22,12,17,14,4,23,19,-6,-9, 18,4,-13,4,20,-5,-17,13,8, -7,-19,3,-21,4,-6,10,8,-14},
  -- Two ranks follow one sweeping angle until the third takes a right turn.
  {name="wrong turn",-16,7,-8,-3,6,4,13,7,11, -8,-11,-9,10,-10,1,20,-7,10, -3,1,5,2,14,16,-16,18,14},
 },
}
