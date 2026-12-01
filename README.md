# Witcher Wisp Light + Combat Jump

This repository contains the source for Nexus Mods release **0.5.1**, tagged
`v0.5.1`. The two WitcherScript files and both installer scripts are the
original files from that release archive.

## Build the release ZIP

No compilation is required to package this mod. The two `.ws` files are shipped
as source and processed by The Witcher 3 when it loads mods. The installer is
shipped as readable Windows batch and PowerShell scripts.

1. Check out `git checkout v0.5.1`.
2. From the repository root, run `python build.py`. The script only uses the
   Python standard library. The byte-for-byte reference build uses CPython
   **3.12.2** with zlib **1.3.1**.
3. Find the result at
   `dist/WitcherWispLight-CombatJump-0.5.1.zip`. Its reference SHA-256 is
   `3dc69b8a48139d1aeca625f57b9bc1cf3b37355a9999da4034f2f49f1ee76f18`.

The packager validates every payload file against the original release manifest.
It reads only the checked-out release files and writes the ZIP under `dist/`.
Move the previous output before rerunning, as the packager refuses to overwrite
it. Other zlib versions may produce different compressed bytes.

## Installer and manual setup

The game uses the scripts in `modWispLightCombatJump/`. Version 0.5.1 adds an
optional `INSTALL.cmd` launcher for `install.ps1`. It invokes the Windows
PowerShell supplied by Windows with `-ExecutionPolicy Bypass` for that process.
The installer locates the game or asks for its folder, copies the two scripts,
and backs up `input.settings` before updating the key bindings. It performs
local file and registry operations.

For manual setup, copy `modWispLightCombatJump` to the game's `Mods` folder
and set up the keys using [README_EN.md](README_EN.md). Manual installation
requires only the game and a text editor. See also [README_RU.md](README_RU.md).

## Licensing and attribution

**Original project contributions have no project-wide license grant.**
This includes the original gameplay code, the installer scripts, and the ZIP
packager. Permission to reuse those contributions must come from the applicable
rights holder.

**DragonLantern-derived portions of the lantern integration** retain the MIT
terms from [DragonLantern by remathes](https://github.com/remathes/DragonLantern).
The [full upstream copyright and permission notice](third_party/DRAGONLANTERN_LICENSE.txt)
applies to those portions and must accompany redistributed copies or substantial
portions of the covered code.

**The Witcher 3 resources** are referenced at runtime and supplied by the game.
Their rights remain with CD PROJEKT RED and the respective rights holders.

See [credits](CREDITS.md) and the [original distribution notices](third_party/THIRD_PARTY_LICENSES.md).
The packager places both notices at the ZIP root to reproduce the 0.5.1 archive
submitted for review.
