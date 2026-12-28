-- Minimal Neovim config

require("kickstart.options")

-- Feature toggles: true = load now, "lazy" = load on first use, false = disabled.
-- Each module declares its own plugins with util.add_plugins().
local enabled = {
	keymaps = true,
	["function"] = true,
	colorscheme = true,
	search = true,
	lsp = true,
	completion = true,
	git = true,
	hop = "lazy",
	statusline = true,
	mini = true,
	tabular = true,
	bookmarks = true,
	calltree = "lazy",
	cpp_lsp = "lazy",
	markdown = "lazy",
	outline = "lazy",
	["file-tree"] = "lazy",
	terminal = "lazy",
	copilot = false,
	sonarqube = false,
	theme = false,
}

-- Load an enabled module now, or return a deferred loader for "lazy" modules.
local function load(name)
	local mode = enabled[name]
	if not mode then
		return nil
	end
	if mode == "lazy" then
		return function()
			require("kickstart." .. name)
		end
	end
	return require("kickstart." .. name)
end

for name, mode in pairs(enabled) do
	if mode == true then
		load(name)
	end
end

require("kickstart.lazy").setup(load)
