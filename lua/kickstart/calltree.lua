require("kickstart.plugins").load("calltree")

require("telescope").setup({
	extensions = {
		hierarchy = {},
	},
})
require("telescope").load_extension("hierarchy")

vim.keymap.set("n", "<leader>ci", "<cmd>Telescope hierarchy incoming_calls<cr>", { desc = "Incoming calls" })
vim.keymap.set("n", "<leader>co", "<cmd>Telescope hierarchy outgoing_calls<cr>", { desc = "Outgoing calls" })

-- litee hooks vim.lsp.buf.incoming_calls/outgoing_calls to open its tree UI
-- vim.lsp.with was removed in newer Neovim; litee-calltree still calls it
if not vim.lsp.with then
	vim.lsp.with = function(handler, override)
		return function(err, result, ctx, config)
			return handler(err, result, ctx, vim.tbl_deep_extend("force", config or {}, override or {}))
		end
	end
end

-- litee.lib uses dot-style client.request/supports_method, which breaks on newer Neovim (expand silently does nothing)
require("litee.lib.lsp").multi_client_request = function(clients, method, params, handler, bufnr)
	for _, client in ipairs(clients) do
		if client:supports_method(method) then
			client:request(method, params, handler, bufnr or 0)
			return client
		end
	end
end

require("litee.lib").setup({})
require("litee.calltree").setup({
	keymaps = {
		expand = "l",
		collapse = "h",
		toggle = "<Tab>",
		collapse_all = "H",
	},
})

vim.keymap.set("n", "<leader>cI", vim.lsp.buf.incoming_calls, { desc = "Incoming calls (litee tree)" })
vim.keymap.set("n", "<leader>cO", vim.lsp.buf.outgoing_calls, { desc = "Outgoing calls (litee tree)" })
