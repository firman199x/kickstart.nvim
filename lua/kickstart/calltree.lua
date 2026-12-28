local util = require("kickstart.util")

util.add_plugins({
	util.gh("ldelossa/litee.nvim"),
	util.gh("ldelossa/litee-calltree.nvim"),
	util.gh("ldelossa/litee-symboltree.nvim"),
	{ src = util.gh("catppuccin/nvim"), name = "catppuccin" },
})

-- litee hooks LSP requests to open its tree UIs.
-- vim.lsp.with was removed in newer Neovim; litee still calls it.
if not vim.lsp.with then
	vim.lsp.with = function(handler, override)
		return function(err, result, ctx, config)
			return handler(err, result, ctx, vim.tbl_deep_extend("force", config or {}, override or {}))
		end
	end
end

-- litee-symboltree still calls vim.lsp.get_active_clients (removed in newer Neovim).
if not vim.lsp.get_active_clients then
	vim.lsp.get_active_clients = vim.lsp.get_clients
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

local calltree_icons = {
	Expanded = "",
	Collapsed = "",
	IndentGuide = " ",
}

require("litee.lib").setup({
	panel = {
		orientation = "left",
		panel_size = 42,
	},
	tree = {
		icon_set = "nerd",
		indent_guides = false,
	},
})

