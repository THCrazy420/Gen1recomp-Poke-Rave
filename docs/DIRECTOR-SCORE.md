# Pass 1178 • Release choreography and timing

## Music to movement

The same score compiler runs for the built-in recordings, analyzed imports and linked files. Each production plan reads the existing recording evidence. The change in DirectorDynamics607 forwards the checked bar measurements it already used for each figure. Personal recordings use their measured pre/post windows and any available phrase role from the import planner.

DirectorComposition1177 weighs the change in bass share, returning mid and upper registers, pulse and spectral change, relative energy lift, a motif's earlier appearance, the available space and a later climax. These are staging decisions. A high register is not evidence of a named instrument. A weak grid gets less pulse-driven action and more breathing room. No event is manufactured to fill an unscored gap.

The score examines standard and gentle releases together, in chronological order. An immediate repeat is discouraged. A recurring theme can bring a familiar movement back. The statement count still reverses wings independently for each type of release. Hold, mirror, soft and full marks retain their authority. The chosen reason is available through each cue's why1178. The Inspector's style applies only to one Director and recording identity. Auto follows the score, Melody favors a returning high line, Low end favors the bottom register, Space makes room around the lead and Contrast emphasizes the change from the previous section. These are preferences. A protected handoff, a user veto or missing source data wins.

The seven artists use their own tables of movements and bank positions. At the first gentle release in Melodic Symbiose, the planned responses at 90.020 seconds are as follows.

| Director | Sequence | Four-bank composition |
| --- | --- | --- |
| Headliner | Melodic bloom | Rising wings |
| Laser Architect | Receding tunnel | Clear centre |
| Cinematic | Horizon peel | High curtain |
| Bass Destroyer | Low recoil | Low shelves |
| Trance Dream | Twin helix | Passing crest |
| Underground | Open centre | Outer echo |
| Chaos | Diagonal fracture | Broken axis |

The table is derived from the default export. There is no song-name exception. Nine shared layouts provide an opening width, height and pulse offset for each of the four ranks. The opening and reply goals are handed to the existing finite world exit solver. Counter rails, Passing crest and Broken axis ask for one crossing before the cadence. Stage and motor constraints can alter or deny individual targets. These decisions cannot count visible beams, certify brightness or guarantee an unobstructed view.

A long eligible phrase may finish with a single pickup or retreat if the next scene changes energy. It leaves the lead bank on its original path and returns to the original boundary pose. Short passages, unresolved grids, saved scene marks and existing folds are excluded. The entire fill is a movement inside a phrase. It adds no attack, flash or optical event.

## Pulse timing and persistence

DirectorConcert1175 uses the measured pulse period at the release. It searches the existing tempo map at compile time and keeps only relevant changes near that cue. A delay or fade expressed in beats integrates those fractional pulses across tempo changes. The Echo answer starts recovering after two pulses at all three groupings. Bar-relative transitions, including the planned two-bar path and the existing tail, stay relative to the bar. The original cue window always wins. An early tail can obscure a longer manual delay. Shorter window caps keep the moving banks inside the release. Unverified music retains the existing fallback pulse length.

The saved style occupies a separate identity-checked slot per recording, duration and Director. Save rejects an unreadable or mismatched slot, verifies readback and advances the existing plan revision. An already held performance stays intact. Recompilation picks up the edit. Mix, marks, regions and source music stay independent. No new per-frame reads, emitters or render passes are used for these decisions.

## Evidence

The default LuaJIT export covers all 560 programmes and 11,963 scenes, including 1,127 scheduled releases. Of these, 294 are soft and 35 share protected accents. The selected sequence changed at 821 releases relative to dev.3. The 161 recording arrivals previously had seven distinct combinations of seven Director choices. This run has 49. Every Director uses five sequences for soft returns, with four or five different first choices across the 24 eligible tracks. These counts measure the schedule only.

Two existing numerical captures ran as imported and linked recordings. All 280 scheduled Echo delays agree with the measured two-pulse interval within 1 ms. The response curve could be isolated in 272 cases, all within 1 ms. Eight six-pulse cases entered their tail too soon and were excluded from that check. The earlier half-bar implementation had 40 such exclusions. The test harness simulates cache and hash identity. No playback latency or rendered timing claim follows. The separate tempo-change fixture exercises the five explicit Mix shapes, three groupings and all seven Directors, including 105 envelope checks, 21 phrase-fill checks and style persistence, isolation and storage failures.

Run from the engineering tree. The final audit also compares the independent programme export when present. Wait for that export to finish before running the audit.

    python3 qa/lua qa/v4/score1178.lua > qa/v4/score1178.log
    python3 qa/lua qa/v4/style-clock.lua src > qa/v4/style-clock.log
    python3 qa/lua qa/v4/meter.lua src normal same > qa/v4/meter.tsv
    python3 qa/lua qa/v4/meter.lua src normal swap >> qa/v4/meter.tsv
    python3 qa/v4/decision-audit.py > qa/v4/decision-audit.log

The decision table identifies each cue by recording, Director and source arrival. The meter table columns are capture, route, Director, pulses per bar, source arrival in seconds, pulse rate, local bar seconds, expected delay, compiled delay and observed response onset or tail exclusion. The last three quantities are seconds relative to the arrival.

## Remaining review

Check perceived separation, continuity at real terrain obstacles, visibility during uninterrupted motion, callbacks with a very short lead, strong low-end music with exposed vocals, very slow tempo maps, unusually dense automated curves and manual holds on physically constrained devices. Verify persistence on real restart and handheld storage. The Inspector explains the intended arrangement. Visibility and frame pacing require separate native evidence.
