local gh = require("kickstart.util").gh

-- ============================================================
-- SECTION 5: SEARCH & NAVIGATION
-- fff for file finding/grep, mini.pick for LSP pickers & ui-select
-- ============================================================
do
	require("kickstart.plugins").load("search")

	vim.api.nvim_create_autocmd("PackChanged", {
		group = vim.api.nvim_create_augroup("fff-build", { clear = true }),
		callback = function(ev)
			local name, kind = ev.data.spec.name, ev.data.kind
			if name == "fff" and (kind == "install" or kind == "update") then
				if not ev.data.active then
					vim.cmd.packadd("fff")
				end
				require("fff.download").download_or_build_binary()
			end
		end,
	})

	vim.g.fff = {
		lazy_sync = true,
	}

	-- fff has no filename highlight, so the list window's Normal text (the filename) is remapped to its own group.
	-- Path and match colors come from hl.directory_path and hl.matched.
	local function set_fff_highlights()
		local nf = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
		vim.api.nvim_set_hl(0, "FFFFileName", { fg = "#e0e0e0", bg = nf.bg })
		vim.api.nvim_set_hl(0, "FFFPath", { fg = "#7a8aa6", bg = nf.bg, italic = true })
		vim.api.nvim_set_hl(0, "FFFMatch", { fg = "#1e1e1e", bg = "#ffb454", bold = true })
	end
	set_fff_highlights()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("fff-highlights", { clear = true }),
		callback = set_fff_highlights,
	})

	require("fff").setup({
		layout = {
			height = 0.9,
			width = 0.9,
			prompt_position = "top",
		},
		hl = {
			directory_path = "FFFPath",
			matched = "FFFMatch",
			winhl = {
				list = "Normal:FFFFileName,FloatBorder:FloatBorder,FloatTitle:Title",
			},
		},
        debug = {
          enabled = true,
          show_scores = true,
        },
		grep = {
			modes = { "plain", "regex", "fuzzy" },
		},
	})

	require("mini.pick").setup()
	require("mini.extra").setup()

	-- LSP picker helper via mini.extra
	local builtin_lsp = function(scope)
		return function()
			require("mini.extra").pickers.lsp({ scope = scope })
		end
	end
	local grep_current_word_or_selection = function()
		local mode = vim.fn.mode()
		local query
		if mode == "v" or mode == "V" or mode == "\22" then
			local start_pos = vim.fn.getpos("v")
			local end_pos = vim.fn.getpos(".")
			vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
			local ok, region = pcall(vim.fn.getregion, start_pos, end_pos)
			if ok and type(region) == "table" and #region > 0 then
				query = table.concat(region, " ")
			end
		end
		if not query or query == "" then
			query = vim.fn.expand("<cword>")
		end
		require("fff").live_grep({ query = query })
	end

	vim.keymap.set(
		{ "n", "x" },
		"<F5><F5>",
		grep_current_word_or_selection,
		{ desc = "Search current word / selection", silent = true }
	)
	vim.keymap.set("n", "<leader>ff", function()
		require("fff").find_files({
			preview = {
				enabled = false,
			},
		})
	end, { desc = "[F]ind [G]it Files" })
	vim.keymap.set("n", "<leader>fg", function()
		local git_root = vim.fn.system("git rev-parse --show-toplevel 2>/dev/null"):gsub("%s+$", "")
		if git_root == "" then
			vim.notify("Not in a git repository", vim.log.levels.WARN)
			return
		end
		require("fff").find_files({ cwd = git_root, title = "Grep (Git Root)" })
	end, {})
	vim.keymap.set("n", "<leader>fd", function()
		local buf_path = vim.api.nvim_buf_get_name(0)
		if buf_path == "" then
			-- Same as <leader>ff
			require("fff").find_files({
				preview = {
					enabled = false,
				},
			})
			return
		end
		local dir = vim.fn.fnamemodify(buf_path, ":p:h")
		require("fff").find_files({
			cwd = dir,
			title = "Find Files (Buffer Dir)",
			preview = {
				enabled = false,
			},
		})
	end, { desc = "[F]ind Files in Buffer [D]irectory" })

	vim.keymap.set("n", "<leader>/", function()
		local buf_path = vim.api.nvim_buf_get_name(0)
		if buf_path == "" then
			require("fff").live_grep()
			return
		end
		local dir = vim.fn.fnamemodify(buf_path, ":p:h")
		require("fff").live_grep({ cwd = dir, title = "Grep (Buffer Dir)" })
	end, { desc = "[G]rep in Buffer [D]irectory" })

	vim.keymap.set("n", "<leader>//", function()
		require("fff").live_grep()
	end, { desc = "[S]earch by [G]rep" })

	vim.keymap.set("n", "<leader>///", function()
		local git_root = vim.fn.system("git rev-parse --show-toplevel 2>/dev/null"):gsub("%s+$", "")
		if git_root == "" then
			vim.notify("Not in a git repository", vim.log.levels.WARN)
			return
		end
		require("fff").live_grep({ cwd = git_root, title = "Grep (Git Root)" })
	end, { desc = "[G]rep from [G]it [R]oot" })

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("mini-lsp-attach", { clear = true }),
		callback = function(event)
			local buf = event.buf
			vim.keymap.set("n", "gr", builtin_lsp("references"), { buffer = buf, desc = "[G]oto [R]eferences" })
			vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = buf, desc = "[G]oto [D]efinition" })
		end,
	})

	vim.api.nvim_create_autocmd({ "WinNew", "BufWinEnter" }, {
		group = vim.api.nvim_create_augroup("fff-preview-no-list", { clear = true }),
		callback = function()
			vim.schedule(function()
				for _, win in ipairs(vim.api.nvim_list_wins()) do
					if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative ~= "" then
						local buf = vim.api.nvim_win_get_buf(win)
						if vim.bo[buf].buftype == "nofile" then
							vim.wo[win].list = false
							-- ^M is a literal CR in the text, so 'list' has no effect; conceal it instead
							if not vim.w[win].fff_cr_concealed then
								vim.w[win].fff_cr_concealed = true
								vim.wo[win].conceallevel = 3
								vim.wo[win].concealcursor = "nvic"
								vim.api.nvim_win_call(win, function()
									vim.fn.matchadd("Conceal", "\\r", 100, -1, { conceal = "" })
								end)
							end
						end
					end
				end
			end)
		end,
	})
end
