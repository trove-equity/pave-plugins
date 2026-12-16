---
name: run-carta-pave-sync
description: Run one Carta → Pave sync. Pulls the Securities Ledger, Vesting Details and Exercised and Settled reports from Carta and sends Pave their download links, so Pave imports the company's equity data. Use when the scheduled Carta sync task runs, when setup-carta-pave-sync runs the first sync, or when the user asks to run or retry the Carta sync to Pave now. Needs a sync set up by setup-carta-pave-sync.
allowed-tools:
  - ToolSearch
  - Bash(sleep *)
  - mcp__Carta__read_tool
  - mcp__Carta__call_tool
  - mcp__carta__read_tool
  - mcp__carta__call_tool
  - mcp__claude_ai_Carta__read_tool
  - mcp__claude_ai_Carta__call_tool
  - mcp__2827383e-1775-4df3-b6ff-04d5392f6d18__read_tool
  - mcp__2827383e-1775-4df3-b6ff-04d5392f6d18__call_tool
  - mcp__Pave_Agent__submit_carta_reports
  - mcp__claude_ai_Pave_Agent__submit_carta_reports
  - mcp__scheduled-tasks__list_scheduled_tasks
  - mcp__claude-code-remote__list_triggers
---

# Run the Carta → Pave sync

Create three reports in Carta, wait until they're ready, and send Pave their download links. Pave downloads the reports itself and imports them.

## Rules for the whole skill

- **Never open a report.** Don't fetch, download, read or summarize one, and never show a download link, in chat or anywhere else. Pass each link to Pave exactly as Carta returned it; it is signed, so any change breaks it.
- **Submit at most once per run.** Every call to `submit_carta_reports` is a new submission. Never call it again in the same run, whatever happened: not after an error, not after a timeout, not with changed inputs. A timed-out submission may still have been accepted.
- **Stop on the first failure.** Don't work around one. The next scheduled run tries again.
- **Use only the Carta and Pave connectors**, and only the calls below.
- **Unattended runs ask nothing.** A run is unattended when its prompt says so, as the scheduled task's does. Then never ask a question; finish with the one-line summary from step 7. When the user is present, speak plainly: never say "MCP", "tool", "corporation id" or "attestation".

Keep a short plain-text run log as you go, one line per step and outcome, for example `scope: unrestricted` or `vesting report: complete after 3 checks`. It goes to Pave as `diagnostics`. Never put a link, a report's contents, a name or an email address in it, and keep it under 2,000 characters.

## 1. Know which company

The company is the Carta company and Carta id given in the prompt, or by setup-carta-pave-sync. Use that id for every call. Never look the company up in Carta, and never use a different one.

If no Carta id was given, as when the user just asks to run the sync now: call `list_scheduled_tasks` or `list_triggers`, whichever you have, find the task whose prompt mentions `run-carta-pave-sync`, and take the company and Carta id from its prompt.

- None: say "The Carta sync isn't set up yet. Ask me to set up the Carta sync to Pave." and stop.
- Several: ask which one, unless the run is unattended; then stop and say several syncs are set up.

## 2. Find the connectors

Search your tools with `ToolSearch` for `read_tool`, `call_tool`, and `submit_carta_reports`.

- **Carta** is the production Carta connector exposing `read_tool` and `call_tool`. Recognized production prefixes are `Carta`, `carta`, `claude_ai_Carta`, and `2827383e-1775-4df3-b6ff-04d5392f6d18`. Never use a sandbox or parenthesized Carta environment (such as `Carta (Sandbox)` or `8eb65db0-0cbd-4f50-833b-3057c150d41a`), and never use a non-Carta server (such as accounting connectors).
- **Pave** is the Pave Agent connector, found via `submit_carta_reports`.

If either is missing, stop. Say Carta isn't connected, or that Pave Agent isn't connected or the admin's Pave account can no longer use the Carta sync (reconnect in Settings → Connectors or ask their Pave admin).

## 3. Check the Carta access

Pave accepts reports only from an admin with full, unrestricted access to the cap table: a limited admin's reports leave out share classes, and Pave would treat the missing grants as deleted.

Call `read_tool` with `{"name": "cap_table__get__limited_admin_scope", "arguments": {"corporation_id": <Carta id>}}`. Its answer is the only access check: never use Carta's `welcome` for it, and never assume access.

- An error, no answer, or an answer whose `corporation_id` isn't the Carta id: stop: "Carta couldn't confirm that the account running this sync can see <company>'s cap table. The next sync will try again."
- `is_limited_admin: true`: stop, whatever `share_classes` holds, even an empty list: "The Carta account running this sync has access to only some of <company>'s share classes, so the reports would be incomplete. A Carta admin with full access needs to set up the sync again."
- Explicit `is_limited_admin: false` for the Carta id: the account has full access to the cap table. Send `capTableAccess: true` and `limitedAdminScope: null`.
- Anything else: stop as for an error.

