# ELITE ARENA — Admin GUI Script (Roblox Studio)

A Luau **LocalScript** for **your own Roblox game**. Smooth iPhone frosted-glass
transparent GUI with tabs and separate buttons — no typing commands.

> ⚠️ This only works in a game **you own / can edit in Roblox Studio**.
> It is normal game-development code, not an executor script. It will not
> work in other people's games.

## Install (2 minutes)

1. Open **Roblox Studio** and open your game.
2. In the **Explorer** panel, hover **StarterGui** → click **+** → insert a **LocalScript**.
   (StarterPlayer → StarterPlayerScripts also works.)
3. Open the LocalScript, delete the default `print("Hello world!")` line.
4. Open `EliteArenaGui.client.lua`, copy **everything**, paste it in.
5. Press **Play** (F5) to test. The ELITE ARENA window appears on screen.
   Drag it by the title bar, minimize with `-`, close with `X`
   (small **ELITE** button reopens it).

## Features

### Movement tab
- **Fly** toggle — WASD / joystick to move, **Space** up, **Left Ctrl** down
- **Fly Speed** slider
- **Noclip** toggle — walk through walls
- **Walk Speed** slider, **Jump Power** slider
- **Infinite Jump** toggle
- **Float** toggle — hover in place
- **Wall Walk** toggle — walk into a wall to climb it

### Teleport tab
- **Goto** type bar + button — type a player name in your server, or a place
  name, then click Goto. Place names work if you put parts/models in Workspace
  named e.g. `Spawn`, `Lobby`, `Center`, `Tower`, `Bridge` (any name works).
- **Quick Places** buttons: Spawn / Lobby / Center / Tower / Bridge
- **Waypoints** — type a name, Save where you stand, click to go back, Delete
- **Click Teleport** toggle — click/tap the ground to teleport there
- **Rejoin Game** button

### Chat tab
- **Chat** box + Send
- **Whisper** — player name + private message
- **Spam** — message + interval seconds + Start/Stop (minimum 1 second)

### Logs tab
- **Chat Logs** — messages in your game, with time
- **Join Logs** — who is in the game, who joined/left, with time

## Notes

- Chat uses the new TextChatService first, legacy chat as fallback.
  For chat to work, your game needs chat enabled (default in Studio).
- Fly/Noclip/speed are client-side: in your own game they work for the
  player running the GUI. If you publish the game for everyone, remember
  every player would get this GUI unless you only give it to admins
  (e.g. check `player.UserId` at the top and `return` for non-admins).
- Not tested inside Studio by the author — if a red error appears in
  Output, copy the error text and ask for a fix.
