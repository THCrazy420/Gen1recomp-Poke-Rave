-- Pass1089: source-authenticated, frame-local *submission witness*. Both
-- participants must originate from independent emitters in the SAME composite
-- mesh. Floor reflections, gobo contact pools, unowned/forced/flash/sky rigs
-- do not qualify. No mutation of rows, no new cue, no output authority.
local V=...
local Beam=V.require('DirectorBeamSupport545')
local T={VERSION='dev547-shader-state-and-independent-core-2'}
local abs,min,max=math.abs,math.min,math.max
local active=setmetatable({},{__mode='k'})
local families={floor_led_grids={bus='floor',primitive='led'},architectural_uplight={bus='environment',primitive='ray'},silhouette_lighting={bus='environment',primitive='ray'},star_curtains={bus='environment',primitive='led'}}
local function finite(x)return type(x)=='number' and x==x and abs(x)<1e8 end
local function int(x)return finite(x) and x%1==0 end
local function admitted(x)return x=='director' or x=='director-score'end
local function reject(q,why) q.invalid=q.invalid or why;return false end
local function sourceMatch(a,b)
 if not a or not b then return false end
 for _,k in ipairs({'planId','lease','index','serial','recording','lead','other','lane','pattern','preference','depth'})do if a[k]~=b[k] then return false end end
 -- Same plan sample (not just same scene or a nearby clock). Decoder itself
 -- may advance inside its existing 80ms witness while GPU geometry builds.
 return abs(a.sourceTime-b.sourceTime)<=.00001 and abs(a.planTime-b.planTime)<=.00001
