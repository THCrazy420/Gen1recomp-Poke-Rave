# Lights Without Lasers · 4.2.0-dev.7

Download **rave_fx-4.2.0-dev.7.zip** from the [release](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.2.0-dev.7) for a complete install. Use the original [4.1.0 installer](https://github.com/THCrazy420/Gen1recomp-Poke-Rave/releases/tag/4.1.0) to return to stable.

## Build from local files

Start with the full original rave_fx-4.1.0.zip file and Python 3.11 or later. Run from the checkout root with a new destination file.

    python3 build.py rave_fx-4.1.0.zip rave_fx-4.2.0-dev.7.zip

The 54 editable files in overlay contain the cumulative changes since 4.1.0. The base supplies the unchanged code, music and art. The builder compares every overlay file against its compressed record and checks the input, parts and final SHA-256. Allow at least 400 MB for the output. Use --edited after modifying the overlay to repackage a local build. Only existing overlay paths are included.

| File | SHA-256 |
| --- | --- |
| 4.1.0 donor | 497054fda966ab82e728c16e2dd0f929faab5210a20080563b971d37cb82529e |
| 4.2.0-dev.7 | ec562b1a6d70c2a31f170726d28822b4041eab5abf45a21422e3862959ca2f9d |

## Guides

* [Performance and testing](docs/TESTING.md)
* [Install, safety and controls](overlay/00_START_HERE_4.2.0-dev.7.md)
* [Lighting without lasers](docs/LIGHTS.md)
* [Director choices](docs/DIRECTOR-SCORE.md)
* [Poke DAW and Light FX](docs/STUDIO.md)
* [Personal music and optional stem input](docs/PERSONAL.md)

The original game, test fixtures and user settings are separate. Keep a backup of your install, projects and settings. This release still requires low-end device testing.
