# Witcher Wisp Light + Combat Jump 0.5.1

Close the game, extract the entire ZIP and double-click INSTALL.cmd. It installs both scripts and sets up Minus and Combat Caps Lock, replacing any bindings on those keys in the relevant sections. Your previous input.settings is backed up alongside the file. Run INSTALL.cmd again to repair reset controls. If detection fails, enter the game folder containing bin. For manual installation follow the steps below.

A hands-free magical companion lights the way on foot, on horseback and by boat. Caps Lock lets Geralt jump from the ground between actions in combat.


The wisp stays active when entering water, diving and returning to shore. To toggle it in water, bind Minus in [Swimming] and [Diving].
One standalone mod with Wisp Light and CombatCapsJump. Hands-free warm magical light plus normal ground jumping during combat.

## Manual install / upgrade
Close game. REMOVE old Mods/modWitcherWispLight and Mods/modCombatCapsJump folders if previously installed. Do not keep either alongside this combined mod: duplicate extensions can break compilation. Do not remove unrelated mods. Copy modWispLightCombatJump into <game>/Mods. It contains two scripts under content/scripts/local.
Back up Documents/The Witcher 3/input.settings. Edit EXISTING sections; do not replace the whole file or duplicate sections.
Add IK_Minus=(Action=WispLightToggle) once under each [Exploration], [Horse], [Boat], [Combat], [Swimming], [Diving].
In [Combat] replace the existing Caps Lock binding (normally IK_CapsLock=(Action=SprintToggle)) with IK_CapsLock=(Action=Jump). Keep only one Caps Lock binding there. Leave other sections and Space unchanged. Remove obsolete IK_F8=(Action=WispLightToggle) prototype bindings. Top-row minus, not NumPad. Preserve already-correct bindings instead of adding duplicates; check for other uses of your chosen key.

## Controls
Minus toggles the wisp; it starts off after save loading. Caps Lock requests a normal jump during combat while grounded and between active actions. Space remains combat roll. Caps no longer toggles sprint in combat; outside combat its existing behavior is unchanged. Attack/roll animations, quest restrictions and normal jump/movement eligibility remain enforced. This is not unrestricted mid-animation jumping.

## Requirements and compatibility
User-tested on The Witcher 3 Remastered 5.01 DX12, built-in REDkit script annotations. No TW3SE, Python, TTS Reader, AutoRUN or external lighting package. Other revisions, DX11 and Classic 1.32 not claimed supported. 
User confirmed cave lighting, visible wisp following while orbiting the camera on a boat, combat light toggle and combat ground jumping. Swimming and diving were user-tested. The user also confirmed the wisp fix during rolls. Broad mod compatibility is not guaranteed.
Jumping out of a boat under siren attack and climbing/pulling up onto ledges during combat are NOT verified features. Those are separate game actions; ground jumping does not establish support for them.
Main light brightness 88 / radius 18, warm, without shadows; it may shine through walls. Stock wisp adds its own light and soft/trailing particles, with no new texture/model. Sound emitter suppression is implemented, not separately certified silent in every scene. Full save/death/world/cutscene/water/riding/photo-mode regression remains incomplete. Nonpersistent entities and cleanup/hide hooks exist but do not establish zero leaks/duplicates in every case. Other mods wrapping the same combat transition/player/world hooks may conflict.

## Removal / reporting
Toggle off, close game, remove Mods/modWispLightCombatJump. Remove only your added Action=WispLightToggle bindings and restore your previous Combat Caps binding (SprintToggle in the tested setup). Keep saves, other mods and the rest of input.settings. Restoring a full old backup may overwrite later personal changes.
On compilation errors provide exact text, game version and mod list; check that the two old folders are gone. If combat animation gets stuck, disable the mod pending investigation. See CREDITS.md, THIRD_PARTY_LICENSES.md and DRAGONLANTERN_LICENSE.txt. No original game assets or executables are redistributed. Unofficial free fan work, not approved or endorsed by CD PROJEKT RED.
