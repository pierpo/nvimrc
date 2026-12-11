return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "saghen/blink.cmp",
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

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
        callback = function(args)
          local bufnr = args.buf

          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
          end

          -- <C-]> also goes to the definition: Neovim sets 'tagfunc' to the LSP
          map("n", "gd", vim.lsp.buf.definition, "LSP definition")
          map("n", "gD", vim.lsp.buf.implementation, "LSP implementation")
          map("n", "gy", vim.lsp.buf.type_definition, "LSP type definition")
          map("n", "<leader>i", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = bufnr }, { bufnr = bufnr })
          end, "Toggle inlay hints")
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
          map("n", "<leader>a", function()
            require("telescope.builtin").diagnostics { bufnr = 0 }
          end, "Buffer diagnostics")
          map("n", "<leader>s", function()
            require("telescope.builtin").lsp_dynamic_workspace_symbols()
          end, "Workspace symbols")
        end,
      })

      -- Completion capabilities: blink.cmp sets them for every vim.lsp.config server
      -- itself (its plugin/ file); typescript-tools, set up separately, needs them passed.
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- Server-specific settings (defaults come from nvim-lspconfig's lsp/*.lua)

      -- Grammar / spelling checker: in Markdown only (by default it also checks code comments)
      vim.lsp.config("harper_ls", { filetypes = { "markdown" } })

      -- eslint: vscode-eslint-language-server, attaches only when the project has an ESLint config
      vim.lsp.enable {
        "lua_ls",
        "gdscript",
        "flow",
        "clangd",
        "rust_analyzer",
        "kotlin_lsp", -- JetBrains' official server
        "harper_ls",
        "eslint",
      }

      -- TypeScript / JavaScript: typescript-tools instead of ts_ls
      require("typescript-tools").setup {
        capabilities = capabilities,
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

  -- Installs LSP servers / DAP adapters / formatters, and puts them on $PATH
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    opts = {},
    config = function(_, opts)
      require("mason").setup(opts)

      -- Mason package -> its executable. Installed when the executable is missing
      -- (neither from Mason nor from the system, e.g. Xcode's clangd).
      -- Not from Mason: typescript-tools (project's typescript), flow (project's
      -- flow-bin), gdscript (Godot editor).
      local PACKAGES = {
        ["lua-language-server"] = "lua-language-server",
        ["clangd"] = "clangd",
        ["rust-analyzer"] = "rust-analyzer",
        ["kotlin-lsp"] = "intellij-server",
        ["harper-ls"] = "harper-ls",
        ["eslint-lsp"] = "vscode-eslint-language-server",
        ["js-debug-adapter"] = "js-debug-adapter",
        ["stylua"] = "stylua",
        ["prettierd"] = "prettierd",
        ["oxfmt"] = "oxfmt",
      }

      local registry = require "mason-registry"
      registry.refresh(vim.schedule_wrap(function()
        for name, executable in pairs(PACKAGES) do
          local ok, pkg = pcall(registry.get_package, name)
          if ok and vim.fn.executable(executable) == 0 and not pkg:is_installed() then
            vim.notify(("Mason: installing %s"):format(name))
            pkg:install()
          end
        end
      end))
    end,
  },
}
