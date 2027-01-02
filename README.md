# Homebrew repack

Versioned packages for custom tool builds.

## Klynt CLI

```sh
brew install anton-iermolenko/repack/klynt
klynt --version
```

The formula installs the prebuilt `klynt` CLI from the Klynt
GitHub Releases: Linux amd64 and macOS Apple Silicon (arm64). It verifies the archive with SHA-256 and leaves CLI upgrades to
Homebrew. The `klynt-legacy` formula preserves the 2026.12.28 hotfix line for
users who still need the `cline` executable; the canonical CLI is `klynt`. The matching VSIX
is an independent download from the same release.
[Klynt releases](https://github.com/anton-iermolenko/klynt-ai-local/releases)

```sh
brew update
brew upgrade anton-iermolenko/repack/klynt
```

For a new CLI release, verify the archives against the published
`SHA256SUMS` and update the formula's version, asset URLs and SHA-256 values
in both platform blocks. Tap CI installs and tests the released archives on
Linux; the macOS advisory workflow tests them when a runner is available.

## Klynt legacy CLI

```sh
brew install anton-iermolenko/repack/klynt-legacy
brew upgrade anton-iermolenko/repack/klynt-legacy
```

The `klynt-legacy` formula installs the 2026.12.28 hotfix built from the
2026.12.19 line, which restores `wait_for_process` for goal-team role sessions.
It keeps the `cline` executable and conflicts with the stock `cline` formula.

## Klynt rules

`klynt-ai-local-rules` packages all seven supplements, including goal worker and
coordinator cleanup. It works on macOS and Linux with either the CLI or VSIX;
installing the CLI is not required. The default package pins the rules to the
immutable `rules/2026.12.37.1` release archive. This is a separate formula in the existing tap.

All tap formulas run their bundled Python scripts with the host `python3`
(3.9 or newer) instead of depending on a Homebrew Python formula.

```sh
brew install anton-iermolenko/repack/klynt-ai-local-rules
klynt-ai-local-rules install
klynt-ai-local-rules status
```

Activation creates seven managed links in `${KLYNT_DIR:-$HOME/.klynt}/rules`.
It does not install README files or inject package metadata as instructions.
The goal cleanup rule applies only to goal teams. Other rule files are left alone.
Installing the Homebrew package itself does not change a user's active rules.

If older copies or locally edited same-name files exist, the installer stops
before changing any rules. Review the target, then use this to retain backups
and replace those seven filenames:

```sh
klynt-ai-local-rules install --dry-run --replace
klynt-ai-local-rules install --replace
```

Backup locations are printed in the result. Private receipts and backups live
beside the rule directory, outside the instructions loaded by Klynt. The tool
never replaces a directory that occupies a rule filename.

For latest Git rules instead of a release tag, install the HEAD channel:

```sh
brew install --HEAD anton-iermolenko/repack/klynt-ai-local-rules
klynt-ai-local-rules install --replace
```

Use one package channel on each host. Stable upgrades follow formula updates;
HEAD upgrades explicitly check `local-main`:

```sh
brew update
brew upgrade anton-iermolenko/repack/klynt-ai-local-rules
# For an installation made with --HEAD:
brew upgrade --fetch-HEAD anton-iermolenko/repack/klynt-ai-local-rules
```

Managed links use Homebrew's stable `opt` path and follow package upgrades.
Reload/restart Klynt after changing or upgrading rules. This updates instructions;
it does not update the CLI/VSIX or change provider settings.

### Separate profiles and containers

Run activation in each Klynt execution environment, or select its exact rule
folder. Status and uninstall accept the same target option:

```sh
klynt-ai-local-rules install --target /path/to/profile/rules --replace
klynt-ai-local-rules status --target /path/to/profile/rules
```

Use `--copy` when the destination cannot access this host's Homebrew prefix.
Copies update when activation is run again; unmodified managed copies update
without replacement prompts, while local edits require `--replace` and backups.
For example, stage the installed bundle and helper into a container, then apply
copies as the user who runs Klynt:

```sh
docker cp "$(brew --prefix klynt-ai-local-rules)/share/klynt-ai-local-rules/rules" CONTAINER:/tmp/klynt-rule-bundle
docker cp "$(brew --prefix klynt-ai-local-rules)/libexec/klynt-ai-local-rules.py" CONTAINER:/tmp/klynt-rules.py
docker exec --user coder CONTAINER python3 /tmp/klynt-rules.py --bundle /tmp/klynt-rule-bundle install --copy --replace
```

Remove the two staging paths after installation. Repeat after upgrading the
package when that container needs the newer rules. Unrelated rules, settings,
and saved chats are preserved.

To remove managed activation before uninstalling the package:

```sh
klynt-ai-local-rules uninstall
brew uninstall klynt-ai-local-rules
```

Uninstall preserves unrelated and locally modified rules and reports retained
customizations. For a new rules release, maintainers update the stable formula
with `python3 scripts/update-klynt-rules.py YEAR.MONTH.RELEASE.REVISION`, review
its URL/checksum (the version is parsed from the URL), then commit it; the fork's
release workflow publishes the matching `rules/<version>` GitHub release.
Linux/macOS CI tests stable and HEAD
packages as well as installer upgrade and preservation behavior.

## Klynt SearXNG plugin

`klynt-searxng` installs the optional standalone SearXNG plugin and its
`klynt-searxng` installer. It depends on the `klynt` formula and is built from
the standalone `searxng/2026.12.32.1` GitHub release, separate from Klynt CLI
assets.

```sh
brew install anton-iermolenko/repack/klynt-searxng
klynt-searxng install-plugin
```

`install-plugin` writes the plugin into a Klynt plugin directory and selects
SearXNG as the web-search provider. Configure a SearXNG `baseUrl` in the plugin
config before searching; the installer prints the expected path.

The installer writes under `~/.klynt` (`$KLYNT_DIR`) and reads the connection
path from `KLYNT_SEARXNG_CONFIG`.

## Klynt DeepSeek tokenizer plugin

`klynt-deepseek-tokenizer` installs the optional DeepSeek v4.1 token counting
plugin together with the complete tokenizer dictionary. It depends on the
`klynt` formula and is built from the standalone
`deepseek-tokenizer/2026.12.36.1` GitHub release, separate from Klynt CLI
assets.

```sh
brew install anton-iermolenko/repack/klynt-deepseek-tokenizer
klynt-deepseek-tokenizer install-plugin
```

`install-plugin` copies the dictionary to
`~/.klynt/data/tokenizers/deepseek-v41/tokenizer.json` (`$KLYNT_DIR`) and
registers the plugin, after which **DeepSeek v4.1 Tokenizer** is selectable in
the token counting plugin selector of a DeepSeek model's local inference
settings. `DEEPSEEK_V41_TOKENIZER_PATH` overrides where the plugin reads the
dictionary from. The plugin is not bundled with Klynt; it is distributed on
its own so the real dictionary ships with it.

## Klynt Home Assistant notifications

`klynt-ha-notify` installs the `klynt-ha-notify` wrapper from the upstream
`anton-iermolenko/klynt-ha-notify` v0.3.0 release (renamed from
`anton-iermolenko/cline-ha-notify`; old GitHub URLs redirect). It sends agent
notifications to a Home Assistant webhook.

It installs hooks under `~/.klynt/hooks` (`$KLYNT_DIR/hooks`) and reads
`KLYNT_HA_WEBHOOK_FILE` / `KLYNT_HA_NOTIFY_SETTINGS_FILE` for overrides.

```sh
brew install anton-iermolenko/repack/klynt-ha-notify
```

## CI

The `Homebrew package` workflow runs the required Linux (`ubuntu-24.04`)
formula installs and tests. macOS is advisory and best-effort: the separate
`Homebrew package (macOS advisory)` workflow runs its tests when a `macos-15`
runner is available. The advisory job is never cancelled while queued; it
waits for a runner for as long as the queue takes, because hosted macOS
allocation depends on the Actions budget. A macOS failure or cancellation
does not gate the Linux workflow.

## Renamed formulas

The previous `cline-*` tap formulas were renamed and removed in this change.
Homebrew does not migrate removed formula names automatically: uninstall the old
formula and install its replacement.

| Previous formula | Replacement |
| --- | --- |
| `cline-ai-local` | `klynt-legacy` |
| `cline-ai-local-rules` | `klynt-ai-local-rules` |
| `cline-ha-notify` | `klynt-ha-notify` |
| `cline-searxng` | `klynt-searxng` |

`klynt-ai-local-rules` also uses a new managed-rules state filename; rerun
`klynt-ai-local-rules install --replace` once to adopt your existing rules after
upgrading from the old formula.

## llama-swap

`llama-swap-local` installs the
`anton-iermolenko/llama-swap` fork, with upstream headers, server-specific
passthrough and QEngine vision discovery merged on `local-main`.
The current release tracks upstream v288: persistent per-model and global
inference locks, generation job APIs with Activity by modality, UI session
expiry and sign-out, and token usage read while a response streams.
It keeps the fork's default Activity filter that hides rows where both Prompt
and Generated tokens are zero, and its thinking-token counts across supported
response formats, enriched from configured ninfer-all and QEngine log patterns
when the API omits them.
See the [custom distribution guide](https://github.com/anton-iermolenko/llama-swap/blob/v288-local.1/docs/local-fork-release.md)
for the included features, the thinking metrics audit and rollout notes.

### Install

```sh
brew install anton-iermolenko/repack/llama-swap-local
llama-swap -version
```

The formula supports Linux and macOS on Intel/AMD64 and ARM64. Release archives
are built from a tagged commit, include the web UI and source reference, and
are pinned by SHA-256. A formula is used because this is a command-line tool
with Linux support; a macOS-only cask is unnecessary.

The stock package also installs `llama-swap`. Unlink or uninstall that package
before installing this one. For a custom service, set its executable to
`$(brew --prefix llama-swap-local)/bin/llama-swap`.

### Configuration and services

The optional Homebrew service reads
`$(brew --prefix)/etc/llama-swap-local/config.yaml` and listens on
`127.0.0.1:8080`. Installation creates an empty model configuration if one does
not exist. It never starts a service or loads a model automatically.

```sh
brew services start anton-iermolenko/repack/llama-swap-local
```

Set the service environment when using `${env.*}` credentials. The full
upstream example is installed in the package's
`share/llama-swap-local` directory.

### Versions and upgrades

The current package version is `288.1`, built from fork tag `v288-local.1`.
`288` tracks the upstream release series and `.1` is the custom revision.

```sh
brew pin llama-swap-local             # keep the installed revision
brew unpin llama-swap-local
brew update
brew upgrade anton-iermolenko/repack/llama-swap-local
```

The tap also keeps a versioned, keg-only formula for each packaged release:

```sh
brew install anton-iermolenko/repack/llama-swap-local@288.1
"$(brew --prefix llama-swap-local@288.1)/bin/llama-swap" -version
```

### Package a new release

First tag the desired `local-main` commit in the source fork and run its
`local-release` workflow. Wait for the release's four archives and
`SHA256SUMS` to finish uploading. Then run:

```sh
./scripts/update-llama-swap.sh v288-local.1 288.1
```

The updater downloads the archives, verifies the release manifest, and writes
both the current formula and a versioned formula with immutable hashes. Review
and commit those files. Tap CI installs and tests the package on Linux
(required) and macOS (best-effort advisory). Older formula files and release
tags remain available for rollback.