-- Combine enclosing scope (namespace/class) with the item name.
local function join_scope(scope, name)
	if scope == nil or scope == "" then
		return name
	end
	if name == "" then
		return scope
	end
	if name == scope or vim.startswith(name, scope .. "::") then
		return name
	end
	local scope_parts = vim.split(scope, "::", { plain = true })
	local name_parts = vim.split(name, "::", { plain = true })
	-- Avoid repeating a class name clangd already includes in the item name
	-- (e.g. scope `ns::Widget` + name `Widget::foo`).
	local max_overlap = math.min(#scope_parts, #name_parts - 1)
	for overlap = max_overlap, 1, -1 do
		local matches = true
		for i = 1, overlap do
			if scope_parts[#scope_parts - overlap + i] ~= name_parts[i] then
				matches = false
				break
			end
		end
		if matches then
			local combined = {}
			vim.list_extend(combined, scope_parts)
			for i = overlap + 1, #name_parts do
				table.insert(combined, name_parts[i])
			end
			return table.concat(combined, "::")
		end
	end
	return scope .. "::" .. name
end

-- clangd puts the enclosing scope in `detail`; other servers may put a
-- signature there, so only treat identifier-like values as scopes.
local function is_scope_detail(detail)
	if type(detail) ~= "string" or detail == "" then
		return false
	end
	return detail:match("^[%a_~][%w_:<>~]*$") ~= nil
end

local function display_name(node)
	local item = node.call_hierarchy_item
	local symbol = node.symbol
	local document_symbol = node.document_symbol
	local name, scope = nil, nil
	if symbol ~= nil then
		name = symbol.name or (item and item.name) or node.name or ""
		scope = symbol.containerName
		if (scope == nil or scope == "") and item ~= nil and is_scope_detail(item.detail) then
			scope = item.detail
		end
	elseif item ~= nil then
		name = item.name or node.name or ""
		if is_scope_detail(item.detail) then
			scope = item.detail
		end
	elseif document_symbol ~= nil then
		name = document_symbol.name or node.name or ""
	else
		name = node.name or ""
	end
	return join_scope(scope or "", name)
end

local lib_util = require("litee.lib.util")

local function litee_icon_set(node)
	if node.document_symbol ~= nil then
		local ok, symboltree = pcall(require, "litee.symboltree")
		if ok and symboltree.icon_set ~= nil then
			return symboltree.icon_set
		end
	end
	local ok, calltree = pcall(require, "litee.calltree")
	if ok and calltree.icon_set ~= nil then
		return calltree.icon_set
	end
	return require("litee.lib").icon_set
end

-- Friendlier node rows: `path:line  ·  N calls` instead of raw path + count.
local function marshal_node(node)
	local icon_set = litee_icon_set(node)
	local name, detail, icon = "", "", ""
	local kind_name, fallback_detail = nil, nil
	local ref_count = node.references and #node.references or 0
	name = display_name(node)
	if node.symbol ~= nil then
		kind_name = vim.lsp.protocol.SymbolKind[node.symbol.kind]
		fallback_detail = node.symbol.detail
	elseif node.call_hierarchy_item ~= nil then
		kind_name = vim.lsp.protocol.SymbolKind[node.call_hierarchy_item.kind]
		fallback_detail = node.call_hierarchy_item.detail
	elseif node.document_symbol ~= nil then
		kind_name = vim.lsp.protocol.SymbolKind[node.document_symbol.kind]
		fallback_detail = node.document_symbol.detail
	end
	if kind_name ~= nil and kind_name ~= "" then
		icon = icon_set and (icon_set[kind_name] or ("[" .. kind_name .. "]")) or ""
	end
	local parts = {}
	local location = node.location
	if location ~= nil and location.uri ~= nil then
		local file, relative = lib_util.relative_path_from_uri(location.uri)
		local path = relative and file or (fallback_detail or file)
		if path and path ~= "" then
			table.insert(parts, path)
		end
		if location.range and location.range.start then
			local line = (location.range.start.line or 0) + 1
			if #parts > 0 then
				parts[#parts] = parts[#parts] .. ":" .. line
			else
				table.insert(parts, ":" .. line)
			end
		end
	elseif fallback_detail and fallback_detail ~= "" then
		table.insert(parts, fallback_detail)
	end
	if ref_count > 0 then
		table.insert(parts, ref_count == 1 and "1 call" or (ref_count .. " calls"))
	end
	detail = table.concat(parts, "  ·  ")
	if node.document_symbol ~= nil and #(node.children or {}) == 0 then
		return name, detail, icon, " "
	end
	return name, detail, icon
end

require("litee.calltree.marshal").marshal_func = marshal_node
require("litee.symboltree.marshal").marshal_func = marshal_node

local calltree_details = require("litee.calltree.details")
local litee_details_func = calltree_details.details_func
calltree_details.details_func = function(state, node)
	local lines = litee_details_func(state, node)
	for i, line in ipairs(lines) do
		if vim.startswith(line, "Name: ") then
			lines[i] = "Name: " .. display_name(node)
			break
		end
	end
	return lines
end

local symboltree_details = require("litee.symboltree.details")
symboltree_details.details_func = function(_, node)
	local lines = {}
	local document_symbol = node.document_symbol or {}
	local kind = vim.lsp.protocol.SymbolKind[document_symbol.kind]
	local location = node.location
	local file = location and location.uri and lib_util.relative_path_from_uri(location.uri)
	local detail = document_symbol.detail
	local children = node.children and #node.children or 0

	table.insert(lines, "=== Document Symbol ===")
	table.insert(lines, "Name: " .. display_name(node))
	if kind ~= nil and kind ~= "" then
		table.insert(lines, "Kind: " .. kind)
	end
	if file ~= nil and file ~= "" then
		table.insert(lines, "File: " .. file)
	end
	if detail ~= nil and detail ~= "" then
		table.insert(lines, "Detail: " .. detail)
	end
	if node.children ~= nil then
		table.insert(lines, "Children: " .. children)
	end
	return lines
end

local function uri_to_fname(uri)
	if vim.uri_to_fname then
		return vim.uri_to_fname(uri)
	end
	return vim.fn.substitute(uri, "file://", "", "")
end

-- C standard library headers (C17 + C23). Calls into these are libc
-- implementation details, not part of the project's call graph.
local c_std_headers = {
	assert = true,
	complex = true,
	ctype = true,
	errno = true,
	fenv = true,
	float = true,
	inttypes = true,
	iso646 = true,
	limits = true,
	locale = true,
	math = true,
	setjmp = true,
	signal = true,
	stdalign = true,
	stdarg = true,
	stdatomic = true,
	stdbit = true,
	stdbool = true,
	stdckdint = true,
	stddef = true,
	stdint = true,
	stdio = true,
	stdlib = true,
	stdnoreturn = true,
	string = true,
	tgmath = true,
	threads = true,
	time = true,
	uchar = true,
	wchar = true,
	wctype = true,
}

local function is_system_c_header(path)
	local filename = path:match("([^/\\]+)$")
	local header = filename and filename:match("^([^%.]+)%.h$")
	if not header or not c_std_headers[header] then
		return false
	end
	return path:find("/usr/include/", 1, true) ~= nil
		or path:find("/usr/local/include/", 1, true) ~= nil
		or path:find("/opt/homebrew/include/", 1, true) ~= nil
end

-- Drop C/C++ standard library symbols from call hierarchy results.
local function is_std_symbol(item)
	if item == nil then
		return false
	end
	local name = item.name or ""
	local detail = item.detail or ""
	local function is_std_scope(text)
		return text == "std"
			or text:match("^std::") ~= nil
			or text:match("^std<") ~= nil
			or text:match("^__gnu_cxx::") ~= nil
	end
	if
		is_std_scope(name)
		or is_std_scope(detail)
		or name:find("std::", 1, true) ~= nil
		or detail:find("std::", 1, true) ~= nil
	then
		return true
	end
	local uri = item.uri
	if uri ~= nil and uri ~= "" then
		local path = uri_to_fname(uri)
		if
			path:find("/include/c++/", 1, true)
			or path:find("/include/c%2B%2B/", 1, true)
			or path:find("/include/c%2b%2b/", 1, true)
			or path:match("/lib/clang/.*/include/") ~= nil
			or path:match("/lib/gcc/.*/include/") ~= nil
			or is_system_c_header(path)
		then
			return true
		end
	end
	return false
end

local function filter_call_hierarchy_result(result)
	if type(result) ~= "table" then
		return result
	end
	local filtered = {}
	for _, call in ipairs(result) do
		if not is_std_symbol(call.from or call.to) then
			table.insert(filtered, call)
		end
	end
	return filtered
end

local function with_std_filter(factory)
	return function(...)
		local handler = factory(...)
		return function(err, result, ctx, config)
			return handler(err, filter_call_hierarchy_result(result), ctx, config)
		end
	end
end

local calltree_handlers = require("litee.calltree.handlers")
calltree_handlers.ch_lsp_handler = with_std_filter(calltree_handlers.ch_lsp_handler)
calltree_handlers.calltree_expand_handler = with_std_filter(calltree_handlers.calltree_expand_handler)
calltree_handlers.calltree_switch_handler = with_std_filter(calltree_handlers.calltree_switch_handler)

require("litee.calltree").setup({
	icon_set = "nerd",
	icon_set_custom = calltree_icons,
	-- litee maps arrow keys to resizing the panel by default; keep normal movement instead.
	map_resize_keys = false,
	keymaps = {
		expand = "l",
		collapse = "h",
		toggle = "<Tab>",
		collapse_all = "H",
	},
})

require("litee.symboltree").setup({
	icon_set = "nerd",
	icon_set_custom = calltree_icons,
	on_open = "panel",
	-- litee maps arrow keys to resizing the panel by default; keep normal movement instead.
	map_resize_keys = false,
	keymaps = {
		expand = "l",
		collapse = "h",
		collapse_all = "H",
		hide = "<C-[>",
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

-- litee.lib.highlights.auto does not validate buffer/range bounds and only
-- looks at the passed window. Symboltree uses it for its source highlight, so
-- replace it with a bounds-aware version that tolerates the UI window being
-- passed instead of the source window.
local lib_auto_hi = require("litee.lib.highlights.auto")
local auto_hi_ns = lib_auto_hi.higlight_ns or vim.api.nvim_create_namespace("calltree-hl")
lib_auto_hi.higlight_ns = auto_hi_ns
lib_auto_hi.highlight = function(node, set, win)
	local location = node and node.location
	local uri = location and location.uri
	local target_buf = uri and buffer_for_uri(uri)
	if target_buf ~= nil and vim.api.nvim_buf_is_valid(target_buf) then
		vim.api.nvim_buf_clear_namespace(target_buf, auto_hi_ns, 0, -1)
	end
	if not set or target_buf == nil or not vim.api.nvim_buf_is_valid(target_buf) then
		return
	end

	local range = location.range
	local sr, sc, er, ec = clamp_range(target_buf, range)
	if sr == nil then
		return
	end
	if er ~= sr then
		local start_line = vim.api.nvim_buf_get_lines(target_buf, sr, sr + 1, false)[1] or ""
		ec = #start_line
	end
	vim.api.nvim_buf_add_highlight(
		target_buf,
		auto_hi_ns,
		lib_hi.hls.SymbolJumpHL,
		sr,
		sc,
		ec
	)

	local source_win = win
	if
		source_win == nil
		or not vim.api.nvim_win_is_valid(source_win)
		or vim.api.nvim_win_get_buf(source_win) ~= target_buf
	then
		source_win = nil
		for _, w in ipairs(vim.api.nvim_list_wins()) do
			if vim.api.nvim_win_get_buf(w) == target_buf then
				source_win = w
				break
			end
		end
	end
	if source_win ~= nil then
		vim.api.nvim_win_set_cursor(source_win, { sr + 1, 0 })
	end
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

-- Re-apply litee tree highlights after each colorscheme change; otherwise
-- colorschemes wipe the LT* groups that litee sets up during startup.
local function apply_calltree_theme()
	local ok, palette = pcall(function()
		return require("catppuccin.palettes").get_palette()
	end)
	local p = ok and palette or {
		base = "#1e1e2e",
		mantle = "#181825",
		surface0 = "#313244",
		surface1 = "#45475a",
		surface2 = "#585b70",
		overlay2 = "#9399b2",
		text = "#cdd6f4",
		lavender = "#b4befe",
		blue = "#89b4fa",
		sky = "#89dceb",
		teal = "#94e2d5",
		green = "#a6e3a1",
		yellow = "#f9e2af",
		peach = "#fab387",
		mauve = "#cba6f7",
		pink = "#f5c2e7",
	}
	local function hl(name, opts)
		vim.api.nvim_set_hl(0, name, opts)
	end
	hl("NormalSB", { fg = p.text, bg = p.mantle })
	hl("LTNormalSB", { fg = p.text, bg = p.mantle })
	hl("CalltreeCursorLine", { bg = p.surface0 })
	hl("CalltreeEndOfBuffer", { fg = p.mantle, bg = p.mantle })
	hl("CalltreeBorder", { fg = p.surface1, bg = p.mantle })
	hl("CalltreeBar", { fg = p.lavender, bg = p.mantle, bold = true })
	hl("LTSymbol", { fg = p.text })
	hl("LTSymbolDetail", { fg = p.overlay2, italic = true })
	hl("LTSymbolJump", { fg = p.base, bg = p.blue, bold = true })
	hl("LTSymbolJumpRefs", { fg = p.base, bg = p.peach, bold = true })
	hl("LTIndentGuide", { fg = p.surface2 })
	hl("LTExpandedGuide", { fg = p.mauve })
	hl("LTCollapsedGuide", { fg = p.blue })
	hl("LTFunction", { fg = p.mauve })
	hl("LTMethod", { fg = p.mauve })
	hl("LTConstructor", { fg = p.mauve })
	hl("LTField", { fg = p.blue })
	hl("LTProperty", { fg = p.blue })
	hl("LTConstant", { fg = p.peach })
	hl("LTBoolean", { fg = p.peach })
	hl("LTNumber", { fg = p.peach })
	hl("LTString", { fg = p.green })
	hl("LTType", { fg = p.yellow })
	hl("LTClass", { fg = p.yellow })
	hl("LTStruct", { fg = p.yellow })
	hl("LTInterface", { fg = p.yellow })
	hl("LTEnum", { fg = p.yellow })
	hl("LTEnumMember", { fg = p.peach })
	hl("LTNamespace", { fg = p.teal })
	hl("LTModule", { fg = p.teal })
	hl("LTPackage", { fg = p.teal })
	hl("LTParameter", { fg = p.pink })
	hl("LTParameterReference", { fg = p.pink })
	hl("LTURI", { fg = p.overlay2 })
	hl("LTOperator", { fg = p.sky })
	hl("LTKeyword", { fg = p.sky })
	hl("LTComment", { fg = p.overlay2, italic = true })
	hl("LTMultiComment", { fg = p.overlay2, italic = true })
end

apply_calltree_theme()
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("kickstart-calltree-theme", { clear = true }),
	callback = apply_calltree_theme,
})

local litee_window_titles = {
	calltree = "Call Hierarchy",
	symboltree = "Symbol Tree",
}

local function apply_calltree_window_style(win, buf)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end
	if vim.api.nvim_win_get_buf(win) ~= buf then
		return
	end
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	local title = litee_window_titles[vim.bo[buf].filetype]
	if title == nil then
		return
	end
	local wo = vim.wo[win]
	wo.number = false
	wo.relativenumber = false
	wo.signcolumn = "no"
	wo.foldcolumn = "0"
	wo.statuscolumn = ""
	wo.wrap = false
	wo.list = false
	wo.spell = false
	wo.colorcolumn = ""
	wo.cursorcolumn = false
	wo.cursorline = true
	wo.winhighlight = table.concat({
		"Normal:NormalSB",
		"CursorLine:CalltreeCursorLine",
		"EndOfBuffer:CalltreeEndOfBuffer",
		"WinSeparator:CalltreeBorder",
		"VertSplit:CalltreeBorder",
		"SignColumn:NormalSB",
		"FoldColumn:NormalSB",
		"ColorColumn:NormalSB",
		"CursorColumn:NormalSB",
		"StatusColumn:NormalSB",
	}, ",")
	local is_float = vim.api.nvim_win_get_config(win).relative ~= ""
	wo.winbar = is_float and "" or ("%#CalltreeBar#  " .. title .. " %*")
end

local function style_calltree_window(ev)
	local buf = ev and ev.buf or vim.api.nvim_get_current_buf()
	local win = vim.api.nvim_get_current_win()
	apply_calltree_window_style(win, buf)
	-- litee sets its own window options right after BufWinEnter; re-apply once
	-- the panel setup has finished so our winhighlight/window options stick.
	vim.schedule(function()
		apply_calltree_window_style(win, buf)
	end)
end

vim.api.nvim_create_autocmd({ "BufWinEnter", "BufEnter", "WinEnter" }, {
	group = vim.api.nvim_create_augroup("kickstart-calltree-window", { clear = true }),
	callback = style_calltree_window,
})

vim.keymap.set("n", "<leader>cI", vim.lsp.buf.incoming_calls, { desc = "Incoming calls (litee tree)" })
vim.keymap.set("n", "<leader>cO", vim.lsp.buf.outgoing_calls, { desc = "Outgoing calls (litee tree)" })
vim.keymap.set("n", "<leader>cS", vim.lsp.buf.document_symbol, { desc = "Document symbols (litee tree)" })
