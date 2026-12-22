# [T.H.U.G.] [TA] TankAddon Changelog:

## [2026.12.23]

- Toc update

## [2026.12.11]

- Added full support for World of Warcraft Retail (12.1.7) and Classic Era / Forever (1.60.1).
- Added one-click taunt on Left-Click and enemy target selection on Right-Click for party/raid unit frames.
- Added real-time threat traffic-light bar colors, and class-colored unit names.
- Added saved frame position across reloads, combat lockdown safety queue, and `/ta test` preview mode.
- Added minimap button, Addon Compartment support, full English (`enUS`) and Russian (`ruRU`) localization, and `/ta` slash commands.

### 1.7.4 (2026.11.15)

- Retail (12.0+) & Classic Era / WoW: Forever (1.60.1) Support: Updated TOC metadata and unified the codebase so a single addon package works seamlessly across both modern Retail and Classic Era / Forever clients.
- Fixed Cyrillic / Russian Font Rendering: Replaced legacy font paths with Unicode-compatible fonts (`FRIZQT__.TTF` / `ARIALN.TTF`) so Russian character names and UI labels display properly instead of empty squares.
- Fixed Combat Lockdown & Taint Errors: Added `InCombatLockdown()` guards around `StopMovingOrSizing()` and frame repositioning to prevent `ADDON_ACTION_BLOCKED` errors during combat.
- Fixed Secret Value Arithmetic Error: Added safe type and value checks for `threatPct` calculations in modern Retail to resolve arithmetic Lua errors.
- Click-Targeting & Macro Fix: Fixed left-click targeting on tank frames so clicking a tank reliably targets them.
- Streamlined UI: Removed the redundant player self-frame so only active party/raid tanks are displayed.
- Full Russian (`ruRU`) Localization: Translated all configuration options, status messages, and tooltips into Russian alongside English.

### 1.0.0 (2026.11.14)

- Fixed (Retail 12.0+): Replaced texture gradient math with native `StatusBar` threat bars to prevent Lua errors with Secret Values (`UnitDetailedThreatSituation`).
- Fixed: Added `STANDARD_TEXT_FONT` fallback and text width clamping so Cyrillic and long character names display cleanly without squares or overlapping.
- Fixed: Enabled click-through on overlay layers (`threatBar`, `textLayer`) and updated click attributes to `type1`/`macrotext1` for reliable one-click taunting.
- Improved: Excluded the player and other tanks from the unit list, and added auto-hide when no eligible group members are present.
- Fixed: Prevented `ADDON_ACTION_BLOCKED` errors by restricting frame dragging (`StartMoving` and `StopMovingOrSizing`) to out-of-combat only.
