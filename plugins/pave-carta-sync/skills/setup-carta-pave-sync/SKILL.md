---
name: setup-carta-pave-sync
description: Set up the scheduled sync that sends a company's Carta equity data to Pave twice a month. Use when a Carta admin asks to connect Carta to Pave, set up, start, schedule or repair the Carta sync to Pave, or stop uploading Carta files to Pave by hand. Interactive and run once per company; the scheduled sync itself is run-carta-pave-sync.
allowed-tools:
  - ToolSearch
  - AskUserQuestion
  - Skill(pave-carta-sync:run-carta-pave-sync)
  - mcp__Carta__welcome
  - mcp__Carta__list_accounts
  - mcp__Carta__read_tool
  - mcp__carta__welcome
  - mcp__carta__list_accounts
  - mcp__carta__read_tool
  - mcp__claude_ai_Carta__welcome
  - mcp__claude_ai_Carta__list_accounts
  - mcp__claude_ai_Carta__read_tool
  - mcp__2827383e-1775-4df3-b6ff-04d5392f6d18__welcome
  - mcp__2827383e-1775-4df3-b6ff-04d5392f6d18__list_accounts
  - mcp__2827383e-1775-4df3-b6ff-04d5392f6d18__read_tool
  - mcp__scheduled-tasks__list_scheduled_tasks
  - mcp__scheduled-tasks__create_scheduled_task
  - mcp__scheduled-tasks__update_scheduled_task
  - mcp__claude-code-remote__list_triggers
  - mcp__claude-code-remote__create_trigger
  - mcp__claude-code-remote__update_trigger
---

# Set up the Carta → Pave sync

Set up a sync that pulls two cap table reports from Carta twice a month and sends Pave their download links. Pave downloads and imports them. Run the first sync before you finish, so the switch happens while the admin is present.

## Rules for the whole skill

- Use only the Carta connector, the Pave connector and scheduled tasks. Never fetch, open or read a Carta report, and never show a download link.
- Speak plainly. Never say "MCP", "tool", "corporation id", "attestation" or similar to the user. Say "your Carta company", "your Carta access".
- Ask every question with `AskUserQuestion`, and list every option in it.
- Never choose the Carta company yourself, even when only one fits.
- If any step says stop, stop: change nothing more and tell the user what to do next. Nothing is changed in Pave or Carta before step 7.

## 1. Find the connectors

Search your tools once with `ToolSearch` for `list_accounts`, `submit_carta_reports`, `scheduled_task`, and `trigger`.

- **Carta** is the Carta connector exposing `list_accounts` (`mcp__<prefix>__list_accounts`), `welcome`, and `read_tool`. Use that exact `<prefix>` for all Carta calls (`welcome`, `list_accounts`, `read_tool`). Recognized production prefixes are `Carta`, `carta`, `claude_ai_Carta`, and `2827383e-1775-4df3-b6ff-04d5392f6d18`. Ignore non-Carta servers (such as accounting connectors) that happen to expose `list_accounts`. If both production and a sandbox or parenthesized environment (such as `Carta (Sandbox)` or `8eb65db0-0cbd-4f50-833b-3057c150d41a`) exist, use the production Carta connector; if two environments exist and it is ambiguous which is production, ask which one to use.
  - None: say "I can't find your Carta connection. Connect Carta in Settings → Connectors, then ask me again." and stop.
- **Pave** is found via `submit_carta_reports` (from the Pave Agent connector).
  - Not found: say "I can't find Carta sync access on your Pave connection. Make sure Pave Agent is connected in Settings → Connectors and signed in with a Pave account that can manage integrations and has the Carta sync enabled, then ask me again. If it's already connected, ask your Pave admin or Pave support." and stop.
- **Scheduled tasks** come as one of two sets, depending on where Claude runs. Use whichever you have:
  - `list_scheduled_tasks`, `create_scheduled_task` and `update_scheduled_task`
  - `list_triggers`, `create_trigger` and `update_trigger`
  - None: say "The sync runs as a scheduled task, and scheduled tasks aren't available here. Open Claude in the desktop app and ask me again." and stop.

## 2. Find the Carta company

Call Carta's `welcome`, then `list_accounts`. Keep only accounts whose id has the form `corporation_pk:<number>`; only those have reports. The number is the company's Carta id.

- None: say "Your Carta account doesn't have admin access to a company's cap table, so there's nothing to sync. Ask your company's Carta admin to set this up." and stop.
- One or more: ask which company to sync with `AskUserQuestion`, one option per company, by name. If two share a name, add "(Carta account <number>)" to tell them apart. Ask even when there is only one, and even when the user named the company: match their wording case-insensitively and put the match first, but let them confirm it.

## 3. Check the Carta access

Pave accepts reports only from an admin with full, unrestricted access to the cap table. A limited admin's reports leave out share classes, and Pave would treat the missing grants as deleted.

