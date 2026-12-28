-- Source-time musical contrast for the existing Director. Call once after
-- decoder qualification on the shared festival frame, never per emitter.
-- Reuse measured spectrum groups and positive flux over the preceding 60 ms.
-- No decoder reads, state, wall clock, allocations, or optical authority.
local V=...
local M={}
local abs, max, min, huge = math.abs, math.max, math.min, math.huge
local function unit(x) return min(1,max(0,x)) end
local function measured(x) return type(x)=='number' and x>=0 and x<=1 end
local function seconds(x) return type(x)=='number' and x>=0 and x<huge end
local function quiet() return 0,0,0,0,0 end

-- All five results are zero on abstention. The first four are relative
-- evidence for a line, bass weight, percussion and air. Weight their
-- influence by the last value. No claim of stem or solo identification.
function M.read(f,t)
 if type(f)~='table' or f.decoderQualified577~=true or f.decoderAuthority576~='source'
    or f.spectrumActual~=true or not seconds(t) or not seconds(f.time)
    or abs(f.time-t)>.080 then return quiet() end
 local track=f.track
 if type(track)~='table' or type(track.file)~='string' or track.file==''
    or track.myBeat or track.recordingSilent or f.playerMusicSilence or f.livingHardOff
    or f.raveEnabled==false or f.raveBlackout or f.paused or f.livingAuthoredPriority
    or f.userEventOverride or f.lightingIntent=='blackout' or f.lightingIntent=='finale_blackout'
    or (f.blackout~=nil and (not measured(f.blackout) or f.blackout>=.70)) then return quiet() end
 -- WorldTour may still be observing the previous deck at a handoff.
 if (f.worldTourSongSerial576~=nil and f.worldTourSongSerial576~=f.serial)
    or (f.worldTourTime~=nil and (not seconds(f.worldTourTime) or abs(f.worldTourTime-t)>.080))
    or (f.decoderDrift577~=nil and (not seconds(f.decoderDrift577) or f.decoderDrift577>.080))
    then return quiet() end

 local sub,bass,mid,pres=f.spectrumSub,f.spectrumBass,f.spectrumMid,f.spectrumPresence
 local lm,bright,air,flux=f.spectrumLowMid,f.spectrumBrilliance,f.spectrumAir,f.spectralFlux
 if lm==nil then lm=mid end
 if not (measured(sub) and measured(bass) and measured(lm) and measured(mid)
    and measured(pres) and measured(bright) and measured(air) and measured(flux)) then return quiet() end
 -- Use only measured energy for the noise gate. Proxy kick/lead and
 -- residual flux alone must never cause an accent in a silent section.
 local peak=max(sub,bass,lm,mid,pres,bright,air)
 if peak<=.055 then return quiet() end
 local u=unit((peak-.055)/.245)
 local activity=u*u*(3-2*u)
 -- Compensate for the typical high-frequency rolloff of the measured
 -- catalogue. These are broad normalized ranges, not physical loudness.
 local low=unit((sub*.57+bass*.43)*1.35)
 local body=unit((lm*.20+mid*.52+pres*.28)*2.05)
 local top=unit((bright*.54+air*.46)*2.85)
 local transient=unit(flux*1.9)
 local leadWeight,pressure,hit=body,low,transient
 -- Original 30 uses a beat-phase kick proxy. Do not turn that proxy
 -- into an observed hit. Imported spectra carry texture evidence only.
 local custom=track.custom or track.imported
 if not custom and track.file:find('festival50/',1,true)==1 then
  local lead,line,kick,snare,hat,vocal=f.lead,f.bassLine,f.kick,f.snare,f.hat,f.vocal
  if not (measured(lead) and measured(line) and measured(kick)
       and measured(snare) and measured(hat) and measured(vocal)) then return quiet() end
  leadWeight=body*(.55+.45*lead)*(1-.28*vocal)
  pressure=low*(.65+.35*line)
  hit=transient*.55+max(kick*low,snare*body,hat*top)*.45
 end
 -- Sustained midrange is more legible between attacks. Upper texture
 -- recedes under percussion, avoiding two simultaneous competing calls.
 local lead=leadWeight*(1-.40*transient)
 local drums=hit*(.28+.72*max(low,body,top))
 local sheen=top*(1-.34*transient)
 local contrast=max(low,body,top)-min(low,body,top)
 local confidence=activity*(.34+.48*contrast+.18*transient)
 if custom then
  confidence=confidence*.55
  local fplan=f.directorProduction488
  local score=fplan and fplan.eventScore499
  if score and score.import612 and score.path==track.file and not fplan.blocked and fplan.applied
     and V and V.require and V.require('DirectorImportPerformance612').matches(score.import612,track) then
   local line,bottom,punch,wash=V.require('CustomMusic').live612(track,t)
   if line then
    lead=.62*lead+.38*line*(1-.35*punch)
    pressure=.66*pressure+.34*bottom
    drums=.46*drums+.54*punch
    sheen=.72*sheen+.28*wash
    confidence=min(.83,confidence+.24*activity)
   end
  end
 end
 return unit(lead),unit(pressure),unit(drums),unit(sheen),unit(confidence)
end
-- The same measured frame supports seven subjective readings. Each pair
-- is a crossfade between bass and percussion, then line and upper texture.
-- The last weight sets whether the first or answering motion gets emphasis.
-- Continuous weights avoid changing a booked role on a one-frame attack.
local blend12={
 headliner={.60,.74,.54},laser_architect={.27,.42,.45},
 cinematic={.78,.29,.34},bass_destroyer={.81,.59,.71},
 trance_dream={.37,.88,.29},underground={.41,.78,.63},chaos={.22,.37,.57}
}
function M.interpret(f)
 f.livePulse12,f.liveFloat12,f.liveBalance12=nil,nil,nil
 local confidence=f.liveConfidence12
 if not confidence or confidence<=0 then return end
 local plan=f.directorProduction488
 local score=plan and plan.eventScore499
 local mix=score and blend12[score.director]
 if not mix or plan.blocked or not plan.applied or not f.track or score.path~=f.track.file then return end
 local pulse=mix[1]*f.liveBass12+(1-mix[1])*f.liveDrums12
 local float=mix[2]*f.liveLead12+(1-mix[2])*f.liveAir12
 f.livePulse12=pulse*confidence
 f.liveFloat12=float*confidence
 f.liveBalance12=confidence*(pulse*mix[3]-float*(1-mix[3]))
end
return M
