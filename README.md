# Homebrew repack

Homebrew tap for custom tool builds and their plugins.

```sh
brew tap anton-iermolenko/repack
```

## Formulas

| Formula | Installs |
|---------|----------|
| `klynt` | Klynt CLI (Linux amd64, macOS arm64) |
| `klynt-legacy` | 2026.12.28 hotfix line that keeps the `cline` executable |
| `klynt-ai-local-rules` | Seven Klynt operating rules; `--HEAD` tracks `local-main` |
| `klynt-searxng` | SearXNG web-search plugin |
| `klynt-deepseek-tokenizer` | DeepSeek v4.1 token counter with dictionary |
| `klynt-ha-notify` | Home Assistant webhook notifications |
| `llama-swap-local` | llama-swap fork `v288-local.1` (versioned `@288.1` kept) |

```sh
brew install anton-iermolenko/repack/<formula>
brew update && brew upgrade <formula>
```

## Notes

- Packages install prebuilt release archives pinned by SHA-256; upgrades go through Homebrew.
  Klynt never updates itself.
- Python helpers (rules, SearXNG, tokenizer) run with the host `python3` (3.9+).
- `klynt-ai-local-rules install` links the rules into `${KLYNT_DIR:-$HOME/.klynt}/rules`;
  installing the package alone does not change active rules. Locally edited or same-name
  files stop the install until `install --replace`, which backs them up. `--copy` stages
  copies for containers, `--target <dir>` selects another rule folder, `status` reports state
  and `uninstall` removes only managed files. `--HEAD` installs the latest `local-main` rules.
- `klynt-searxng install-plugin` registers the plugin and selects SearXNG for web search; it
  needs a `baseUrl` in the plugin config. `klynt-deepseek-tokenizer install-plugin` copies the
  dictionary to `~/.klynt/data/tokenizers/deepseek-v41/tokenizer.json`. Both depend on `klynt`.
- `klynt-ha-notify` installs hooks under `$KLYNT_DIR/hooks`.
- `llama-swap-local` conflicts with a stock `llama-swap` formula (unlink or uninstall it
  first). The optional service reads `$(brew --prefix)/etc/llama-swap-local/config.yaml`:
  `brew services start anton-iermolenko/repack/llama-swap-local`. `brew pin`/`unpin` holds or
  releases a revision.

## Updating formulas

- `klynt`: take the version and both SHA-256 values from the `klynt-ai-local` release's
  `SHA256SUMS` and update `Formula/klynt.rb` (Linux url plus the `on_macos on_arm` block).
- Rules: `python3 scripts/update-klynt-rules.py YEAR.MONTH.RELEASE.REVISION` (version from
  the URL).
- llama-swap: `./scripts/update-llama-swap.sh v288-local.1 288.1` writes the current and the
  versioned formula.

CI (`Homebrew package`) installs and tests every formula on Linux; the macOS tests run in an
advisory workflow when a runner is available.
