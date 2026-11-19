-- godlygeek/tabular: alignment helpers, loaded on first buffer read/new file.
local loaded = false

local function load()
	if loaded then
		return
	end
	loaded = true

	require("kickstart.plugins").load("tabular")

	vim.keymap.set("n", "<space><space>=", ":Tabularize /=<CR>", { silent = true, noremap = true })
	vim.keymap.set("n", "<space><space>,", ":Tabularize /,<CR>", { silent = true, noremap = true })
end

vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
	once = true,
	callback = load,
})