# Director Studio test notes • 4.2.0-dev.4

This is a prerelease for testing. Use [4.1.0](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.1.0) for the stable release. The engineering comparison below uses the immediately preceding 4.2.0-dev.3. Development measurements do not establish a speedup or visual approval on a player’s device.

## What changed on the score

All 560 song and Director combinations were evaluated. The schedule preserved 11,963 scene boundaries and all 1,127 scheduled arrivals, including 294 soft ones. The selected movement sequence changed at 821 arrivals. The seven Directors together used 49 different combinations of movement names at 161 underlying musical moments, up from seven. This measures diversity of decisions. A particular target can be blocked in the world. The 21 songs without scheduled bank releases still have phrase scores. No synthetic drops were inserted to fill them.

The test harness checked all 560 opening transfers into Light FX, their undo operations, and a preview at every scheduled arrival. A 1,617-case settings sweep checked 32,340 plan and movement combinations. Safety controls, disabled settings, cue conflicts and held attacks still take precedence. The paired accent checks found zero missing samples or unexpected changes to identity and focus out of 6,258 attack samples.

Two cached feature captures were assigned to both personal music routes. Echo delay matched two pulses across 280 cases including three, four and six pulses per bar. Of those, 272 response curves could be measured independently and all 272 were within 1 ms. Eight tails obscured the response. The optional family color function admitted 130 of 224 probes per personal route and protected the other 94. These results do not measure speaker delay or guarantee correct detection for an arbitrary recording. Optional aligned stem tests used synthetic signals.

## Mod-wide checks

The audit checked the manifest and compiled all 485 runtime Lua files. Dynamic references matched the previous host dependencies. The archive check verified every member and all 569 original assets against stable. The source build and both rollback directions reproduced their target ZIP hashes.

104 selected historical tests covered the wider mod. The initial comparison returned 90 passes on both versions, 11 failures on both, two timeouts on both and a timeout on dev.3 alone. Follow-up cases identified stale fixtures, outdated UI expectations and missing host substitutes. Six older source or motion comparisons still disagree with obsolete or historical baselines on both versions. Two old full-catalogue jobs exceeded the test limit. There is no claim that every historical test passed. A separate Kanto layout harness exercised all 20 workspaces across six sizes. Native tests use a real Yellow host with a temporary profile, virtual input and software graphics. That setup cannot establish real phone, console or Crystal behavior.

## Frame pacing

The first implementation was slower and was reworked before packaging. The revised motor shares a formation's local movement and preserves each fixture’s independent target, projection and travel. A comparison against the unshared implementation matched 752,640 positions and on/off flags across seven Directors. A separate 301,056-target comparison checked the spread of exit planning. It reduced the peak number of searches in a sampled frame from 197 to 36 with 4,137 searches in both runs.

On three alternating 192-head LuaJIT trials per version, 30,240 steps each, the final planner averaged 2.051 ms versus 1.974 ms on dev.3. The average of 120-step block 95th percentiles rose from 7.47 to 7.92 ms. The average block 99th percentile fell from 17.39 to 15.16 ms. The single largest sample fell from 185.55 to 125.11 ms. Average block peak Lua heap was 21,738 versus 21,625 KiB. These are CPU measurements of a synthetic planner workload during other QA activity. Individual runs varied. This build still has a small average cost increase and retains a risk of stalls. No visual setting was reduced to obtain these results.

## What to check in play

Keep the startup warning and choose suitable motion and flash settings. In a fixed first-person view compare the gentle opening around 1:30.020 in Melodic Symbiose, the protected accent near 3:15.025 and the handoff after each. Check both uninterrupted playback and a seek into the song. In a linked folder song, set the downbeat, verify the grid and compare Echo with Auto. Check locked cues before and after Capture. Back up your existing settings and projects before testing. Physical low-end devices, long sessions, unfamiliar music, Crystal and full artistic review are outstanding.

The same 104 cases were run again on the optimized source. All 104 returned the same status as the initial dev.4 audit.
