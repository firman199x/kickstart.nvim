local M = {}

function M.gh(repo)
	return "https://github.com/" .. repo
end

local added_plugins = {}

function M.add_plugins(specs)
	local pending = {}
	for _, spec in ipairs(specs) do
		local src = type(spec) == "string" and spec or spec.src
		if not added_plugins[src] then
			added_plugins[src] = true
			table.insert(pending, spec)
		end
	end
	if #pending > 0 then
		vim.pack.add(pending)
	end
end

function M.safe_require(module)
	local ok, mod = pcall(require, module)
	if not ok then
		vim.notify("Failed to load module: " .. module .. "\n" .. tostring(mod), vim.log.levels.ERROR)
		return nil
	end
	return mod
end

function M.notify(msg, level)
	vim.notify(msg, level or vim.log.levels.INFO)
end

return M
