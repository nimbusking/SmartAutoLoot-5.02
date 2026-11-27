# The Witcher 3: My temporary GPT-assisted fix for Smart AutoLoot on patch 5.02

[简体中文](readme.md) · **English**

[![Smart AutoLoot cover by moordeks](https://staticdelivery.nexusmods.com/mods/952/images/headers/13035_1790705195.jpg)](https://www.nexusmods.com/witcher3/mods/13035?tab=description)

Smart AutoLoot stopped working for me after The Witcher 3 updated to 5.02. I used GPT to port moordeks' version 1.1.7 to the new patch, then loaded my game and confirmed that automatic looting worked again.

**Want to get back to playing? [Download the ready-to-install release (ZIP)](release/SmartAutoLoot-1.1.7-W3-5.02-r1-Install.zip?raw=true).** Close the game and disable any older copy of Smart AutoLoot. Extract the `Mods` and `bin` folders from the ZIP **into your Witcher 3 installation folder**. Allow Windows to merge the folders, then launch the game.

If you're happy to wait, I recommend [checking Nexus Mods for an update from moordeks](https://www.nexusmods.com/witcher3/mods/13035?tab=files). This is an unofficial, temporary fix I made for my own game. I tested it on Windows with the Steam release of patch 5.02 (build `26940956`).

I've only tested it on my own setup, so you may still run into issues. I can't promise an urgent fix if something breaks. The original author's releases take precedence. If you'd prefer to wait for one, I understand. Thanks!

## Where to install it

In your Steam library, right-click The Witcher 3 and choose **Manage → Browse local files**. After extraction, you should see these three entries under the folder that opens:

```text
The Witcher 3/
├── Mods/modSmartAutoLoot502Local/
├── bin/config/base/autoloot.ini
└── bin/config/r4game/user_config_matrix/pc/modAutoLoot.xml
```

Back up any existing configuration files with the same names before replacing them. I also recommend keeping a manual save from before installation. To test the default looting mode, walk up to an ordinary monster corpse that still has loot and see whether the items are collected automatically.

## What changed

Smart AutoLoot 1.1.7 ships an older copy of `playerWitcher.ws`. I used the game's 5.02 version as the base and brought over four blocks of the author's looting code, adding 43 lines including blank lines. These create the loot manager, restart scanning when the player spawns, recreate the manager if it's missing, and scan for items at the configured interval.

This keeps the four sword-combo reset timers introduced in 5.02 and the updated return type of `GetHeldSwordEntity()`. The other seven scripts and both configuration files are byte-for-byte identical to moordeks' 1.1.7 release. I also verified that all ten files built from source match the ones I used in-game.

## How to roll back

Close the game and remove the mod folder and the two configuration files listed above. Restore any same-named files you backed up. To undo loot pickups already recorded in a save, load your pre-installation manual save.

## Build from source

Download the **SmartAutoLoot Remaster V1.1.7** main file from [the author's files page](https://www.nexusmods.com/witcher3/mods/13035?tab=files). Run [src/Build.cmd](src/Build.cmd) and enter the paths to the original ZIP and your Witcher 3 installation when prompted. Windows PowerShell 5.1 is sufficient.

[Porting script](src/Build-SmartAutoLoot.ps1) · [Installed file SHA-256 checksums](src/INSTALL-SHA256.txt) · [r1 build tools](src/)

The original mod and its cover are by **moordeks**. The game scripts are by **CD PROJEKT RED**. The repository's MIT license applies only to patch code that this project has the right to license. [Original mod and permissions](https://www.nexusmods.com/witcher3/mods/13035?tab=description)
