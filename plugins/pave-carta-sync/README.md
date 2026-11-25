# Pave Carta Sync

Keeps your Carta equity data in Pave up to date without manual exports. On a schedule, Claude pulls two cap table reports from Carta (Securities Ledger and Vesting Details) and sends Pave their download links. Pave downloads the reports itself and imports them as your company's equity data.

> **Status:** in development, not yet tested end to end.

## Install

In Claude Code:

```
/plugin install pave-carta-sync --marketplace trove-equity/pave-plugins
```

## What you need

- A Carta account with **full, unrestricted admin access** to your company's cap table. Pave refuses reports from an admin whose access is limited to some share classes, because the reports would be incomplete.
- A Pave account that can manage integrations.
- Claude with the **Carta** and **Pave Agent** connectors connected. Find both in Claude's connector directory under Settings → Connectors.

## How it works

- **Setup** asks you to pick your Carta company, explains that the sync replaces manual Carta uploads in Pave, and asks you to confirm. It then schedules a sync twice a month and runs the first one straight away, while you're there.
- **Each sync** checks your Carta access, creates the two reports, waits for them, and sends Pave their download links. Report contents never pass through the conversation, and Claude never repeats the links.
- **Switching over:** after the first successful sync, Pave turns off your previous Carta integration (manual upload or email). Nothing is deleted, so Pave support can switch you back.
- **If syncs stop**, Pave emails your company's admins when no sync has arrived for 28 days.

## Privacy and security

- Pave never sees your Carta credentials. Claude's connectors hold the Carta and Pave sign-ins.
- Carta's download links expire after 6 hours. Pave downloads them only from Carta's document host.
- Pave checks your permissions on every sync, so removing your access in Pave or Carta stops the next one.

See Pave's [privacy policy](https://www.pave.com/company/legal/privacy-policy).

## Support

Contact Pave support for help with this plugin.
