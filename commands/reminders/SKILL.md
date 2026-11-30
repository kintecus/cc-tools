---
name: reminders
description: >
  Read and write Apple Reminders (and synced iCloud/CalDAV lists). Reads via
  icalBuddy (fast, read-only). Writes (create, reschedule, mark complete,
  delete, and a guided reconcile/cleanup pass) via a bundled EventKit script.
  Triggers: "reminders", "my reminders", "what's due", "due today", "overdue
  reminders", "remind me to", "add a reminder", "create reminder", "mark X
  done", "complete reminder", "tick off", "clean up reminders", "reconcile
  reminders", "stale reminders". Apple Reminders is the source; iCloud lists
  sync via macOS.
---

# Reminders

Reads tasks from Apple Reminders with `icalBuddy`, the same fast, read-only
tool the `/calendar` skill uses for events. Writes go through the bundled
`reminders-ek` EventKit script, the sibling of `/calendar`'s `calendar-ek`.

**Read with `icalBuddy`, write with `reminders-ek`. Do not write with
AppleScript** — see [Why not AppleScript](#why-not-applescript).

```bash
REM_EK="${CLAUDE_PLUGIN_ROOT}/commands/reminders/reminders-ek.swift"
```

Invoke as `swift "$REM_EK" <subcommand> [flags]`. Each call takes about 1s
(the `swift` interpreter compiles it); there is no build artifact.

## Requirements

- macOS with `icalBuddy` installed: `brew install ical-buddy`
- Xcode Command Line Tools, for the `swift` interpreter: `xcode-select --install`
- Reminders permission granted to the terminal running Claude Code (System
  Settings → Privacy & Security → Reminders → enable your terminal app). The
  same permission covers icalBuddy and the EventKit script.
- Allowlist `Bash(icalBuddy:*)` in `~/.claude/settings.json` to skip
  per-command prompts for reads

## Lists

**Fetch list names live before targeting one; never use a remembered name.**
Lists get renamed, and a stale name fails the write.

```bash
swift "$REM_EK" lists
# Groceries	[rw]	iCloud
# Inbox	[rw]	iCloud
# Someday	[rw]	iCloud
```

Names must match verbatim (spaces, apostrophes, non-ASCII). A wrong name fails
with the full list of available names, so one failed call is enough to correct
it. Never surface items from a `Someday`-style list as urgent.

## Read queries

`icalBuddy` returns title, list, due date, priority, and notes in one fast
call. Use `-n` (blank line between items) and `-b "• "` or `-b ""`.

```bash
icalBuddy -n -b "• " uncompletedTasks                         # everything open
icalBuddy -ic "Inbox,Groceries" -n -b "• " uncompletedTasks   # specific lists
icalBuddy tasksDueBefore:tomorrow                             # due today or overdue
icalBuddy tasksDueBefore:'today+7'                            # due within a week
icalBuddy -nc -b "" -iep "title,due,priority" uncompletedTasks  # compact
```

`tasksDueBefore:` only returns reminders that have a due date; use
`uncompletedTasks` to see everything.

icalBuddy does not print ids. When a write needs one, use `reminders-ek list`:

```bash
swift "$REM_EK" list --list "Inbox"                 # open reminders, sorted by due
swift "$REM_EK" list --title "Pay the water bill"   # exact title, all lists
swift "$REM_EK" list --list "Inbox" --completed
# 2026-06-20 (Sat) 09:00 | Pay the water bill | Inbox | alarms=1 | id=1B57...
```

## Write operations

**Always confirm with the user before writing.** Show the resolved title,
list, due date, and alert, and ask for confirmation. Reminders sync to all
the user's devices via iCloud.

### Create

```bash
swift "$REM_EK" add --list "Inbox" --title "Pay the water bill" \
  --due "2026-06-20 09:00" --notes "Account no. on the last invoice" --priority high
# created 2026-06-20 (Sat) 09:00 | Pay the water bill | Inbox | alarms=1 | id=...
```

- `--due "YYYY-MM-DD HH:MM"` makes a timed reminder **with an alert at that
  time**; add `--no-alarm` to suppress it. The alert is the point of a timed
  reminder, which is why this default is the opposite of `/calendar`'s.
- `--due YYYY-MM-DD` makes an all-day reminder; Reminders.app notifies at its
  own default time.
- `--priority high|medium|low|none`. Omit `--due` for an undated reminder.
- Convert relative dates ("next Friday") to absolute ones from the current
  date in context, and state the weekday back to the user.
- Before creating, check for an open reminder with the same title
  (`list --title`) so a repeated request doesn't make a duplicate.

Capture and report the `id` from the output; it is the handle for later writes.

### Complete (the reversible write)

```bash
swift "$REM_EK" complete --id "<ID>" [--id "<ID>" ...]
```

Prefer completing over deleting: a completed reminder is kept in history. If
you only know the title, run `list --title` first; when more than one matches,
read the candidates back to the user and pick by id. Never guess.

### Reschedule

```bash
swift "$REM_EK" reschedule --id "<ID>" --due "2026-06-27 09:00"
```

Replaces the due date and its alert (same `--no-alarm` rule as `add`).

### Delete

```bash
swift "$REM_EK" delete --id "<ID>" [--id "<ID>" ...]
```

Only for obsolete items, and only inside reconcile mode or on an explicit
request. Every id is resolved before anything is changed, so a bad id aborts
the whole call.

### Verify a write landed

Confirm from a second code path:

```bash
icalBuddy -b "• " uncompletedTasks 2>&1 | grep -F "<title>"
```

A created reminder appears in `uncompletedTasks`; a completed one disappears.

## Reconcile / cleanup mode

The "make the list stop lying to you" pass: items get done in real life but
never ticked, due dates pass, and "expires in a week"-style text goes stale.
This is a guided, batch-confirmed sweep.

1. **Read everything** with `swift "$REM_EK" list` (it has ids; icalBuddy does
   not).
2. **Flag stale candidates**, without acting on them:
   - due date in the past
   - title text implying a deadline that has passed ("ends tomorrow", a past year)
   - duplicates of the same task across lists
   - items the daily notes or recent work show as already done
3. **Propose one action per item:** `complete` (done in reality; the default),
   `delete` (obsolete), `keep`, or `reschedule` (still live, wrong date).
4. **Batch-confirm:** present the full action list and get one confirmation
   before applying anything.
5. **Apply** with `complete` / `delete` / `reschedule`; each takes repeated
   `--id` where supported.
6. **Verify:** re-run `list` and report the before/after count.

## Why not AppleScript

This skill used to write through `osascript` → `tell application "Reminders"`.
Three problems made that path unreliable:

1. **Cold-start timeouts.** The first call of a session often exceeded the
   120s AppleEvent timeout (`-1712`).
2. **Duplicates on retry.** A timed-out create had usually already saved, so a
   retry made a second copy.
3. **Missing lists.** `get name of lists` returned only some of the user's
   lists, apparently skipping lists inside list groups.

EventKit saves synchronously, needs no running app, and sees every list.

## When to use this skill

- "What are my reminders" / "what's due" / "anything overdue"
- "Remind me to X" / "add a reminder to X"
- "Mark X done" / "tick off X" / "move X to next week"
- "Clean up my reminders" / "reconcile reminders" / "what's stale"
- Surfacing dated obligations during weekly triage/planning

## When NOT to use this skill

- Date-anchored events (meetings, appointments) → `/calendar`
- Obsidian-internal task tracking / daily-note todos → `daily-note`
- GTD triage of the week's daily notes → `/triage-week` (which may call this
  skill to cross-check reminders)
- Editing a reminder's title or notes → no subcommand by design; complete and
  recreate, or have the user edit it in Reminders.app

## Rules

- **Read is the default; writes need confirmation.** They sync to every device.
- **Fetch list names live.** `reminders-ek lists`, never a remembered name.
- **Act by id.** Report the id from `add`; when a title matches more than one
  reminder, ask rather than guess.
- **Complete, don't delete, when the task was done.** Completing is reversible.
- **Absolute dates only.** Resolve relative dates yourself and state the weekday.
- **Don't surface `Someday`-style lists as urgent.**
- **Respect privacy.** Reminders can hold medical or financial details; redact
  when summarizing unless the user asks for raw data.

## Allowlisting

Allowlist `Bash(icalBuddy:*)` for prompt-free reads. Deliberately **not**
allowlisted: the write script (`Bash(swift:*)` would allow running arbitrary
Swift). The per-call permission prompt is the last checkpoint before a write
reaches iCloud.
