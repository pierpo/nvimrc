return {
  {
    "saghen/blink.cmp",
    version = "1.*", -- release tag: downloads the prebuilt fuzzy matcher
    event = "InsertEnter",
    dependencies = { "L3MON4D3/LuaSnip" },
    opts = function()
      local kind_icons = {}
      for kind, def in pairs(require("const.LSP_KIND").Completion) do
        kind_icons[kind] = def.icon
      end

      return {
        keymap = {
          preset = "none",
          ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
          ["<C-e>"] = { "hide", "fallback" },
          ["<CR>"] = { "accept", "fallback" },
          ["<C-y>"] = { "select_and_accept", "fallback" },
          ["<C-n>"] = { "select_next", "fallback" },
          ["<C-p>"] = { "select_prev", "fallback" },
          ["<Down>"] = { "select_next", "fallback" },
          ["<Up>"] = { "select_prev", "fallback" },
          ["<C-b>"] = { "scroll_documentation_up", "fallback" },
          ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        },

        appearance = { kind_icons = kind_icons },

        completion = {
          -- First item selected, inserted only on <CR>
          list = { selection = { preselect = true, auto_insert = false } },
          documentation = { auto_show = true },
          menu = {
            draw = {
              columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
              components = {
                kind_icon = {
                  text = function(ctx)
                    return (" %s "):format(ctx.kind_icon)
                  end,
                  highlight = function(ctx)
                    return ("BlinkCmpKind%sIcon"):format(ctx.kind)
                  end,
                },
              },
            },
          },
        },

        -- Signature help while typing a function's arguments
        signature = { enabled = true },

        -- Command-line completion stays Neovim's
        cmdline = { enabled = false },

        snippets = { preset = "luasnip" },

        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
          per_filetype = { lua = { inherit_defaults = true, "lazydev" } },
          providers = {
            lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
          },
        },
      }
    end,
    config = function(_, opts)
      require("blink.cmp").setup(opts)

      -- After setup, which defines the BlinkCmpKind* groups
      local COMPLETION_KIND = require("const.LSP_KIND").Completion
      -- Kind icon on a tinted background: the kind's color blended over the menu's
      require("sugar.highlight").colorscheme(function(h)
        local base = h.bg("BlinkCmpMenu", { "Pmenu", "NormalFloat", "Normal" })
        for kind, _ in pairs(COMPLETION_KIND) do
          local inherit = ("BlinkCmpKind%s"):format(kind)
          local fallback = { ("@%s"):format(kind:lower()), "BlinkCmpKind", "Normal" }
          local bg = h.blend(h.fg(inherit, fallback), base, 0.15)
          h.set(("%sIcon"):format(inherit), { inherit = inherit, bg = bg })
        end
      end)
    end,
  },

  -- Snippets: snipmate format, in snippets/<filetype>.snippets
  {
    "L3MON4D3/LuaSnip",
    lazy = true,
    cmd = "LuaSnippetEdit",
    config = function()
      require("luasnip.loaders.from_snipmate").lazy_load()

      vim.api.nvim_create_user_command("LuaSnippetEdit", function()
        local snippet_file = vim.fn.stdpath "config" .. "/snippets/" .. vim.bo.filetype .. ".snippets"
        vim.cmd.edit(vim.fn.fnameescape(snippet_file))
      end, { nargs = 0, desc = "Edit snippets for the current filetype" })
    end,
  },

  -- Brackets after a completed function are added by blink.cmp (auto_brackets)
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = { check_ts = true },
  },
}