Never send `limitedAdminScope` as Carta's answer itself; Pave takes `null` for unrestricted.

## 4. Create the three reports

Call `call_tool` three times, in the same turn:

```
{"name": "reporting__create__report", "arguments": {"corporation_id": <Carta id>, "report_type": "securities_ledger_report", "as_of_date": "<today, YYYY-MM-DD>", "report_name": "Pave sync <today> securities ledger", "export_format": "json"}}
{"name": "reporting__create__report", "arguments": {"corporation_id": <Carta id>, "report_type": "vesting_details_report", "as_of_date": "<today, YYYY-MM-DD>", "report_name": "Pave sync <today> vesting details", "export_format": "json"}}
{"name": "reporting__create__report", "arguments": {"corporation_id": <Carta id>, "report_type": "exercised_and_settled_report", "as_of_date": "<today, YYYY-MM-DD>", "report_name": "Pave sync <today> exercised and settled", "export_format": "json"}}
```

Each returns a `user_report_pk`. The exercised and settled report carries the exercise history; Pave needs it as much as the other two, so treat a failure on it like any other. Never add any scoping or filter parameter (`stakeholder_pk`, `stakeholder_ids`, `share_class_ids`, `equity_plan_ids`, `security_ids`, `issued_from`, `issued_to`): Pave needs the whole company, and a filtered report would make it delete grants. Never ask for a preview.

- If `reporting__create__report` returns `scope_required` (or says write/modify cap table permission is required), stop immediately and tell the user in plain language that their Carta connection needs permission to create reports ("Read and Modify Cap Table") — reconnect Carta with that permission and re-run.
- If Carta rejects a call for a missing parameter, call `read_tool` once with `{"name": "reporting__search__report_types", "arguments": {"corporation_id": <Carta id>, "query": "<report type>", "json_export_supported": true}}`. Even if `params_schema` lists any scoping or filter parameter (`stakeholder_pk`, `stakeholder_ids`, `share_class_ids`, `equity_plan_ids`, `security_ids`, `issued_from`, `issued_to`) as required, NEVER add it — stop immediately instead and report that Carta required a filter Pave cannot accept. Otherwise, add only non-filter required parameters from `params_schema` and try once more. If it still fails, stop: "Carta couldn't create the reports. The next sync will try again."

## 5. Wait for the reports

For each report, call `read_tool` with `{"name": "reporting__get__report_status", "arguments": {"user_report_pk": <pk>}}` while `status` is `pending` (or `queued` or `running`) until `status` is `complete`. Wait about 10 seconds between checks (`sleep 10` if you have a shell), capping polling at 60 checks when `sleep 10` is available or 10 checks if no shell/sleep is available. Small companies are usually ready at the first check.

- `not_found`, `error`, `failed`, or any status other than `pending`/`queued`/`running`/`complete`: stop immediately: "Carta couldn't finish the reports. The next sync will try again."
- Still not `complete` after the check cap: stop: "Carta's reports weren't ready in time. The next sync will try again."

Then get each link with `read_tool`: `{"name": "reporting__get__download_url", "arguments": {"user_report_pk": <pk>, "corporation_id": <Carta id>}}`. If any call fails, stop as above.

## 6. Send the links to Pave

Only run this step if all three reports finished and Carta returned a real `https://` download link for each. Never call `submit_carta_reports` with missing, placeholder, or error text.

Call `submit_carta_reports` once:

```
{
  "securitiesLedgerUrl": "<the securities ledger link, exactly as returned>",
  "vestingDetailsUrl": "<the vesting details link, exactly as returned>",
  "exercisedAndSettledUrl": "<the exercised and settled link, exactly as returned>",
  "capTableAccess": true,
  "limitedAdminScope": null,
  "diagnostics": "<the run log>"
}
```

Send no other fields.

- **Accepted:** Pave returns a `submissionId`. The sync worked; Pave imports in the background.
- **An error:** stop and pass on Pave's message as it is. Pave explains what to fix, such as missing permissions in Pave or reports from a different Carta company than before.
- **No answer, or a timeout:** stop. Never submit again: "I couldn't confirm that Pave received the reports. Pave may still have accepted them, so don't run the sync again now; check the Carta integration in Pave. Otherwise the next sync will send them."

## 7. Finish

- **Unattended:** end with one line: `Carta → Pave sync for <company>: accepted (submission <submissionId>)`, or `Carta → Pave sync for <company>: stopped: <reason>`.
- **User present:** say Pave is importing <company>'s Carta data and it shows up in Pave when the import finishes, or explain why the sync stopped and what to do. Never show the links.
