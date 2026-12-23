local M = {}

function M.setup(load)
	-- Load filetype-specific modules lazily to keep startup lean.
	local cpp_lsp = load("cpp_lsp", true)
	if cpp_lsp then
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
			once = true,
			callback = cpp_lsp,
		})
	end

	local markdown = load("markdown", true)
	if markdown then
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "markdown",
			once = true,
			callback = markdown,
		})
	end

	-- Lazy-load heavier UI modules on first use.
	local outline = load("outline", true)
	if outline then
		vim.keymap.set("n", "<F3>", function()
			outline()
			vim.cmd("Outline")
		end, { desc = "Toggle Outline" })
	end

	local file_tree = load("file-tree", true)
	if file_tree then
		vim.keymap.set("n", "<C-n>", function()
			file_tree()
			vim.cmd("NvimTreeToggle")
		end, { desc = "Toggle NvimTree" })
	end

	local terminal = load("terminal", true)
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
end

return M
