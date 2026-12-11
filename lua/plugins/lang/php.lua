-- PHP: php-lsp (primary) or intelephense (fallback), Xdebug, PHPUnit via neotest.
-- phpactor CLI only (after/ftplugin/php.lua)

---@type LazySpec
return {
    -- 1. LSP: php-lsp (primary), intelephense (fallback)
    {
        "neovim/nvim-lspconfig",
        opts = function(_, opts)
            opts.servers = opts.servers or {}
            -- Explicitly disable LazyVim's default phpactor to stop Mason auto-install
            opts.servers.phpactor = { enabled = false }

            if vim.fn.executable("php-lsp") == 1 then
                -- Disable the LazyVim default intelephense
                opts.servers.intelephense = { enabled = false }
                -- Config ships with nvim-lspconfig (lsp/php_lsp.lua); not a Mason package
                opts.servers.php_lsp = { mason = false }
            else
                -- intelephense: fallback if php-lsp is not present
                opts.servers.intelephense = {
                    enabled = true,
                    settings = {
                        intelephense = {
                            environment = {
                                phpVersion = "8.4",
                                includePaths = {
                                    "vendor/rector/rector/vendor/rector",
                                    "var/cache/dev/Symfony/Config",
                                },
                            },
                            files = {
                                exclude = {
                                    "**/.git",
                                    "**/node_modules",
                                    "**/vendor/**/{Tests,tests}",
                                    "**/.history",
                                    "**/vendor/**/vendor",
                                    "**/var",
                                    "**/build",
                                    "**/public/bundles",
                                },
                            },
                        },
                    },
                }
            end

            -- Autocommand for LSP tweaks
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("php_lsp_tweaks", { clear = true }),
                callback = function(args)
                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    if not client then
                        return
                    end
                    -- Disable pull diagnostics for php-lsp to prevent duplicate push/pull diagnostics
                    if client.name == "php_lsp" then
                        client.server_capabilities.diagnosticProvider = nil
                    end
                    -- intelephense advertises formatting as false yet serves the request;
                    -- force it on so <leader>cf can format PHP on demand. Format-on-save
                    -- stays off (after/ftplugin/php.lua) since cs-fixer runs pre-commit.
                    if client.name == "intelephense" then
                        client.server_capabilities.documentFormattingProvider = true
                        client.server_capabilities.documentRangeFormattingProvider = true
                    end
                end,
            })

            return opts
        end,
    },

    -- 2. Disable default phpcs linter
    {
        "mfussenegger/nvim-lint",
        opts = function(_, opts)
            opts.linters_by_ft = opts.linters_by_ft or {}
            opts.linters_by_ft.php = {}
            return opts
        end,
    },

    -- 3. Disable php-cs-fixer
    {
        "stevearc/conform.nvim",
        opts = function(_, opts)
            opts.formatters_by_ft = opts.formatters_by_ft or {}
            opts.formatters_by_ft.php = {}
            return opts
        end,
    },

    -- 4. Stop Mason from installing disabled PHP tools
    {
        "mason-org/mason.nvim",
        opts = function(_, opts)
            ---@param name string
            ---@return boolean
            local function keep(name)
                return name ~= "php-cs-fixer" and name ~= "phpcbf" and name ~= "phpcs"
            end
            opts.ensure_installed = vim.tbl_filter(keep, opts.ensure_installed or {})
            return opts
        end,
    },

    -- 5. Xdebug: LazyVim's dap.core + lang.php extras register `php-debug-adapter`
    -- (Mason) as dap.adapters.php. Path mappings default to /var/www → workspace
    -- root (common Docker setup); override per-project in a trusted .nvim.lua (exrc).
    {
        "mason-org/mason.nvim",
        opts = { ensure_installed = { "php-debug-adapter" } },
    },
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

    -- 6. PHPUnit: extends LazyVim's test.core extra (neotest + UI keymaps)
    {
        "nvim-neotest/neotest",
        dependencies = {
            "olimorris/neotest-phpunit",
        },
        keys = {
            {
                "<leader>tp",
                function()
                    vim.ui.input({
                        prompt = "Number of paratest processes: ",
                        default = tostring(vim.g.paratest_processes or 6),
                    }, function(input)
                        if input and tonumber(input) then
                            vim.g.paratest_processes = tonumber(input)
                            vim.notify("Paratest processes set to " .. input)
                        end
                    end)
                end,
                desc = "Set Paratest Processes",
            },
        },
        opts = function(_, opts)
            opts.adapters = opts.adapters or {}
            opts.discovery = {
                concurrent = 0,
                filter_dir = function(_name, rel_path, _root)
                    return rel_path == "tests" or string.match(rel_path, "^tests/") ~= nil
                end,
            }
            vim.list_extend(opts.adapters, {
                require("neotest-phpunit")({
                    phpunit_cmd = function()
                        local cmd = vim.env.NEOTEST_PHPUNIT_CMD
                            or vim.fn.expand("~/.local/bin/neotest-remote")
                        return vim.fn.executable(cmd) == 1 and cmd or "vendor/bin/phpunit"
                    end,
                    env = function()
                        return {
                            PARATEST_PROCESSES = tostring(vim.g.paratest_processes or 6),
                        }
                    end,
                }),
            })
            return opts
        end,
    },
}
