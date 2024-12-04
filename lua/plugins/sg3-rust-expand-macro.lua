local function iter_lines(s)
  if s:sub(-1) ~= "\n" then s = s .. "\n" end
  return s:gmatch "(.-)\n"
end
local function make_buffer_lines(name, expansion)
  local lines = {}
  local header = "// Recursive expansion of the " .. name .. " macro"
  table.insert(lines, header)
  table.insert(lines, "// " .. string.rep("=", string.len(header) - 3))
  table.insert(lines, "")

  for line in iter_lines(expansion) do
    table.insert(lines, line)
  end

  return lines
end

local expansion_buf_id = nil
local function rustExpandMacro(responses)
  if responses == nil or responses[1] == nil or responses[1].result == nil then
    vim.notify("No macro expansion available", vim.log.levels.WARN)
  end

  local name = responses[1].result.name
  local expansion = responses[1].result.expansion

  -- vim.print(make_buffer_lines(name, expansion))

  -- if there already is an expansion buffer open, delete it first
  if expansion_buf_id ~= nil then vim.api.nvim_buf_delete(expansion_buf_id, { force = true }) end

  -- create new buffer for macro expansion
  expansion_buf_id = vim.api.nvim_create_buf(false, true)

  -- set the contents of the buffer and it's type for syntax highlighting
  vim.api.nvim_buf_set_lines(expansion_buf_id, 0, 0, false, make_buffer_lines(name, expansion))
  vim.api.nvim_set_option_value("filetype", "rust", { buf = expansion_buf_id })

  -- create new window for macro expansion
  vim.cmd "vsplit"
  local win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(win, expansion_buf_id)
  vim.api.nvim_win_set_cursor(win, { 1, 0 })
end

local function handler()
  vim.lsp.buf_request_all(0, "rust-analyzer/expandMacro", vim.lsp.util.make_position_params(), rustExpandMacro)
end

-- vim.api.nvim_set_keymap("n", "<C-M>", ":RustExpandMacro<CR>", { desc = "Rust-Analyzer expand macro in new split" })

return {
  {
    "AstroNvim/astrocore",
    ---@type AstroCoreOpts
    opts = {
      mappings = {
        n = {
          ["<C-M>"] = {
            handler,
          },
        },
      },
    },
  },
  -- {
  --   "AstroNvim/astrolsp",
  --   opts = {
  --     commands = {
  --       RustExpandMacro = {
  --         handler,
  --       },
  --     },
  --   },
  -- },
}
