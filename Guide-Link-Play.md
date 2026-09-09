# Link play

Use the launcher’s **ONLINE** tab to find a battle lobby, host a battle, or
join with a short room code. This page is for players. Mod authors who need
to understand compatibility should use [Link Compatibility](Guide-Link-Compatibility).

## Before you start

Import the game and save you want to use, then open the launcher’s **ONLINE**
tab. You need an internet connection to connect to the online lobby. The
current client opens a TCP connection to the relay; players do not need to
exchange a host IP address or configure the old direct-link port flow.

## Connect and join

1. Enter a display name and select **Connect**. Wait for the status to say
   that you are connected to the lobby.
2. Select **Play**.
3. To join a listed lobby, select its **Join** button. To join a private room,
   enter its six-character code under **Join by code**, then select **Join**.
4. Follow the prompts for **Which game?**, **Which save?**, and **Pick your
   team**. Review the summary before joining.

The room screen shows the room code and a **Copy** button. A host can select
**Host a battle**, choose the game, save, team, rules, and visibility, then
select **Host the battle**. Share the displayed room code with your friend.
The room screen reports whether it is waiting for a challenger, ready, or in
progress. In the current UI these states read **Waiting for a challenger**,
**Both trainers are picking a team**, and **Battle in progress**. Those labels
are the observable connection result.

## Compatibility

Choose one of the launcher’s approved cart modes on both sides: a vanilla
cart or a **sealed custom cart**. Mods included in that sealed custom cart are
part of the approved link setup. Loose mods enabled outside the selected cart
are not; disable those before hosting or joining. The launcher checks the
selected carts and refuses an unsupported pairing before the room begins.

The details, and how mod authors keep their mods link-safe, are in
[Link Compatibility](Guide-Link-Compatibility).

## Generation availability

The online screen currently shows a notice that Gen 2 battles come later and
that browsing and trading may still be available. Read the message shown by
your build after choosing the game. Cross-generation behavior and any
generation-specific trade conversion should be treated as release-dependent;
do not assume that a Gen 1 party can be used in a Gen 2 room.

## Troubleshooting

- If the tab says **OFFLINE**, check the internet connection and select
  **Connect** again. If it reports an error, record the exact message before
  retrying and see [Troubleshooting](Troubleshooting#find-the-error).
- If no lobbies appear, confirm the status says connected. You can still use
  **Host a battle** when the list is empty; a private room uses its displayed
  code.
- If **Join** is disabled for a code, enter exactly six characters. If the
  room says you cannot join, follow the reason printed under the lobby name.
- If the game refuses a battle or trade for compatibility, both players should
  compare the selected cart id, version, and seal state. Disable loose mods
  and reimport the intended sealed custom cart if needed. See
  [Link Compatibility](Guide-Link-Compatibility) for cart-author guidance.
- If the refusal says **cart differs**, **cart version differs**, or **cart
  hash differs**, import the same sealed cart release on both machines and
  choose the game that cart targets.

## Check and recover

The visible success checkpoint is **ONLINE**, a room code after **Host a
battle** or **Join**, and the room status **Both trainers are picking a team**.
If that checkpoint is not reached, return to the launcher, restore the intended
vanilla or sealed custom cart selection, disable loose mods, and retry after
recording the displayed message.
