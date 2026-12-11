-- PHP / Xdebug debugging
-- Builds on LazyVim's dap.core extra and lang.php extra (which registers the
-- `php-debug-adapter` executable from Mason as dap.adapters.php).
--
-- Path mappings default to /var/www → workspace root (common Docker setup).
-- Override per-project in a trusted .nvim.lua at the project root (exrc).

---@type LazySpec
return {
    -- Ensure Mason installs the PHP debug adapter
    {
        "mason-org/mason.nvim",
        opts = { ensure_installed = { "php-debug-adapter" } },
    },

    -- PHP/Xdebug adapter configuration
    {
        "mfussenegger/nvim-dap",
        optional = true,
        opts = function()
            require("dap").configurations.php = {
                {
                    type = "php",
                    request = "launch",
                    name = "Listen for Xdebug (Docker: /var/www)",
                    port = 9003,
                    pathMappings = {
                        ["/var/www"] = "${workspaceFolder}",
                    },
                },
                {
                    type = "php",
                    request = "launch",
                    name = "Listen for Xdebug (local)",
                    port = 9003,
                },
            }
        end,
    },
}
