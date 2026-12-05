return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "hrsh7th/cmp-nvim-lsp",
      { "pmizio/typescript-tools.nvim", dependencies = { "nvim-lua/plenary.nvim" } },
      "dmmulroy/ts-error-translator.nvim",
    },
    config = function()
      -- Neovim's default LSP mappings (grn, gra, grr, gri, grt, grx) would make `gr`
      -- wait for 'timeoutlen'; this config has its own mappings below.
      for _, lhs in ipairs { "grn", "gra", "grr", "gri", "grt", "grx" } do
        pcall(vim.keymap.del, "n", lhs)
      end
      pcall(vim.keymap.del, "x", "gra")

      --- Format with ESLint alone when it is attached (the project has an ESLint config),
      --- otherwise with the other language servers (typescript-tools, lua_ls…).
      local function format(bufnr)
        local use_eslint = #vim.lsp.get_clients { bufnr = bufnr, name = "eslint" } > 0
        vim.lsp.buf.format {
          bufnr = bufnr,
          -- tsserver can take a few seconds to answer while it loads the project
          timeout_ms = 5000,
          filter = function(c)
            return (c.name == "eslint") == use_eslint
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
          map("n", "gD", vim.lsp.buf.implementation, "LSP implementation")
          map("n", "<c-e>", vim.lsp.buf.signature_help, "LSP signature help")
          map("n", "1gD", vim.lsp.buf.type_definition, "LSP type definition")
          map("n", "gr", vim.lsp.buf.references, "LSP references")
          map("n", "gR", vim.lsp.buf.rename, "LSP rename")
          -- The message shows up below the line (virtual_lines, see core/options.lua)
          map("n", "]g", function()
            vim.diagnostic.jump { count = 1 }
          end, "Next diagnostic")
          map("n", "[g", function()
            vim.diagnostic.jump { count = -1 }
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
      vim.lsp.config("kotlin_language_server", {
        root_markers = { "settings.gradle", "settings.gradle.kts", "build.gradle", "build.gradle.kts", ".git" },
      })

      -- Grammar / spelling checker: in Markdown only (by default it also checks code comments)
      vim.lsp.config("harper_ls", { filetypes = { "markdown" } })

      -- eslint: vscode-eslint-language-server, attaches only when the project has an ESLint config
      vim.lsp.enable {
        "lua_ls",
        "gdscript",
        "flow",
        "clangd",
        "rust_analyzer",
        "kotlin_language_server",
        "harper_ls",
        "eslint",
      }

      -- TypeScript / JavaScript: typescript-tools instead of ts_ls
      require("typescript-tools").setup {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      }
      require("ts-error-translator").setup()
    end,
  },

  -- Neovim API and plugin types for lua_ls, in this config's Lua files
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  -- Installs LSP servers / DAP adapters, and puts them on $PATH
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {},
  },
}
