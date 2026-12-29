-- Supplemental release designs. Four banks lean into a written diagonal,
-- arc through centre, then part along their own height/width corridors.
-- Profiles are relative to the committed exit. The actual solver still
-- rejects blocked world paths and preserves the original clock.
local M={}
local order={{0,2,3,1},{3,1,0,2},{1,0,2,3},{2,3,1,0},{0,3,1,2},{3,2,0,1}}
local marks={
 -- Approach pan, rise, exit distance from centre, exit height
 a={-.9,.1,.85,.02}, b={.9,.1,.85,.02}, c={-.7,.85,.68,.33},d={.7,.85,.68,.33},
 e={-.7,-.72,.78,-.28}, f={.7,-.72,.78,-.28},g={-.15,1,.28,.40},h={.15,1,.28,.40},
 i={-.20,-.7,.31,-.22},j={.20,-.7,.31,-.22},k={-.39,.48,.48,.19},l={.39,.48,.48,.19},
 m={-.49,-.1,.56,-.04},n={.49,-.1,.56,-.04}}
local all={}
local function style(id)
 local set={}
 all[id]=set
 return function(name,start,finish,a,h,b,j,c,k)
  local n=#set+1
  local row={name=name,profile={{a,h},{b,j},{c,k}},move={order[n],n<4 and .29 or .41,.42,.15,.01}}
  for i=1,4 do
   row[i]=assert(marks[start:sub(i,i)])
   row[i+4]=assert(marks[finish:sub(i,i)])
  end
  set[n]=row
 end
end
-- Bass, pulse, air for a gentle statement, then the same three roles
-- for a full release. Distances are radians and fractions of rig height.
local add=style('headliner')
add('wide sunrise','mnij','abcd',.21,.08,.36,.18,.09,.24)
add('tier ripple','klef','cdmn',.26,.04,-.16,.14,.38,.12)
add('sail bloom','ghmn','abgh',.16,.18,.34,.08,.42,.21)
add('broadside','efgh','abef',.63,-.09,.19,.13,.51,.23)
add('flank volley','baij','efcd',.54,.14,-.37,.12,.62,-.03)
add('main arch','ijab','ghcd',.43,.26,.63,.06,.27,.21)
add=style('laser_architect')
add('sliding tiles','enmf','klij',.19,-.10,.31,.12,-.18,.04)
add('pivot grid','bcda','ijgh',-.21,.05,.34,.16,.22,-.07)
add('glass kite','ghij','cbad',.19,.17,-.31,.05,.27,.16)
add('box shear','ghef','fecd',.51,-.17,-.39,.09,.48,-.11)
add('locking jaws','badc','ijab',-.43,.12,.53,-.12,.21,.18)
add('open prism','mfne','ghab',.52,.22,.31,-.14,-.38,.16)
add=style('cinematic')
add('long shadow','ihgj','menf',.12,-.08,.32,.07,.18,.19)
add('curtain lift','cdef','klgh',.09,.14,.35,.17,-.11,.09)
add('high halo','lmkn','cdgh',.09,.19,.24,.21,.37,.03)
add('horizon fault','alik','efab',.54,-.14,.29,.16,.09,.26)
add('scene change','ijlk','adcb',-.22,.17,.39,.23,.51,.03)
add('temple doors','ijgh','cdab',.31,.25,.55,.18,.14,.07)
add=style('bass_destroyer')
add('deep shelves','efmn','ijef',.26,-.12,.13,-.04,.29,.07)
add('half step','anmb','mefn',.28,-.05,-.22,.07,.17,-.11)
add('lifted rail','mkln','efkl',.19,.11,.33,-.06,.14,.07)
add('twin piston','cdij','efij',.63,-.19,-.22,.11,.53,-.16)
add('impact vice','ghab','efnm',-.34,-.12,.62,-.18,.32,.14)
add('low thunder','abef','mncd',.59,.14,.16,-.17,.57,-.03)
add=style('trance_dream')
add('ebb tide','anmb','ijcd',.16,-.09,.33,.03,.24,.19)
add('petal turn','ghef','kldc',.24,.14,-.22,.03,.11,.20)
add('silk arc','cdlk','ghmn',.15,.22,.35,.13,.25,-.02)
add('rolling surf','ijba','efgh',.49,-.12,.33,.17,-.18,.21)
add('ribbon braid','ecfd','dacf',.35,.16,-.37,.22,.54,-.04)
add('solar wind','ijmn','cdkl',.41,.24,.62,.10,.36,-.11)
add=style('underground')
add('low slot','mnef','ijmn',.12,-.05,-.07,-.08,.21,.02)
add('shutter line','lkij','mnij',-.09,.06,.22,.02,.11,-.04)
add('air gap','klmn','ghij',.11,.11,.16,.05,-.08,.07)
add('tunnel cut','imej','efmn',.38,-.10,.16,-.06,-.13,.07)
add('side break','hakb','injm',-.22,.06,.36,-.09,.14,.08)
add('bare frame','baji','klab',.31,.12,-.19,.02,.28,-.08)
add=style('chaos')
add('tilt shift','dhai','ebkg',.27,-.09,-.19,.09,.22,.17)
add('skip corner','bhfc','ciea',-.22,.11,.32,-.09,.16,.07)
add('inside out','adcj','ghfe',.22,.17,-.29,-.05,.31,.11)
add('fault line','hidk','afje',.58,-.18,-.44,.12,.52,.04)
add('broken star','ejgb','dcif',-.47,.17,.57,-.10,-.32,.16)
add('comet fork','ncke','gbad',.43,.23,.62,-.13,-.28,.20)
local abs=math.abs
function M.select(c,book,pick,spacious,prev,older,a,d,h)
 local pool=all[book.director]
 if not pool or not c.move607 then return end
 local n=spacious and 0 or 3
 -- Keep the original silhouette for closely balanced bass, drums and
 -- high bands. Preserve gentler and harder articulation as separate sets.
 local best,alternate=pool[n+pick],pool[n+(pick==1 and (d>h and 2 or 3) or pick==2 and (a>h and 1 or 3) or (a>d and 1 or 2))]
 local prior=prev and prev.figure607
 local earlier=older and older.figure607
 local spread=math.max(a,d,h)-math.min(a,d,h)
 if spread<.32 and not (spacious and ((c.score or 0)>.90 or prev and prev.arrival and c.arrival-prev.arrival<=c.bar*24)) and prior~=c.figure607 and earlier~=c.figure607 then return end
 if best.name==prior or best.name==earlier then
  if prior==c.figure607 or earlier==c.figure607 or spread>.67 then best=alternate else return end
 end
 if best.name==prior then return end
 c.exit616=best;c.figure607=best.name;c.move607=best.move;c.profile608=best.profile
end
function M.lean(row,r,u)
 local a,b=row[r+1],row[r+5]
 local w=u*u*(3-2*u)
 return a[1]+(b[1]-a[1])*w,a[2]+(b[2]-a[2])*w
end
function M.frame(c,rank,preferred,jy)
 local i=rank%4
 local side=i%2==0 and -1 or 1
 if c.echo608 then i=(i+2)%4 end
 local target=c.exit616[i+5]
 return side*(target[3]+.22*(abs(preferred)-.69)),jy+target[4]
end
return M
