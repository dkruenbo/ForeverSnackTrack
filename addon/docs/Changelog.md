# Changelog

## 1.0.17 - 2026-12-01

### Player-facing

- In icon mode, choose Off, Inside, or Outside for the reminder glow. Outside keeps the existing look; the choice is saved per character.
- Recheck Well-Rested after entering the world instead of immediately prompting to use the Sleeping Bag when login aura data is empty or missing its stack count.

## 1.0.16 - 2026-11-29

### Player-facing

- Reduced repeated bag and buff scans that may have contributed to CPU spikes. If you noticed stuttering, please retry the same activity and let us know whether it still happens.
- Use the reminder's food icon in the AddOns list.
- Hide on-screen reminders during flight paths as well as flying, and restore eligible alerts after landing.
- Reserve ten Barbecued Buzzard Wings for Enticing Negolash by excluding them from the Eat action when ten or fewer are carried and the quest is active.

### Technical

- Clear stale item data without rescanning when an item is not carried, and verify slot identity before caching food stats. Skip cooldown checks in combat and at the level cap, including checks queued before suppression.
- Invalidate buff status immediately on player aura changes, but rebuild the tooltip cache only on the next eligible scan.
- Skip non-ASCII case substitutions for ASCII tooltip text. Prepare localized stat terms once and read food stats on first display rather than during inventory scans.
- Skip Sleeping Bag status scans in combat and at level 60. Update the visible timeline bar at most four times per second from its frame timer and only format the label when its countdown changes.
- Limit movement polling to active Sleeping Bag rest sessions. Ignore item-data notifications for items not in the last bag scan and batch relevant notifications into one refresh.
- Reuse complete buff results on inventory refreshes when food has not been consumed and the best bonus is unchanged; retain aura-event, expiry, and periodic checks.
- Skip bag cooldown events when Sleeping Bag tracking is off. When enabled, combine bursts, reuse the bag location until inventory changes, and rescan reminders only when its readiness changes.
- Check `UnitOnTaxi` alongside `IsFlying` for alerts and the Sleeping Bag timeline.
- Throttle Sleeping Bag timeline text and icon glow updates to reduce repeated per-frame UI work.
- Add regressions for the reported Goblin Deviled Clams tooltip and quest-aware wing reservation.

## 1.0.15 - 2026-11-19

### Player-facing

- Choose a one-time snooze duration for food and Sleeping Bag reminders without changing the configured default.

### Technical

- Offer the shared snooze durations from popup pickers and icon right-click menus; keep the Snooze button on the configured default.

## 1.0.14 - 2026-11-16

### Player-facing

- Prevent Sleeping Bag tracking from triggering restricted-aura errors during combat.

### Technical

- Query Well-Rested by spell ID instead of enumerating helpful auras, including in Sleeping Bag diagnostics.
- Guard XP-buff aura reads against secret or inaccessible data; keep failed reads unresolved and retry on subsequent scans.

## 1.0.13 - 2026-11-15

### Player-facing

- Recognize German victory-based and French enemy-elimination XP-food wording, plus English fallback descriptions on Italian pages.

### Technical

- Add localized tooltip parsing regression cases for all supported locale keys.

## 1.0.12 - 2026-11-14

### Player-facing

- Add opt-in Cozy Sleeping Bag reminders for building Well-Rested stacks and refreshing the full buff before it expires.
- Show a separate 0/3-to-3/3 progress HUD while resting; use the bag's icon for Sleeping Bag reminders in icon mode. `/fst bag` manually starts/stops the timeline for a party-owned bag before the first aura stack appears.

### Technical

- Split food scanning and supply into `Food.lua`; isolate Sleeping Bag status, reminders, timeline, and diagnostics in `SleepingBag.lua`.
- Use item 211527 and Well-Rested aura 429959. `/fst debug sleepingbag` reports cooldown, stack, expiry, resting state, location matching, and timeline gates.
- Start the own-bag HUD from the verified unroll cast and nearby resting transition; for party bags, use stack growth or `/fst bag`. End the session on movement, and keep cooldown tracking after the placed bag disappears.
- Resume the HUD at the current stack when resting again near the last detected bag position; distant resting areas alone cannot revive it.
- Guard movement-speed checks against secret values returned during combat.

## 1.0.11 - 2026-11-11

### Player-facing

- Add an optional per-character low-stock reminder threshold for qualifying XP food, disabled by default; notify once when stock reaches the threshold and re-arm after stock rises above it.

### Technical

- Reuse the existing bag scan and suppress low-stock notices while any recognized XP buff is active; incomplete food counts never trigger the notice. Include threshold, known serving count, and count completeness in `/fst debug`.
- Prompt players to restock XP food on its own popup and chat lines, independent of custom screen text; show the same warning in the icon tooltip only at or below the threshold.
- Avoid duplicating the no-food alert with a low-stock notice when both options are enabled.

## 1.0.10 - 2026-11-10

### Player-facing

- Format carried-food estimates compactly and compare the active XP buff with the carried food bonus in the icon tooltip.
- Remember the selected food per character; if it is unavailable, use another recognized food without changing the saved preference.

### Technical

- Use only cached scan results for the tooltip comparison and update it on existing aura, bag, and item-data events; add no hover-triggered scans.
- Keep duration units compact by omitting zero hours or minutes.

