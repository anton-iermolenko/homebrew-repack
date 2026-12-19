# Homebrew repack

Versioned packages for custom tool builds.

## Cline / AI Local CLI

```sh
brew install anton-iermolenko/repack/cline-ai-local
cline --version
```

The formula installs the prebuilt Linux amd64 CLI from the fork's GitHub
Releases. It verifies the archive with SHA-256 and leaves CLI upgrades to
Homebrew. If the stock `cline` formula is linked, unlink it before installing
this package. The matching VSIX is an independent download from the same
release. [Cline / AI Local releases](https://github.com/anton-iermolenko/cline-ai-local/releases)

```sh
brew update
brew upgrade anton-iermolenko/repack/cline-ai-local
```

For a new CLI release, verify the Linux archive against the published
`SHA256SUMS` and update the formula's version, asset URL and SHA-256. Tap CI
installs and tests the released archive on Linux.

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
