local group = vim.api.nvim_create_augroup("vimrc", { clear = true })

-- Close preview window on completion
vim.api.nvim_create_autocmd("CompleteDone", {
  group = group,
  command = "silent! pclose!",
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank { higroup = "IncSearch", timeout = 700 }
  end,
})
