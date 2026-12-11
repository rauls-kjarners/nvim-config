-- Database tooling (replaces PhpStorm's DB tool window)
-- vim-dadbod: DB connection engine
-- vim-dadbod-ui: visual schema browser + query runner
-- vim-dadbod-completion: table/column name completion in SQL buffers

---@type LazySpec
return {
    {
        "tpope/vim-dadbod",
        cmd = "DB",
    },

    {
        "kristijanhusak/vim-dadbod-ui",
        dependencies = { "tpope/vim-dadbod" },
        cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
        keys = {
            { "<leader>Du", "<cmd>DBUIToggle<cr>", desc = "DB: toggle UI" },
            { "<leader>Da", "<cmd>DBUIAddConnection<cr>", desc = "DB: add connection" },
        },
        init = function()
            vim.g.db_ui_use_nerd_fonts = 1
            vim.g.db_ui_show_database_icon = 1

            -- Re-assert window navigation to prevent DBUI from hijacking <C-j> and <C-k>
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("user_dbui_nav", { clear = true }),
                pattern = { "dbui" },
                callback = function()
                    require("config.nav").map_normal(0)
                end,
            })
        end,
    },

    {
        "kristijanhusak/vim-dadbod-completion",
        dependencies = { "tpope/vim-dadbod" },
        ft = { "sql", "mysql", "plsql" },
    },

    -- Wire dadbod source into blink.cmp for SQL buffer completion
    {
        "saghen/blink.cmp",
        optional = true,
        opts = {
            sources = {
                providers = {
                    dadbod = {
                        name = "Dadbod",
                        module = "vim_dadbod_completion.blink",
                    },
                },
                per_filetype = {
                    sql = { "dadbod", "buffer" },
                    mysql = { "dadbod", "buffer" },
                    plsql = { "dadbod", "buffer" },
                },
            },
        },
    },
}
