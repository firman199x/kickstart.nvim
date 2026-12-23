require("kickstart.plugins").load("calltree")

require("telescope").setup({
	extensions = {
		hierarchy = {},
	},
})
require("telescope").load_extension("hierarchy")

vim.keymap.set("n", "<leader>ci", "<cmd>Telescope hierarchy incoming_calls<cr>", { desc = "Incoming calls" })
vim.keymap.set("n", "<leader>co", "<cmd>Telescope hierarchy outgoing_calls<cr>", { desc = "Outgoing calls" })

-- litee hooks vim.lsp.buf.incoming_calls/outgoing_calls to open its tree UI
-- vim.lsp.with was removed in newer Neovim; litee-calltree still calls it
if not vim.lsp.with then
	vim.lsp.with = function(handler, override)
		return function(err, result, ctx, config)
			return handler(err, result, ctx, vim.tbl_deep_extend("force", config or {}, override or {}))
		end
	end
end

-- vim.lsp.util.jump_to_location was removed in newer Neovim; litee.lib.jumps still calls it
if not vim.lsp.util.jump_to_location then
	vim.lsp.util.jump_to_location = function(location, offset_encoding, reuse_win)
		return vim.lsp.util.show_document(location, offset_encoding or "utf-8", { reuse_win = reuse_win == true })
	end
end

-- litee.lib uses dot-style client.request/supports_method, which breaks on newer Neovim (expand silently does nothing)
require("litee.lib.lsp").multi_client_request = function(clients, method, params, handler, bufnr)
	for _, client in ipairs(clients) do
		if client:supports_method(method) then
			client:request(method, params, handler, bufnr or 0)
			return client
		end
	end
end

require("litee.lib").setup({})
require("litee.calltree").setup({
	keymaps = {
		expand = "l",
		collapse = "h",
		toggle = "<Tab>",
		collapse_all = "H",
	},
})

-- litee-calltree's CursorMoved highlight jumps windows to reference ranges
-- without checking that the range belongs to the window's buffer or even fits
-- in it. This raises "Invalid cursor line: out of range" when selecting nodes
-- from another file. Replace it with a file- and bounds-aware version.
local calltree_autocmds = require("litee.calltree.autocmds")
local lib_state = require("litee.lib.state")
local lib_tree = require("litee.lib.tree")
local lib_hi = require("litee.lib.highlights")

local function uri_to_fname(uri)
	if vim.uri_to_fname then
		return vim.uri_to_fname(uri)
	end
	return vim.fn.substitute(uri, "file://", "", "")
end

local function buffer_for_uri(uri)
	local target = vim.fn.fnamemodify(uri_to_fname(uri), ":p")
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		local name = vim.api.nvim_buf_get_name(buf)
		if
			name ~= ""
			and vim.api.nvim_buf_is_valid(buf)
			and vim.fn.fnamemodify(name, ":p") == target
		then
			return buf
		end
	end
end

local function find_parent(tree, node)
	local function search(parent)
		for _, child in ipairs(parent.children or {}) do
			if child == node or child.key == node.key then
				return parent
			end
			local found = search(child)
			if found then
				return found
			end
		end
	end
	if tree and tree.root then
		return search(tree.root)
	end
end

local function target_uri(ct, tree, node)
	if node.depth == 0 or ct.direction == "from" then
		return node.location and node.location.uri
	end
	-- Outgoing-call references are ranges in the parent caller's file.
	local parent = find_parent(tree, node)
	return parent and parent.location and parent.location.uri
end

local function add_highlight(buf, range)
	if range == nil or range.start == nil or range["end"] == nil then
		return
	end
	local line_count = vim.api.nvim_buf_line_count(buf)
	if range.start.line < 0 or range.start.line >= line_count then
		return
	end
	vim.api.nvim_buf_add_highlight(
		buf,
		calltree_autocmds.highlight_ns,
		lib_hi.hls.SymbolJumpHL,
		range.start.line,
		range.start.character,
		range["end"].character
	)
end

