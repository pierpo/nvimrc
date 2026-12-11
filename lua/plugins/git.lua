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

        map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage/unstage hunk" })
        map("n", "<leader>hr", gs.reset_hunk, { desc = "Reset hunk" })
        map("x", "<leader>hs", function()
          gs.stage_hunk { vim.fn.line ".", vim.fn.line "v" }
        end, { desc = "Stage selected lines" })
        map("x", "<leader>hr", function()
          gs.reset_hunk { vim.fn.line ".", vim.fn.line "v" }
        end, { desc = "Reset selected lines" })
        map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })
        map("n", "<leader>hb", function()
          gs.blame_line { full = true }
        end, { desc = "Blame line" })
      end,
    },
  },

  { "akinsho/git-conflict.nvim", event = { "BufReadPre", "BufNewFile" }, opts = {} },
}
