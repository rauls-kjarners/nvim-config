-- Window navigation on the j/k/l/; scheme, shared by every place that has to
-- re-assert it (global maps, plain terminals, plugin buffers, snacks terminals).
local M = {}

---@class config.nav.Dir
---@field key string
---@field wincmd string
---@field desc string

---@type config.nav.Dir[]
M.dirs = {
    { key = "<C-j>", wincmd = "h", desc = "Go to Left Window" },
    { key = "<C-k>", wincmd = "j", desc = "Go to Lower Window" },
    { key = "<C-l>", wincmd = "k", desc = "Go to Upper Window" },
    { key = "<C-;>", wincmd = "l", desc = "Go to Right Window" },
}

---@param buf? integer buffer-local when set
function M.map_normal(buf)
    for _, d in ipairs(M.dirs) do
        vim.keymap.set("n", d.key, "<C-w>" .. d.wincmd, { desc = d.desc, remap = true, buf = buf })
    end
end

---@param buf integer
function M.map_terminal(buf)
    for _, d in ipairs(M.dirs) do
        vim.keymap.set("t", d.key, "<C-\\><C-n><C-w>" .. d.wincmd, { desc = d.desc, buf = buf })
    end
end

-- Floating snacks terminals pass the key through instead of leaving the float.
-- Keyed by wincmd so the four entries replace snacks' default nav_h/j/k/l (<C-h>..<C-l>).
---@return table<string, snacks.win.Keys>
function M.snacks_terminal_keys()
    local keys = {} ---@type table<string, snacks.win.Keys>
    for _, d in ipairs(M.dirs) do
        keys["nav_" .. d.wincmd] = {
            d.key,
            function(self)
                return self:is_floating() and d.key
                    or vim.schedule(function()
                        vim.cmd.wincmd(d.wincmd)
                    end)
            end,
            desc = d.desc,
            expr = true,
            mode = "t",
        }
    end
    return keys
end

return M
