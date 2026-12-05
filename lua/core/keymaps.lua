local map = vim.keymap.set

map("n", "Y", "yg_", { silent = true })
map("v", "<", "<gv", { silent = true })
map("v", ">", ">gv", { silent = true })

-- Window navigation, also from terminal mode
for _, key in ipairs { "h", "j", "k", "l" } do
  map("n", "<C-" .. key .. ">", "<C-w>" .. key)
  map("t", "<C-" .. key .. ">", "<C-\\><C-N><C-w>" .. key)
end

map("n", "<Leader>W", "<cmd>noautocmd w<CR>", { silent = true, desc = "Write without autocmds" })

-- Grep (ripgrep, see grepprg in core/options.lua)
map("n", "<Leader>rg", ':grep! "<C-R><C-W>"<CR>', { silent = true, desc = "Grep word under cursor" })
map("n", "<Leader>grep", ':grep! -F ""<Left>', { desc = "Grep" })

-- Clear search highlight (macOS Alt+H / Alt+-)
map("n", "¬", "<cmd>nohlsearch<CR>", { silent = true })
map("n", "–", "<cmd>nohlsearch<CR>", { silent = true })
