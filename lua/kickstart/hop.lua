local util = require("kickstart.util")

util.add_plugins({
	util.gh("Borber/hop.nvim"),
})

require("hop").setup({
	multi_windows = false,
	keys = "lkjsdf.,mxcv",
})

vim.keymap.set("n", "f", ":HopWord<cr>", { remap = true, silent = true, desc = "f" })
