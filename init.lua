-- Minimal Neovim config

require("kickstart.options")

-- Feature toggles. Each module declares its own plugins with util.add_plugins().
local enabled = {
	keymaps = true,
	["function"] = true,
	colorscheme = true,
	search = true,
	lsp = true,
	completion = true,
	git = true,
	hop = true,
	statusline = true,
	mini = true,
	tabular = true,
	bookmarks = true,
	calltree = true,
	cpp_lsp = true,
	markdown = true,
	outline = true,
	["file-tree"] = true,
	terminal = true,
	copilot = true,
	sonarqube = false,
	theme = false,
}

local function load(name)
	if enabled[name] then
		require("kickstart." .. name)
	end
end

load("keymaps")
load("function")
load("search")
load("lsp")
load("completion")
load("git")
load("colorscheme")
load("hop")
load("statusline")
load("mini")
load("tabular")
load("bookmarks")
load("calltree")
load("copilot")
load("sonarqube")
load("theme")

require("kickstart.lazy").setup(enabled)
