---
name: mac-reminders
description: 'Create reminders in the macOS Reminders app with a due date, title, and notes via AppleScript. Use when the user asks to be reminded, says "remind me", asks to add a reminder, or mentions "/reminder". Supports: (1) Relative dates (tomorrow, Monday, in N days), (2) Explicit dates and times, (3) Notes/body text, (4) Listing upcoming reminders'
license: MIT
allowed-tools: Bash
---

# macOS Reminders

Create reminders in the Reminders app on this Mac using `osascript`.

## Create a reminder

1. Resolve the due date and time from the current date in the environment context. "Monday" means the next upcoming Monday. Default time is 9:00 AM unless the user gives one.
2. Build the date from explicit parts. Set `day` after `month`, and set `time` last. Do not use locale-dependent date strings.
3. Keep title and body free of double quotes, or escape them as `\"`. Keep shell metacharacters out of the arguments.
4. Run `osascript` with one `-e` per line.

Template (replace the placeholders):

```sh
osascript \
  -e 'tell application "Reminders"' \
  -e 'set theDate to current date' \
  -e 'set year of theDate to YEAR' \
  -e 'set month of theDate to MONTH_NAME' \
  -e 'set day of theDate to DAY' \
  -e 'set time of theDate to HOUR * hours' \
  -e 'make new reminder with properties {name:"TITLE", body:"NOTES", remind me date:theDate}' \
  -e 'end tell'
```

- `MONTH_NAME` is an AppleScript month constant, such as `October`.
- `HOUR` is 24-hour, so 9 AM is `9` and 3 PM is `15`.
- A successful run prints `reminder id x-apple-reminder://...`.

## List upcoming reminders

```sh
osascript -e 'tell application "Reminders" to get name of (reminders whose completed is false)'
```

## Notes

- The first run may prompt to let the terminal control Reminders. Approve it, or enable it under System Settings > Privacy & Security > Automation.
- Confirm to the user with the title and due date/time.
- Reminders go to the default list. To use another list, wrap the `make new reminder` line in `tell list "NAME"` ... `end tell`.
