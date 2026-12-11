-- after/ftplugin/php.lua
-- Loaded after all plugin ftplugins. PHP-specific keymaps only.
if vim.b.did_ftplugin_php_custom then
    return
end
vim.b.did_ftplugin_php_custom = true

local map = vim.keymap.set

vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 4
vim.bo.expandtab = true

-- Phpactor CLI: move class to a new file path
map("n", "<leader>cM", function()
    local old_buf = vim.api.nvim_get_current_buf()
    local current = vim.api.nvim_buf_get_name(old_buf)
    vim.ui.input(
        { prompt = "Move class to: ", default = current, completion = "file" },
        function(target)
            if not target or target == "" or target == current then
                return
            end

            if vim.fn.executable("phpactor") == 0 then
                vim.notify("phpactor not found in PATH", vim.log.levels.ERROR)
                return
            end

            -- 1. Save if modified so Phpactor sees latest state
            vim.api.nvim_buf_call(old_buf, vim.cmd.update)

            -- 2. Execute move
            local obj = vim.system({ "phpactor", "class:move", current, target }, { text = true })
                :wait()

            if obj.code ~= 0 then
                local err = obj.stderr ~= "" and obj.stderr or obj.stdout
                vim.notify("Phpactor move failed:\n" .. err, vim.log.levels.ERROR)
                return
            end

            -- Swap to new file and destroy the old deleted buffer
            vim.cmd.edit(target)
            if vim.api.nvim_buf_is_valid(old_buf) then
                vim.api.nvim_buf_delete(old_buf, { force = true })
            end

            -- Reload updated imports
            vim.cmd.checktime()
        end
    )
end, { desc = "Phpactor: Move Class", buf = 0 })

-- No format-on-save for PHP: php-cs-fixer runs over the whole tree before commit,
-- and intelephense would reindent entire files on every write.
-- <leader>cf formats on demand; <leader>uF toggles autoformat for the buffer.
vim.b.autoformat = false
-- ftplugin.vim runs b:undo_ftplugin on every FileType event but only unlets
-- b:undo_ftplugin/b:did_ftplugin, so the custom guard must clear itself too or
-- a plain :e drops b:autoformat and never re-applies it.
vim.b.undo_ftplugin = (vim.b.undo_ftplugin and vim.b.undo_ftplugin .. " | " or "")
    .. "unlet! b:autoformat b:did_ftplugin_php_custom"
