return {
  -- Colorschemes: tokyonight is the default, the others load on `:colorscheme`
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup {
        on_colors = function(colors)
          colors.border = colors.blue
        end,
      }
      vim.cmd.colorscheme "tokyonight"
    end,
  },
  { "catppuccin/nvim", name = "catppuccin", lazy = true },
  { "projekt0n/github-nvim-theme", lazy = true },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "tokyonight",
        section_separators = { left = "", right = "" },
        component_separators = { left = "", right = "" },
        icons_enabled = true,
        globalstatus = true,
      },
      sections = {
        lualine_a = { { "mode", upper = true } },
        lualine_b = { { "branch", icon = "" } },
        lualine_c = { { "filename", file_status = true }, { "diagnostics", sources = { "nvim_diagnostic" } } },
        lualine_x = { "encoding", "fileformat", "filetype" },
        lualine_y = { "progress", "diff" },
        lualine_z = { "location" },
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { "filename" },
        lualine_x = { "location" },
        lualine_y = {},
        lualine_z = {},
      },
    },
  },

  {
    "rcarriga/nvim-notify",
    lazy = true,
    keys = {
      {
        "<C-_>",
        function()
          require("notify").dismiss()
        end,
        desc = "Dismiss notifications",
      },
    },
    opts = {
      stages = "static",
      background_colour = "FloatShadow",
      timeout = 3000,
    },
  },

  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    opts = {
      presets = {
        lsp_doc_border = true,
      },
      -- Signature help is blink.cmp's (completion.lua)
      lsp = { signature = { enabled = false } },
      routes = {
        -- Macro recording as a notification; the other modes are in lualine
        {
          view = "notify",
          filter = { event = "msg_showmode", find = "recording" },
        },
        {
          filter = { event = "msg_showmode" },
          opts = { skip = true },
        },
      },
    },
  },

  { "catgoose/nvim-colorizer.lua", event = { "BufReadPost", "BufNewFile" }, opts = {} },

  -- Icons, also for plugins that require nvim-web-devicons (lualine, telescope…)
  {
    "echasnovski/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
}
