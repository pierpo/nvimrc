return {
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    keys = {
      { "<C-p>", "<cmd>Telescope find_files hidden=true<CR>", desc = "Find files" },
      { "π", "<cmd>Telescope find_files hidden=true no_ignore=true<CR>", desc = "Find files (all)" }, -- Alt+P
      { "<leader>;", "<cmd>Telescope buffers<CR>", desc = "Buffers" },
      { "<leader>gt", "<cmd>Telescope live_grep<CR>", desc = "Live grep" },
    },
    config = function()
      local telescope = require "telescope"
      telescope.setup {}
      telescope.load_extension "fzf"
    end,
  },
}
