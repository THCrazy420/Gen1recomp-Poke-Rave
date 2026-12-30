# Player Music and linked folders

## What players should hear and see

All seven Directors can use measured changes in the low register, percussion and foreground line when planning the next phrase. Two short lines separated by a breath can now earn a continuous solo. A steady tone, a long gap or a genuine silence should keep them separate. A second, smaller return can move a supporting bank in reply without opening the stage twice. Each Director keeps its own movement budget. Timing follows the recording and the selected pulse grouping.

With Family Color enabled, a verified personal recording can borrow an existing palette slot under the same optical restrictions as the library. Ordinary movement continues to work on tracks without a verified pulse. The optional tint needs both measured timing and authenticated recording identity. File imports and linked folders share the same checks. A direct stream without a usable content digest does not qualify for this optional tint or a persistent stem file. Manual locks, local effect settings, flash safety, silence, transitions, preparation, payoff and protected short notes remain authoritative.

## Optional user-supplied stems

A stem is a separate recording of a part of a mix. The optional desktop helper reads stems you supply. It runs locally with Python 3, NumPy and FFmpeg on PATH. Gameplay never requires those packages. Ordinary Player Music works without these files.

1. Render each stem with the same start point and duration as the complete mix. Include rests. Export your parts from the same project, with matching alignment and polarity. Use at most one file per supported role. The lead and voice roles can supply additional solo contours. Bass and drums guide phrase selection. Other marks the remaining accompaniment and can prevent a false solo assignment.
2. Close Gen1Recomp. Locate the existing **mod_cache/rave_fx** folder in your current Gen1Recomp profile. The helper must target that folder. Use the exact full mix selected in Player Music. Converting or retagging it changes its file identity.
3. Run the helper with your own paths. Any subset of the five role options is allowed.

    ```sh
    python3 tools/stem-roles1178.py "Full mix.wav" \
      --cache "/path/to/mod_cache/rave_fx" \
      --lead "Guitar.wav" --voice "Vocals.wav" --bass "Bass.wav" \
      --drums "Drums.wav" --other "Backing.wav"
    ```

4. Reopen the game and select the same full mix through Add Music File or Link Music Folder. Do not put separate stems in an automatically scanned folder unless you also want them listed as songs. No stem audio is imported by the helper. To disable these roles, move the generated .bin file outside the cache with the game closed. Keep a backup. The helper refuses to overwrite an existing file.

The cache path is **custom_music/stems_v1/&lt;mix SHA-256&gt;.bin** under the chosen root. Each 100 ms record stores a role, a contribution estimate and a bounded spectral contour. The helper measures positive projection onto the mix and rejects ambiguous competition. It uses 8 kHz mono analysis buffers only. It leaves playback audio untouched. The helper is conservative about phase, codec padding, dynamics processing and panning. These can prevent a real part from qualifying. The name of a role comes from the user. Ordinary spectral analysis cannot identify a particular singer or instrument with certainty.

Only known audio formats are accepted. The game checks the mix identity, file size, frame count, role codes and ranges before using the file. The format is limited to two hours and 216,069 bytes. A matching role file stays on one of the existing two analysis pages. No new data is stored on each playlist row. No device upload, decoder or file read runs in the drawing callback. The SHA identifies the full mix. It does not certify that a user named a part correctly. Restrict these files to your own output.

## Implementation and limits

