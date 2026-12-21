# Neovim Configuration 🌙

[![CI](https://github.com/rauls-kjarners/nvim-config/actions/workflows/ci.yml/badge.svg)](https://github.com/rauls-kjarners/nvim-config/actions/workflows/ci.yml)
[![Neovim](https://img.shields.io/badge/Neovim-0.13+-blueviolet.svg)](https://neovim.io/)

Modern, strict, highly-extensible Neovim configuration built around [LazyVim](https://www.lazyvim.org/).

This repository contains purely editor configuration and UI logic. It is strictly decoupled from host system configuration to ensure maximum portability across macOS, Linux, SSH sessions, and containers. Protected by an automated CI pipeline ensuring zero startup errors.

## 🚀 Installation

Requires Neovim (>= **0.13.0**) installed

```bash
# Backup existing config (if any)
mv ~/.config/nvim ~/.config/nvim.bak

# Clone this repository
git clone https://github.com/rauls-kjarners/nvim-config ~/.config/nvim

# Start Neovim (Lazy.nvim will automatically bootstrap and install plugins)
nvim
```

## 📦 Dependencies

LSP servers, formatters, linters and the PHP debug adapter are installed by Mason. The host provides:

- **Core:** `git`, `ripgrep`, `fd`, `lazygit`, `node`
- **Compilers:** `gcc` / `make` (for tree-sitter parsers)
- **Optional:** `php-lsp` on `PATH` (preferred over intelephense when present)

Host-specific paths are overridable via environment:

- `OBSIDIAN_VAULT` - Obsidian vault (default `~/OneDrive/vaults/main`; plugin loads only for files in it or on `:Obsidian`)
- `NEOTEST_PHPUNIT_CMD` - PHPUnit runner (default `~/.local/bin/neotest-remote`, else `vendor/bin/phpunit`)

## 📂 Structure

- `init.lua` - Entry point
- `lazyvim.json` - LazyVim configuration
- `lua/config/` - Options, keymaps, autocmds, lazy.nvim bootstrap
- `lua/plugins/` - Custom plugin additions and LazyVim overrides, one file per language or plugin/concern:
  - `lang/` - Language support (LSP, DAP, tests, linters, parsers)
  - `editor/` - Navigation, refactoring, picker, editing tools
  - `ui/` - Theme, statusline, diagnostics display
  - `ai/` - AI assistant integrations
- `after/ftplugin/` - Filetype-specific settings
- `tests/` - Headless smoke test

## 🧪 Development

Requires [`mise`](https://mise.jdx.dev): `mise install` provides `just`, `stylua` and `lua-language-server` at the versions and checksums in `mise.lock`.

```bash
just check   # fmt-check + strict typecheck + headless smoke test (same as CI)
just fmt     # format with StyLua
just hooks   # run `just check` as a pre-commit hook
```

CI boots the plugin set pinned in `lazy-lock.json`; a weekly workflow opens a PR with plugin updates once the smoke test passes. Renovate keeps GitHub Actions and the mise toolchain (with `mise.lock` checksums) up to date. It merges non-major updates into `main` itself once a release is 3 days old and CI passes; major updates come as PRs.

## 💡 Philosophy

- **Portable:** No host-specific paths without an override and a guard.
- **Lazy by Default:** Every custom plugin declares a load trigger.
- **Strict:** Type-checked against Neovim runtime and plugin annotations; every change boots headless in CI.
