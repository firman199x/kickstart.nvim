local util = require("kickstart.util")

util.add_plugins({
	util.gh("neovim/nvim-lspconfig"),
	util.gh("mason-org/mason.nvim"),
	util.gh("mason-org/mason-lspconfig.nvim"),
	util.gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
})

-- ============================================================
-- SECTION 6: LSP
-- ============================================================
do
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
		callback = function(event)
			local opts = { buffer = event.buf, silent = true }

			opts.desc = "Smart rename"
			vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, opts)

			opts.desc = "Show line diagnostics"
			vim.keymap.set("n", "<space>d", vim.diagnostic.open_float, opts)

			opts.desc = "Go to previous diagnostic"
			vim.keymap.set("n", "[d", function()
				vim.diagnostic.jump({ count = -1, on_jump = vim.diagnostic.open_float })
			end, opts)

			opts.desc = "Go to next diagnostic"
			vim.keymap.set("n", "]d", function()
				vim.diagnostic.jump({ count = 1, on_jump = vim.diagnostic.open_float })
			end, opts)

			opts.desc = "Show documentation for what is under cursor"
			vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)

			opts.desc = "Restart LSP"
			vim.keymap.set(
				"n",
				"<space>rs",
				":LspRestart<CR>",
				{ buffer = event.buf, noremap = true, desc = "<space>rs" }
			)

			opts.desc = "Fix Error"
			vim.keymap.set("n", "<space>fx", function()
				local row = vim.api.nvim_win_get_cursor(0)[1] - 1
				local diags = vim.lsp.diagnostic.from(vim.diagnostic.get(event.buf, { lnum = row }))
				vim.lsp.buf.code_action({
					context = { diagnostics = diags },
					apply = #diags > 0 and nil or false,
					filter = function(a)
						return a.title ~= nil
					end,
				})
				vim.defer_fn(function()
					if #diags == 0 then
						vim.notify("No diagnostics on this line; showing general code actions", vim.log.levels.INFO)
					end
				end, 0)
			end, opts)

			opts.desc = "Format the whole file"
			vim.keymap.set("n", "<space><space>f", function()
				vim.lsp.buf.format({ async = true })
			end, opts)

			opts.desc = "Format selected text"
			vim.keymap.set("x", "<space>f", function()
				-- '< and '> are stale while still in visual mode; use live positions
				local a, b = vim.fn.getpos("v"), vim.fn.getpos(".")
				if a[2] > b[2] or (a[2] == b[2] and a[3] > b[3]) then
					a, b = b, a
				end
				local mode = vim.fn.mode()
				local last_line = vim.api.nvim_buf_get_lines(0, b[2] - 1, b[2], false)[1] or ""
				local end_col = mode == "V" and #last_line or b[3]
				local start_col = mode == "V" and 0 or a[3] - 1
				vim.lsp.buf.format({
					range = { start = { a[2], start_col }, ["end"] = { b[2], end_col } },
					async = true,
				})
				vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
			end, { buffer = event.buf, silent = true })

			vim.keymap.set("n", "<space>f", function()
				vim.cmd("normal vip")
				vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<space>f", true, false, true), "x", false)
				vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
			end, { buffer = event.buf })

			-- The following two autocommands are used to highlight references of the
			-- word under your cursor when your cursor rests there for a little while.
			--    See `:help CursorHold` for information about when this is executed
			--
			-- When you move your cursor, the highlights will be cleared (the second autocommand).
			local client = vim.lsp.get_client_by_id(event.data.client_id)
			if client and client:supports_method("textDocument/documentHighlight", event.buf) then
				local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
				vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.document_highlight,
				})

				vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.clear_references,
				})

				vim.api.nvim_create_autocmd("LspDetach", {
					group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
					callback = function(event2)
						vim.lsp.buf.clear_references()
						vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
					end,
				})
			end

			-- The following code creates a keymap to toggle inlay hints in your
			-- code, if the language server you are using supports them
			--
			-- This may be unwanted, since they displace some of your code
			if client and client:supports_method("textDocument/inlayHint", event.buf) then
				vim.keymap.set("n", "<leader>th", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
				end, { buffer = event.buf, desc = "[T]oggle Inlay [H]ints" })
			end
		end,
	})

	-- Enable the following language servers
	--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
	--  See `:help lsp-config` for information about keys and how to configure

	-- Drop stale diagnostics for the buffer and ask the server to re-publish by re-sending the full text
	vim.keymap.set("n", "<space>rd", function()
		local buf = vim.api.nvim_get_current_buf()
		vim.diagnostic.reset(nil, buf)
		for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
			c:notify("textDocument/didChange", {
				textDocument = { uri = vim.uri_from_bufnr(buf), version = vim.b[buf].changedtick },
				contentChanges = { { text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n" } },
			})
		end
	end, { desc = "Refresh diagnostics" })

	local servers = {
        jedi_language_server = {
            init_options = {
                workspace = {
                    extraPaths = {
                        "/mnt/c/Users/FSukri/source/repos/3-matic/master/Deployment/python_api",
                    },
                },
            },
        },
		clangd = {
			cmd = {
				"clangd",
				"--background-index",
				"--pch-storage=memory",
				"--limit-results=200",
				"--clang-tidy=false", -- clang-tidy makes each reparse (and diagnostic refresh) much slower
				"-j=" .. math.max(2, (vim.uv.available_parallelism() or 4) - 2),
			},
			filetypes = { "c", "cpp" },
			flags = { debounce_text_changes = 300 },
			handlers = {
				["textDocument/publishDiagnostics"] = function(err, result, ctx, config)
					if result and result.diagnostics then
						result.diagnostics = vim.tbl_filter(function(d)
							return d.severity == vim.diagnostic.severity.ERROR
						end, result.diagnostics)
					end

					vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx, config)
				end,
			},
		},
		stylua = {},
		lua_ls = {
			on_init = function(client)
				client.server_capabilities.documentFormattingProvider = false
				if client.workspace_folders then
					local path = client.workspace_folders[1].name
					if
						path ~= vim.fn.stdpath("config")
						and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
					then
						return
					end
				end
				client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
					runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
					workspace = { checkThirdParty = false, library = vim.api.nvim_get_runtime_file("", true) },
				})
			end,
			settings = { Lua = { format = { enable = false } } },
		},
	}

	require("mason").setup({})
	require("mason-tool-installer").setup({ ensure_installed = vim.tbl_keys(servers) })

	for name, server in pairs(servers) do
		vim.lsp.config(name, server)
		vim.lsp.enable(name)
	end
end
