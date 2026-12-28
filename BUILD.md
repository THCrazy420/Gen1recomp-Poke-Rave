# Poké Rave • dev.607 Pass1167 • personal music

This development branch contains the source changes since [4.0.1](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.0.1) and a local builder. **The branch ZIP is a source update.** Use the complete mod ZIP produced below for installation. The existing GitHub release stays available for rollback.

## Build the complete mod

1. Download the mod ZIP attached to 4.0.1 and leave it compressed. Keep a backup. Use your own copy of the host and game.
2. Download and extract [the source branch](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/archive/refs/heads/dev607-pass1167-imports.zip). Open a terminal in the folder containing this file and build.py. Leave about 400 MB free for the new file.
3. Run the command below with Python 3.11 or newer. Use the actual path to your 4.0.1 ZIP. On Windows the launcher may be called py.

```sh
python3 build.py "POKE_RAVE_DEV607_PRIVATE_FULL_WINDOWS_MOD.2.zip" "POKE_RAVE_DEV607_PASS1167.zip"
```

4. Check for the verified result, then back up preferences, shows, projects and saves. Import the new full ZIP or use an empty mods/rave_fx directory with manifest.json at its root. Enable only one copy of Poké Rave. To roll back, reinstall your original full ZIP into a clean directory.

The standard library builder reads the 4.0.1 archive and the overlay in this branch. It regenerates 130 numeric analysis pages from the existing two analysis banks. All 347 audio entries stay unchanged. The normal build checks the base, each source file, the complete output hash and ZIP integrity. It refuses to overwrite an existing file. The reference environment used CPython 3.12.14 and zlib 1.3.2. Different compression libraries can change the final hash. Developers can pass `--edited` to test changes to existing overlay files. That mode produces an unverified local build.

| Archive | SHA-256 |
|---|---|
| Original 4.0.1 | `ce42f77cbbd930990dda2b246512aebe04b44f5d67bbc9046c9f6483b56788f6` |
| Pass1167 private.15, 375,389,899 bytes | `fdc8bee5066591b3559ef6849032b49a48faff49eb2adb94abc5830aa5bea9ee` |

## What to try

Use Add Music File or, on desktop, Link Music Folder. Pick a Director and start several seconds before an arrival to let the lasers gather. All seven Directors can now respond to measured builds, soft and harder returns, sustained reductions and prominent moving lead lines. Playback-time measurements also steer supporting light and atmosphere. The [player guide](overlay/00_START_HERE_DEV607_PASS1159.md) explains the Music Monitor.

This is an **evaluation build**. Native Yellow testing used Gen1Recomp 0.4.12 and DramaticShapeVoxelMod 1.11.2 on a Linux software renderer with two re-encoded tracks. The measured laser story registered on all 97 sampled updates. A dominant line may be a voice or an instrument. The first decode can take several seconds. A linked release looked dim. Against private.14, peak process memory decreased, but average Max update intervals increased by 35.8% for the file and 16.7% for the folder. These tests do not establish phone performance, Crystal compatibility, visual approval or audible synchronization.
