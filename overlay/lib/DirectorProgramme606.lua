-- Pass1158. Source-locked bank timing. Preserve spatial endpoints and handedness.
-- No extra state per head, no transport, visibility or optical writes.
local V=...
local M={}
-- Pass1161. Independent entrance, exchange and exit timing for the same
-- four physical roles. Positive means lead, negative means wait. The
-- score chooses the rank order once. A reply returns to the shared knot.
local fan609={
 -- Inside pair parts, then outside pair leads the reply.
 headliner={-.95,1,1,-.95,    1,-.70,-.70,1,    -.48,.52,.52,-.48},
 -- Crossing diagonals swap their order and resolve from front to back.
 laser_architect={1,-1,.70,-.70,    -.8,.8,-1,1,    1,.34,-.34,-1},
 -- Near-to-far curtain with a late, broad reveal in depth.
 cinematic={-.78,-.38,.35,.81,    -.4,-.28,.28,.6,    .85,.32,-.26,-.88},
 -- Lead downstroke, two answering ranks and a last low recoil.
 bass_destroyer={1,-.65,-.9,-.7,    -.71,.95,.65,-.26,    .60,-.32,-.48,1},
 -- Adjacent pairs travel together, then yield to the far pair.
 trance_dream={.82,.51,-.49,-.84,    .3,-.45,-.35,.57,    -.74,-.4,.44,.77},
 -- One answering voice. Two banks are intentionally at written time.
 underground={0,-.65,0,.28,    .50,0,-.50,0,    0,.32,0,-.40},
 -- An anchored bank and two asymmetric exchanges, repeatable on seek.
 chaos={0,-1,.82,-.33,    .89,0,-.6,1,    -.96,.48,0,.12}
}
local min609,max609=math.min,math.max
function M.link609(book)
 local lanes=fan609[book.director]
 if not lanes then return end
 for _,r in ipairs(book.sceneScores) do
  if r.drive606 and not r.fold604 then
   r.timing609=lanes
   -- Crossfade from the established rubato into a returning pair.
   -- Let an open phrase fan out, a development pass across the rig,
   -- and a reprise give the earlier answer first refusal.
   r.offset609=r.action=='open' and 0 or r.action=='reprise' and 8 or 4
   r.weight609=.29+.15*r.air606+.13*r.press606
  end
 end
 for i=1,2 do
  local set=i==1 and book.cues or book.gentle607
  if set then for _,c in ipairs(set)do
   if c.profile608 and c.phase=='drop' and c.move607 then
    c.timing609=lanes
    -- A release can yield early to the next build or withdrawal.
    -- Retain the original clock for any leg that cannot finish.
    -- Compute once so the last bank never gets stranded by our fan.
    local stop=c.followFinish or c.finish
    if stop+1e-6<c.arrival+2*c.bar then
     c.last609=(stop+1e-6<c.arrival+c.bar*.25*c.answer608) and 1 or 2
    end
    c.weight609=(c.gentle607 and .38 or c.aggressive607 and .57 or .48)
                *(.78+.22*min609(1,max609(0,c.strength)))
   end
  end end
 end
end
-- A monotone map within one movement. No second oscillator or future
-- event. A short interval gets less lag so motors need no extra speed.
function M.leg609(c,rank,phase,u,beats)
 if not c.timing609 or u<=0 or u>=1 or (c.last609 and phase>c.last609) then return u end
 local lane=c.echo608 and (rank+2)%4 or rank
 local v=c.timing609[(phase-1)*4+lane+1]
 local k=c.weight609*v*min609(1,beats*c.bar*.25/.78)
 return u+u*(1-u)*k
end

local function decode(a)
 if not a then return end
 if a>=65 and a<=90 then return (a-65)/31 end
 if a>=97 and a<=102 then return (a-71)/31 end
end
local atlas
function M.attach(book)
 if not book.import612 and not atlas then
  local ok,t=pcall(V.require,'DirectorProgrammeAtlas606')
  if not ok or type(t)~='table' then return end
  atlas=t
 end
 local data=atlas and atlas[book.sha]
 if not book.import612 and (type(data)~='string' or #data~=4*#book.sceneScores) then return end
 for i,s in ipairs(book.sceneScores) do
  local drive,air,tension,d
  if book.import612 then
   local r=book.import612.phrases[i]
   drive,air,tension,d=r.drive,r.air,r.pressure,r.reply<0 and 66 or 65
  else
   local a,b,c
   a,b,c,d=string.byte(data,4*i-3,4*i)
   drive,air,tension=decode(a),decode(b),decode(c)
  end
  if drive and air and tension and (d==65 or d==66) and s.finish-s.start>=3.5 and
    (s.action=='develop' or s.action=='open' or s.action=='reprise') and
    not s.fold604 and s.energy>=.12 and s.confidence>=.55 then
   -- Preserve the existing two-bar return and its physical 1.3s
   -- handover even if it straddles a scene boundary. Fade the timing
   -- offset back in over another handover instead of stepping at the seam.
   for _,c in ipairs(book.cues or {})do
    if c.phase=='drop' then
     local back=c.finish+2*book.bar
     if back+2.60>s.start and back<s.finish then
      s.handover606=true
      break
     end
    end
   end
   s.drive606=drive;s.air606=air;s.press606=tension;s.reply606=d==66 and -1 or 1
  end
 end
end
function M.handover(book,t)
 local drops=book.chapters and book.chapters.drops
 if drops then
  for i=#drops,1,-1 do
   local c=drops[i]
   if t>=c.start then
    local u=(t-c.finish-2*book.bar-1.30)/1.30
    if u<=0 then return 0 elseif u>=1 then return 1 end
    return u*u*u*(10+u*(-15+6*u))
   end
  end
 end
 return 1
end
-- Rank zero is the existing lead. Returning spectral material exchanges callers.
-- Monotone warping of the current progression has slope >= .30 even at the ends.
function M.rubato(s,d,rank,u)
 if not s.drive606 or u<=0 or u>=1 then return u end
 local call=s.reply606
 local pair=rank%2==0 and call or -call
 local side=(1.5-rank)/1.5*call
 local k=0
 if d=='headliner' then
  k=(rank==0 or rank==3) and .18+.49*s.press606 or -.35*s.press606
  k=k*call
 elseif d=='laser_architect' then k=pair*(.30+.38*s.air606)
 elseif d=='cinematic' then k=side*(.18+.46*s.air606)
 elseif d=='bass_destroyer' then k=(rank==0 and .68 or -.36)*s.drive606
 elseif d=='trance_dream' then k=(rank<2 and call or -call)*(.14+.46*(1-s.press606))
 elseif d=='underground' then k=rank==0 and -.50*s.drive606 or rank==2 and .30*s.drive606 or 0
 elseif d=='chaos' then
  -- One straight reference, one late and two unequal early diagonals.
  k=(rank==0 and 0 or rank==1 and -.66 or rank==2 and .56 or .26)*call*(.5+.5*s.press606)
 end
 -- One clock per bank, with the same two endpoints. Both linear
 -- coefficients are bounded by 0.70 so the derivative remains >=0.30.
 if s.timing609 then
  local j=s.offset609
  local pos=rank+1
  local a=s.timing609[j+pos]
  local b=s.timing609[(j+4)%12+pos]
  local nextK=.69*call*(a+(b-a)*u)
  k=k+(nextK-k)*s.weight609
 end
 return u+k*u*(1-u)
end
return M
