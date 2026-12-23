local util = require("kickstart.util")

util.add_plugins({
	util.gh("zbirenbaum/copilot.lua"),
	util.gh("nvim-lua/plenary.nvim"),
	util.gh("CopilotC-Nvim/CopilotChat.nvim"),
})

-- WSL1 can't exec the bundled native server, so use the npm one via a user-local Node
local node_bin = vim.fn.expand("~/.local/node/bin")
if vim.fn.isdirectory(node_bin) == 1 and not vim.env.PATH:find(node_bin, 1, true) then
	vim.env.PATH = node_bin .. ":" .. vim.env.PATH
end

require("copilot").setup({
	copilot_node_command = node_bin .. "/node",
	server_opts_overrides = { cmd = { node_bin .. "/copilot-language-server", "--stdio" } },
	suggestion = {
		enabled = true,
		auto_trigger = true,
		keymap = {
			accept = "<leader>yy",
			accept_word = "<<leader>yw>",
			next = "<M-]>",
			prev = "<M-[>",
			dismiss = "<C-]>",
		},
	},
	panel = { enabled = false },
})

require("CopilotChat").setup({
	model = "claude-sonnet-5",
})

-- In visual mode, <Esc> first so the '< and '> marks are set for CopilotChat's selection
local function map(lhs, cmd, desc)
	vim.keymap.set("n", lhs, "<cmd>" .. cmd .. "<cr>", { desc = desc })
	vim.keymap.set("x", lhs, "<Esc><cmd>" .. cmd .. "<cr>", { desc = desc })
end

map("<leader>cc", "CopilotChatToggle", "Copilot Chat toggle")
map("<leader>ce", "CopilotChatExplain", "Copilot explain")
map("<leader>cf", "CopilotChatFix", "Copilot fix")
