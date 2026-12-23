local util = require("kickstart.util")

util.add_plugins({
	util.gh("iamkarasik/sonarqube.nvim"),
})

local ext = vim.fn.stdpath("data") .. "/mason/packages/sonarlint-language-server/extension"

local analyzers = {}
for _, name in ipairs({
	"sonargo",
	"sonarhtml",
	"sonariac",
	"sonarjava",
	"sonarjavasymbolicexecution",
	"sonarjs",
	"sonarphp",
	"sonarpython",
	"sonartext",
	"sonarxml",
}) do
	table.insert(analyzers, ext .. "/analyzers/" .. name .. ".jar")
end

-- Mason's package doesn't ship the CFamily (C/C++) analyzer jar; it is kept outside
-- the mason dir so reinstalls don't remove it. Version must match sonarlint-vscode
-- (4.39.0 -> 6.76.0.93913):
-- https://binaries.sonarsource.com/CommercialDistribution/sonar-cfamily-plugin/sonar-cfamily-plugin-6.76.0.93913.jar
local cfamily = vim.fn.stdpath("data") .. "/sonarqube/analyzers/sonarcfamily.jar"
if vim.uv.fs_stat(cfamily) then
	table.insert(analyzers, cfamily)
end

local cmd = { vim.fn.exepath("java"), "-jar", ext .. "/server/sonarlint-ls.jar", "-stdio", "-analyzers" }
vim.list_extend(cmd, analyzers)

-- The plugin has no C/C++ support yet; register it before setup() so the
-- FileType autocmd it creates includes c/cpp.
local server = require("sonarqube.lsp.server")
server.register_filetypes({ "c", "cpp" })
server.register_root_files({ "compile_commands.json" })

require("sonarqube").setup({
	lsp = { cmd = cmd },
	csharp = { enabled = false },
})

local function find_compile_commands()
	local dirs = { "", "build/", "out/", "cmake-build-debug/", "cmake-build-release/" }
	local root = vim.fs.root(0, { "compile_commands.json", ".git" }) or vim.fn.getcwd()
	for _, base in ipairs({ root, vim.fn.getcwd() }) do
		for _, d in ipairs(dirs) do
			local path = base .. "/" .. d .. "compile_commands.json"
			if vim.uv.fs_stat(path) then
				return vim.fs.normalize(path)
			end
		end
	end
end

-- Point sonarlint's CFamily analyzer at compile_commands.json when attaching.
local prev_on_change = server.did_change_configuration
server.did_change_configuration = function(client)
	local path = find_compile_commands()
	if path then
		server.settings = vim.tbl_deep_extend("force", server.settings, {
			sonarlint = { pathToCompileCommands = path },
		})
		if client then
			client.settings = server.settings
		end
	end
	prev_on_change(client)
end
