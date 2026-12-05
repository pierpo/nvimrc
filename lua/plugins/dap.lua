return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      "nvim-telescope/telescope-dap.nvim",
    },
    keys = {
      {
        "<leader>db",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "DAP toggle breakpoint",
      },
      {
        "<leader>dk",
        function()
          require("dapui").eval()
        end,
        mode = { "n", "v" },
        desc = "DAP eval",
      },
      {
        "<leader>du",
        function()
          require("dapui").toggle()
        end,
        desc = "DAP toggle UI",
      },
      {
        "<F8>",
        function()
          require("dap").continue()
        end,
        desc = "DAP continue",
      },
      {
        "<F10>",
        function()
          require("dap").step_over()
        end,
        desc = "DAP step over",
      },
      {
        "<F11>",
        function()
          require("dap").step_into()
        end,
        desc = "DAP step into",
      },
      {
        "<F12>",
        function()
          require("dap").step_out()
        end,
        desc = "DAP step out",
      },
    },
    config = function()
      local dap = require "dap"
      require("dapui").setup()
      require("telescope").load_extension "dap"

      -- vscode-js-debug, installed with `:MasonInstall js-debug-adapter`
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = {
          command = vim.fn.exepath "js-debug-adapter" ~= "" and "js-debug-adapter"
            or vim.fn.stdpath "data" .. "/mason/bin/js-debug-adapter",
          args = { "${port}" },
        },
      }

      local js_configurations = {
        {
          name = "Attach (node --inspect, port 9229)",
          type = "pwa-node",
          request = "attach",
          port = 9229,
          cwd = "${workspaceFolder}",
          sourceMaps = true,
        },
        {
          name = "Pick a node process to attach",
          type = "pwa-node",
          request = "attach",
          processId = require("dap.utils").pick_process,
          cwd = "${workspaceFolder}",
          sourceMaps = true,
        },
        {
          name = "Launch current file",
          type = "pwa-node",
          request = "launch",
          program = "${file}",
          cwd = "${workspaceFolder}",
          sourceMaps = true,
        },
      }

      for _, ft in ipairs { "javascript", "javascriptreact", "typescript", "typescriptreact" } do
        dap.configurations[ft] = js_configurations
      end

      vim.fn.sign_define("DapStopped", { text = "🟢", texthl = "", linehl = "", numhl = "" })
      vim.fn.sign_define("DapBreakpoint", { text = "⭕️", texthl = "", linehl = "", numhl = "" })
      vim.fn.sign_define("DapBreakpointRejected", { text = "⛔️", texthl = "", linehl = "", numhl = "" })
    end,
  },
}