## 1.0.9 - 2026-11-08

### Player-facing

- Show carried XP-food servings and estimated buff time in the popup, icon tooltip, and options, separate from the active buff.
- Identify Gourmand as a Legacy talent, account for its detected rank, use a labeled 15-minute fallback when unavailable, and mark loading food counts as partial.

### Technical

- Reuse cached qualifying-food counts and cache trait lookups; refresh supply displays on bag/item-data and trait changes, not frame updates.
- Split the Gourmand rank and estimated duration into separate tooltip/options lines for easier reading.
- Estimate 15/20/25/30 minutes per serving for Gourmand ranks 0/1/2/3. Trait identifiers, rank fields, duration values, and UI layout require Forever client verification.

## 1.0.8 - 2026-11-07

### Player-facing

- Pulse the gold glow on the reminder icon, extending it slightly beyond the edges to make it easier to notice.
- Remove bag-item highlighting and its repeated background UI scans to address reported lag and frame drops; the affected test user confirmed the fix.
- Keep popup and icon reminders beneath ordinary UI windows, including the map and options.

### Technical

- Keep the 1.2-second pulse confined to the visible icon; popup mode does not animate a hidden glow or change reminder timing.
- Remove bag-frame discovery, item-button hooks, bag-addon overlays, and the periodic highlight refresh.
- Use LOW frame strata and a low frame level for both reminder modes.

## 1.0.7 - 2026-11-06

### Player-facing

- Add a bright gold glow to the fixed reminder icon.
- Highlight qualifying XP food in open bags while a popup or icon reminder is visible.
- Hide the screen reminder while flying and restore it after landing; chat reminders continue normally.

### Technical

- Match bag-slot highlights against recognized XP-food item IDs and clear them when the alert hides or the item no longer qualifies.
- Support unnamed bag buttons and bag/slot methods, and refresh highlights after bag layouts populate.
- Integrate EllesmereUI bag windows and its item-overlay API, drawing highlights on its item overlay layer when available.
- Check flight state during active reminders so screen alerts are suppressed and restored without changing chat timing.

## 1.0.6 - 2026-11-05

### Player-facing

- Reduce the reminder size to 25% in options; the size is saved per character.
- Optionally replace the popup with a fixed food icon. Hover for reminder and selected-food details, left-click to eat, and right-click for food selection, snooze, and dismiss.

### Technical

- Share reminder visibility, expiration, and saved position between popup and icon modes without changing chat timing.
- Keep icon previews non-actionable and disable eating when no qualifying food is available.

## 1.0.5 - 2026-10-18

### Player-facing

- Send a chat-only warning before the active XP buff expires; set the lead time from 0 to 15 minutes.
- Keep addon options independently per character while carrying forward existing account-wide preferences.

### Technical

- Track XP-buff expiration times and send at most one warning per expiration; the lead defaults to 5 minutes and 0 disables it.
- Accept loaded buff-tooltip body text as a complete non-XP result when the spell-description API is empty; keep title-only and loading tooltips unresolved.
- Store preferences in `ForeverSnackTrackCharDB`, copying current or legacy account-wide settings once for each character.

## 1.0.4 - 2026-10-16

### Player-facing

- Hide the on-screen reminder while dead and restore it after resurrection without suppressing chat reminders.
- Keep the Eat action available for recognized XP food when another item's tooltip is unresolved.

### Technical

- Parse stats only for XP food, reuse available-food results, and coalesce aura-triggered scans while still invalidating buff caches.
- Cache negative food and buff results only when their item-use or spell descriptions confirm tooltip completeness; otherwise retry. Recognize Forever's literal `Use:` marker.
- Let a known sufficient XP buff resolve the comparison even if another aura tooltip is unresolved.
- Report unresolved buff tooltips in diagnostics, fall back to English for missing locale keys, and guard optional dropdown helpers.

## 1.0.3 - 2026-10-14

- Suppress reminders at level 60, the level cap; players with XP locked can disable the addon.
- Show recognized stat bonuses, such as attack power, spell damage, healing, armor, crit, movement speed, and professions, in the food dropdown.

## 1.0.2 - 2026-10-13

- Add a secure Eat action for the strongest available XP food, with a dropdown to select another qualifying food before clicking Eat.

## 1.0.1 - 2026-10-11

- Restore the current screen alert after re-enabling screen reminders or closing a preview, even when repeat reminders are disabled.
- Preserve finite alert expiry and avoid interrupting an active positioning preview.
- Restore alerts after combat or resting without sending extra chat reminders when repeats are disabled.
- Correct saved alert positions when dragging at a non-default scale, and keep the position stable when changing scale.
- Restrict bag detection to food and drink so equipment and other XP items do not trigger food reminders.
- Retry loading and title-only food and buff tooltips instead of caching them as definitive non-XP results.
- Refresh cached buff values when player auras change.
- Apply the same food classification and tooltip handling to diagnostic scans.
- Update the addon version to 1.0.1.

## 1.0.0 - Initial Release

- Scan bags for XP food and compare its bonus with the active buff.
- Provide configurable chat reminders and a movable screen alert.
- Support custom alert text, color, size, duration, and repeat interval.
- Allow snoozing or dismissing reminders, with optional restock reminders.
- Suppress reminders during combat and, by default, in resting areas.
- Include localized interface text and tooltip matching.