# Tempo

Tempo (**T**imes, **E**ntries, **M**eets, **P**lacings, **O**verall ranking) helps you
organize and run a swimming competition, from the first registration to the final
leaderboard.

> **Heads-up: this project is heavily vibe coded.** Most of the code, tests and docs were
> written by [Claude](https://claude.com/claude-code) (Anthropic's AI) in conversation with
> me. I set the direction, make the decisions and test the result, but don't expect every
> line to have been written or reviewed by hand.

## What it does

- **Set up a competition**: disciplines, age groups, clubs and swimmers. Import swimmers
  from an earlier competition instead of typing them again.
- **Plan the heats**: random seeding per age group, then adjust lanes by drag and drop.
- **Enter times** heat by heat while the competition runs.
- **Show results live**: leaderboards per discipline and overall, plus a scoreboard view
  for a big screen that alternates the latest results and the next heats.
- **Work together**: one computer holds the data, and any number of other devices on the
  local network connect to it and see every change immediately.

The app is available in English and German.

## Screenshots

![The Heats page: four heats of a 50 m Freestyle race with swimmers on their lanes](docs/images/heats.png)

![The Results page: leaderboards per age group with places, times and gaps](docs/images/results.png)

(Sample data with made-up names.)

## Trying it out

Tempo currently builds on Linux (Windows is planned). With the
[prerequisites](docs/development.md#building-on-linux) installed:

```bash
scripts/run.sh
```

On the start page, choose **On this computer** and pick a folder for the data. To let
other devices join, tick *Allow other devices to connect*; they then choose
**Connect to server** and enter the address shown in the sidebar.

## Status

Usable end to end for a single competition, still in active development. Next up are
device rights with an optional password, printing, a Windows build and automated
releases. See [docs/requirements.md](docs/requirements.md) for the full scope and plan.

## More documentation

- [docs/development.md](docs/development.md): building, scripts, tests, changing the protocol
- [docs/architecture.md](docs/architecture.md): how server and clients talk, the API, the start page
- [docs/requirements.md](docs/requirements.md): agreed scope and decisions
- [docs/ui-review.md](docs/ui-review.md): UI design review and redesign plan

## License

Copyright (C) 2026 Fabian Sorkalla

Tempo is free software: you can redistribute it and/or modify it under the terms of the
GNU Affero General Public License, version 3 only (`AGPL-3.0-only`), as published by the
Free Software Foundation. It is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
A PARTICULAR PURPOSE. See [LICENSE](LICENSE) for the full text.

The Barlow fonts in `client/assets/fonts/` are licensed under the SIL Open Font License,
Version 1.1 ([OFL.txt](client/assets/fonts/OFL.txt)).
