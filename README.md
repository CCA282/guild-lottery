# Guild Lottery

A World of Warcraft Forever addon (Interface 16001) for organizing guild lotteries.

> **Current status:** The addon is being rebuilt incrementally. This first implementation provides the user interface shell only. Lottery rules, tickets, payments, drawing, refunds, and guild synchronization are not implemented.

## Current implementation

- A draggable minimap button, with a setting to show or hide it.
- A main window with a close button and three empty tabs: Lottery, Administration, and History.
- English interface text.
- A slash command: `/guildlottery`.

## Installation

Download the latest version from the [Releases page](https://github.com/CCA282/guild-lottery/releases/latest). Download the `GuildLottery-X.Y.Z.zip` asset, extract it, and place the `GuildLottery` folder in:

```
Interface/AddOns/GuildLottery/
```

The exact game installation path may differ depending on your client.

## Releases and packaging

Every push to `main` triggers the packaging workflow. It creates a single ZIP containing the installable `GuildLottery/` folder and publishes it as a GitHub Release. Releases are listed on the repository homepage and on the [Releases page](https://github.com/CCA282/guild-lottery/releases).

Before pushing a new release, update the `## Version` field in `GuildLottery/GuildLottery.toc` (for example, `1.0.1` to `1.0.2`). Each version must be unique.

The release ZIP contains the `GuildLottery/` folder directly. It does not contain another ZIP file.

## Project structure

- `GuildLottery/`: addon source and runtime textures.
- `Design/Images/`: approved original design assets. These source files are kept unchanged.
- `Design/Maquettes/`: interface mockups.
- `SPECIFICATION.md`: project specification and planned behavior.

The design mockups describe the intended future interface. Features not listed under Current implementation are not available yet.
