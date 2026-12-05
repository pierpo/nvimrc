local dap = require "dap"
local dapui = require "dapui"

dapui.setup()
require("telescope").load_extension "dap"

vim.keymap.set({ "n", "v" }, "<leader>dk", dapui.eval, { desc = "DAP eval" })
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "DAP toggle breakpoint" })
vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "DAP toggle UI" })
vim.keymap.set("n", "<F8>", dap.continue, { desc = "DAP continue" })
vim.keymap.set("n", "<F10>", dap.step_over, { desc = "DAP step over" })
vim.keymap.set("n", "<F11>", dap.step_into, { desc = "DAP step into" })
vim.keymap.set("n", "<F12>", dap.step_out, { desc = "DAP step out" })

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
