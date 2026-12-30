# Director Studio performance preview · 4.2.0-dev.5

This prerelease keeps the dev.4 choreography and reduces temporary allocations in show planning, laser movement, clouds and weather. It also releases discarded audio sources, sample buffers and graphics resources earlier. Held decks, crossfades and prepared audio have separate ownership checks.

**Safety warning** — Bright lights, flashes and fast movement are present. Keep the startup warning enabled. Select No Flash and reduced motion as needed. Stop playing if uncomfortable.

## What changed in testing

The comparison used 4.2.0-dev.4 as the control. Each percentage below applies only to that component. None predicts total RAM or device FPS.

| Workload | Result |
| --- | --- |
| Dense dual-bank clouds, simulated graphics | Temporary Lua allocations fell from 68.35 to 20.88 KiB per frame. CPU results varied. |
| Whole-song sequence selection, 596 invocations | Mean temporary allocation fell 48.6%. Mean CPU time rose 6.3%. All 12,930 scene choices matched. |
| Laser targets, instrumented interpreter | Temporary Lua allocation fell 15.0% across 107,520 target requests. |
| Laser movement, 192 heads and 30,240 synthetic steps per build | Mean CPU time fell 4.2%. Some spikes were longer on warm playback. |

The catalog comparison covered 80 songs and all seven Directors. The 560 results matched dev.4. Separate tests checked 752,640 laser positions and 1,617 settings cases across bundled, imported and linked music. No quality settings were lowered. The tests do not establish full visual or listening approval.

## In-game limits

Native Yellow tests used Gen1Recomp 0.4.12 with DramaticShapeVoxelMod 1.11.2 on Linux with Mesa software rendering and a null audio driver. Both builds used the same 672 × 378 camera, max quality, full detail, far effects, two cloud banks, No Flash and 200% lasers. The 100 controlled positions in Melodic Symbiose matched on cue, phase, two sampled laser groups and beam count. The simulated touch test checked Poke DAW, Stage, live rehearsal, cue capture, undo and game control restoration.

Peak process memory was effectively unchanged at about 1,048 MiB. Controlled seeks were faster in one run. Ordinary playback was slower in a short sample. First world loading varied enough to reverse the comparison on a repeat. A separate dev.5 test showed a shorter first visible frame with a warm graphics driver shader cache. The installer does not change driver settings. Startup stalls, high memory use and longer frame times on some systems remain under investigation.

Three inherited tests still fail. One expects identical laser eligibility with the lead on and off. An independent test found a single case where the neutral aim is too close to its mount and the lead aim is legal. The distance guard remains enabled. Two older audio tests expect a different settings mock or mobile interface. Current companion checks passed. Physical mobile and console hardware, Crystal, long sessions and full visual approval remain open.

## Help test this preview

Compare the same camera, map, song, Director, quality and safety settings on both builds. Include a fresh start and a second visit. Try the soft release at 1:30.020 and the paired passage around 3:15.025 in Melodic Symbiose, song skips, folder imports and leaving a DAW rehearsal. When reporting a stall, include the device, game and mod versions, camera, map, song position and whether it happened again. Keep game files and personal music private.

[Director Studio controls](STUDIO.md) · [Music imports](PERSONAL.md) · [Previous test notes](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/blob/4.2.0-dev.4/docs/TESTING.md)
