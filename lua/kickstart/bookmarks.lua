-- Disabled (was `enabled = false`). Enable with: require("kickstart.bookmarks") in init.lua
require("kickstart.plugins").load("bookmarks")

-- plugin/bookmarks.lua resets vim.g.bookmarks_config after init.lua, so setup must run after startup
local function setup()
	require("bookmarks").setup({}) -- must be called to init the sqlite db
end
if vim.v.vim_did_enter == 1 then
	setup()
else
	vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = setup })
end

vim.keymap.set({ "n" }, "mm", "<cmd>BookmarksMark<cr>", { desc = "Mark current line into active BookmarkList." })
vim.keymap.set({ "n" }, "mn", "<cmd>BookmarksGotoNext<cr>", { desc = "Next bookmark in active BookmarkList." })
vim.keymap.set({ "n" }, "mp", "<cmd>BookmarksGotoPrev<cr>", { desc = "Previous bookmark in active BookmarkList." })
vim.keymap.set({ "n" }, "mo", "<cmd>BookmarksGoto<cr>", { desc = "Go to bookmark at current active BookmarkList" })
vim.keymap.set({ "n" }, "ma", "<cmd>BookmarksCommands<cr>", { desc = "Find and trigger a bookmark command." })
vim.keymap.set({ "n" }, "mt", "<cmd>BookmarksTree<cr>", { desc = "BookmarksMark Tree" })
