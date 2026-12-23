local util = require("kickstart.util")

util.add_plugins({
	{ src = util.gh("catppuccin/nvim"), name = "catppuccin" },
})

vim.cmd.colorscheme("catppuccin")
