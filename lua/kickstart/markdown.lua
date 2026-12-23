local util = require("kickstart.util")

util.add_plugins({
	util.gh("epwalsh/obsidian.nvim"),
	util.gh("nvim-lua/plenary.nvim"),
	util.gh("OXY2DEV/markview.nvim"),
	util.gh("tadmccorkle/markdown.nvim"),
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		local ok, treesitter = pcall(require, "nvim-treesitter.configs")
		if ok then
			treesitter.setup({
				ensure_installed = { "markdown", "markdown_inline" },
				auto_install = true,
				highlight = { enable = true },
			})
		end
		local presets = require("markview.presets")
		---@diagnostic disable: missing-fields
		require("markview").setup({
			markdown = {
				headings = presets.headings.glow,
				horizontal_rules = presets.horizontal_rules.dotted,
				tables = presets.tables.rounded,
			},
		})
		---@diagnostic enable: missing-fields
		require("markdown").setup()
	end,
})

require("obsidian").setup({
	workspaces = {
		{ name = "personal", path = "~/vaults/personal" },
		{ name = "work", path = "~/vaults/work" },
	},
	ui = { enable = false },
})
vim.keymap.set("n", "<leader>ot", "<cmd>ObsidianToday<cr>", { silent = true, noremap = true, desc = "<leader>ot" })
vim.keymap.set("n", "<leader>oy", "<cmd>ObsidianYesterday<cr>", { silent = true, noremap = true, desc = "<leader>oy" })
vim.keymap.set("n", "<leader>od", "<cmd>ObsidianDailies<cr>", { silent = true, noremap = true, desc = "<leader>od" })
vim.keymap.set("n", "<BS>", "<cmd>ObsidianBacklinks<cr>", { silent = true, noremap = true, desc = "<BS>" })
vim.keymap.set("n", "gd", "<cmd>ObsidianFollowLink<cr>", { silent = true, noremap = true, desc = "gd" })
vim.keymap.set("n", "gt", "<cmd>ObsidianTags<cr>", { silent = true, noremap = true, desc = "gt" })
