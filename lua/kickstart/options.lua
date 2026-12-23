-- Disable a few unused built-in plugins to keep startup lean.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_netrwSettings = 1
vim.g.loaded_netrwFileHandlers = 1
vim.g.loaded_gzip = 1
vim.g.loaded_tar = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_zip = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_tohtml = 1
vim.g.loaded_tutor = 1

do
	vim.loader.enable()
	vim.g.mapleader = " "
	vim.g.maplocalleader = " "
	vim.g.have_nerd_font = true

	vim.o.termguicolors = true
	vim.o.number = true
	vim.o.mouse = "a"
	vim.o.showmode = false
	vim.schedule(function()
		vim.o.clipboard = "unnamedplus"
	end)
	vim.o.breakindent = true
	vim.o.undofile = true
	vim.o.ignorecase = true
	vim.o.smartcase = true
	vim.o.signcolumn = "yes"
	vim.o.updatetime = 250
	vim.o.timeoutlen = 300
	vim.o.splitright = true
	vim.o.splitbelow = true
	vim.o.list = true
	vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
	vim.o.inccommand = "split"
	vim.o.cursorline = true
	vim.o.confirm = true

	vim.o.wrap = false

	vim.opt.tabstop = 4 -- Number of spaces that a <Tab> in the file counts for
	vim.opt.shiftwidth = 4 -- Size of an indent
	vim.opt.softtabstop = 4 -- Number of spaces that a <Tab> counts for while performing editing operations
	vim.opt.expandtab = true -- Convert tabs to spaces
	vim.opt.swapfile = false
end

-- Consistent diagnostics presentation and navigation.
vim.diagnostic.config({
	virtual_text = { current_line = true },
	signs = true,
	underline = { severity = { min = vim.diagnostic.severity.WARN } },
	update_in_insert = false,
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
	virtual_lines = false,
	jump = {
		on_jump = function(_, bufnr)
			vim.diagnostic.open_float({
				bufnr = bufnr,
				scope = "cursor",
				focus = false,
			})
		end,
	},
})
