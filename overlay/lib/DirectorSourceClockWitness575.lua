-- Pass575: QA-only post-clock witness. No renderer ownership or settings.
local M={VERSION='PASS575_DECODER_SOURCE_RENDER_CONSISTENCY'}
local abs=math.abs
local function finite(v)
 v=tonumber(v)
 if not v or v~=v or v==math.huge or v==-math.huge or abs(v)>1e7 then return nil end
 return v
end
function M.evaluate(decoder,visual)
 decoder=type(decoder)=='table' and decoder or {}
 visual=type(visual)=='table' and visual or {}
 local d=finite(decoder.decoderSeconds)
 local adjusted=finite(decoder.presentation1177)
 local aligned=d and adjusted and abs(adjusted-d)<=.250001 and adjusted or d
 local vt=finite(visual.time)
 local source=visual.directorSourceVoiceCue530
 local score=type(source)=='table' and source.fullSongEnsembleScore533 or nil
 local scoreTime=type(score)=='table' and finite(score.sourceTime) or nil
 local proof=visual.directorSourceVoiceInfo530
 local vserial=finite(visual.serial)
 local dserial=finite(decoder.serial)
 local serialAligned=vserial~=nil and dserial~=nil and vserial==dserial
 local track=visual.track
 local trackId=type(track)=='table' and (track.show or track.file or track.id) or nil
 local recordingAligned=trackId~=nil and decoder.showId~=nil and
    tostring(trackId)==tostring(decoder.showId)
 local sceneBracket=type(score)=='table' and scoreTime~=nil and
    scoreTime>= (finite(score.sceneStart) or math.huge) and
    scoreTime< (finite(score.sceneFinish) or -math.huge)
 local directorAligned=type(score)=='table' and
   tostring(score.director or '')==tostring(visual.owningDirector or visual.directorPersonality or '')
 local decoderLive=decoder.authority=='source' and decoder.playing==true and decoder.paused~=true
 local deviation= aligned and vt and abs(aligned-vt) or nil
 local scoreDeviation= scoreTime and vt and abs(scoreTime-vt) or nil
 local sourceAccepted=type(proof)=='table' and proof.id~=nil and proof.verification~=nil
   and type(score)=='table' and score.sourceClock=='original_song_seconds'
   and score.noBrightnessAuthority==true and score.noShutterAuthority==true
 local frameQualified=decoderLive and serialAligned and recordingAligned and deviation~=nil and deviation<=.080
 local precise=frameQualified and deviation<=.040
 local scoreQualified=frameQualified and sourceAccepted and directorAligned and sceneBracket and scoreDeviation~=nil and scoreDeviation<=.080
 return {version=M.VERSION,ready=d~=nil and vt~=nil,decoderTime=d,visualTime=vt,alignedSeconds1177=aligned,rawDrift1177=d and vt and abs(d-vt),
  rendererSerial=vserial,decoderSerial=dserial,serialAligned=serialAligned,recordingAligned=recordingAligned,sceneBracket=sceneBracket==true,directorAligned=directorAligned==true,
  decoderAuthority=decoder.authority,decoderPlaying=decoder.playing==true,
  paused=decoder.paused==true,visualOwner=decoder.visualOwner,
  sourceToRendererDriftSeconds=deviation,
  within40ms=precise==true,within80ms=frameQualified==true,
  sceneToRendererDriftSeconds=scoreDeviation,scoreQualified=scoreQualified==true,
  realOriginalSourceProven=sourceAccepted==true,sceneIndex=score and score.sceneIndex,
  sourceStatus=(not decoderLive and 'decoder_unqualified') or
    (not serialAligned and 'different_song_serial') or
    (not recordingAligned and 'different_recording') or
    (not frameQualified and 'clock_outside_80ms') or
    (not scoreQualified and 'original_scene_unproven') or 'qualified',
  noControlAuthority=true,noNewFixtures=true,noMotorAuthority=true,noShutterAuthority=true}
end
return M