end
local function snapshot(q,rows,first,last,target)
 if rows~=q.rows or not int(first) or not int(last) or first<1 or last-first~=5 or first%6~=1 or last>200000 then return reject(q,'invalid_vertex_range')end
 local refs,values={},{}
 local a,tag
 for i=first,last do
  local r=rows[i];if type(r)~='table' or q.indices[i] then return reject(q,'missing_or_overlapping_row')end
  local v={};for k=1,11 do if not finite(r[k])then return reject(q,'invalid_vertex')end;v[k]=r[k]end
  if r[7]<=.001 or r[7]>1 then return false end
  -- Class 2 is a haze/halo, not independent core emission. Experimental
  -- contrast/coverage/monument tags have a different shader contract.
  -- Keep only standard additive primitives (base shape 0..1; +8 auto core).
  local optical=r[11]
  if not ((optical>=0 and optical<=1) or (target=='beam' and optical>=8 and optical<=9)) then return false end
  if tag and abs(tag-optical)>1e-9 then return reject(q,'mixed_primitive_class')end;tag=optical
  if a and abs(a-r[7])>1e-9 then return reject(q,'mixed_primitive_alpha')end;a=r[7]
  refs[#refs+1]=r;values[#values+1]=v
 end
 for i=first,last do q.indices[i]=true end
 q.spans[#q.spans+1]={first=first,last=last,refs=refs,values=values,target=target}
 local b=q.stats[target];b.primitives=b.primitives+1;b.minAlpha=min(b.minAlpha,a);b.maxAlpha=max(b.maxAlpha,a);b.alphaSum=b.alphaSum+a
 return true
end
local function stats()return {primitives=0,minAlpha=1,maxAlpha=0,alphaSum=0}end
function T.begin(rows,segs,n,epoch,f,get,t,pattern,rapid,solo,decoder,map,renderId)
 if type(rows)~='table' or not int(renderId) or not int(epoch) or type(map)~='string' or map=='' then return nil,'invalid_frame_identity' end
 local proof=Beam.inspect(segs,n,epoch,f,get,t,pattern,rapid,solo,decoder)
 if not proof.qualified then return nil,proof.status end
 if not finite(proof.serial) or type(proof.recording)~='string' or proof.recording=='' or type(proof.lease)~='string' or proof.lease=='' then return nil,'invalid_source_identity' end
 local token={};local eligible={}
 for i=1,n do local s=segs[i];if Beam.eligibleCore(s,epoch) then eligible[s]=s[12]..':'..s[13]end end
 active[token]={rows=rows,proof=proof,map=map,renderId=renderId,epoch=epoch,get=get,eligible=eligible,seenHeads={},spans={},indices={},families={},stats={beam=stats(),partner=stats()},settings={raveSupportDialogue537=get('raveSupportDialogue537'),raveProMaster=get('raveProMaster'),raveFlashSafety=get('raveFlashSafety'),raveLaserPattern=get('raveLaserPattern'),raveLasers=get('raveLasers'),raveFloorLights=get('raveFloorLights'),raveEnvironmentLight=get('raveEnvironmentLight'),raveGoboAnimation=get('raveGoboAnimation')},stage='beam'}
 return token,'source_and_post_shutter_core'
end
function T.beam(token,rows,first,last,s,epoch)
 local q=active[token];if not q or q.stage~='beam' or q.invalid then return false end
 local id=q.eligible[s];if not id or epoch~=q.epoch or not Beam.eligibleCore(s,epoch) or q.seenHeads[id] then return false end
 if last<first then return false end -- culled, not a rendered head
 if snapshot(q,rows,first,last,'beam') then q.seenHeads[id]=true;return true end
 return false
end
function T.partner(token,rows,f,get,t,pattern,rapid,solo,decoder,map,renderId,forced)
 local q=active[token];if not q or q.stage~='beam' then return false end
 if q.invalid or rows~=q.rows or q.map~=map or q.renderId~=renderId or forced~=nil then return reject(q,'foreign_or_forced_composite')end
 if q.stats.beam.primitives<1 then return reject(q,'no_emitted_core')end
 if q.proof.lane=='gobo' then return reject(q,'gobo_separate_render_transaction')end
 local p,why=Beam.sourceProof(f,get,t,pattern,rapid,solo,decoder)
 if not sourceMatch(q.proof,p) then return reject(q,'partner_source_'..(why or 'mismatch'))end
 if get('raveProMaster')~='on' then return reject(q,'pro_master_off')end
 q.stage='partner';return true
end
function T.emitPartner(token,rows,first,last,family,primitive,bank,owner)
 local q=active[token];if not q or q.stage~='partner' or q.invalid then return false end
 local def=families[family];if not def or def.bus~=q.proof.other or def.primitive~=primitive then return false end
 if q.get('ravePro_'..family)~='on' or type(bank)~='table' or bank.shutter~=true or not admitted(bank.ownerDimmer) or not admitted(bank.ownerMotion) or not admitted(bank.ownerColor) or not finite(bank.dimmer) or bank.dimmer<=.001 or bank.dimmer>1 or type(owner)~='table' or owner.id~=family or owner.bus~=def.bus or type(owner.owner)~='table' or not admitted(owner.owner.dimmer) or bank.ownerDimmer~=owner.owner.dimmer or bank.ownerMotion~=owner.owner.movement or bank.ownerColor~=owner.owner.palette or type(owner.groups)~='table' or owner.groups[bank.slot]~=bank or type(bank.id)~='string' or bank.id:sub(1,#family+6)~=family..':bank-' then return false end
 if snapshot(q,rows,first,last,'partner') then q.families[family]=true;q.settings['ravePro_'..family]='on';return true end
 return false
end
-- Record the REAL normal selection, not a substitute or an injected family.
-- Distinguish absent eligible selection from selected but culled/closed/invalid.
function T.selection(token,report)
 local q=active[token];if not q or q.stage~='partner' or type(report)~='table' or type(report.systems)~='table' then return false end
 q.selection={};q.selectedEligible=0;q.selectedEligibleVertices=0
 for _,r in ipairs(report.systems) do
  if type(r)=='table' and type(r.id)=='string' and int(r.vertices) and r.vertices>=0 then
   local d=families[r.id];local eligible=d~=nil and d.bus==q.proof.other
   q.selection[#q.selection+1]={id=r.id,vertices=r.vertices,eligible=eligible}
   if eligible then q.selectedEligible=q.selectedEligible+1;q.selectedEligibleVertices=q.selectedEligibleVertices+r.vertices end
  end
 end
 return true
end
-- Verify the exact rows that will be sent, including all final alpha values.
-- Never use a synthetic vertex, cached earlier draw, or fallback overlay.
function T.seal(token,rows,n,epoch,map,renderId)
 local q=active[token];if not q then return false end
 if q.invalid then return false end
 if q.stage~='partner' or q.stats.partner.primitives<1 then
  local why='no_independent_partner_vertices'
  if q.selection then
   why=q.selectedEligible==0 and 'no_eligible_partner_selected' or q.selectedEligibleVertices==0 and 'selected_partner_no_geometry' or 'selected_partner_no_admitted_core'
  end
  return reject(q,why)
 end
 if rows~=q.rows or not int(n) or n%6~=0 or epoch~=q.epoch or map~=q.map or renderId~=q.renderId then return reject(q,'stale_composite')end
 for _,s in ipairs(q.spans)do
  if s.last>n then return reject(q,'truncated_composite')end
  for j=1,6 do local r=rows[s.first+j-1];if r~=s.refs[j]then return reject(q,'recycled_vertex')end
   for k=1,11 do if r[k]~=s.values[j][k]then return reject(q,'changed_vertex_after_proof')end end
  end
 end
 q.stage='sealed';q.vertexCount=n;return true
end
function T.finish(token,upload,began,haze,core,decoder,map,renderId,shader)
 local q=active[token];if not q then return {status='no_transaction',qualified=false,noOutputAuthority=true}end
 active[token]=nil
 local report={qualified=false,sourceTime=q.proof.sourceTime,planId=q.proof.planId,lease=q.proof.lease,serial=q.proof.serial,index=q.proof.index,recording=q.proof.recording,map=q.map,renderId=q.renderId,epoch=q.epoch,lead=q.proof.lead,other=q.proof.other,lane=q.proof.lane,pattern=q.proof.pattern,preference=q.proof.preference,beam=q.stats.beam,partner=q.stats.partner,families=q.families,vertexCount=q.vertexCount,noOutputAuthority=true,framebufferVerified=false}
 local why=q.invalid
 if not why and (q.stage~='sealed' or not(upload==true and began==true and haze==true and core==true)) then why='gpu_submission_unproven' end
 if not why and (map~=q.map or renderId~=q.renderId or type(decoder)~='table' or decoder.authority~='source' or decoder.playing~=true or decoder.paused==true or decoder.serial~=q.proof.serial or decoder.showId~=q.proof.recording or not finite(decoder.decoderSeconds) or decoder.presentation1177~=nil and (not finite(decoder.presentation1177) or abs(decoder.presentation1177-decoder.decoderSeconds)>.250001) or abs((decoder.presentation1177 or decoder.decoderSeconds)-q.proof.sourceTime)>.08)then why='late_decoder_or_map_change'end
 if not why then for k,v in pairs(q.settings)do if q.get(k)~=v then why='late_setting_change';break end end end
 -- A successful draw alone is not sufficient. A failed uniform or blend
 -- operation can leave the previous pass state active even if draw returns.
 local shaderKeys={'depth','vp','curve','axis','hazeBlend','hazePass','coreBlend','corePass'}
 if not why then
  if type(shader)~='table' then why='shader_state_unproven'
  else for _,k in ipairs(shaderKeys)do if shader[k]~=true then why='shader_state_'..k;break end end end
 end
 report.shaderState=shader;report.selection=q.selection;report.selectedEligible=q.selectedEligible;report.selectedEligibleVertices=q.selectedEligibleVertices
 report.status=why or 'paired_same_mesh_submitted_shadow';report.qualified=why==nil
 -- These are real emitted alpha ranges, NOT normalized gain headroom or lumens.
 -- The pro floor/environment rows do not yet consume Craft.gain for that bus;
 -- never call the old scalar proposal with invented baselines.
 report.liveTransferAllowed=false;return report
end
return T
