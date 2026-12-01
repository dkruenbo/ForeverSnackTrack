# Forever SnackTrack

A lightweight World of Warcraft Forever addon that helps you maintain the kill-experience bonus from qualifying food. It reads the percentage from the tooltip; 5% is the current example, not a hard-coded limit.

## Features

- Scans carried bags for items classified as food and drink whose tooltip grants additional experience from kills and extracts its percentage.
- Shows carried XP-food servings and estimated buff time in the popup, icon tooltip, and options. Durations use compact units such as `15m` and `1h 15m`. The tooltip compares the active XP buff with carried food using cached scan data.
- Remembers the selected food per character. If it is unavailable, the alert uses another recognized food without replacing the saved preference. While Enticing Negolash is active, the Eat action reserves ten Barbecued Buzzard Wings for the quest.
- The estimate names the Gourmand Legacy talent and rank; if rank detection fails, it labels the 15-minute-per-food fallback. Loading food counts remain partial, and active-buff time is separate.
- Compares food bonuses with the active `Well Fed` XP buff; an equal or stronger buff suppresses reminders.
- Sends configurable chat and screen reminders when the active buff is weaker than the best food bonus.
- Sends a chat-only warning before an XP buff expires; the lead time defaults to 5 minutes and can be disabled in the options.
- Stores options per character; existing account-wide preferences are copied to each character the first time it loads the update.
- Suppresses reminders at level 60, the level cap. Players with XP locked can disable the addon.
- Hides the on-screen reminder while dead or flying and restores it after resurrection or landing; chat reminders are unaffected.
- Optionally reminds you when no qualifying food is in your bags.
- Optionally reminds you when qualifying XP food falls to a per-character low-stock threshold; this one-shot warning is disabled by default and waits for a complete bag count.
- Optionally tracks the Cozy Sleeping Bag's Well-Rested buff, with reminders to build/refresh its three stacks and a separate timeline while resting. This feature is experimental and needs broader in-game testing.
- Provides a movable screen alert with custom text, duration, size, and color.
- Scales the reminder from 25% to 150%, with size and display mode saved per character.
- Offers a fixed-icon alternative to the popup: hover for reminder and selected-food details, left-click to eat, or right-click for food selection, snooze, and dismiss. Drag the icon to reposition it. Both modes use the same reminder visibility rules.
- Pulses the gold glow on the fixed icon while it is visible.
- Keeps popup and icon reminders beneath ordinary UI windows, including the map and options.
- Lets you eat the strongest available XP food from the alert or choose another qualifying food in the dropdown, which shows its XP bonus, stack count, and recognized stat bonuses.
- Uses a 1-minute repeat interval and unlimited screen-alert duration by default on new installations.
- Starts with default preferences without opening options; closing options checks reminders again.
- Supports snoozing reminders or dismissing the current reminder condition.
- Suppresses reminders during combat and checks again when combat ends.
- Suppresses reminders in resting areas by default; enable **Remind while resting** to override. Checks again immediately when leaving a resting area.
- Restores eligible screen alerts without sending extra chat messages; finite alerts keep their original expiry.
- Includes localized interface text and tooltip matching for standard WoW locales.

## Install

1. Download [ForeverSnackTrack-1.0.17.zip](ForeverSnackTrack-1.0.17.zip) and extract its `ForeverSnackTrack` folder into `World of Warcraft\_retail_\Interface\AddOns\`.
2. Enable **Forever SnackTrack** in the AddOns list and log in.
3. Reminders work immediately with default preferences. To customize them, open the in-game options with `/snacktrack` or `/fst`. New installations repeat reminders every minute, warn in chat 5 minutes before an XP buff expires, and keep screen alerts visible until snoozed, dismissed, suppressed by combat, resting, or flight, hidden while dead, or no longer needed. Set the buff-warning lead time to 0 to disable it.
4. Run `/fst debug` to print the low-stock threshold, recognized XP food and serving-count completeness, active XP buffs, and relevant tooltip candidates to chat. Run `/fst debug sleepingbag` to inspect Sleeping Bag cooldown, aura, and session details.

The addon targets interface `16001`. The game client must provide the Retail APIs used by the addon, including item classification through `C_Item.GetItemInfoInstant` or `GetItemInfoInstant`. Missing classification or loading tooltip data is treated as unresolved rather than as proof that no XP food exists.

## Upgrading From ForeverExpFood

Exit the game before upgrading. To keep existing preferences, copy `ForeverExpFood.lua` to `ForeverSnackTrack.lua` in each account's `WTF/Account/<account>/SavedVariables/` folder. The renamed addon imports the old settings when no new settings exist. Keep a backup of the original file.

Remove the old `Interface/AddOns/ForeverExpFood` folder after installing `ForeverSnackTrack` so both versions do not run together. The new options commands are `/snacktrack` and `/fst`.

## Troubleshooting

If XP food is in your bags but no reminder appears, open `/fst` and check that at least one alert is enabled. Reminders are suppressed during combat, in resting areas by default, while snoozed, or after dismissing the current reminder condition. The on-screen alert is hidden while dead or flying; chat reminders remain unaffected.

Prefer a WeakAura? See the [WeakAura README](../weakaura/README.md) for its import and options.

Run `/fst debug` out of combat to inspect reminder settings, recognized food and buffs, and unavailable tooltip data. If your food is not recognized, include the debug output, food name, full tooltip text, and game language in a bug report.

## License

MIT. See [LICENSE](../LICENSE).

## Tests

Sleeping Bag tracking and its stack timeline are experimental and still need broader in-game testing.

Run `lua addon/tests/addon.lua` from the repository root for mocked reminder-state, tooltip, item-classification, and scaled-position regression checks. Client API behavior and localized tooltips still require in-game testing.

From inside `addon/`, run `lua tests/addon.lua` instead.

## Documentation

- [Changelog](docs/Changelog.md)
- [CurseForge description](docs/CURSEFORGE-DESCRIPTION.md)
- [Specification](docs/spec.md)
- [Implementation plan](implementation-plan.md)
- [Roadmap](docs/ROADMAP.md)
