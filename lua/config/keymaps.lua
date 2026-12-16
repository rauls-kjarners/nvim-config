-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- Ergonomic Movement
map({ "n", "v", "o" }, "j", "h", { desc = "Move Left" })
map({ "n", "v", "o" }, "k", "j", { desc = "Move Down" })
map({ "n", "v", "o" }, "l", "k", { desc = "Move Up" })
map({ "n", "v", "o" }, ";", "l", { desc = "Move Right" })

-- Re-map repeat search
map({ "n", "v", "o" }, "'", ";", { desc = "Repeat Search" })

-- <C-l> is taken by window nav, so <Esc> also clears multicursors (Neovim's default <C-l> does that)
local mcursor_ns = vim.api.nvim_create_namespace("nvim.multicursor")
map("n", "<esc>", function()
    vim.cmd("noh")
    LazyVim.cmp.actions.snippet_stop()
    vim.api.nvim_buf_clear_namespace(0, mcursor_ns, 0, -1)
    return "<esc>"
end, { expr = true, desc = "Escape, Clear hlsearch and Multicursors" })

-- Window navigation
require("config.nav").map_normal()

-- Buffer navigation (<S-Left>=prev, <S-Right>=next; replaces LazyVim defaults <S-h>/<S-l>)
pcall(vim.keymap.del, "n", "<S-h>")
pcall(vim.keymap.del, "n", "<S-l>")
map("n", "<S-Left>", "<cmd>bprev<cr>", { desc = "Prev Buffer" })
map("n", "<S-Right>", "<cmd>bnext<cr>", { desc = "Next Buffer" })

-- Terminal window navigation for non-snacks terminals (buffer-local, prevents interception)
-- Note: Snacks terminal handles its own nav via opts.terminal.win.keys in snacks.lua
pcall(vim.keymap.del, "t", "<C-h>")
vim.api.nvim_create_autocmd("TermOpen", {
    group = vim.api.nvim_create_augroup("custom-term-nav", { clear = true }),
    callback = function()
        if vim.b.snacks_terminal then
            return
        end
        require("config.nav").map_terminal(0)
    end,
})
