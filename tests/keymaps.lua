-- Exercise real key input so word deletion cannot silently close the buffer.
vim.opt.runtimepath:append(vim.fn.getcwd())
dofile("lua/config/keymaps.lua")

local function press(keys)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), "xt", false)
end

for _, key in ipairs({ "<C-BS>" }) do
  for _, case in ipairs({
    { before = "first second", after = "first " },
    { before = "first second   ", after = "first " },
    { before = "", after = "" },
  }) do
    vim.cmd("enew!")
    local buffer = vim.api.nvim_get_current_buf()
    vim.api.nvim_buf_set_lines(buffer, 0, -1, false, { case.before })
    vim.bo.modified = false
    press("A" .. key .. "<Esc>")
    assert(vim.api.nvim_get_current_buf() == buffer, key .. " closed the buffer")
    assert(vim.api.nvim_get_current_line() == case.after, key .. " did not delete the previous word")
  end
end

for _, keys in ipairs({ "<C-w>", "i<C-w><Esc>" }) do
  vim.cmd("enew!")
  local buffer = vim.api.nvim_get_current_buf()
  press(keys)
  assert(not vim.api.nvim_buf_is_loaded(buffer), keys .. " did not close the buffer")
end
print("Keymap tests passed: Ctrl+Backspace deletes words; Ctrl+W closes in Normal and Insert modes")
