require("kickstart.plugins").load("calltree")

require("telescope").setup({
	extensions = {
		hierarchy = {},
	},
})
require("telescope").load_extension("hierarchy")

vim.keymap.set("n", "<leader>ci", "<cmd>Telescope hierarchy incoming_calls<cr>", { desc = "Incoming calls" })
vim.keymap.set("n", "<leader>co", "<cmd>Telescope hierarchy outgoing_calls<cr>", { desc = "Outgoing calls" })