local function set_cursor(win, range)
	if not vim.api.nvim_win_is_valid(win) or range == nil or range.start == nil then
		return
	end
	local buf = vim.api.nvim_win_get_buf(win)
	local line = range.start.line + 1
	if line < 1 or line > vim.api.nvim_buf_line_count(buf) then
		return
	end
	vim.api.nvim_win_set_cursor(win, { line, 0 })
end

local function set_cursor_in_windows(buf, range)
	for _, w in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_get_buf(w) == buf then
			set_cursor(w, range)
		end
	end
end

local last_highlighted_buf = nil

calltree_autocmds.highlight = function(set)
	local win = vim.api.nvim_get_current_win()
	local tab = vim.api.nvim_win_get_tabpage(win)
	local state = lib_state.get_state(tab)
	local ct = state and state["calltree"]
	if
		ct == nil
		or ct.tree == nil
		or ct.win == nil
		or not vim.api.nvim_win_is_valid(ct.win)
	then
		return
	end
	local node = lib_tree.marshal_line(vim.api.nvim_win_get_cursor(ct.win), ct.tree)
	if node == nil then
		return
	end

	if last_highlighted_buf and vim.api.nvim_buf_is_valid(last_highlighted_buf) then
		vim.api.nvim_buf_clear_namespace(
			last_highlighted_buf,
			calltree_autocmds.highlight_ns,
			0,
			-1
		)
	end
	last_highlighted_buf = nil
	if not set then
		return
	end

	local tree = lib_tree.get_tree(ct.tree)
	local uri = target_uri(ct, tree, node)
	if uri == nil then
		return
	end
	local buf = buffer_for_uri(uri)
	if buf == nil then
		return
	end
	last_highlighted_buf = buf

	if node.depth == 0 then
		local range = node.location and node.location.range
		add_highlight(buf, range)
		set_cursor_in_windows(buf, range)
		return
	end

	if node.references == nil or #node.references == 0 then
		return
	end
	for i, ref in ipairs(node.references) do
		add_highlight(buf, ref)
		if i == 1 then
			set_cursor_in_windows(buf, ref)
			calltree_autocmds.last_jumped_reference = {
				node_key = node.key,
				ref_idx = 1,
				node = node,
			}
		end
	end
end

calltree_autocmds.jumpto_next_reference = function()
	local ctx_ref = calltree_autocmds.last_jumped_reference
	if ctx_ref == nil then
		return
	end
	local win = vim.api.nvim_get_current_win()
	local tab = vim.api.nvim_win_get_tabpage(win)
	local state = lib_state.get_state(tab)
	local ct = state and state["calltree"]
	if ct == nil or ct.tree == nil then
		return
	end
	local node = lib_tree.marshal_line(vim.api.nvim_win_get_cursor(ct.win), ct.tree)
	if node == nil or node.key ~= ctx_ref.node_key then
		return
	end
	if node.references == nil or #node.references == 0 then
		return
	end

	local tree = lib_tree.get_tree(ct.tree)
	local uri = target_uri(ct, tree, node)
	local buf = uri and buffer_for_uri(uri)
	if buf == nil then
		return
	end

	local i = ctx_ref.ref_idx + 1
	if i > #node.references then
		i = 1
	end
	local ref = node.references[i]
	set_cursor_in_windows(buf, ref)
	calltree_autocmds.last_jumped_reference = {
		node_key = node.key,
		ref_idx = i,
		node = node,
	}
end

local calltree_handlers = require("litee.calltree.handlers")
local lib_util_win = require("litee.lib.util.window")
local extmark_ns = vim.api.nvim_create_namespace("calltree-extmarks")

