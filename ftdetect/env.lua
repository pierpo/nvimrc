-- Neovim detects `.env` and `.env.*` as the `env` filetype; do the same for `env.local`,
-- `env.example`… The lowest priority makes it a fallback: `env.ts`, `env.js`… keep their own filetype.
vim.filetype.add {
  pattern = {
    ["env%..*"] = { "env", { priority = -math.huge } },
  },
}
