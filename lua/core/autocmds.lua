local group = vim.api.nvim_create_augroup("vimrc", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank { higroup = "IncSearch", timeout = 700 }
  end,
})

-- Reload files changed outside Neovim (other tools, git checkout)
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermClose" }, {
  group = group,
  command = "silent! checktime",
})
