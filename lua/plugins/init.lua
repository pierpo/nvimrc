-- lua/plugins/init.lua
return {
  -- lazy itself
  { "folke/lazy.nvim" },

  {
    "stevearc/oil.nvim",
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {},
    -- Optional dependencies
    dependencies = { { "echasnovski/mini.icons", opts = {} } },
    lazy = false,
  },

  -- Snippets
  "L3MON4D3/LuaSnip",
  "saadparwaiz1/cmp_luasnip",

  -- Utilities
  "godlygeek/tabular",
  "bronson/vim-trailing-whitespace",
  "AndrewRadev/switch.vim",
  "AndrewRadev/sideways.vim",
  "romainl/vim-qf",

  -- Lualine
  "nvim-lualine/lualine.nvim",

  -- tpope plugins
  "tpope/vim-surround",
  "tpope/vim-unimpaired",
  "tpope/vim-repeat",
  "tpope/vim-eunuch",
  "tpope/vim-abolish",
  "tpope/vim-fugitive",
  "tpope/vim-rhubarb",

  -- text objects
  "kana/vim-textobj-user",
  {
    "Julian/vim-textobj-variable-segment",
    dependencies = { "kana/vim-textobj-user" },
  },
  {
    "kana/vim-textobj-line",
    dependencies = { "kana/vim-textobj-user" },
  },
  "michaeljsmith/vim-indent-object",

  -- motion
  "arp242/jumpy.vim",

  -- colorschemes (alternatives are loaded on `:colorscheme`)
  { "folke/tokyonight.nvim", priority = 1000 },
  { "catppuccin/nvim", name = "catppuccin", lazy = true },
  { "projekt0n/github-nvim-theme", lazy = true },

  -- Git
  "lewis6991/gitsigns.nvim",
  "akinsho/git-conflict.nvim",

  -- treesitter
  { "nvim-treesitter/nvim-treesitter", branch = "main", build = ":TSUpdate" },

  -- LSP
  "neovim/nvim-lspconfig",
  "hrsh7th/cmp-nvim-lsp",
  "hrsh7th/cmp-nvim-lua",
  "hrsh7th/cmp-buffer",
  "hrsh7th/cmp-path",
  "hrsh7th/nvim-cmp",
  { "williamboman/mason.nvim", build = ":MasonUpdate" },

  { "pmizio/typescript-tools.nvim", dependencies = { "nvim-lua/plenary.nvim", "neovim/nvim-lspconfig" } },
  "dmmulroy/ts-error-translator.nvim",

  -- Telescope
  "nvim-lua/plenary.nvim",
  "nvim-telescope/telescope.nvim",
  { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },

  -- UI/UX
  "nvim-tree/nvim-web-devicons",
  "NvChad/nvim-colorizer.lua",
  "stevearc/dressing.nvim",
  "rcarriga/nvim-notify",

  -- Comments: native `gc`, made JSX/embedded-language aware
  "JoosepAlviste/nvim-ts-context-commentstring",

  -- DAP
  "mfussenegger/nvim-dap",
  "nvim-telescope/telescope-dap.nvim",
  "rcarriga/nvim-dap-ui",
  "nvim-neotest/nvim-nio",

  -- Autopairs
  "windwp/nvim-autopairs",
  "windwp/nvim-ts-autotag",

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

  -- Better notifications / command-line UI
  {
    "folke/noice.nvim",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
  },

  {
    "nvimtools/none-ls.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvimtools/none-ls-extras.nvim",
    },
  },

  {
    "hedyhli/outline.nvim",
    lazy = true,
    cmd = { "Outline", "OutlineOpen" },
    keys = {
      { "<leader>o", "<cmd>Outline<CR>", desc = "Toggle outline" },
    },
    opts = {},
  },
}
