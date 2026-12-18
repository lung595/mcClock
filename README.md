<div align="center">

<img src="docs/images/hero.png" alt="Minecraft Clock, a plugin for Dux Modular Shell: on the left the title and four points, the exact frame the game shows, whole pixels only, a desktop widget and a dashboard card, textures fetched from Mojang on first start; on the right the desktop widget with the clock at noon, a smaller dashboard card at 18:00, and a row of four frames at 00:00, 06:00, 12:00 and 18:00" width="100%">

**The clock from Minecraft, on your desktop and in your dashboard, for [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell) (DMS).**

Pixel for pixel the item from the game, turning with your local time.
No redrawn clock, no approximations: the texture and the frame come from Mojang's own files.

[Getting started](#getting-started) · [Features](#features) · [How the dial is picked](#how-the-dial-is-picked) · [Settings](#settings) · [Troubleshooting](#troubleshooting) · [Changelog](CHANGELOG.md)

</div>

## What it looks like

| Desktop widget | Dashboard card |
| --- | --- |
| ![The Minecraft clock on the desktop widget at noon, the sun on top, over a rounded translucent tile](docs/images/desktop.png) | ![The Minecraft clock as a dashboard card at 12:55, on the dark dashboard surface](docs/images/dashboard.png) |

![The Dux dashboard overview: the Minecraft clock card top left, next to Weather, the Calendar, media controls and Screen time](docs/images/dashboard-overview.png)

## Getting started

### Requirements

| Dependency | Version | Needed for |
| --- | --- | --- |
| Dux Modular Shell (DMS) | 2.0.0 or newer | Everything |
| `unzip` | Any | Taking the clock out of the Minecraft client jar, once |

### 1. Install

From the plugin browser: **Settings → Plugins**, search for **Minecraft Clock**, click *Install*. Or from a terminal:

```sh
dms plugins install mcClock
```

<details>
<summary>Manual install</summary>

```sh
git clone https://github.com/lung595/mcClock ~/.config/dms/plugins/mcClock
```

Then click **Settings → Plugins → *Scan for plugins***.
</details>

### 2. Enable

In **Settings → Plugins**, turn **Minecraft Clock** on, or run `dms ipc call plugins enable mcClock`.

On the first start the plugin downloads the latest Minecraft release client from Mojang (about 43 MB), checks it against Mojang's SHA-1, keeps only the clock files in `~/.cache/dms/plugins/mcClock` and deletes the jar. Until then the widget says *Downloading the clock from Mojang…*; if it fails, it says so and offers **Retry**.

### 3. Add a widget

| Where | How |
| --- | --- |
| **Desktop** | Desktop edit mode → add widget → **Minecraft Clock** |
| **Dashboard** | Open the dash, hover the selected page icon, click the pencil, **Add widget** → **Minecraft Clock** |

### 4. First steps

1. **Pick the desktop size** in the plugin settings: screen pixels per texture pixel, ×1 to ×32.
2. **Turn on *Show the time*** if you want the time as text under the clock, in 24 hours, 12 hours or like the shell.
3. **Watch it turn**: noon shows the sun on top, midnight the moon, and the dial lingers around noon while it hurries around midnight.

## Features

- **The real item, pixel for pixel.** One shared component draws the sprite with nearest-neighbour scaling and *smooth* and *mipmap* off: every texel stays a square of screen pixels.
- **Whole pixels only.** The size is a whole number of screen pixels per texel, so the clock stays crisp at every size and on HiDPI screens.
- **The frame the game would show.** Picked from the item model and the day timeline in the client jar, then driven by your local time.
- **Two places, one clock.** A desktop widget that fits your theme, and a dashboard card that takes the largest whole size that fits its cell.
- **Fetched from Mojang, not shipped.** The textures are downloaded once, checked against Mojang's SHA-1, and never committed here.
- **Quiet.** One timer fires when the next frame is due, never in between; no animation runs while the clock sits still.
- **No telemetry.** The only network request is the one to Mojang on the first start.

## How the dial is picked

Everything comes from the files in the client jar (26.4.1 when this was written), not from guesses:

- `assets/minecraft/items/clock.json`: in the overworld, `range_dispatch` on `minecraft:time` with `source: daytime`, `scale: 64`, thresholds `0, 0.5, 1.5 … 62.5` for `clock_00 … clock_63`, and `63.5` back to `clock_00`. So the frame is the daytime value × 64, rounded.
- `daytime` is the sun angle / 360. `data/minecraft/timeline/day.json` takes the sun angle from 0° at tick 6000 (noon) to 360° one day later, eased by `cubic_bezier(0.362, 0.241, 0.638, 0.759)`.
- Your local time is mapped onto the 24 000-tick day (06:00 = tick 0, noon = tick 6000).

| Time | Frame | What it looks like |
| --- | --- | --- |
| 00:00 | `clock_32` | Moon on top |
| 06:00 | `clock_50` | Sunrise |
| 12:00 | `clock_00` | Sun on top |
| 18:00 | `clock_14` | Sunset |

The dial lingers around noon (about 33 min a frame) and hurries around midnight (about 19 min). The in-game *wobble* (the needle overshooting after a jump, e.g. after sleeping) is left out: a desktop clock never jumps.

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
- **The clock is not on the desktop**: enabling the plugin is not enough; add the **Minecraft Clock** widget in desktop edit mode (or as a dashboard card, see above).

## Documentation

- [CHANGELOG.md](CHANGELOG.md): what changed in each version.
- [LICENSE](LICENSE): MIT.

## Credits

- **Notch and Mojang**: the clock is the item from Minecraft; its textures and models are theirs.
- **Dux Labs**: Dux Modular Shell, the desktop shell this plugin runs in.

Not an official Minecraft product; not approved by or associated with Mojang or Microsoft.

## Licence and Mojang assets

The plugin's code is MIT ([LICENSE](LICENSE)). The clock textures and models are Mojang's and are **not** in this repository, and must never be committed or redistributed: the [Minecraft EULA](https://www.minecraft.net/eula) and [Usage Guidelines](https://www.minecraft.net/usage-guidelines) do not allow sharing the game's assets. The plugin downloads them on your machine from Mojang's own servers, as the launcher does, for your personal use. Not an official Minecraft product; not approved by or associated with Mojang or Microsoft.
