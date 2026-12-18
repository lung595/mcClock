# Changelog

All notable changes to Minecraft Clock are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org/).

## 1.0.0 - 2026-12-18

### Added

- **The Minecraft clock on the desktop and in the dashboard.** One shared component draws the item sprite with nearest-neighbour scaling at a whole number of screen pixels per texel, so it stays crisp at every size.
- **The frame the game would show.** Picked from the item model and the day timeline in the client jar (`items/clock.json`, `timeline/day.json`), with your local time mapped onto the Minecraft day.
- **Assets fetched from Mojang on first start.** The latest release client is checked against Mojang's SHA-1; only the clock files are kept in `~/.cache/dms/plugins/mcClock`. A loading state, and *Retry* if it fails.
- **Settings**: desktop size, the time under the clock, 12 or 24 hours.
