return {
  -- Loaded on its commands; rhubarb adds :GBrowse for GitHub
  {
    "tpope/vim-fugitive",
    dependencies = { "tpope/vim-rhubarb" },
    cmd = {
      "G",
      "Git",
      "Gedit",
      "Gsplit",
      "Gvsplit",
      "Gtabedit",
      "Gdiffsplit",
      "Gvdiffsplit",
      "Ghdiffsplit",
      "Gread",
      "Gwrite",
      "Ggrep",
      "Glgrep",
      "Gclog",
      "Gllog",
      "GMove",
      "GRename",
      "GDelete",
      "GRemove",
      "GUnlink",
      "GBrowse",
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gs = require "gitsigns"

        local function map(mode, lhs, rhs, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, lhs, rhs, opts)
        end

        -- ]c / [c: next/previous hunk, or the native diff motion in diff mode
        map("n", "]c", function()
          if vim.wo.diff then
            vim.cmd.normal { "]c", bang = true }
          else
            gs.nav_hunk "next"
          end
        end, { desc = "Next hunk" })

        map("n", "[c", function()
          if vim.wo.diff then
            vim.cmd.normal { "[c", bang = true }
          else
            gs.nav_hunk "prev"
          end
        end, { desc = "Previous hunk" })

        map({ "o", "x" }, "ih", gs.select_hunk, { desc = "Hunk" })
      end,
    },
  },

  { "akinsho/git-conflict.nvim", event = { "BufReadPre", "BufNewFile" }, opts = {} },
}
