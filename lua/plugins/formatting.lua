local PRETTIER_FILETYPES = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "json",
  "jsonc",
  "css",
  "scss",
  "html",
  "yaml",
  "markdown",
}

return {
  -- Format on save:
  -- - prettierd / stylua when the project has their config file
  -- - then ESLint fixes when the eslint server is attached (project with an ESLint config)
  -- - otherwise, without any formatter, the language server (typescript-tools, lua_ls…)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = function()
      local formatters_by_ft = { lua = { "stylua" } }
      for _, ft in ipairs(PRETTIER_FILETYPES) do
        formatters_by_ft[ft] = { "prettierd" }
      end

      return {
        formatters_by_ft = formatters_by_ft,
        formatters = {
          prettierd = { require_cwd = true },
          stylua = { require_cwd = true },
        },
        format_on_save = function(bufnr)
          -- tsserver can take a few seconds to answer while it loads the project
          local opts = { timeout_ms = 5000, lsp_format = "fallback" }
          if #vim.lsp.get_clients { bufnr = bufnr, name = "eslint" } > 0 then
            opts.lsp_format = "last"
            opts.filter = function(client)
              return client.name == "eslint"
            end
          end
          return opts
        end,
      }
    end,
  },
}
