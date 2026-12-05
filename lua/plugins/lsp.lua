return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "hrsh7th/cmp-nvim-lsp",
      { "pmizio/typescript-tools.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
      "dmmulroy/ts-error-translator.nvim",
      { "nvimtools/none-ls.nvim", dependencies = { "nvim-lua/plenary.nvim", "nvimtools/none-ls-extras.nvim" } },
    },
    config = function()
      -- Neovim's default LSP mappings (grn, gra, grr, gri, grt, grx) would make `gr`
      -- wait for 'timeoutlen'; this config has its own mappings below.
      for _, lhs in ipairs { "grn", "gra", "grr", "gri", "grt", "grx" } do
        pcall(vim.keymap.del, "n", lhs)
      end
      pcall(vim.keymap.del, "x", "gra")

      local FLOAT = { border = "double" }

      local ESLINT_CONFIGS = {
        "eslint.config.js",
        "eslint.config.mjs",
        "eslint.config.cjs",
        "eslint.config.ts",
        "eslint.config.mts",
        "eslint.config.cts",
        ".eslintrc",
        ".eslintrc.js",
        ".eslintrc.cjs",
        ".eslintrc.json",
        ".eslintrc.yml",
        ".eslintrc.yaml",
      }

      --- Whether an ESLint config exists in the buffer's directory or above
      local function has_eslint_config(bufnr)
        return vim.fs.root(bufnr, ESLINT_CONFIGS) ~= nil
      end

      --- Format with eslint_d (none-ls) alone when the project has an ESLint config,
      --- otherwise with the language servers (typescript-tools, lua_ls…).
      local function format(bufnr)
        local null_ls_can_format =
          vim.iter(vim.lsp.get_clients { bufnr = bufnr, method = "textDocument/formatting" }):any(
            function(c)
              return c.name == "null-ls"
            end
          )
        local use_eslint = null_ls_can_format and has_eslint_config(bufnr)
        vim.lsp.buf.format {
          bufnr = bufnr,
          -- tsserver can take a few seconds to answer while it loads the project
          timeout_ms = 5000,
          filter = function(c)
            return (c.name == "null-ls") == use_eslint
          end,
        }
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
        callback = function(args)
          local bufnr = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)

          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
          end

          map("n", "gd", vim.lsp.buf.declaration, "LSP declaration")
          map("n", "<c-]>", vim.lsp.buf.definition, "LSP definition")
          map("n", "K", function()
            vim.lsp.buf.hover(FLOAT)
          end, "LSP hover")
          map("n", "gD", vim.lsp.buf.implementation, "LSP implementation")
          map("n", "<c-e>", function()
            vim.lsp.buf.signature_help(FLOAT)
          end, "LSP signature help")
          map("n", "1gD", vim.lsp.buf.type_definition, "LSP type definition")
          map("n", "gr", vim.lsp.buf.references, "LSP references")
          map("n", "gR", vim.lsp.buf.rename, "LSP rename")
          map("n", "]g", function()
            vim.diagnostic.jump { count = 1, float = FLOAT }
          end, "Next diagnostic")
          map("n", "[g", function()
            vim.diagnostic.jump { count = -1, float = FLOAT }
          end, "Previous diagnostic")
          map("n", "gA", vim.lsp.buf.code_action, "LSP code action")
          map("v", "ga", function()
            vim.lsp.buf.code_action { context = { only = { "quickfix", "refactor" }, diagnostics = {} } }
          end, "LSP code action (range)")
          map("n", "<space>a", function()
            require("telescope.builtin").diagnostics { bufnr = 0 }
          end, "Buffer diagnostics")
          map("n", "<space>s", function()
            require("telescope.builtin").lsp_dynamic_workspace_symbols()
          end, "Workspace symbols")

          -- Format on save, once per buffer whatever the number of attached clients
          if client and client:supports_method("textDocument/formatting", bufnr) then
            vim.api.nvim_create_autocmd("BufWritePre", {
              group = vim.api.nvim_create_augroup("UserLspFormat" .. bufnr, { clear = true }),
              buffer = bufnr,
              callback = function()
                format(bufnr)
              end,
            })
          end
        end,
      })

      -- Completion capabilities from nvim-cmp for every server
      vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

      -- Server-specific settings (defaults come from nvim-lspconfig's lsp/*.lua)
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
          },
        },
      })

      vim.lsp.config("kotlin_language_server", {
        root_markers = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", ".git" },
      })

      -- prosemd-lsp (Markdown prose linter) is not shipped by nvim-lspconfig
      vim.lsp.config("prosemd", {
        cmd = { "prosemd-lsp", "--stdio" },
        filetypes = { "markdown" },
        root_markers = { ".git" },
      })

      vim.lsp.enable { "lua_ls", "gdscript", "flow", "clangd", "rust_analyzer", "kotlin_language_server", "prosemd" }

      -- TypeScript / JavaScript: typescript-tools instead of ts_ls
      require("typescript-tools").setup {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      }
      require("ts-error-translator").setup()

      -- ESLint through eslint_d (diagnostics, code actions, formatting)
      local null_ls = require "null-ls"
      -- Only run eslint_d in projects that have an ESLint config
      local function eslint(source)
        return source.with {
          runtime_condition = function(params)
            return has_eslint_config(params.bufnr)
          end,
        }
      end
      null_ls.setup {
        sources = {
          eslint(require "none-ls.diagnostics.eslint_d"),
          eslint(require "none-ls.code_actions.eslint_d"),
          eslint(require "none-ls.formatting.eslint_d"),
        },
      }
    end,
  },

  -- Installs LSP servers / DAP adapters, and puts them on $PATH
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {},
  },
}
