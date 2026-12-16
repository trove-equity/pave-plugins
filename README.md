# Pave Plugins

Official Pave plugins and integrations. Connect Pave's compensation data and workflows with the platforms and tools your team already uses.

## Plugins

Add the marketplace once, then install plugins from it:

```
/plugin marketplace add trove-equity/pave-plugins
```

| Plugin | What it does |
| --- | --- |
| [`pave-carta-sync`](plugins/pave-carta-sync) | Keeps your Carta equity data in Pave up to date. Claude pulls your cap table reports from Carta on a schedule and sends them to Pave. |

Each plugin lives in `plugins/<name>/` with its own README describing setup and usage.

## License and terms

The files in this repository are licensed under the [Apache License, Version 2.0](LICENSE). See [NOTICE](NOTICE).

The license covers these files only. Use of the Pave service is governed by your agreement with Pave, such as the Master Subscription Agreement, and by Pave's [terms](https://www.pave.com/company/legal), not by this license.

## Trademarks

Pave and the Pave logo are trademarks of Trove Information Technologies, Inc. Carta, Claude and other names mentioned here are trademarks of their respective owners. The license doesn't grant permission to use any of them, except to describe where these files come from.

## Contributing

This repository is maintained by Pave. We don't accept pull requests from outside contributors. To report a problem with a plugin, contact Pave support. If we start accepting contributions, every commit will need a [Developer Certificate of Origin](https://developercertificate.org/) sign-off, and a check will enforce it before the first outside pull request is merged.

Pave reviews every change before it's published here. Each release arrives as a pull request, which merges only when the checks below pass.

### Checks

| Check | What it enforces |
| --- | --- |
| Validate manifests | The marketplace manifest and every plugin pass `claude plugin validate --strict`. Plugins also pass the plugin directory's submission rules (`--profile directory`), which require a README, a license and an icon. |
| Secret scan | [gitleaks](https://github.com/gitleaks/gitleaks) finds no secrets anywhere in the git history. |
| Content policy | Links use HTTPS, no email addresses outside `example.com`, no presigned URLs and no bearer tokens. |
| Link check | Every link in a Markdown file resolves. |

To run the manifest and content checks locally (the first needs Claude Code installed):

```sh
.github/scripts/validate-plugins.sh
.github/scripts/check-content.sh
```
