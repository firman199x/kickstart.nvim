local M = {}

function M.setup(load)
	-- Load filetype-specific modules lazily to keep startup lean.
	local cpp_lsp = load("cpp_lsp")
	if cpp_lsp then
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
			once = true,
			callback = cpp_lsp,
		})
	end

	local markdown = load("markdown")
	if markdown then
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "markdown",
			once = true,
			callback = markdown,
		})
	end

	-- Lazy-load heavier UI modules on first use.
	local outline = load("outline")
	if outline then
		vim.keymap.set("n", "<F3>", function()
			outline()
			vim.cmd("Outline")
		end, { desc = "Toggle Outline" })
	end

	local file_tree = load("file-tree")
	if file_tree then
		vim.keymap.set("n", "<C-n>", function()
			file_tree()
			vim.cmd("NvimTreeToggle")
		end, { desc = "Toggle NvimTree" })
	end

	local terminal = load("terminal")
	if terminal then
		vim.keymap.set("n", "<F12>", function()
			terminal()
			vim.cmd("ToggleTerm direction=float")
		end, { desc = "Toggle floating terminal" })
		vim.api.nvim_create_user_command("VTerm", function()
			terminal()
			vim.cmd("ToggleTerm direction=vertical size=80")
		end, {})
		vim.api.nvim_create_user_command("HTerm", function()
			terminal()
			vim.cmd("ToggleTerm direction=horizontal size=80")
		end, {})
	end

	local hop = load("hop")
	if type(hop) == "function" then
		vim.keymap.set("n", "f", function()
			hop()
			vim.cmd("HopWord")
		end, { desc = "f" })
	end

	local calltree = load("calltree")
	if type(calltree) == "function" then
		vim.keymap.set("n", "<leader>cI", function()
			calltree()
			vim.lsp.buf.incoming_calls()
		end, { desc = "Incoming calls (litee tree)" })
		vim.keymap.set("n", "<leader>cO", function()
			calltree()
			vim.lsp.buf.outgoing_calls()
		end, { desc = "Outgoing calls (litee tree)" })
		vim.keymap.set("n", "<leader>cS", function()
			calltree()
			vim.lsp.buf.document_symbol()
		end, { desc = "Document symbols (litee tree)" })
	end
end

return M