* DirectorImportPerformance612 keeps corroborated return candidates while the normal spacing rules select major arrivals. Only later returns outside preparation, release, breakdown and foreground windows receive an answer suggestion. The event allocator can decline the movement due to scene fit, an existing attack or role limits. It either annotates a nearby recorded peak or offers its own measured moment. The turn cannot add flash or brightness authority. A new pair of strong short foreground runs must have a continuous audio bed, close spacing, movement and sufficient dominance. Repeated patterns and sustained tones retain conservative checks.
* DirectorInstrumentSolo607 samples its one- and two-pulse delays backward through measured tempo sections. This applies to both ordinary and stem-assisted solo movements. Unverified material retains the original source-seconds fallback.
* DirectorStemRoles1178 annotates measured lines and fills empty spaces with dominant aligned lead or voice windows between 2.7 and 32 seconds. DirectorComposition1177 consumes the resulting phrase roles. Existing score and manual priorities remain in force. Exact copies assigned to an original catalogue score keep their catalogue interpretation.
* DirectorLaserPerformance499 keeps weak references to the measured evidence behind an admitted import book. LaserFamilyPalette531 rechecks the live track, grid, time, digest and source. It rejects copied book tables or stale evidence before the optional hue treatment. CinematicAtmos opts into reusing the three original RGB numbers on a renderer-owned pooled row. Map memory copies the three values immediately. Independent callers still receive their own snapshots. Rendering budgets and optical quality settings are unchanged.

## Reproducing the checks

Run `sh qa/v4/imports.sh` from the engineering checkout with the dev3 reference, QA numerical fixtures and Python Lupa LuaJIT harness. The first test additionally uses the optional desktop packages above. The projection test uses temporary noise files. The runtime stem test uses generated role labels alongside the two established player routes. Palette and routing probes use numerical captures and an in-memory host with substitute hashes. These cases do not constitute real-device listening or visual sign-off.

The palette run covered 840 calls. Each personal route admitted 130 of 224, with 70 preparation, 14 payoff and 10 protected-note cases withheld. Previously neither personal route admitted any. The bundled control retained 324 admissions and 68 protected-note exclusions. Negative probes covered copied event books, altered identity, unverified grids, silence, authored ownership, manual, safety and rapid gates. The renderer scratch test checked 240,000 RGB and saved-channel values and observed greatly reduced temporary allocations in a 200 × 200 synthetic row trial. CPU times varied by run. This does not measure total RAM, GPU work, native frame rate or sustained performance.

The synthetic close-return case produced one opening and a reply for all seven Directors. A conflicting original hit vetoed the reply. Long-form numerical fixtures include two hours and a rejected continuous drone. Remaining review includes listening through real mixed and separated recordings, changed or moved files, external providers, physical devices, full-speed native playback and end-to-end AV sync.

### Preparation cost

Isolated costs vary under concurrent QA. The first ABBA run in qa/v4/import-cpu.log predates the short foreground pairing and final QA. The later qa/v4/import-abba.log compares separate dev.3 and dev.4 VMs using `python3 qa/lua qa/v3/import-perf.lua ROOT` with dev3, src, src, dev3 in that order. Each VM warms up four calls and reports ten more with GC disabled during the measured region. The imported fixture increased from 27.97 and 26.07 ms to 36.77 and 37.87 ms. The linked fixture measured 19.70 and 23.08 ms versus 18.26 and 23.20 ms. An earlier sample gave the opposite trend.

To isolate the changed analyzer, `python3 qa/lua qa/v4/import-interleave.lua src` uses one process and the same resident pages while alternating the original and updated DirectorImportPerformance612 module. Each recording has 32 timed calls per version after warmup. In qa/v4/import-interleave.tsv the columns are feature capture, block, module version, CPU ms and temporary allocation KiB.

| Capture | Median CPU dev.3 | Median CPU dev.4 | Median allocation dev.3 | Median allocation dev.4 |
|---|---:|---:|---:|---:|
| Imported | 36.05 ms | 34.42 ms | 709.94 KiB | 712.44 KiB |
| Linked | 29.90 ms | 31.92 ms | 430.21 KiB | 432.08 KiB |

These measurements cover preparation of numerical evidence. They exclude cold decoding, cache reads for stems, native drawing and live audio. A small additional allocation was observed. The inconsistent CPU differences require repeated measurements on an idle target device. Neither scenario establishes the effect on playback, total RAM or cold track load.
