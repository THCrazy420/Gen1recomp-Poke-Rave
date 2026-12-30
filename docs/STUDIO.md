# Poke DAW • Director editing

## Inspect a show

Stop project playback. Go to Light FX → Timeline → Directors, or press F6 there. Choose a song. For an imported file or linked folder recording, press Load first. Choose a Cue and a 2, 4, 8 or 16 bar window. Press Designer, then Inspect.

* **Detail** cycles the musical reason for a decision, bank layout, authored or reserved ownership, answering and background roles, and scheduled recovery time at the marker. Timing is in seconds. These are score decisions. Venue substitutions, visibility, user settings, optical rules and motor travel still govern the result.
* Cycle the purple style button between Auto, Melody, Low end, Space and Contrast. Press Apply. The preference is saved for this recording and this Director. Switching artists discards an unapplied choice. This applies to recorded releases where the score offers alternative treatments.
* **Stage** freezes the private loop or uses the stopped marker. Inspect the isolated target plot from several angles, zoom or choose a rank. Back restores the previous playback state. Hand-held playback stays held. Use the existing 3D laser rehearsal for a separate sample in the world.
* **Use in DAW** stores the selected Director for this project's next automatic generation. Reset DAW restores the project's preset-based interpretation. Neither command overwrites existing cues.

## Copy one phrase

1. Select Designer → Capture. The source window and artist come from Directors. Choose a destination with Bar − and Bar +, or press Selected to start at the currently selected Light FX cue. The displayed bar numbers begin at one.
2. Choose **Family** for a shared laser curve. Choose **Rig 1-4** for independent motion and intensity curves on up to four enabled world-fixed laser fixtures, in project patch order. The rig option needs at least one suitable patch. Support roles use existing project lanes.
3. Press **Preview**. Review the number to add, replace, keep and skip. Use the Row buttons to review each decision and its intensity curve. Green means add, pink means replace, cyan means protect and orange means skip. The plot shows the selected cue's intensity envelope before fixture limits, global safety and fades. Changing the source cue, window, artist, target or rig cancels the proposal.
4. **Apply** commits a single project edit. The new cues can replace fully contained generated cues on overlapping lanes. Manual, muted, locked, timing-linked, quarantined and crossing cues stay in place. Occupied protected lanes and disabled lanes veto conflicting proposals. An authored blackout reserves all affected lanes. Review other existing cues, especially unlinked flash cues on separate lanes, before playing the combined result.
5. **Undo** removes that whole transfer while it is still the latest change. **Edit** opens the existing Curve editor at the first added cue. Edit patch trajectories in Motion. After further edits, use regular project history. Save the project normally. A future full automatic generation can replace unedited generated cues. Lock the cues you wish to retain.

The transfer copies a lighting interpretation, without the song, library path, waveform or decoder. For a measured grid the project receives the same fractional bars, with each duration and key mapped through the project's tempo and meter. **Time** indicates the estimated-grid fallback. It uses elapsed seconds from the selected bar. Material beyond the end of the current arrangement becomes audible in rehearsal only once the arrangement reaches it. Source playback and the project transport remain separate.

## Engineering notes

DirectorDesk1175 presents the menus, routes actions through the existing touch/controller interface and checks source ownership. DirectorCapture1178 uses the prepared concert book. It splits the source window at scene and scored arrival boundaries, reads the real rank and response envelopes including Mix recovery, and samples the selected preset's projected pose and movement legs for the optional patch. A foreground line can steer a patched lead and soften its answering layer. No captured cue requests a rapid flash or copies an impact. Curves obey the existing 16 intensity and 12 motion key limits, so this is an editable approximation of the score. It does not reproduce individual world-space raycasts, depth occlusion, lighting arbitration or the live optical output.

MusicMaker commits through the normal project undo history only after checking project identity, revision, cue IDs, active edits, fixture state and curve validity. DirectorProject1178 changes automatic generation in the project only. Explicit generation refreshes project event analysis in its existing cancellable job. It uses the arrangement's kick, bass, melodic, fill and energy rows, timing marks, meter and tempo. The selected artist changes the treatment, time of the reply and support layer. Builds follow their actual marker span and fills can replace a strobe pickup. A lead-dominated drop receives movement and a delayed answer. A strong bass return can retain a preset's accent. Empty marker lists can use sounding arrangement scenes without claiming a detected drop. These decisions do not infer named instruments from an arbitrary stereo recording. No new analysis runs in the game render loop.

## Evidence

Run the following from the development tree with the existing Lupa LuaJIT harness and numerical features. These checks are separate from native device testing.

    python3 qa/lua qa/v4/capture.lua src
    python3 qa/lua qa/v4/capture.lua src all
    python3 qa/lua qa/v4/capture-edges.lua src
    python3 qa/lua qa/v4/project-gen.lua src

* capture.log covers all seven Directors with a bundled recording and two personal feature captures. The test checks controls at three pane sizes, playing and stopped transitions, styles, A/B cancellation, locks, preview, stale edit rejection, reapplication, undo, curve handoff, two patches and save/reload. Constructed instrument rows test seven distinct generated cue lists, fills and melodic returns. During refinement the test exposed unnecessary reanalysis when only the project's Director changed. The source signature now distinguishes changes to the music from lighting preferences.
* capture-initial.log and capture-all.log cover the initial and refined catalogue sweeps. Each tests the opening window of every song and artist combination, a preview for each scheduled release, valid curves, project validation, commit and undo. This is programme coverage, independent of native playback or listening.
* capture-edges.log checks a forced elapsed-time transfer, active gestures, disabled lanes, overlapping boundaries, muted cues, malformed keys, busy transport, project switches and stream closure. project-gen.log covers asynchronous cancellation, stale edits, late marker updates, lock preservation, undo and redo.
* Historical music_maker_lightshow_freshness_153 and music_maker_producer_path_pass43 passed, including WAV rendering and package generation in memory. Two older harnesses did not run to completion on either dev.3 or this candidate. Pass104 omits the module loader MusicMaker requires. Pass149 expects an obsolete advaction:9 control. See daw-history.log and daw-legacy.log. Neither is counted as a pass.
* Remaining checks include actual hardware displays and controllers, audio and optical alignment, whole-project stress during long editing sessions, and hearing and seeing the transfer after different tempo maps, user edits and fixture assignments. The catalogue sweep uses a mock host. Any native evidence and its source snapshot are reported separately.
