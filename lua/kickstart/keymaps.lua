-- ============================================================
-- SECTION 2: KEYMAPS
-- basic keymaps
-- ============================================================
do
	-- [[ Basic Keymaps ]]
	--  See `:help vim.keymap.set()`
	vim.keymap.set("n", "zx", "zt", { desc = "Scroll current line to top" })

	vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
	vim.keymap.set("n", "<C-q>", ":qa<CR>", { silent = true, desc = "<C-q>" })
	vim.keymap.set("n", "<F4>", "<C-^>", { silent = true, desc = "<F4>" })
	vim.keymap.set("n", "<BS>u", "<C-^>", { silent = true, desc = "<BS>u" })
	vim.keymap.set("n", "<BS>m", "<C-^>", { silent = true, desc = "<BS>m" })
	vim.keymap.set("n", "<C-m>", "<C-^>", { silent = true, desc = "<C-m>" })
	vim.keymap.set("n", "]]", "]czz", { silent = true, desc = "]]" })
	vim.keymap.set("n", "[[", "[czz", { silent = true, desc = "[[" })

	vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move focus to the left window" })
	vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move focus to the right window" })
	vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move focus to the lower window" })
	vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move focus to the upper window" })

	vim.keymap.set("n", "<space>H", "<C-w>H", { silent = true, desc = "<space>H" })
	vim.keymap.set("n", "<space>J", "<C-w>J", { silent = true, desc = "<space>J" })
	vim.keymap.set("n", "<space>K", "<C-w>K", { silent = true, desc = "<space>K" })
	vim.keymap.set("n", "<space>L", "<C-w>L", { silent = true, desc = "<space>L" })

	vim.keymap.set("n", "<space><space>l", "gt", { silent = true, desc = "<space><space>l" })
	vim.keymap.set("n", "<space><space>h", "gT", { silent = true, desc = "<space><space>h" })

	vim.keymap.set("n", "<A-h>", ":vertical resize +10<CR>", { silent = true, desc = "<A-h>" })
	vim.keymap.set("n", "<A-l>", ":vertical resize -10<CR>", { silent = true, desc = "<A-l>" })
	vim.keymap.set("n", "<A-k>", ":resize +10<CR>", { silent = true, desc = "<A-k>" })
	vim.keymap.set("n", "<A-j>", ":resize -10<CR>", { silent = true, desc = "<A-j>" })

	vim.keymap.set("n", "<C-o>", "<C-o>zz", { silent = true, desc = "<C-o>" })
	vim.keymap.set("n", "<C-i>", "<C-i>zz", { silent = true, desc = "<C-i>" })

	vim.keymap.set("i", "{<CR>", "{<CR>}<Esc>O", { silent = true, desc = "{<CR>" })
	vim.keymap.set("i", "{}<CR>", "{<CR>}<Esc>O", { silent = true, desc = "{}<CR>" })
	vim.keymap.set("i", "[]<CR>", "[<CR>]<Esc>O", { silent = true, desc = "[]<CR>" })
	vim.keymap.set("i", "()<CR>", "()<CR>)<Esc>O", { silent = true, desc = "()<CR>" })

	vim.keymap.set("i", "()", "()<Esc>i", { silent = true, desc = "()" })
	vim.keymap.set("i", "{}", "{}<Esc>ha", { silent = true, desc = "{}" })
	vim.keymap.set("i", "<>", "<><Esc>ha", { silent = true, desc = "<>" })
	vim.keymap.set("i", "[]", "[]<Esc>ha", { silent = true, desc = "[]" })
	vim.keymap.set("i", '""', '""<Esc>ha', { silent = true, desc = '""' })
	vim.keymap.set("i", '","', '","', { silent = true, desc = '","' })
	vim.keymap.set("i", "''", "''<Esc>ha", { silent = true, desc = "''" })
	vim.keymap.set("i", "','", "','", { silent = true, desc = "','" })

	vim.keymap.set("n", ";;", "$a;<Esc>", { silent = true, desc = ";;" })
	vim.keymap.set("i", ";;", "<Esc>$a;<Esc>", { silent = true, desc = ";;" })
	vim.keymap.set("i", ",,", "<Esc>$a,<Esc>", { silent = true, desc = ",," })
	vim.keymap.set("n", ",,", "$a,<Esc>", { silent = true, desc = ",," })

	vim.keymap.set("i", "()<CR>", "()<CR>", { silent = true, desc = "()<CR>" })
	vim.keymap.set("i", "();", "();", { silent = true, desc = "();" })
	vim.keymap.set("i", "():", "():", { silent = true, desc = "():" })
	vim.keymap.set("i", "().", "().", { silent = true, desc = "()." })

	-- Delete Trailing Whitespace
	vim.keymap.set("n", "<Space><BS>", [[:%s/\s\+$//e<CR>]], { silent = true, desc = "<Space><BS>" })

	vim.keymap.set("v", "<Down>", "5j", { silent = true, desc = "<Down>" })
	vim.keymap.set("v", "<Up>", "5k", { silent = true, desc = "<Up>" })
	vim.keymap.set("n", "<Down>", "5j", { silent = true, desc = "<Down>" })
	vim.keymap.set("n", "<Up>", "5k", { silent = true, desc = "<Up>" })
	vim.keymap.set("n", "<Right>", "W", { silent = true, desc = "<Right>" })
	vim.keymap.set("n", "<Left>", "B", { silent = true, desc = "<Left>" })

	vim.keymap.set("n", "<A-n>", "<C-w>jj<CR>zz", { silent = true, desc = "<A-n>" })
	vim.keymap.set("n", "<A-m>", "<C-w>jk<CR>zz", { silent = true, desc = "<A-m>" })

	-- Retain the clipboard data when pasting using V-Mode
	vim.keymap.set("x", "p", [["_dP]], { silent = true, desc = "p" })

	vim.keymap.set("x", "<space>F", [[:'<,'>!jq --indent 4 .<CR>]], { silent = true, desc = "<space>F" })
	vim.keymap.set("n", "<F1><F1>", [[:set list!<CR>]], { silent = true, desc = "<F1><F1>" })
	vim.keymap.set("n", "<space><space>zf", "va}zf", { silent = true, desc = "<space><space>zf" })
	vim.keymap.set("x", "<space>sn", "}i$<esc>li:<esc>ih", { silent = true, desc = "<space>sn" })
	vim.keymap.set("n", "zl", "40zl", { silent = true, desc = "zl" })
	vim.keymap.set("n", "zh", "40zh", { silent = true, desc = "zh" })
	vim.keymap.set("n", "json", ":set filetype=json<CR>", { silent = true, desc = "json" })
	vim.keymap.set("n", "<Del>", "<Nop>", { silent = true, desc = "<Del>" })
	vim.keymap.set("n", "<space>Z", "vi}zf", { silent = true, desc = "<space>Z" })

    vim.keymap.set("x", "m", "<esc>`<lv`>h")
    vim.keymap.set("x", "M", "<esc>`<hv`>l")

	vim.keymap.set(
		"n",
		"<F5>",
		[[:let @/='\<<C-R>=expand("<cword>")<CR>\>'<CR>:set hls<CR>]],
		{ silent = true, desc = "<F5>" }
	)
	vim.keymap.set(
		"x",
		"<F5>",
		[[:<C-u>let @/=getline("'<")[getpos("'<")[2]-1:getpos("'>")[2]-1]<CR>:set hls<CR>]],
		{ silent = true, desc = "Highlight visual selection" }
	)
	local function open_file_location()
		local system = vim.loop.os_uname().sysname
		if system == "Windows_NT" then
			vim.api.nvim_command("silent !start explorer /select,%:p")
		elseif system == "Linux" then
			vim.api.nvim_command('silent !explorer.exe "$(wslpath -w "$(realpath %:p:h)")"')
		end
	end
	vim.keymap.set(
		"n",
		"<space><space>n",
		open_file_location,
		{ silent = true, desc = "Open file location in explorer" }
	)

	local function append_current_word_to_search()
		local current_word = vim.fn.expand("<cword>")
		local search_pattern = vim.fn.getreg("/")

		if search_pattern == "" then
			search_pattern = current_word
		else
			search_pattern = search_pattern .. "\\|" .. current_word
		end

		vim.fn.setreg("/", search_pattern)
		vim.cmd("set hls")
	end
	vim.keymap.set(
		"n",
		"<F1>",
		append_current_word_to_search,
		{ noremap = true, silent = true, desc = "Append current word to search" }
	)

	-- Diagnostic Keymaps
	--  See `:help vim.diagnostic.Opts`
	vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

	-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
	-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
	-- is not what someone will guess without a bit more experience.
	--
	-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
	-- or just use <C-\><C-n> to exit terminal mode
	vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

	-- [[ Basic Autocommands ]]
	--  See `:help lua-guide-autocommands`

	-- Highlight when yanking (copying) text
	--  Try it with `yap` in normal mode
	--  See `:help vim.hl.on_yank()`
	vim.api.nvim_create_autocmd("TextYankPost", {
		desc = "Highlight when yanking (copying) text",
		group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
		callback = function()
			vim.hl.hl_op({ higroup = "DiffAdd", timeout = 800 })
		end,
	})

	vim.api.nvim_create_autocmd("ModeChanged", {
		desc = "EnableRelativeLineNumbers",
		group = vim.api.nvim_create_augroup("EnableRelativeLineNumbers", { clear = true }),
		pattern = "*",
		callback = function()
			vim.wo.relativenumber = vim.fn.mode() ~= "n"
		end,
	})

	local function gitbrowse()
		local git_root = vim.fn.system("git rev-parse --show-toplevel 2>/dev/null"):gsub("%s+$", "")
		if git_root == "" then
			return vim.notify("Not in a git repo", vim.log.levels.WARN)
		end

		local file = vim.fn.expand("%:p")
		local rel = file:sub(#git_root + 2)
		local line = vim.fn.line(".")
		local branch = vim.fn.system("git rev-parse --abbrev-ref HEAD 2>/dev/null"):gsub("%s+$", "")
		if branch == "" then
			branch = "HEAD"
		end

		local remote = vim.fn.system("git remote get-url origin 2>/dev/null"):gsub("%s+$", "")
		local repo_path = remote:gsub("^git@github%.com:", ""):gsub("^https://github%.com/", ""):gsub("%.git$", "")
		if repo_path == "" or repo_path == remote then
			return vim.notify("Could not parse GitHub remote", vim.log.levels.WARN)
		end

		local url = string.format("https://github.com/%s/blob/%s/%s#L%d", repo_path, branch, rel, line)
		vim.fn.setreg("+", url)
		vim.notify("Copied: " .. url, vim.log.levels.INFO)
	end
	vim.keymap.set("n", "<leader>gh", gitbrowse, { desc = "Open on [G]it[H]ub" })
	-- vim.api.nvim_create_user_command("GitBrowse", gitbrowse, {})
end
