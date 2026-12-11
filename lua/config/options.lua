-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Python LSP selection (pyright + ruff via lang.python extra)
vim.g.lazyvim_python_lsp = "pyright"

-- Persistent undo (required for undotree cross-session history)
vim.o.undofile = true
vim.o.undodir = vim.fn.stdpath("data") .. "/undo"

vim.o.wrap = false

-- Disable whole line highlight (reduces noise and fixes color conflict with ColorColumn)
vim.o.cursorline = false

-- Hide the tab/buffer line at the top
vim.o.showtabline = 0

-- Disable swap files (prevents annoying "Swap file already exists" prompts)
vim.o.swapfile = false

-- Per-project .nvim.lua overrides (see Xdebug path mappings in plugins/lang/php.lua)
vim.o.exrc = true
