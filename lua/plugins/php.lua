-- php-lsp (primary) or intelephense (fallback); phpactor CLI only (after/ftplugin/php.lua)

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
}
