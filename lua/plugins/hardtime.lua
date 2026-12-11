---@type LazySpec
return {
    "m4xshen/hardtime.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
        restricted_keys = {
            ["j"] = { "n", "x" },
            ["k"] = { "n", "x" },
            ["l"] = { "n", "x" },
            [";"] = { "n", "x" },
            ["h"] = false,
            ["-"] = { "n", "x" },
        },
        disabled_keys = {
            ["<Up>"] = false,
            ["<Down>"] = false,
            ["<Left>"] = false,
            ["<Right>"] = false,
        },
    },
}
