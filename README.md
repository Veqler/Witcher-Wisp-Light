# Witcher Wisp Light + Combat Jump

Witcher Wisp Light + Combat Jump adds a hands-free magical light and a grounded
jump during combat. Release **0.5.2** targets The Witcher 3 Remastered on PC.
The author confirmed that the gameplay scripts work on patch 5.02.

## Install

Close the game. Extract the release ZIP, copy `modWispLightCombatJump` into
the game's `Mods` folder, and set up Minus and Combat Caps Lock in
`input.settings` using [the English guide](README_EN.md) or
[the Russian guide](README_RU.md). Installation is manual. The game loads the
two WitcherScript files directly. The mod requires no external dependencies.

## Build the release ZIP

1. Check out `git checkout v0.5.2`.
2. Run `python build.py` from the repository root.
3. Find the ZIP in `dist/WitcherWispLight-CombatJump-0.5.2.zip`.

Packaging requires Python's standard library. No compilation or external
packages are required. The reference build uses CPython 3.12.2 and zlib 1.3.1.
The packager validates the files against the release manifest. Other zlib
versions may produce different compressed bytes. Move the old output before
rebuilding because the packager refuses to overwrite an existing ZIP.

See the [changelog](CHANGELOG.txt) for release changes.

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
The packager places both notices at the ZIP root when building the release ZIP.
