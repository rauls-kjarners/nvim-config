-- Headless smoke test: boots the full config, waits for VeryLazy (which `+qa` never
-- reaches), then exercises keymaps, ftplugins and LSP wiring.
-- Run: nvim --headless -c "luafile tests/smoke.lua"   (exits non-zero on failure)

local failures = {} ---@type string[]

---@param ok any
---@param msg string
local function check(ok, msg)
    if not ok then
        failures[#failures + 1] = msg
    end
end

local notify = vim.notify
vim.notify = function(msg, level, opts) ---@diagnostic disable-line: duplicate-set-field
    if level and level >= vim.log.levels.ERROR then
        failures[#failures + 1] = "notify: " .. tostring(msg)
    end
    return notify(msg, level, opts)
end

---@param code integer
local function finish(code)
    for _, f in ipairs(failures) do
        io.stderr:write("FAIL: " .. f .. "\n")
    end
    io.stderr:write(code == 0 and "smoke: ok\n" or "smoke: failed\n")
    vim.cmd(code == 0 and "qa!" or "cq!")
end

---@param path string
---@param lines string[]
local function open(path, lines)
    vim.fn.writefile(lines, path)
    vim.cmd.edit(vim.fn.fnameescape(path))
end

local function run()
    -- vim.lsp.config.<name> resolves from lspconfig's lsp/ dir even when unused, and
    -- Mason-managed servers only get enabled after an async install, so assert our opts.
    local servers = LazyVim.opts("nvim-lspconfig").servers ---@type table<string, { enabled?: boolean }>

    -- hardtime may wrap `k` in its own expr mapping, so assert the motion, not the rhs
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "a", "b" })
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
    vim.cmd("normal k")
    check(vim.api.nvim_win_get_cursor(0)[1] == 2, "ergonomic keymaps not loaded (k moves down)")
    check(vim.fn.maparg("<C-j>", "n") == "<C-W>h", "window nav <C-j> not mapped")
    check(vim.fn.maparg("<S-l>", "n"):find("bprev") ~= nil, "<S-l> not mapped to :bprev")

    local root = vim.fn.tempname()
    vim.fn.mkdir(root, "p")
    vim.fn.writefile({ "{}" }, root .. "/composer.json")
    vim.cmd.cd(root)

    open(root .. "/Foo.php", { "<?php", "", "final class Foo {}" })
    check(vim.bo.filetype == "php", "php filetype not detected")
    check(vim.bo.shiftwidth == 4, "php ftplugin shiftwidth ~= 4")
    check(vim.b.autoformat == false, "php autoformat not disabled")
    check(vim.fn.maparg("<leader>cM", "n") ~= "", "php <leader>cM not mapped")
    check(
        vim.lsp.is_enabled("php_lsp") or servers.intelephense.enabled == true,
        "no PHP LSP configured"
    )
    if vim.fn.executable("php-lsp") == 1 then
        local attached = vim.wait(15000, function()
            return #vim.lsp.get_clients({ bufnr = 0, name = "php_lsp" }) > 0
        end)
        check(attached, "php_lsp did not attach")
    end

    open(root .. "/view.html.twig", { "{{ foo }}" })
    check(vim.bo.filetype == "twig", "twig filetype not detected")
    check(servers.twiggy_language_server ~= nil, "twiggy_language_server not configured")

    open(root .. "/doc.xml", { "<a/>" })
    check(vim.bo.filetype == "xml", "xml filetype not detected")

    check(vim.v.errmsg == "", "v:errmsg: " .. vim.v.errmsg)
    finish(#failures == 0 and 0 or 1)
end

vim.defer_fn(function()
    failures[#failures + 1] = "timed out waiting for VeryLazy"
    finish(1)
end, 60000)

-- lazy.nvim fires VeryLazy from UIEnter, which never happens without a UI attached.
vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
        vim.api.nvim_exec_autocmds("UIEnter", { modeline = false })
    end,
})

vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    once = true,
    callback = function()
        vim.schedule(run)
    end,
})
