-- Optional, source-bound, user-labelled foreground data. Contributions
-- grant motion roles only. No note, optical or effect authority.
local M={}
local min,max,floor,abs=math.min,math.max,math.floor,math.abs
local roles={'lead','voice','bass','drums','other'}
local offset=69
function M.valid(data,sha,duration)
 if type(data)~='string' or #data>216000+offset or #data<90+offset or
    (#data-offset)%3~=0 or abs((#data-offset)/30-duration)>.121 or
    data:sub(1,offset)~='PR1\n'..sha..'\n' then return false end
 for i=offset+1,#data,3 do
  local role,level,shape=data:byte(i,i+2)
  if role>5 or (role==0 and level~=0) or (role>0 and level<96) or shape<49 or shape>109 then return false end
 end
 return true
end

-- Clip a role to the same source window as the Director phrase. Count
-- rests against the claim and abstain on divided or intermittent leads.
function M.part(data,l,r)
 local best,wins=0,0
 local first,last=max(0,floor(l*10+.5)),min((#data-offset)/3,floor(r*10+.5))
 for i=first,last-1 do
  local role=data:byte(offset+i*3+1)
  if wins==0 then best,wins=role,1
  elseif best==role then wins=wins+1 else wins=wins-1 end
 end
 if best==0 or wins==0 then return end
 local sum=0
 for i=first,last-1 do
  if data:byte(offset+i*3+1)==best then sum=sum+1 end
 end
 if sum>(last-first)*.5 then return roles[best] end
end

-- A dominant lead or voice can be embedded in a dense arrangement. Keep
-- strong existing mix gestures. Fill only genuinely unused solo windows.
function M.enrich(a,tr,r,data)
 local list=a.solos.events
 local original=#list
 local j=1
 for _,e in ipairs(list) do e.part1178=M.part(data,e.start,e.finish) end
 local start,last,part
 local function finish()
  if not start or last-start<26 or last-start>=320 then return end
  local l,z=start*.1,(last+1)*.1
  while j<=original and list[j].finish<=l do j=j+1 end
  if j<=original and list[j].start<z then return end
  local shape,score,hits,travel,total,prev={},0,0,0,0,nil
  for k=start,last do
   local role,confidence,curve=data:byte(offset+1+k*3,offset+3+k*3)
   if role==part then
    score=score+confidence
    hits=hits+1
    if prev then travel=travel+min(abs(curve-prev),15) end
    prev=curve
   end
   total=total+prev
   shape[#shape+1]=string.char(prev)
  end
  local mean=score/(255*hits)
  if hits<.75*(last-start+1) or mean<.49 or travel<8 then return end
  local center=total/#shape
  list[#list+1]={start=l,finish=z,shape=table.concat(shape),kind=travel/hits>2.8 and 'run' or 'sustain',
   register=center<70 and 1 or center>88 and 3 or 2,id='stem:'..start,source='aligned_user_part',
   score=min(.84,.45+.42*mean),part1178=roles[part]}
 end
 for k=0,(#data-offset)/3-1 do
  local role=data:byte(offset+1+k*3)
  local t=(k+.5)*.1
  local muted=(role>0 or start) and (t>=a.duration or r.silence(tr,t))
  if start and (muted or k-last>3 or role>0 and role~=part) then finish();start=nil end
  if not muted and (role==1 or role==2) then start=start or k;last=k;part=role end
 end
 finish()
 if #list>original then table.sort(list,function(a,b)return a.start<b.start end) end
end
return M
