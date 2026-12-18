<div align="center">

**Minecraft Clock for [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell).**

The clock item from Minecraft, pixel for pixel, turning with your local time.
On the desktop and as a card in the dashboard.

[Getting started](#getting-started) · [How the dial is picked](#how-the-dial-is-picked) · [Settings](#settings) · [Licence](#licence-and-mojang-assets) · [Changelog](CHANGELOG.md)

</div>

| Desktop widget | Dashboard card |
| --- | --- |
| ![The clock on the desktop at noon](docs/desktop.png) | ![The clock card in the dashboard](docs/dashboard.png) |

## Getting started

### Requirements

| Dependency | Version | Needed for |
| --- | --- | --- |
| Dux Modular Shell | 2.0.0 or newer | Everything |
| `unzip` | Any | Taking the clock out of the Minecraft client jar, once |

### 1. Enable

**Settings → Plugins**, turn **Minecraft Clock** on, or `dms ipc call plugins enable mcClock`.

On the first start the plugin downloads the latest Minecraft release client from Mojang (about 43 MB), checks it against Mojang's SHA-1, keeps only the clock files in `~/.cache/dms/plugins/mcClock` and deletes the jar. Until then the widget says *Downloading the clock from Mojang…*; if it fails, it says so and offers **Retry**.

### 2. Add it

| Where | How |
| --- | --- |
| **Desktop** | Desktop edit mode → add widget → **Minecraft Clock** |
| **Dashboard** | Open the dash, hover the selected page icon, click the pencil, **Add widget** → **Minecraft Clock** |

## How the dial is picked

Everything comes from the files in the client jar (26.4.1 when this was written), not from guesses:

- `assets/minecraft/items/clock.json`: in the overworld, `range_dispatch` on `minecraft:time` with `source: daytime`, `scale: 64`, thresholds `0, 0.5, 1.5 … 62.5` for `clock_00 … clock_63`, and `63.5` back to `clock_00`. So the frame is the daytime value × 64, rounded.
- `daytime` is the sun angle / 360. `data/minecraft/timeline/day.json` takes the sun angle from 0° at tick 6000 (noon) to 360° one day later, eased by `cubic_bezier(0.362, 0.241, 0.638, 0.759)`.
- Your local time is mapped onto the 24 000-tick day (06:00 = tick 0, noon = tick 6000). Noon shows `clock_00` (sun on top), midnight `clock_32` (moon on top), 18:00 `clock_14`, 06:00 `clock_50`.

The dial lingers around noon (about 33 min a frame) and hurries around midnight (about 19 min). One timer fires when the next frame is due, never in between. The in-game *wobble* (the needle overshooting after a jump, e.g. after sleeping) is left out: a desktop clock never jumps.

`node tests/clockMath.test.js` checks the frame maths over a whole day.

## Settings

| Setting | What it does |
| --- | --- |
| **Desktop size** | Screen pixels per texture pixel on the desktop (×1 to ×32). Whole numbers only, so every texel stays square. The dashboard card takes the largest whole size that fits its cell. |
| **Show the time** | The time as text under the clock. |
| **Time format** | Like the shell, 24 hours or 12 hours. |

## Troubleshooting

- **Download failed**: check your connection and that `unzip` is installed, then click **Retry**. The DMS log (`journalctl --user -u dms.service | grep mcClock`) says which step failed.
- **Start again from a clean cache**: `rm -rf ~/.cache/dms/plugins/mcClock`, then `dms ipc call plugins reload mcClock`.

## Licence and Mojang assets

The plugin's code is MIT ([LICENSE](LICENSE)). The clock textures and models are Mojang's and are **not** in this repository, and must never be committed or redistributed: the [Minecraft EULA](https://www.minecraft.net/eula) and [Usage Guidelines](https://www.minecraft.net/usage-guidelines) do not allow sharing the game's assets. The plugin downloads them on your machine from Mojang's own servers, as the launcher does, for your personal use. Not an official Minecraft product; not approved by or associated with Mojang or Microsoft.
