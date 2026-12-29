# Poké Rave 4.1.0 • Kanto

For installation, download **rave_fx-4.1.0.zip** from [the 4.1.0 release](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.1.0). The release targets the Kanto source branch. The repository archive contains the source changes and a reproducible local builder. The base audio and the remaining source files stay in the original 4.0.1 mod ZIP.

## Rebuild

Use Python 3.11 or later and the original full mod ZIP attached to [4.0.1](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.0.1). From this directory run

    python3 build.py POKE_RAVE_DEV607_PRIVATE_FULL_WINDOWS_MOD.2.zip rave_fx-4.1.0.zip

Allow about 400 MB of free disk space. The builder verifies the base, all 75 editable source and asset overrides, their compressed records and the result. It regenerates 130 analysis pages from the original banks. The compressed records in release-records.zip avoid compressor version differences. That file alone is incomplete. Use --edited to try changes to existing overlay files in an unverified local build.

SHA-256 for the complete 4.1.0 mod is `497054fda966ab82e728c16e2dd0f929faab5210a20080563b971d37cb82529e`.

**Download `rave_fx-4.1.0.zip` under Assets for the complete mod.** The automatic GitHub source downloads are for development.

### Poké DAW arrives in Kanto

Open **START → Poke DAW** or choose it in the Poké Rave menu. All 20 workspaces share the new Kanto design. Use **More** on narrow screens.

- **Track View** shows a partner and a preview of the selected track. On desktop, open **Arrange → Canvas → Track view**. Pick a track, then select **Edit** to work on its source.
- **Rack Map** in **FX / Auto** lets you inspect tracks, buses, inserts and routing warnings, then jump to the channel you want.
- **Cue Finder** in **Light FX** finds cues that start in a section or carry into it. Reviewing a cue leaves playback and the playhead alone.
- Seven partner portraits use the installed game's Pokédex artwork when available. Smaller controls use dedicated pixel icons. The clip caption now follows the selected track.

### Concerts and personal music

All seven Directors can plan laser movement for imported tracks and desktop music folders. Melodic callbacks, soft drops and lead passages have more distinct choreography. Existing flash limits and manual controls still apply. For analysis details, open **Controls and Display → Developer Tools → Show Debug Info → Music Monitor**.

### Install or roll back

Back up projects, recordings, shows, settings and saves. Import the complete ZIP in Gen1Recomp or extract it into a clean `mods/rave_fx` directory with `manifest.json` directly inside. Enable one copy. Supply the host, game and any voxel mod separately. To roll back, install [4.0.1](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.0.1) in a clean profile and use your backups.

### Testing and known issues

The Kanto editor was tested with Yellow, Gen1Recomp 0.4.12 and Dramatic Shape Voxel Mod 1.11.2 across five window sizes on a Linux software renderer. At 640 × 480 some labels shorten. First analysis can take several seconds. Editor frame pacing, world rendering stalls and memory use still need work. Physical phone and console performance, controller ergonomics, audio hardware and Crystal remain unverified.
