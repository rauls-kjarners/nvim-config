---@type LazySpec
return {
    -- Not used by nvim (LazyVim runs vtsls). Claude Code's typescript-lsp plugin runs it
    -- from Mason's bin: Mason bundles a TypeScript with tsserver.js, mise and brew don't.
    {
        "mason-org/mason.nvim",
        opts = { ensure_installed = { "typescript-language-server" } },
    },
}
