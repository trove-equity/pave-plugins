# AGENTS.md

Everything in this repository is public. Pave publishes it on GitHub, where anyone can read, copy and keep it: the files, the commit history, branches, pull requests and release notes.

## Before you write anything

- Never include customer names, people's names or email addresses, or credentials of any kind, including test ones.
- Never link to internal tools or documents, and never mention ticket numbers.
- Never mention internal infrastructure, such as hostnames, cloud project IDs, bucket names or service accounts.
- Never explain a change with internal reasons, such as incidents, customer requests, roadmap or partners. Say what changed and why it helps the user.
- Use placeholders in examples: `@example.com` addresses, `Acme Corp`, made-up IDs.
- Write code comments about what the code does, not the story behind it.
- Write release notes for customers: what changed for them, with no ticket or pull request numbers.
- When in doubt, leave it out.

## Layout

- `plugins/<plugin>/`: one Claude plugin per folder, with its manifest in `.claude-plugin/plugin.json`, its skills in `skills/` and a README.
- `.claude-plugin/marketplace.json`: the marketplace that lists the plugins.
- `.github/`: CI, the release workflow and the scripts they run.

## Checks

Run these before proposing a change. The first needs Claude Code installed.

```sh
.github/scripts/validate-plugins.sh
.github/scripts/check-content.sh
```

They catch secrets, real email addresses and similar patterns, but not a customer name or an internal reason written in plain words. Read your change as a stranger would.
