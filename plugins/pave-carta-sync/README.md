# Pave Carta Sync

Keeps your Carta equity data in Pave up to date without manual exports. On a schedule, Claude pulls three cap table reports from Carta (Securities Ledger, Vesting Details, and Exercised and Settled) and sends Pave their download links. Pave downloads the reports itself and imports them as your company's equity data.

> **Status:** beta. Versions before 1.0 may still change how setup and the sync work.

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
- **Each sync** checks your Carta access, creates the three reports, waits for them, and sends Pave their download links. Report contents never pass through the conversation, and Claude never repeats the links.
- **Switching over:** after the first successful sync, Pave turns off your previous Carta integration (manual upload or email). Nothing is deleted, so Pave support can switch you back.
- **If syncs stop**, Pave emails your company's admins when no sync has arrived for 28 days.

## Privacy and security

- Pave never sees your Carta credentials. Claude's connectors hold the Carta and Pave sign-ins.
- Carta's download links expire after 6 hours. Pave downloads them only from Carta's document host.
- Pave checks your permissions on every sync, so removing your access in Pave or Carta stops the next one.

See Pave's [privacy policy](https://www.pave.com/company/legal/privacy-policy).

## Support

Contact Pave support for help with this plugin.

## License and terms

This plugin is licensed under the [Apache License, Version 2.0](LICENSE). See [NOTICE](NOTICE). The license covers the plugin's files only. Use of the Pave service is governed by your agreement with Pave, such as the Master Subscription Agreement, and by Pave's [terms](https://www.pave.com/company/legal), not by this license.

Pave and the Pave logo are trademarks of Trove Information Technologies, Inc. Carta, Claude and other names mentioned here are trademarks of their respective owners. The license doesn't grant permission to use any of them, except to describe where this plugin comes from.
