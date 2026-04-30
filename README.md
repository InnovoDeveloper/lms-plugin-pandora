# Pandora plugin for Lyrion Music Server (Innovo distribution)

This is a fork of [sspiff/lms-plugin-pyrrha](https://github.com/sspiff/lms-plugin-pyrrha) — *Pyrrha: Daughter of Pandora* — distributed by [Innovo](https://github.com/InnovoDeveloper) as **Pandora** for our own deployments and anyone else who finds it useful. All credit for the underlying plugin goes to [sspiff](https://github.com/sspiff).

## What's different from upstream

- **Display name** is "Pandora" instead of "Pyrrha" in the LMS UI. The internal Perl namespace, command tag (`pyrrha`), and prefs filename (`pyrrha.prefs`) are preserved so installations migrate cleanly without losing credentials.
- **Distinct extension UUID** (`CFAC35BB-075E-4FBA-9B04-8FC48CCD169C`) so this plugin coexists with upstream Pyrrha on the same LMS without collision.
- **Includes a station-list session-recovery fix** ([clear cached websvc when getStationList sees apiCode 1001](https://github.com/sspiff/lms-plugin-pyrrha/pull/46)) — the same patch is also submitted upstream as PR #46.
- Builds publishable on Linux runners (the upstream Makefile is macOS-only because of `date -r`).

## Subscribing your LMS to this plugin's updates

Add this URL to LMS → Settings → Plugins → Additional Repositories:

```
https://innovodeveloper.github.io/lms-plugin-pandora/extensions.xml
```

After saving, the LMS plugin manager will offer **Pandora** under "3rd Party Plugins". Enable it, restart LMS, and from then on every release published here is picked up by the plugin manager's normal update polling.

## Trademark note

"Pandora" is a registered trademark of Pandora Media (now SiriusXM). This plugin is an unofficial third-party client. It does not have permission from Pandora Media to use that name; we ship it under that label for our own internal product naming. If you redistribute this plugin further, that's your call — same gray-zone footing as every other community plugin that talks to a trademarked service. Use at your own risk.

## Maintaining the fork

```
git remote add upstream https://github.com/sspiff/lms-plugin-pyrrha
git fetch upstream
git checkout main
git merge --ff-only upstream/main      # keep main as a verbatim mirror
git push origin main

git checkout innovo/main
git rebase main                         # bring our patches forward
git push --force-with-lease origin innovo/main

git tag -a 0.X.Y+innovo.N -m "..." innovo/main
git push origin 0.X.Y+innovo.N          # CI builds + publishes
```

## Original README

[Available on the upstream project.](https://github.com/sspiff/lms-plugin-pyrrha)

## License

Same as upstream.
