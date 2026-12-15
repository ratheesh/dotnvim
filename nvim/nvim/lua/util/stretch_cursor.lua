

local M = {}

local ns = vim.api.nvim_create_namespace("stretch-cursor")
local hl_group = "SretchCursor"
local stretch_modes = { n = true, v = true, V = true, ["\22"] = true }

if vim.g.stretch_cursor == nil then
  vim.g.stretch_cursor = true
end

local function define_hl()
  vim.api.nvim_set_hl(0, hl_group, { link = "Cursor", default = true })
end

function M.clear(buf)
  vim.api.nvim_buf_clear_namespace(buf or 0, ns, 0, -1)
end

function M.update()
  local buf = vim.api.nvim_get_current_buf()
  M.clear(buf)

  if not vim.g.stretch_cursor or not stretch_modes[vim.api.nvim_get_mode().mode:sub(1, 1)] then
    return
  end

  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local char = vim.fn.matchstr(line:sub(col + 1), "^.")
  if char == "" then
    return
  end

  -- Display column where the char starts; virtcol of the previous bytes is its end column
  local start_vcol = col > 0 and vim.fn.virtcol({ row, col }) or 0
  local width = vim.fn.strdisplaywidth(char, start_vcol)
  if width <=1 then
    return
  end

  vim.api.nvim_buf_set_extmark(buf, ns, row - 1, col, {
  end_col = col + #char,
  hl_group = hl_group,
  priority = 200,
  })
end

function M.setup()
  define_hl()
  vim.api.nvim_create_autocmd("ColorScheme", { callback = define_hl })

  local group = vim.api.nvim_create_augroup("stretch_cursor", { clear = true })
  vim.api.nvim_create_autocmd({ "CursorMoved", "ModeChanged", "BufEnter", "WinEnter", "TextChanged" }, {
    group = group,
    callback = M.update,
  })

  vim.api.nvim_create_user_command("StretchCursorToggle", function()
    vim.g.stretch_cursor = not vim.g.stretch_cursor
    M.update()
    vim.notify("Stretch cursor " .. (vim.g.stretch_cursor and "enabled" or "disabled"))
  end, { desc = "Toggle strecthed cursor over wide characters" })
end


return M
