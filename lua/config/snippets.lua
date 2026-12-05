require("luasnip.loaders.from_snipmate").load()

vim.api.nvim_create_user_command("LuaSnippetEdit", function()
  local filetype = vim.bo.filetype
  local snippet_file = vim.fn.stdpath "config" .. "/snippets/" .. filetype .. ".snippets"
  vim.cmd.edit(vim.fn.fnameescape(snippet_file))
end, { nargs = 0 })
