return {
  -- File explorer (replaces netrw), not lazy-loaded on purpose
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = { "echasnovski/mini.icons" },
    keys = {
      { "-", "<cmd>Oil<CR>", desc = "Open parent directory" },
    },
    opts = {},
  },

  -- Utilities
  { "godlygeek/tabular", cmd = { "Tabularize", "AddTabularPattern", "AddTabularPipeline" } },
  { "AndrewRadev/switch.vim", cmd = { "Switch", "SwitchReverse", "SwitchExtend" }, keys = { "gs" } },
  { "AndrewRadev/sideways.vim", cmd = { "SidewaysLeft", "SidewaysRight", "SidewaysJumpLeft", "SidewaysJumpRight" } },
  "romainl/vim-qf",
  "arp242/jumpy.vim",

  -- tpope
  "tpope/vim-surround",
  "tpope/vim-repeat",
  "tpope/vim-eunuch",
  "tpope/vim-abolish",

  -- Text objects
  {
    "Julian/vim-textobj-variable-segment",
    dependencies = { "kana/vim-textobj-user" },
  },
  {
    "kana/vim-textobj-line",
    dependencies = { "kana/vim-textobj-user" },
  },
  "michaeljsmith/vim-indent-object",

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
