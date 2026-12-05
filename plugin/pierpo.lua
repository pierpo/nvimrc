local command = vim.api.nvim_create_user_command

command("PPGrepNodeModules", function()
  vim.api.nvim_feedkeys(vim.keycode [[:grep! -uu -g 'node_modules/**' -F ""<Left>]], "n", false)
end, { desc = "Grep in node_modules" })

command("PPFzfNodeModules", function()
  require("telescope.builtin").find_files { cwd = "node_modules", no_ignore = true }
end, { desc = "Find files in node_modules" })

command("PPConflicts", function()
  vim.cmd.cexpr "system('git lconflicts')"
  vim.cmd.copen()
end, { desc = "Quickfix list of git conflicts" })

--- Run a test watcher on the current file in a vertical terminal split
local function watch_tests(cmd)
  vim.cmd.vsplit("term://" .. cmd .. " " .. vim.fn.fnameescape(vim.fn.expand "%:r"))
end

command("PPWatchTests", function()
  watch_tests "yarn jest --watch"
end, { desc = "Watch the current file's tests (jest)" })

command("PPWatchTestsCRA", function()
  watch_tests "yarn react-scripts test"
end, { desc = "Watch the current file's tests (create-react-app)" })

--- foo.ts -> foo.test.ts
local function test_file()
  return vim.fn.expand "%:r" .. ".test." .. vim.fn.expand "%:e"
end

command("PPOpenTest", function()
  vim.cmd.edit(vim.fn.fnameescape(test_file()))
end, { desc = "Open the current file's test" })

command("PPOpenTestSplit", function()
  vim.cmd.vsplit(vim.fn.fnameescape(test_file()))
end, { desc = "Open the current file's test in a vertical split" })

vim.keymap.set("n", "<Leader>test", "<cmd>PPOpenTest<CR>", { desc = "Open test file" })
vim.keymap.set("n", "<Leader>vtest", "<cmd>PPOpenTestSplit<CR>", { desc = "Open test file in a split" })
