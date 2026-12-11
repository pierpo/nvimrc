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
  -- ii/ai (indent) and il/al (line), as vim-indent-object / vim-textobj-line had them
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    dependencies = { "nvim-mini/mini.extra" },
    opts = function()
      local spec = require("mini.extra").gen_ai_spec
      return {
        custom_textobjects = { i = spec.indent(), l = spec.line() },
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
