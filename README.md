# Guild Lottery

A World of Warcraft Forever addon (Interface 16001) for organizing guild lotteries.

> **Current status:** The addon is being rebuilt incrementally. This first implementation provides the user interface shell only. Lottery rules, tickets, payments, drawing, refunds, and guild synchronization are not implemented.

## Current implementation

- A draggable minimap button, with a setting to show or hide it.
- A main window with a close button and three empty tabs: Lottery, Administration, and History.
- English interface text.
- A slash command: `/guildlottery`.

## Installation

Download the latest **GuildLottery** package from the [Actions artifacts](https://github.com/CCA282/guild-lottery/actions) page, extract the `GuildLottery` folder, and place it in:

```
World of Warcraft/_classic_/Interface/AddOns/GuildLottery/
```

The exact game installation path may differ depending on your client.

## Build packages

Every push to `main` triggers the GitHub Actions packaging workflow. It creates a ZIP containing only the installable `GuildLottery/` addon folder and uploads it as a workflow artifact.

## Project structure

- `GuildLottery/`: addon source and runtime textures.
- `Design/Images/`: approved original design assets. These source files are kept unchanged.
- `Design/Maquettes/`: interface mockups.
- `SPECIFICATION.md`: project specification and planned behavior.

The design mockups describe the intended future interface. Features not listed under Current implementation are not available yet.
