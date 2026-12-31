# [Bugfix] Wake Me Up Before You Go-Go

<p align="center">
  <a href="README.zh-CN.md">简体中文</a> ·
  <a href="README.uk.md">Українська</a>
</p>

<p align="center">
  <img src="preview.png" alt="Wake Me Up Before You Go-Go" width="240">
</p>

<p align="center">
  <a href="https://steamcommunity.com/sharedfiles/filedetails/?id=3866887239"><img src="https://img.shields.io/badge/Steam_Workshop-Subscribe-2a475e?style=for-the-badge" alt="Steam Workshop: Subscribe"></a>
</p>

## Your animals are no longer frozen and invisible after the server starts

A mod for Project Zomboid (Build 42.23.0) multiplayer servers.

## The problem
After a server start, all animals in a livestock zone can be missing. They are still in the save, but they stand still and no player
can see them. Joining again does not help.

It happens when something keeps the area loaded, such as a car that was left with its engine running or a stove that is on. The
game loads such an area as soon as the server starts, takes the zone for one that was loaded all along, and so never wakes its
animals.

## What the mod does
When the server starts, before any part of the map is loaded, it marks the livestock zones as not loaded, with the game's own
function. The game then wakes the animals in its normal way as soon as the zone is there. The mod does nothing else, and does not
touch the animals.

## Good to know
- It takes effect at the next start of the server. Animals that are missing because of this bug come back then.
- Only the server uses it, but like every mod of a server, the players need it too. In single player it does nothing: the bug did
  not appear there.
- It also helps dogs of the mod Companion Dogs that stay in a livestock zone.
- As always when the game loads a zone, it works out the weight and size of the animals from their age again.
- There are no options. You can add or remove it at any time; it saves nothing.
- It works around a bug of the game, which is still there.

## Known limits
Both are read from the game's code and were not tried:
- If a livestock zone lies across four of the game's map areas (64 x 64 squares each), animals in an area that is loaded later than
  the zone's two opposite corners can stay frozen.
- An animal that wanders into a livestock zone whose area is already loaded can stay frozen.

In both cases they should wake when the zone is unloaded and loaded again: turn off engines and stoves there, and let every player
leave the area for about half a minute.

## Tests
`tests/` has tests for [pz-dev](https://github.com/swinzy/pzdev-cli), each with a server and a client. They need a test runner that
can restart the server, and a world without zombies.
- `bug_without_mod.lua` shows the game's bug.
- `restart.lua` does the same with the mod, and then again after a crash of the server.

They ran on Linux without Steam.

## Licence
MIT, except for the pictures: see [LICENSE](LICENSE) and [LICENSE-ARTWORK.md](LICENSE-ARTWORK.md).

---

- [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3866887239)
- Workshop ID: `3866887239`
- Mod ID: `WakeMeUpBeforeYouGoGo`
