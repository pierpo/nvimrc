return {
  -- File explorer (replaces netrw), not lazy-loaded on purpose
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "nvim-mini/mini.icons" },
    keys = {
      { "-", "<cmd>Oil<CR>", desc = "Open parent directory" },
    },
    opts = {},
  },

  -- Utilities
  { "AndrewRadev/switch.vim", cmd = { "Switch", "SwitchReverse", "SwitchExtend" }, keys = { "gs" } },
  "romainl/vim-qf",
  "arp242/jumpy.vim",

  -- tpope
  "tpope/vim-repeat",
  "tpope/vim-eunuch",
  "tpope/vim-abolish",

  -- Text objects
  {
    "Julian/vim-textobj-variable-segment",
    dependencies = { "kana/vim-textobj-user" },
  },
  -- Queries for the function/class text objects below, and ]f / [f motions
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    keys = {
      {
        "]f",
        function()
          require("nvim-treesitter-textobjects.move").goto_next_start("@function.outer", "textobjects")
        end,
        mode = { "n", "x", "o" },
        desc = "Next function",
      },
      {
        "[f",
        function()
          require("nvim-treesitter-textobjects.move").goto_previous_start("@function.outer", "textobjects")
        end,
        mode = { "n", "x", "o" },
        desc = "Previous function",
      },
    },
    opts = { move = { set_jumps = true } },
  },

  -- ii/ai (indent) and il/al (line), as vim-indent-object / vim-textobj-line had them;
  -- if/af (function definition), ic/ac (class), iF/aF (function call)
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    dependencies = { "nvim-mini/mini.extra", "nvim-treesitter/nvim-treesitter-textobjects" },
    opts = function()
      local ai = require "mini.ai"
      local spec = require("mini.extra").gen_ai_spec
      return {
        custom_textobjects = {
          i = spec.indent(),
          l = spec.line(),
          f = ai.gen_spec.treesitter { a = "@function.outer", i = "@function.inner" },
          c = ai.gen_spec.treesitter { a = "@class.outer", i = "@class.inner" },
          F = ai.gen_spec.function_call(),
        },
        -- Default around_last/inside_last (al/il) would shadow the line object
        mappings = { around_last = "aN", inside_last = "iN" },
        n_lines = 100,
      }
    end,
  },

  -- Same mappings as vim-surround: ys{motion}, yss, ds, cs, S (visual)
  {
    "nvim-mini/mini.surround",
    keys = {
      { "ys", desc = "Add surrounding" },
      { "yss", "ys_", remap = true, desc = "Surround line" },
      { "ds", desc = "Delete surrounding" },
      { "cs", desc = "Replace surrounding" },
      { "S", mode = "x", desc = "Add surrounding" },
    },
    opts = {
      mappings = {
        add = "ys",
        delete = "ds",
        replace = "cs",
        add_visual = "S",
        find = "",
        find_left = "",
        highlight = "",
        update_n_lines = "",
      },
    },
  },

  -- Replaces tabular: gl{motion}{char} aligns, gL previews
  {
    "nvim-mini/mini.align",
    keys = {
      { "gl", mode = { "n", "x" }, desc = "Align" },
      { "gL", mode = { "n", "x" }, desc = "Align with preview" },
    },
    opts = { mappings = { start = "gl", start_with_preview = "gL" } },
  },

  -- Treesitter-based smart join/split (gS / gJ, like splitjoin.vim)
  {
    "Wansmer/treesj",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    keys = {
      { "gS", "<cmd>TSJSplit<CR>", desc = "Split node" },
      { "gJ", "<cmd>TSJJoin<CR>", desc = "Join node" },
    },
    opts = { use_default_keymaps = false, max_join_length = 1000 },
  },

  {
    "hedyhli/outline.nvim",
    cmd = { "Outline", "OutlineOpen" },
    keys = {
      { "<leader>o", "<cmd>Outline<CR>", desc = "Toggle outline" },
    },
    opts = {},
  },
}
