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

-- Load a module now, or return a deferred loader when `lazy` is true.
local function load(name, lazy)
	if not enabled[name] then
		return nil
	end
	if lazy then
		return function()
			require("kickstart." .. name)
		end
	end
	return require("kickstart." .. name)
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

require("kickstart.lazy").setup(load)
