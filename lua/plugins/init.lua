-- Plugins are managed by Neovim's built-in vim.pack (0.12+).
-- Add plugin sources here; they are installed on next start.
-- Update with :lua vim.pack.update()
vim.pack.add({
    -- "https://github.com/nvim-treesitter/nvim-treesitter",
    -- Server configs for vim.lsp.enable (e.g. roslyn_ls, which needs
    -- custom handlers to load solutions and projects)
    "https://github.com/neovim/nvim-lspconfig",
    -- Debug Adapter Protocol client
    "https://github.com/mfussenegger/nvim-dap",
})

-- Per-plugin setup lives in lua/plugins/<name>.lua
require("plugins.dap")
