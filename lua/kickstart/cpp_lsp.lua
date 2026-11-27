vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("kickstart-cpp-lsp", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client and client.name == "clangd" then
			local compile_command = io.open("compile_commands.json", "r")
			if compile_command then
				compile_command:close()
				return
			end
			-- createClangDFile()
		end
	end,
})

local function switch_cpp_header()
  local path = vim.fn.expand("%:p")
  local dir = vim.fn.expand("%:p:h")
  local name = vim.fn.expand("%:t:r")
  local ext = vim.fn.expand("%:e")

  local src_exts = { "cpp", "cc", "cxx", "c" }
  local hdr_exts = { "h", "hpp", "hh", "hxx" }
  local src_names = { "src", "source", "sources" }
  local inc_names = { "incl", "include", "inc", "headers" }
  local impl_names = { "Implement", "Implementation" }

  local function set(list)
    local s = {}
    for _, v in ipairs(list) do s[v:lower()] = true end
    return s
  end
  local src_set, inc_set, impl_set = set(src_names), set(inc_names), set(impl_names)

  local is_header = set(hdr_exts)[ext:lower()]
  local is_source = set(src_exts)[ext:lower()]
  if not (is_header or is_source) then return end

  local segs = vim.split(dir, "[/\\]")
  local function join(t, n) return table.concat(t, "/", 1, n or #t) end

  -- Ordered list of directories to search for the counterpart
  local dirs, seen = {}, {}
  local function add_dir(d)
    if d and not seen[d] then seen[d] = true; table.insert(dirs, d) end
  end

  -- Strip a trailing Implement/Implementation to get the "base" directory
  local base_n = #segs
  local in_impl = impl_set[segs[#segs]:lower()]
  if in_impl then base_n = base_n - 1 end

  if is_source and in_impl then add_dir(join(segs, base_n)) end
  add_dir(dir)
  if is_header then
    for _, i in ipairs(impl_names) do add_dir(dir .. "/" .. i) end
  end

  -- Mirrored trees: swap src <-> incl segment, keep the sub-path after it
  local from_set = is_header and inc_set or src_set
  local to_names = is_header and src_names or inc_names
  for i = base_n, 1, -1 do
    if from_set[segs[i]:lower()] then
      local prefix = join(segs, i - 1)
      local rest = i < base_n and ("/" .. table.concat(segs, "/", i + 1, base_n)) or ""
      for _, to in ipairs(to_names) do
        local root = (prefix ~= "" and prefix .. "/" or "/") .. to
        add_dir(root .. rest)
        if is_header then
          for _, im in ipairs(impl_names) do add_dir(root .. rest .. "/" .. im) end
        end
        add_dir(root) -- flat variant: src/sub/a.cpp -> incl/a.h
      end
      break
    end
  end

  local target_exts = is_header and src_exts or hdr_exts
  local target, default
  for _, d in ipairs(dirs) do
    for _, e in ipairs(target_exts) do
      local c = d .. "/" .. name .. "." .. e
      default = default or c
      if vim.fn.filereadable(c) == 1 then target = c; break end
    end
    if target then break end
  end

  target = target or default
  if target and target ~= path then
    vim.cmd.edit(vim.fn.fnameescape(target))
  end
end

vim.keymap.set("n", "-", switch_cpp_header, { desc = "Switch between .h and .cpp" })


local OPEN_TO_TEXTOBJ = {
  ['"'] = '"', ["'"] = "'", ["`"] = "`",
  ["("] = ")", [")"] = ")",
  ["{"] = "}", ["}"] = "}",
  ["["] = "]", ["]"] = "]",
}

-- Scans from the column after the cursor (up to max_col); returns true if it selected something.
local function select_inside(max_col)
  max_col = max_col or 120
  local line = vim.api.nvim_get_current_line()
  local row, c0 = unpack(vim.api.nvim_win_get_cursor(0))
  for i = c0 + 2, math.min(#line, max_col) do -- c0 + 2 = next column, 1-based
    local obj = OPEN_TO_TEXTOBJ[line:sub(i, i)]
    if obj then
      vim.api.nvim_win_set_cursor(0, { row, i - 1 })
      vim.cmd.normal({ "vi" .. obj, bang = true })
      return true
    end
  end
  return false
end

local function expand_selection()
  vim.cmd.normal({ "\27`>l", bang = true }) -- exit visual, go to end of selection, move right one
  if not select_inside() then
    vim.cmd.normal({ "gv", bang = true }) -- marks are untouched, so this restores the original selection
  end
end

vim.keymap.set("n", "<C-Space>", function()
  if not select_inside() then
    vim.notify("No delimiter found to the right (up to col 120)", vim.log.levels.INFO)
  end
end, { desc = "Select inside next delimiter" })
vim.keymap.set("x", "<C-Space>", expand_selection, { desc = "Expand selection to next delimiter" })