1. In the `welcome` response, `cap_table_access` must be `true`. If it is `false` or missing, say "Your Carta account doesn't have access to <company>'s cap table." and stop. Ignore other access fields, such as `fund_admin_access`.
2. Call `read_tool` with `{"name": "cap_table__get__limited_admin_scope", "arguments": {"corporation_id": <number>}}`.
   - Explicit `is_limited_admin: false`: continue.
   - `is_limited_admin: true`, with any `share_classes`, including none: say "Your Carta access to <company> is limited to some share classes, so the reports would be incomplete. Pave needs an admin with full access. Ask a Carta admin with full access to set up the sync." and stop.
   - An error, no answer, or anything other than explicit `is_limited_admin: false`: say "I couldn't confirm your Carta access to <company>. Try again later; if it keeps happening, contact Pave support." and stop. Never assume full access.

## 4. Look for an existing sync

Call `list_scheduled_tasks` or `list_triggers`. A task whose prompt mentions `run-carta-pave-sync` is an existing sync; match each existing sync by its Carta id (`Carta id <number>`).

- If *any* existing sync targets a different Carta id (even when multiple syncs exist, and even if another sync already matches `<number>`): say "You already sync <other company> to Pave. Pave accepts data from one Carta company only, so switching needs Pave support. Contact them before setting up <company>." and stop.
- One sync matching `<number>`: you'll update it in step 6 instead of adding another. Tell the user you found it.
- Multiple syncs all matching `<number>`: tell the user, then update one of them and leave the rest for them to remove.

## 5. Ask for confirmation

Before building the confirmation, check that you know the current time and the user's IANA time zone from system context. If the system doesn't provide either, ask the user for their current time or time zone first (never guess the time zone or pick a hardcoded round hour).

Ask with `AskUserQuestion`. Put this in the question, filled in:

> Set up the Carta sync for **<company>**?
>
> - Claude will send <company>'s Carta equity data to Pave now, and then twice a month, on day <day 1> and day <day 2> at <time>.
> - After the first successful sync, Pave turns off your current Carta connection in Pave (manual upload or email). Nothing is deleted, and Pave support can switch you back.
> - The sync runs as you, with your Claude and Carta accounts. If you lose access or leave, it stops, and Pave emails your company's admins after 28 days without a sync.

Options: "Yes, set up the sync" and "No, cancel". Continue only on "Yes". On anything else, say nothing was changed and stop.

## 6. Schedule the sync

Create the task with `create_scheduled_task` or `create_trigger`, or change the existing one from step 4 with `update_scheduled_task` or `update_trigger`.

- **Name:** `Carta → Pave sync (<company>)`
- **Schedule:** twice a month, on two days about 15 days apart, in the user's time zone. Work them out as below, never by picking numbers yourself:
  - X = today's day of the month. If X is 29, 30 or 31, use 1, 2 or 3 instead, because not every month has those days.
  - day 1 = X
  - day 2 = (X + 15) mod 28, and 28 if that gives 0
  - time = the current time, to the minute

  For example, setup at 14:37 on the 20th gives day 20 and day 7 ((20 + 15) mod 28 = 7), both at 14:37. Companies set up on different days and at different times, so their syncs spread over the month and the day instead of all asking Carta for reports at once. The gap between syncs stays between 13 and 18 days; Pave warns the admins after 28 days without one. Use the same days and time in the confirmation in step 5, so work them out before asking. Running setup again on another day moves the schedule, which is fine.

- **Cron expression**, when the tool takes one: `CRON_TZ=<user's IANA time zone> <minute> <hour> <earlier day>,<later day> * *` with the two days sorted ascending, for example `CRON_TZ=Europe/Warsaw 37 14 7,20 * *`. Never guess the time zone or pick a hardcoded round hour; if you didn't have the user's time or time zone from system context, you should have asked before step 5.
- **For `create_trigger`:** set `initiation` to `human_request`. Leave `run_once_at`, `environment_id`, `folders`, `permission_mode` and `requires_local_device` unset: the sync needs only the Carta and Pave connectors, not this computer.
- **Prompt:** exactly this, filled in, and nothing else:

  ```
  Use the pave-carta-sync:run-carta-pave-sync skill to sync the Carta company "<company>" (Carta id <number>) to Pave. This is an unattended scheduled run: don't ask questions, and stop and report if anything fails.
  ```

The prompt must never hold a link, a token or report data. The Carta id in it is what keeps every later sync on this company, so copy it exactly.

If scheduling fails, say "I couldn't schedule the sync, so I haven't changed anything. Try again in a few minutes." and stop. Don't run the first sync without a schedule: Pave would switch over and then go stale.

## 7. Run the first sync

Run the `pave-carta-sync:run-carta-pave-sync` skill for the same company and Carta id. The user is present, so it may tell them about problems as they happen.

- Pave accepted the reports: say "Done. Pave is importing <company>'s Carta data now; it shows up in Pave once the import finishes. The next sync runs on <date of next scheduled run>."
- It failed: pass on what the sync said, and add "The schedule is in place, so the next sync will try again on <date>. You can also fix the problem and ask me to run the Carta sync now." Pave turns off the old Carta connection only after a successful sync, so nothing changed for the company.
