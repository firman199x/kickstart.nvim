# kickstart.nvim (personal fork)

A modular Neovim configuration built on `vim.pack`, LSP, blink.cmp, mini.nvim, and fff.nvim.

## Requirements

- Neovim 0.13+ (tested with 0.13; uses `vim.pack` and `vim.lsp.config`)
- Git
- A Nerd Font (optional, but recommended)
- `ripgrep` and `fd` for fast search
- Language servers via Mason (`clangd`, `lua-language-server`, `stylua`, ...)

## Install

```sh
git clone <this-repo> ~/.config/kickstart
NVIM_APPNAME=kickstart nvim
```

On first launch, `vim.pack` installs plugins and Mason installs servers.

## Structure

```
init.lua                feature toggles and module loading
lua/kickstart/
  options.lua           built-in plugin disables, editor options, diagnostics
  keymaps.lua           core keymaps, basic autocmds
  function.lua          delimiter selection helpers
  lazy.lua              lazy-load triggers for filetype and UI modules
  colorscheme.lua       catppuccin setup
  search.lua            fff, mini.pick, LSP pickers
  lsp.lua               LSP setup, Mason, diagnostic keymaps
  completion.lua        blink.cmp, LuaSnip, scissors
  git.lua               vim-fugitive
  cpp_lsp.lua           C/C++ helpers (lazy on c/cpp filetypes)
  markdown.lua          Obsidian, markview, markdown (lazy on markdown)
  file-tree.lua         nvim-tree (lazy on <C-n>)
  outline.lua           outline.nvim (lazy on <F3>)
  terminal.lua          toggleterm (lazy on <F12>, :VTerm, :HTerm)
  statusline.lua        lualine, barbar, buffer keymaps
  calltree.lua          litee call hierarchy and symbol tree integration
  bookmarks.lua         bookmarks.nvim
  hop.lua               hop.nvim
  mini.lua              mini.indentscope, mini.surround, mini.move
  tabular.lua           tabular alignment
  util.lua              shared helpers and vim.pack plugin declarations
  health.lua            :checkhealth kickstart
  copilot.lua           optional (toggle in init.lua)
  sonarqube.lua         optional (disabled by default in init.lua)
  theme.lua             optional gruvbox-material theme (disabled by default)
scripts/
  smoke.sh              headless startup smoke test
  benchmark.sh          headless startup time profile
  check-deps.sh         dependency check
```

Each feature module declares its own plugins with `util.add_plugins(...)` and owns its setup/mappings. Control each feature from the `enabled` table in `init.lua`: `true` loads it at startup, `"lazy"` defers loading until first use, and `false` disables it. Adding a plugin means adding its declaration and configuration in the relevant module, or creating a new module and listing it in `enabled`.

## Useful commands

- `:checkhealth` - verify Neovim and plugins
- `:checkhealth kickstart` - verify this configuration's dependencies
- `:Mason` - manage language servers/formatters
- `:LspInfo` - inspect attached LSP clients
- `:VTerm` / `:HTerm` - toggle vertical/horizontal terminals

## Reproducibility

- This config targets Neovim 0.13+.
- Plugin versions are managed by `vim.pack`.
- For reproducible installs, track `nvim-pack-lock.json` in version control.
- Run `scripts/check-deps.sh` before first launch.
- Run `scripts/smoke.sh` for a headless startup check and `scripts/benchmark.sh` to measure startup time.

## Notes

- `gd` jumps directly to a definition; `gr` opens a reference picker.
- Snippets are loaded from `stdpath("config")/.lua_snippet`.
- Outline, NvimTree, terminal, C/C++, Markdown, hop, and calltree modules load lazily on first use.
- Snippet plugins (LuaSnip, friendly-snippets, scissors) load on first insert or use; blink.cmp stays eager so LSP capabilities are present at startup.
- fff defers its first index scan until first use. Searches stay on one indexed root by scoping subdirectory queries with a glob constraint instead of re-indexing; `<leader>fr` falls back to the normal file picker while the first scan is running instead of blocking.
- See `KEYMAPS.md` for the curated keymap reference.

## Troubleshooting

- If search does not work, run `:lua require("fff.download").download_or_build_binary()`.
- If a plugin fails to load, check `:messages` and `:checkhealth`.
- Startup time can be checked with `scripts/benchmark.sh`.

## For my personal usage
    - MasonInstall jedi==0.19.2
