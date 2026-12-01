# Addon Roadmap

**Latest release: 1.0.17.** Icon mode offers Off, Inside, and Outside glow. Sleeping Bag reminders recheck Well-Rested after login when aura data is empty or incomplete. See the [changelog](Changelog.md) for release history.

## Planned

Version targets are tentative, in priority order.

### 1.0.18 - Sleeping Bag Logout Reminder

- During the 20-second logout countdown outside a resting area, show a choice popup when the Cozy Sleeping Bag is ready: **Use Bag & Stay** cancels logout and uses the bag; **Log Out Anyway** leaves the countdown untouched. Do not block or delay logout while waiting for a choice.
- Listen for `PLAYER_CAMPING` to catch the start of the 20-second countdown, and use `IsResting()` to skip the prompt in inns and cities. Verify that both behave as expected on Forever, along with supported logout-cancel/item-use actions and bag cooldown/readiness APIs.

### 1.0.19 - Optional Camping Nudge

- Add a separate per-character, disabled-by-default **Camping nudge** option. Enable its control only when **Track Cozy Sleeping Bag Well-Rested buff** is enabled; append “While you're at it, you might want to set up camp?” to the 10-minute Well-Rested expiry warning during play. Camping provides another 2-hour buff, so this is an in-play refresh suggestion, not a logout reminder or separate alert.
- Show a clear disclaimer beside the option: this is only a reminder and does not detect or track the camping buff or check camping availability.

### 1.0.20 - Optional XP Food Tracking

- Add a per-character option to disable XP-food scanning and reminders while leaving Cozy Sleeping Bag tracking available.
- Keep food tracking enabled by default to preserve current behavior, and retain food preferences while it is disabled.
