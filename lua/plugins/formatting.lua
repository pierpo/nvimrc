-- Filetypes formatted by oxfmt or prettierd
local WEB_FILETYPES = {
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
  -- Format after save:
  -- - oxfmt, else prettierd, else stylua: each only when the project has its config file
  -- - then ESLint fixes when the eslint server is attached (project with an ESLint config)
  -- - otherwise, without any formatter, the language server (typescript-tools, lua_ls…)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = function()
      local formatters_by_ft = { lua = { "stylua" } }
      for _, ft in ipairs(WEB_FILETYPES) do
        formatters_by_ft[ft] = { "oxfmt", "prettierd", stop_after_first = true }
      end

      return {
        formatters_by_ft = formatters_by_ft,
        formatters = {
          -- oxfmt ignores .prettierrc: only in projects configured for oxfmt. conform also
          -- treats vite.config.* as an oxfmt config (Vite+), which would catch Prettier projects.
          oxfmt = {
            require_cwd = true,
            cwd = require("conform.util").root_file {
              ".oxfmtrc.json",
              ".oxfmtrc.jsonc",
              "oxfmt.config.ts",
              "oxfmt.config.mts",
            },
          },
          prettierd = { require_cwd = true },
          stylua = { require_cwd = true },
        },
        -- Asynchronous, after the write (then written again): no freeze while tsserver
        -- loads the project. `<Leader>W` writes without formatting.
        format_after_save = function(bufnr)
          local opts = { lsp_format = "fallback" }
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
