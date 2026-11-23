# Pave Plugins

Official Pave plugins and integrations. Connect Pave's compensation data and workflows with the platforms and tools your team already uses.

## Plugins

No plugins yet. Each plugin lives in its own directory with its own README describing setup and usage.

## Contributing

This repository is maintained by Pave. We don't accept pull requests from outside contributors. To report a problem with a plugin, contact Pave support.

Pave's own changes go through pull requests. Code owners listed in [`.github/CODEOWNERS`](.github/CODEOWNERS) review every pull request, and a pull request merges only when the checks below pass.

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
