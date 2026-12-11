-- Navigation enhancements
-- glance.nvim: peek definitions/references without leaving current position
-- trouble.nvim: call hierarchy (incoming/outgoing calls)

---@type LazySpec
return {
    -- Peek definitions, references, implementations in a floating window
    {
        "dnlhc/glance.nvim",
        cmd = "Glance",
        keys = {
            { "gpd", "<cmd>Glance definitions<cr>", desc = "Peek: definitions" },
            { "gpr", "<cmd>Glance references<cr>", desc = "Peek: references" },
            { "gpt", "<cmd>Glance type_definitions<cr>", desc = "Peek: type definitions" },
            { "gpi", "<cmd>Glance implementations<cr>", desc = "Peek: implementations" },
        },
        opts = {},
    },

    -- Call hierarchy via trouble.nvim (PhpStorm's "Call Hierarchy" tool window)
    {
        "folke/trouble.nvim",
        optional = true,
        keys = {
            { "<leader>ci", "<cmd>Trouble lsp_incoming_calls toggle<cr>", desc = "Incoming calls" },
            { "<leader>cO", "<cmd>Trouble lsp_outgoing_calls toggle<cr>", desc = "Outgoing calls" },
        },
    },
}
