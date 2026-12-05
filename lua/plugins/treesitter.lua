-- nvim-treesitter (branch `main`): only installs parsers/queries. Highlighting is
-- started by Neovim itself via `vim.treesitter.start()`. Requires a recent `tree-sitter` CLI.
-- Incremental selection is built into Neovim 0.12: `an` / `in` / `]n` / `[n` in visual mode.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- does not support lazy-loading
    build = ":TSUpdate",
    dependencies = {
      "JoosepAlviste/nvim-ts-context-commentstring",
      "windwp/nvim-ts-autotag",
    },
    config = function()
      local parsers = {
        "bash",
        "c",
        "cpp",
        "css",
        "diff",
        "dockerfile",
        "gdscript",
        "gitcommit",
        "html",
        "javascript",
        "jsdoc",
        "json",
        "kotlin",
        "lua",
        "make",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "regex",
        "ruby",
        "rust",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "yaml",
      }

      require("nvim-treesitter").install(parsers)

      local MAX_CHARS = 500000

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
        callback = function(args)
          local buf = args.buf
          local char_count = vim.api.nvim_buf_get_offset(buf, vim.api.nvim_buf_line_count(buf))
          if char_count > MAX_CHARS then
            return
          end
          -- Fails silently when no parser exists for this filetype
          if not pcall(vim.treesitter.start, buf) then
            return
          end
          -- Treesitter indentation, for languages with an indents query (else the
          -- filetype's own indent script stays)
          local lang = vim.treesitter.language.get_lang(args.match)
          if lang and vim.treesitter.query.get(lang, "indents") then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      -- Context-aware commentstring (JSX, embedded languages) for native `gc` commenting
      require("ts_context_commentstring").setup { enable_autocmd = false }
      local get_option = vim.filetype.get_option
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.filetype.get_option = function(filetype, option)
        return option == "commentstring" and require("ts_context_commentstring.internal").calculate_commentstring()
          or get_option(filetype, option)
      end

      require("nvim-ts-autotag").setup()
    end,
  },
}
