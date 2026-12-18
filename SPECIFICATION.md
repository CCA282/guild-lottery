# Guild Lottery - Specification

Version 0.2 · 18 December 2026

## 1. Scope

Guild Lottery is an addon for World of Warcraft Forever (Interface 16001). Its long-term purpose is to let guilds organize lotteries funded with in-game gold sent through the mailbox.

The first development iteration is intentionally limited to the graphical interface and basic addon settings. It does not implement any lottery business logic.

## 2. Current implementation

- Addon folder: `GuildLottery/`.
- English user interface.
- Main window with a frame, a close button, a dice icon in the upper-left corner, and three tabs.
- The tabs are currently empty:
  - Lottery
  - Administration
  - History
- A draggable minimap button.
- A system setting to show or hide the minimap button.
- The slash command `/guildlottery` opens or closes the main window.

No ticket handling, payments, refunds, drawing, permissions, persistence of lottery data, or guild communication is implemented in this iteration.

## 3. Planned roles and permissions

| Action | Lottery creator | Other guild master/officer | Member |
| --- | --- | --- | --- |
| View the lottery and history | Yes | Yes | Yes |
| Request a ticket | No | Yes | Yes |
| Create a lottery | Yes, if guild master or officer | Yes | No |
| Validate, reject, or refund tickets | Yes | No | No |
| Close, draw, and finalize | Yes | No | No |
| Cancel the lottery | Yes | No | No |

The lottery creator receives the gold and is therefore the only person who can verify payments. Only one lottery can be active per guild.

Guild permissions follow guild ranks. The guild master is rank 0. The officer rank defaults to the rank immediately below the guild master and can be configured by the guild master. The lottery creator cannot participate in their own lottery.

## 4. Planned navigation

The interface will contain three tabs: **Lottery**, **Administration** (guild master and officers only), and **History**.

## 5. Planned lottery lifecycle

| Step | Effect | Confirmation |
| --- | --- | --- |
| Create | Enter the name, ticket price, per-player ticket limit (3 by default), and description | No |
| Open | Members can buy tickets | No |
| Close | No further purchases; pending tickets are handled as described below | Yes, showing the number of pending tickets |
| Draw | Select one validated ticket at random; every ticket has an equal chance | Yes |
| Finalize | Record the prize payment and archive the lottery | Yes, showing the winner and amounts |

A completed step cannot be undone. A draw requires at least one validated ticket.

## 6. Planned ticket purchase and validation

1. The player opens a mailbox and clicks **Buy a ticket**. The addon prepares a message with the correct recipient, subject, and amount.
2. The player checks the message and clicks **Send**. Once sent successfully, the ticket becomes pending.
3. Blizzard applies a 60-minute delivery delay to gold sent to another player.
4. The creator opens their mailbox. The addon recognizes the message, receives the gold, and validates the ticket.

The per-player limit includes both validated and pending tickets.

Incorrect amounts, unrecognized subjects, and limit violations must never be validated automatically. The creator is notified and returns the message.

## 7. Planned rejection, cancellation, and refunds

- **Rejection:** The creator rejects a pending ticket. The gold is returned to the sender and the ticket slot becomes available again.
- **Ticket cancellation:** The creator can cancel a validated ticket before the draw, after confirmation, and issue a refund.
- **Late delivery:** A message delivered after the lottery closes is rejected and refunded, even if it was sent before closing. Arrival time, not reading time, determines eligibility.
- **Lottery cancellation:** The creator can cancel the lottery before the draw. All tickets must be refunded.

A refund remains listed as pending until the refund message is actually sent. Finalization is blocked while refunds remain outstanding.

## 8. Planned mailbox behavior

Buying, validating, refunding, and paying out require an open mailbox. Otherwise, the relevant action is disabled and the addon displays a message explaining that the player must open a mailbox.

The addon cannot open a mailbox for the player. Once the mailbox is open, it prepares the message and the player clicks **Send**. If automatic gold collection fails, the addon identifies the message to open and validates the ticket once the gold has been received.

## 9. Planned prize and guild bank split

The prize is split evenly: 50% to the winner and 50% to the guild bank. Any indivisible copper remainder goes to the guild bank.

After the draw, the organizer must confirm that the prize was sent to the winner and the other share deposited in the guild bank before finalizing the lottery.

## 10. Planned synchronization and history

Connected players exchange data through addon messages on the guild channel.

- When the addon opens, it requests the latest state (lottery, tickets, and history).
- Every change is broadcast to connected guild members.
- The creator is the authoritative source. If they are offline, another connected player relays the latest version they have.
- The interface displays the last update date. Instance addon restrictions may delay synchronization.

The History tab will show the current lottery and the three most recently completed lotteries, including the winner, prize, and total pot.

## 11. Planned test mode

The `/guildlottery test` command will enable a simulation mode with administrator permissions, fake players, fake mail, instant or delayed delivery, a simulated mailbox, and a simulated guild bank.

No gold is sent, no data is broadcast to the guild, and test data is kept separate from real data. A **TEST MODE** banner remains visible.

## 12. Minimap button and settings

A small round button sits beside the minimap and opens or closes the addon. It can be dragged around the minimap, and its position is saved.

In **Options > AddOns > Guild Lottery**, the **Show minimap button** checkbox controls its visibility. The slash command continues to work when the minimap button is hidden.

## 13. Custom textures

Approved source images are stored in `Design/Images/`. Runtime copies used by the addon are stored in `GuildLottery/Textures/`.

- PNG or JPG formats are preferred; TGA and BLP are also possible.
- PNG should be used for transparency; JPG should be used for opaque backgrounds.
- File extensions must be included in texture paths.
- Text should be rendered by the addon, not embedded in images.
- A standard in-game texture should be used as a fallback if a custom image is missing.