local function clamp_range(buf, range)
	if range == nil or range.start == nil or range["end"] == nil then
		return nil
	end
	local line_count = vim.api.nvim_buf_line_count(buf)
	if line_count < 1 then
		return nil
	end
	local start_row = math.max(0, math.min(range.start.line or 0, line_count - 1))
	local end_row = math.max(start_row, math.min(range["end"].line or start_row, line_count - 1))
	local start_line = vim.api.nvim_buf_get_lines(buf, start_row, start_row + 1, false)[1] or ""
	local end_line = vim.api.nvim_buf_get_lines(buf, end_row, end_row + 1, false)[1] or ""
	local start_col = math.max(0, math.min(range.start.character or 0, #start_line))
	local end_col = math.max(0, math.min(range["end"].character or 0, #end_line))
	if end_row == start_row and end_col < start_col then
		end_col = start_col
	end
	return start_row, start_col, end_row, end_col
end

local function create_extmark(buf, range)
	local sr, sc, er, ec = clamp_range(buf, range)
	if sr == nil then
		return nil
	end
	local ok, id = pcall(vim.api.nvim_buf_set_extmark, buf, extmark_ns, sr, sc, {
		end_row = er,
		end_col = ec,
	})
	if not ok then
		return nil
	end
	return { buf = buf, id = id }
end

local function sync_range_from_extmark(range, mark)
	if range == nil or range.start == nil or range["end"] == nil or mark == nil then
		return
	end
	if mark.buf == nil or not vim.api.nvim_buf_is_valid(mark.buf) then
		return
	end
	local pos = vim.api.nvim_buf_get_extmark_by_id(mark.buf, extmark_ns, mark.id, {})
	if #pos ~= 2 then
		return
	end
	local line_delta = (range["end"].line or 0) - (range.start.line or 0)
	local char_delta = (range["end"].character or 0) - (range.start.character or 0)
	range.start.line = pos[1]
	range.start.character = pos[2]
	range["end"].line = pos[1] + line_delta
	range["end"].character = pos[2] + char_delta
end

local function update_location_extmark(node, buf)
	local range = node.location and node.location.range
	if range == nil then
		return
	end
	if node.extmark == nil then
		node.extmark = create_extmark(buf, range)
	else
		sync_range_from_extmark(range, node.extmark)
	end
end

local function references_uri(ct, tree, node)
	if node.references == nil then
		return nil
	end
	if node.depth == 0 or ct.direction == "from" then
		return node.location and node.location.uri
	end
	local parent = find_parent(tree, node)
	return parent and parent.location and parent.location.uri
end

local function update_reference_extmarks(node, buf)
	if node.references == nil then
		return
	end
	if node.ref_extmarks == nil then
		local ref_extmarks = {}
		for _, reference in ipairs(node.references) do
			local mark = create_extmark(buf, reference)
			if mark ~= nil then
				table.insert(ref_extmarks, mark)
			end
		end
		node.ref_extmarks = ref_extmarks
	else
		for i, ref_extmark in ipairs(node.ref_extmarks) do
			local reference = node.references[i]
			if reference ~= nil then
				sync_range_from_extmark(reference, ref_extmark)
			end
		end
	end
end

-- litee-calltree creates extmarks for every node reference in the buffer it
-- enters, even when those reference ranges belong to a different file (and
-- can be beyond the end of the line). Reimplement the update with file
-- matching and range clamping.
calltree_handlers.update_calltree_extmarks = function()
	local buf = vim.api.nvim_get_current_buf()
	local win = vim.api.nvim_get_current_win()
	local tab = vim.api.nvim_win_get_tabpage(win)
	local state = lib_state.get_state(tab)
	if
		state == nil
		or state["calltree"] == nil
		or state["calltree"].tree == nil
		or lib_util_win.inside_component_win()
	then
		return
	end
	local ct = state["calltree"]
	local tree = lib_tree.get_tree(ct.tree)
	if tree == nil or tree.root == nil or tree.depth_table == nil then
		return
	end
	local name = vim.api.nvim_buf_get_name(buf)
	if name == "" then
		return
	end
	local full_name = vim.fn.fnamemodify(name, ":p")
	local function matches(uri)
		if uri == nil then
			return false
		end
		return vim.fn.fnamemodify(uri_to_fname(uri), ":p") == full_name
	end

	for _, node in ipairs(lib_tree.flatten_depth_table(tree.depth_table)) do
		if node.location and matches(node.location.uri) then
			update_location_extmark(node, buf)
		end
		if matches(references_uri(ct, tree, node)) then
			update_reference_extmarks(node, buf)
		end
	end
end

vim.keymap.set("n", "<leader>cI", vim.lsp.buf.incoming_calls, { desc = "Incoming calls (litee tree)" })
vim.keymap.set("n", "<leader>cO", vim.lsp.buf.outgoing_calls, { desc = "Outgoing calls (litee tree)" })
