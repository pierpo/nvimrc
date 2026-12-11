return {
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-telescope/telescope-ui-select.nvim",
    },
    init = function()
      -- vim.ui.select (code actions, DAP process picker…) loads Telescope, whose
      -- ui-select extension then replaces vim.ui.select
      ---@diagnostic disable-next-line: duplicate-set-field
      vim.ui.select = function(...)
        require("lazy").load { plugins = { "telescope.nvim" } }
        return vim.ui.select(...)
      end
    end,
    keys = {
      { "<C-p>", "<cmd>Telescope find_files hidden=true<CR>", desc = "Find files" },
      { "π", "<cmd>Telescope find_files hidden=true no_ignore=true<CR>", desc = "Find files (all)" }, -- Alt+P
      { "<leader>;", "<cmd>Telescope buffers<CR>", desc = "Buffers" },
      { "<leader>gt", "<cmd>Telescope live_grep<CR>", desc = "Live grep" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help tags" },
      { "<leader>fo", "<cmd>Telescope oldfiles<CR>", desc = "Recent files" },
      { "<leader>fr", "<cmd>Telescope resume<CR>", desc = "Resume last picker" },
      { "<leader>fg", "<cmd>Telescope git_status<CR>", desc = "Git status" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", desc = "Document symbols" },
    },
    config = function()
      local telescope = require "telescope"
      telescope.setup {
        -- find_files runs with hidden=true, which would otherwise list .git/
        defaults = { file_ignore_patterns = { "^%.git/" } },
        extensions = {
          ["ui-select"] = { require("telescope.themes").get_dropdown() },
        },
      }
      telescope.load_extension "fzf"
      telescope.load_extension "ui-select"
    end,
  },
}
