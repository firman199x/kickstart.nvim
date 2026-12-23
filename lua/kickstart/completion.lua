local util = require("kickstart.util")

util.add_plugins({
	{ src = util.gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
})

-- Defer snippet plugin setup until first insert/use so startup stays fast.
local deferred_plugins_added = false
local function add_deferred_plugins()
	if deferred_plugins_added then
		return
	end
	deferred_plugins_added = true
	util.add_plugins({
		{ src = util.gh("L3MON4D3/LuaSnip"), version = vim.version.range("2.*") },
		util.gh("rafamadriz/friendly-snippets"),
		util.gh("chrisgrieser/nvim-scissors"),
	})
end

local snippets_ready = false
local function ensure_snippets()
	if not snippets_ready then
		add_deferred_plugins()
		local ls = require("luasnip")
		ls.setup({})
		local vscode = require("luasnip.loaders.from_vscode")
		vscode.lazy_load({ exclude = { "cpp", "vue" } })
		vscode.lazy_load({ paths = vim.fn.stdpath("config") .. "/.lua_snippet" })
		snippets_ready = true
	end
	return require("luasnip")
end

vim.api.nvim_create_autocmd("InsertEnter", {
	once = true,
	callback = ensure_snippets,
})

vim.keymap.set({ "i", "s" }, "<C-l>", function()
	local ls = ensure_snippets()
	if ls.expand_or_locally_jumpable() then
		ls.expand_or_jump()
	end
end, { desc = "Snippet: jump forward" })
vim.keymap.set({ "i", "s" }, "<C-h>", function()
	local ls = ensure_snippets()
	if ls.locally_jumpable(-1) then
		ls.jump(-1)
	end
end, { desc = "Snippet: jump backward" })

local scissors_ready = false
local function ensure_scissors()
	if not scissors_ready then
		add_deferred_plugins()
		require("scissors").setup({
			snippetDir = vim.fn.stdpath("config") .. "/.lua_snippet",
		})
		scissors_ready = true
	end
	return require("scissors")
end

vim.keymap.set("n", "<leader>se", function()
	ensure_scissors().editSnippet()
end, { desc = "Snippet: [E]dit" })
vim.keymap.set({ "n", "x" }, "<leader>sa", function()
	ensure_scissors().addNewSnippet()
end, { desc = "Snippet: [A]dd" })

require("blink.cmp").setup({
	keymap = {
		["<C-j>"] = { "select_next", "fallback" },
		["<Down>"] = { "select_next", "fallback" },
		["<C-k>"] = { "select_prev", "fallback" },
		["<Up>"] = { "select_prev", "fallback" },
		["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
	},
	appearance = { nerd_font_variant = "mono" },
	completion = { documentation = { auto_show = false } },
	sources = { default = { "lsp", "path", "snippets" } },
	snippets = { preset = "luasnip" },
	fuzzy = { implementation = "lua" },
	cmdline = {
		keymap = {
			["<Tab>"] = { "select_and_accept", "fallback" },
			["<Up>"] = { "select_prev", "fallback" },
			["<Down>"] = { "select_next", "fallback" },
		},
		sources = { "buffer", "cmdline" },
		completion = { menu = { auto_show = true } },
	},
})

vim.keymap.set("n", "<tab><tab>l", "3X", { noremap = true, silent = true, desc = "<tab><tab>l" })
vim.keymap.set("n", "<tab><tab>h", "2X", { noremap = true, silent = true, desc = "<tab><tab>h" })
-- Keep LSP running during Git commands; stopping it globally caused stale diagnostics.
