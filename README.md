# Homebrew repack

Versioned packages for custom tool builds.

## Klynt CLI

```sh
brew install anton-iermolenko/repack/klynt
klynt --version
```

The formula installs the prebuilt Linux amd64 `klynt` CLI from the Klynt
GitHub Releases. It verifies the archive with SHA-256 and leaves CLI upgrades to
Homebrew. The legacy `cline-ai-local` formula is available for the 2026.12.19 hotfix line. The matching VSIX
is an independent download from the same release.
[Klynt releases](https://github.com/anton-iermolenko/klynt-ai-local/releases)

```sh
brew update
brew upgrade anton-iermolenko/repack/klynt
```

For a new CLI release, verify the Linux archive against the published
`SHA256SUMS` and update the formula's version, asset URL and SHA-256. Tap CI
installs and tests the released archive on Linux.

## Cline AI Local hotfix CLI

```sh
brew update
brew upgrade anton-iermolenko/repack/cline-ai-local
```

The `cline-ai-local` formula installs the 2026.12.28 hotfix built from the
2026.12.19 line, which restores `wait_for_process` for goal-team role sessions.
It keeps the `cline` executable and conflicts with the stock `cline` formula.

## Cline AI Local rules

`cline-ai-local-rules` packages all seven supplements, including goal worker and
coordinator cleanup. It works on macOS and Linux with either the CLI or VSIX;
installing the CLI is not required. The default package pins the rules to
`fork/2026.12.14`. This is a separate formula in the existing tap.

```sh
brew install anton-iermolenko/repack/cline-ai-local-rules
cline-ai-local-rules install
cline-ai-local-rules status
```

Activation creates seven managed links in `${CLINE_DIR:-$HOME/.cline}/rules`.
It does not install README files or inject package metadata as instructions.
The goal cleanup rule applies only to goal teams. Other rule files are left alone.
Installing the Homebrew package itself does not change a user's active rules.

If older copies or locally edited same-name files exist, the installer stops
before changing any rules. Review the target, then use this to retain backups
and replace those seven filenames:

```sh
cline-ai-local-rules install --dry-run --replace
cline-ai-local-rules install --replace
```

Backup locations are printed in the result. Private receipts and backups live
beside the rule directory, outside the instructions loaded by Cline. The tool
never replaces a directory that occupies a rule filename.

For latest Git rules instead of a release tag, install the HEAD channel:

```sh
brew install --HEAD anton-iermolenko/repack/cline-ai-local-rules
cline-ai-local-rules install --replace
```

Use one package channel on each host. Stable upgrades follow formula updates;
HEAD upgrades explicitly check `local-main`:

```sh
brew update
brew upgrade anton-iermolenko/repack/cline-ai-local-rules
# For an installation made with --HEAD:
brew upgrade --fetch-HEAD anton-iermolenko/repack/cline-ai-local-rules
```

Managed links use Homebrew's stable `opt` path and follow package upgrades.
Reload/restart Cline after changing or upgrading rules. This updates instructions;
it does not update the CLI/VSIX or change provider settings.

### Separate profiles and containers

Run activation in each Cline execution environment, or select its exact rule
folder. Status and uninstall accept the same target option:

```sh
cline-ai-local-rules install --target /path/to/profile/rules --replace
cline-ai-local-rules status --target /path/to/profile/rules
```

Use `--copy` when the destination cannot access this host's Homebrew prefix.
Copies update when activation is run again; unmodified managed copies update
without replacement prompts, while local edits require `--replace` and backups.
For example, stage the installed bundle and helper into a container, then apply
copies as the user who runs Cline:

```sh
docker cp "$(brew --prefix cline-ai-local-rules)/share/cline-ai-local-rules/rules" CONTAINER:/tmp/cline-rule-bundle
docker cp "$(brew --prefix cline-ai-local-rules)/libexec/cline-ai-local-rules.py" CONTAINER:/tmp/cline-rules.py
docker exec --user coder CONTAINER python3 /tmp/cline-rules.py --bundle /tmp/cline-rule-bundle install --copy --replace
```

Remove the two staging paths after installation. Repeat after upgrading the
package when that container needs the newer rules. Unrelated rules, settings,
and saved chats are preserved.

To remove managed activation before uninstalling the package:

```sh
cline-ai-local-rules uninstall
brew uninstall cline-ai-local-rules
```

Uninstall preserves unrelated and locally modified rules and reports retained
customizations. For a new tagged source release, maintainers update the stable
formula with `python3 scripts/update-cline-rules.py YEAR.MONTH.RELEASE`, review
its URL/version/checksum, then commit it. Linux/macOS CI tests stable and HEAD
packages as well as installer upgrade and preservation behavior.

## llama-swap

`llama-swap-local` installs the
`anton-iermolenko/llama-swap` fork, with upstream headers, server-specific
passthrough and QEngine vision discovery merged on `local-main`.
The current release includes API-key form sign-in and a default Activity filter
that hides rows where both Prompt and Generated tokens are zero.
It also records reported thinking-token counts across supported response formats
and can enrich missing counts from configured ninfer-all and QEngine log patterns.
See the [thinking metrics guide](https://github.com/anton-iermolenko/llama-swap/blob/v284-local.2/docs/development/thinking-metrics.md)
for engine support and log configuration requirements.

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

The current package version is `284.2`, built from fork tag `v284-local.2`.
`284` tracks the upstream release series and `.2` is the custom revision.

```sh
brew pin llama-swap-local             # keep the installed revision
brew unpin llama-swap-local
brew update
brew upgrade anton-iermolenko/repack/llama-swap-local
```

The tap also keeps a versioned, keg-only formula for each packaged release:

```sh
brew install anton-iermolenko/repack/llama-swap-local@284.2
"$(brew --prefix llama-swap-local@284.2)/bin/llama-swap" -version
```

### Package a new release

First tag the desired `local-main` commit in the source fork and run its
`local-release` workflow. Wait for the release's four archives and
`SHA256SUMS` to finish uploading. Then run:

```sh
./scripts/update-llama-swap.sh v284-local.2 284.2
```

The updater downloads the archives, verifies the release manifest, and writes
both the current formula and a versioned formula with immutable hashes. Review
and commit those files. Tap CI installs and tests the package on Linux and
macOS. Older formula files and release tags remain available for rollback.
