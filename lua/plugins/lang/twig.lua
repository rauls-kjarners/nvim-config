-- Twig template support (Symfony)
-- 1. Treesitter parser for syntax highlighting
-- 2. twiggy-language-server for basic completion/hover (limited but usable, handled by Mason)
-- 3. prettier-plugin-twig is handled by formatting.prettier extra (conform)

---@type LazySpec
return {
    -- Twig treesitter grammar
    {
        "nvim-treesitter/nvim-treesitter",
        opts = { ensure_installed = { "twig" } },
    },

    -- Twig LSP (basic: snippets, completion, hover — no full type analysis available)
    {
        "neovim/nvim-lspconfig",
        opts = {
            servers = {
                twiggy_language_server = {},
            },
        },
    },
}
