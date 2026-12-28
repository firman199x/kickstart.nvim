# Keymaps

This is a curated reference for the most important keybindings. Many smaller text-editing shortcuts also exist; use `:map` or `:verbose map <key>` to inspect them.

## General

| Key | Mode | Description |
|---|---|---|
| `<Esc>` | n | Clear search highlight |
| `<C-q>` | n | Quit all |
| `<C-h/j/k/l>` | n | Move between windows |
| `<A-h/j/k/l>` | n | Resize windows |
| `<space>H/J/K/L` | n | Move current window |
| `<F4>` / `<BS>u` / `<BS>m` / `<C-m>` | n | Alternate buffer |
| `<C-o>` / `<C-i>` | n | Jump back/forward (centered) |
| `<space><space>l/h` | n | Next/previous tab |
| `zx` | n | Scroll current line to top (`zt`) |
| `<leader>q` | n | Open diagnostics in location list |

## Search and files

| Key | Mode | Description |
|---|---|---|
| `<leader>ff` | n | Find files |
| `<leader>fr` | n | Find top 20 frecent files |
| `<leader>fg` | n | Find files from Git root |
| `<leader>fd` | n | Find files in buffer directory |
| `<leader>/` | n | Live grep in buffer directory |
| `<leader>//` | n | Live grep |
| `<leader>///` | n | Live grep from Git root |
| `<F5>` | n / x | Highlight current word / selection |
| `<F5><F5>` | n / x | Search current word / selection |
| `<F1>` | n | Append current word to search |
| `<F1><F1>` | n | Toggle `list` |
| `<leader>gh` | n | Copy GitHub URL for current line |

## LSP

| Key | Mode | Description |
|---|---|---|
| `gd` | n | Go to definition |
| `gr` | n | Go to references (picker) |
| `K` | n | Hover documentation |
| `<space>rn` | n | Rename symbol |
| `<space>fx` | n | Code action / fix error |
| `<space>d` | n | Show line diagnostics |
| `[d` / `]d` | n | Previous/next diagnostic |
| `<space>rd` | n | Refresh diagnostics |
| `<space>rs` | n | Restart LSP |
| `<space><space>f` | n | Format file |
| `<space>f` | n / x | Format paragraph / selection |
| `<leader>th` | n | Toggle inlay hints (when supported) |

## UI and navigation

| Key | Mode | Description |
|---|---|---|
| `<C-n>` | n | Toggle NvimTree |
| `<F3>` | n | Toggle Outline |
| `<F12>` | n | Toggle floating terminal |
| `ZZ` | n | Smart close buffer/window |
| `<space>xc` | n | Close all except current window |
| `<space>sd` | n | Close all buffers except visible |
| `<space><space>n` | n | Open file location in explorer (WSL) |
| `<C-Left/Right>` | n | Previous/next buffer |
| `<C-Up/Down>` | n | Move buffer |
| `<BS>j/k/l/;` | n | Go to buffer 1/2/3/4 |
| `<space><space>=` / `<space><space>,` | n | Tabularize by `=` / `,` |

## Call hierarchy and symbols

| Key | Mode | Description |
|---|---|---|
| `<leader>cI` | n | Incoming calls (litee tree) |
| `<leader>cO` | n | Outgoing calls (litee tree) |
| `<leader>cS` | n | Document symbols (litee tree) |

## Bookmarks

| Key | Mode | Description |
|---|---|---|
| `mm` | n | Mark current line in active bookmark list |
| `mn` / `mp` | n | Next/previous bookmark |
| `mo` | n | Go to bookmark in active list |
| `ma` | n | Bookmark commands |
| `mt` | n | Bookmark tree |

## C/C++

| Key | Mode | Description |
|---|---|---|
| `-` | n | Switch between header and source |
| `<C-Space>` | n | Select inside next delimiter |
| `<C-Space>` | x | Expand selection to next delimiter |

## Markdown / Obsidian

| Key | Mode | Description |
|---|---|---|
| `gd` | n | Follow Obsidian link |
| `gt` | n | Obsidian tags |
| `<leader>od` | n | Obsidian dailies |
| `<leader>ot` | n | Obsidian today |
| `<leader>oy` | n | Obsidian yesterday |
| `<BS>` | n | Obsidian backlinks |

## Completion and snippets

| Key | Mode | Description |
|---|---|---|
| `<Tab>` | i | Accept completion / snippet forward |
| `<C-j>` / `<Down>` | i | Next completion item |
| `<C-k>` / `<Up>` | i | Previous completion item |
| `<C-l>` | i / s | Expand or jump snippet forward |
| `<C-h>` | i / s | Jump snippet backward |
| `<leader>se` | n | Edit snippet |
| `<leader>sa` | n / x | Add snippet |

## Editing helpers

| Key | Mode | Description |
|---|---|---|
| `<Space><BS>` | n | Delete trailing whitespace |
| `;;` / `,,` | n / i | Append `;` / `,` at end of line |
| `()`, `{}`, `[]`, `<>`, quotes | i | Auto-pair characters |
| `q`, `Q`, `'`, `"`, `(`, `)`, `{`, `}`, `[`, `]`, `` ` `` | x | Surround selection with mini.surround |
| `p` | x | Paste without overwriting the clipboard register |
| `<S-Up/Down/Left/Right>` | n / x | Move lines/selection with mini.move |

## Terminal

| Key / command | Mode | Description |
|---|---|---|
| `:VTerm` | command | Toggle vertical terminal (size 80) |
| `:HTerm` | command | Toggle horizontal terminal (size 80) |
| `:Term` | command | Open a toggleterm Terminal |
| `<Esc><Esc>` / `<Esc>` | t | Exit terminal mode |
| `<C-h/j/k/l>` | t | Move between windows from terminal |

## Notes

- `gd` jumps directly; `gr` opens a picker because references are usually multiple.
- `<F5>` highlights the current word; `<F5><F5>` searches it.
- Outline, NvimTree, terminal, C/C++, and Markdown modules load lazily on first use.

## Known conflicts and caveats

- `<F5>` and `<F5><F5>` share a prefix, so double-F5 has a small `timeoutlen` delay.
- Arrow keys are intentionally remapped in normal mode (`<Up/Down>` move 5 lines, `<Left/Right>` move by word); `<Up/Down>` also move 5 lines in visual mode.
- `<C-h/j/k/l>` are used for window navigation, which may conflict with terminal multiplexers.
- Markdown files override `gd` for Obsidian links and `<BS>` for backlinks.
