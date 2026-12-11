# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal Neovim configuration written in Lua, using **lazy.nvim** as the plugin manager.

## No Build/Test Commands

This is a configuration repository — there are no build, lint, or test commands. Changes take effect when Neovim is restarted or files are re-sourced.

To apply plugin changes: open Neovim and run `:Lazy sync`. To format Lua files: `stylua .` (config in `.stylua.toml`; conform runs it on save).

## Architecture

**Entry point**: `init.lua` — sets leader key (Space, local leader `,`) then requires `lua/core/*`.

**Core** (`lua/core/`): `options.lua`, `keymaps.lua` (global, non-plugin keymaps), `autocmds.lua`, `lazy.lua` (lazy.nvim bootstrap + `import = "plugins"`).

**Plugins** (`lua/plugins/`): each file returns a list of lazy.nvim specs, with the plugin's configuration inside the spec (`opts` / `config`) and its keymaps in `keys`. Plugins are lazy-loaded (`event`, `cmd`, `keys`) unless they cannot be:
- `ui.lua` — Catppuccin mocha (default colorscheme, loaded first; TokyoNight and github-theme on `:colorscheme`), lualine, noice + nvim-notify, colorizer, mini.icons
- `editor.lua` — oil (replaces netrw), mini.ai/surround/align (vim-surround mappings kept; `gl` aligns), tpope/utility Vim plugins, treesj (`gS`/`gJ`), outline
- `git.lua` — fugitive (loaded on its commands), gitsigns (hunk navigation `]c`/`[c`, `ih`), git-conflict
- `treesitter.lua` — nvim-treesitter `main` branch: parser install + `vim.treesitter.start()` and treesitter `indentexpr` on FileType (requires a recent `tree-sitter` CLI); context-aware commentstring for native `gc`; autotag
- `lsp.lua` — mason (installs missing servers/formatters/js-debug-adapter), servers, `LspAttach` keymaps, typescript-tools, eslint LSP, lazydev
- `formatting.lua` — conform.nvim asynchronous format after save (oxfmt, else prettierd, else stylua, each when the project has its config, then ESLint fixes, else an allowlisted language server: `LSP_FORMATTERS`)
- `completion.lua` — blink.cmp, LuaSnip (`:LuaSnippetEdit`), autopairs
- `telescope.lua` — fuzzy finder and its keymaps
- `dap.lua` — Node.js debugger (vscode-js-debug `pwa-node` adapter, installed via Mason)

**Shared utilities**:
- `lua/const/LSP_KIND.lua` — Nerd Font icon mappings for LSP symbol kinds
- `lua/sugar/highlight.lua` — highlight group helpers (`set`, `link`, `fg`, `bg`, `blend`, `colorscheme`, which re-applies on `ColorScheme`)

**Filetype overrides**: `ftplugin/<filetype>.vim` for per-language settings.

**Snippets**: `snippets/` — LuaSnip in vim-snipmate format. Edit with `:LuaSnippetEdit`.

## Key Design Patterns

- Plugin configuration lives in its lazy.nvim spec; lazy.nvim reports config errors itself (no `pcall` wrappers).
- A single `LspAttach` autocmd in `lua/plugins/lsp.lua` sets buffer-local keymaps. Formatting after save is conform.nvim's (`lua/plugins/formatting.lua`): oxfmt, prettierd and stylua only run when the project has their config file (oxfmt first: it ignores .prettierrc); when the eslint server is attached, its fixes run last and no other language server formats; otherwise only the servers of `LSP_FORMATTERS` format (clangd only with a `.clang-format`).
- TypeScript uses `typescript-tools.nvim` (not standard lspconfig); ESLint runs as a language server (`eslint`, vscode-eslint-language-server from Mason), attached only in projects with an ESLint config.
- The `Highlight` module in `lua/sugar/highlight.lua` is used for dynamic colorscheme-aware styling (e.g., the completion kind icons in `completion.lua`).
- Indentation default: 2 spaces (expandtab). GDScript overrides to 4-wide tabs in `ftplugin/gdscript.vim`, C/C++ to 8-wide tabs in `ftplugin/c.vim` (Neovim's cpp ftplugin sources it).

## Configured LSP Servers

`lua_ls`, `typescript-tools` (TS/JS), `gdscript` (Godot), `flow`, `clangd` (C/C++), `rust_analyzer`, `kotlin_lsp` (JetBrains), `harper_ls` (Markdown grammar).
