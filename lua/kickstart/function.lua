local OPEN_TO_TEXTOBJ = {
  ['"'] = '"', ["'"] = "'", ["`"] = "`",
  ["("] = ")", [")"] = ")",
  ["{"] = "}", ["}"] = "}",
  ["["] = "]", ["]"] = "]",
  ["<"] = ">", [">"] = ">",
}

-- Ignore < or > after a space or -, and any << or >> operator.
local function delim_at(line, i)
  local ch = line:sub(i, i)
  local obj = OPEN_TO_TEXTOBJ[ch]
  if obj and (ch == "<" or ch == ">") then
    local prev = line:sub(i - 1, i - 1)
    local next = line:sub(i + 1, i + 1)
    if prev == " " or prev == "-" or prev == ch or next == ch then return nil end
  end
  return obj
end

-- Scans from the column after the cursor (up to max_col); returns true if it selected something.
local function select_inside(max_col)
  max_col = max_col or 120
  local line = vim.api.nvim_get_current_line()
  local row, c0 = unpack(vim.api.nvim_win_get_cursor(0))
  for i = c0 + 2, math.min(#line, max_col) do -- c0 + 2 = next column, 1-based
    local obj = delim_at(line, i)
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
