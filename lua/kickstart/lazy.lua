local M = {}

function M.setup(enabled)
	-- Load filetype-specific modules lazily to keep startup lean.
	if enabled.cpp_lsp then
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
			once = true,
			callback = function()
				require("kickstart.cpp_lsp")
			end,
		})
	end

	if enabled.markdown then
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "markdown",
			once = true,
			callback = function()
				require("kickstart.markdown")
			end,
		})
	end

	-- Lazy-load heavier UI modules on first use.
	if enabled.outline then
		vim.keymap.set("n", "<F3>", function()
			require("kickstart.outline")
			vim.cmd("Outline")
		end, { desc = "Toggle Outline" })
	end

	if enabled["file-tree"] then
		vim.keymap.set("n", "<C-n>", function()
			require("kickstart.file-tree")
			vim.cmd("NvimTreeToggle")
		end, { desc = "Toggle NvimTree" })
	end

	if enabled.terminal then
		local function load_terminal()
			require("kickstart.terminal")
		end
		vim.keymap.set("n", "<F12>", function()
			load_terminal()
			vim.cmd("ToggleTerm direction=float")
		end, { desc = "Toggle floating terminal" })
		vim.api.nvim_create_user_command("VTerm", function()
			load_terminal()
			vim.cmd("ToggleTerm direction=vertical size=80")
		end, {})
		vim.api.nvim_create_user_command("HTerm", function()
			load_terminal()
			vim.cmd("ToggleTerm direction=horizontal size=80")
		end, {})
	end
end

return M
