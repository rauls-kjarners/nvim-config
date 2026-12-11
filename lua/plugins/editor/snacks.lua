local exclude = {
    ".git/",
    "node_modules/",
    ".idea/",
    ".venv/",
    "__pycache__/",
    "dist/",
    "build/",
    ".next/",
    ".DS_Store",
    "var/",
}

---@type LazySpec
return {
    {
        "folke/snacks.nvim",
        keys = {
            -- Terminal toggle workaround (Ctrl+/ translates to Ctrl+- via WezTerm/Herdr)
            {
                "<C-->",
                function()
                    Snacks.terminal()
                end,
                mode = { "n", "i", "t" },
                desc = "Toggle Terminal",
            },
        },
        opts = {
            picker = {
                sources = {
                    explorer = {
                        hidden = true,
                        ignored = true,
                        exclude = exclude,
                        layout = {
                            preview = true,
                            layout = {
                                box = "vertical",
                                position = "left",
                                border = "none",
                                backdrop = false,
                                height = 0,
                                width = 50,
                                { win = "input", height = 1, border = "bottom" },
                                { win = "list", border = "none" },
                                {
                                    win = "preview",
                                    title = "{preview}",
                                    height = 20,
                                    border = "top",
                                },
                            },
                        },
                        win = {
                            input = {
                                keys = {
                                    ["l"] = { "list_up", mode = "n" },
                                    ["k"] = { "list_down", mode = "n" },
                                    ["j"] = { "explorer_close", mode = "n" },
                                    [";"] = { "confirm", mode = "n" },
                                    ["h"] = false,
                                },
                            },
                            list = {
                                keys = {
                                    ["l"] = "list_up",
                                    ["k"] = "list_down",
                                    ["j"] = "explorer_close",
                                    [";"] = "confirm",
                                    ["h"] = false,
                                },
                            },
                        },
                    }, -- <leader>e (File Explorer)
                    files = {
                        hidden = true,
                        ignored = true,
                        exclude = exclude,
                    }, -- <leader>ff (Find Files)
                    smart = {
                        hidden = true,
                        ignored = true,
                        exclude = exclude,
                    }, -- <leader><space> (Smart Find Files)
                    grep = {
                        hidden = true,
                        ignored = true,
                        exclude = exclude,
                    }, -- <leader>sg (Live Grep)
                },
                win = {
                    input = {
                        keys = {
                            -- Adapt picker keys to j=left k=down l=up ;=right scheme
                            ["<C-j>"] = false,
                            ["<C-k>"] = { "list_down", mode = { "i", "n" } },
                            ["<C-l>"] = { "list_up", mode = { "i", "n" } },
                            ["j"] = false,
                            ["k"] = { "list_down", mode = "n" },
                            ["l"] = { "list_up", mode = "n" },
                        },
                    },
                    list = {
                        keys = {
                            ["j"] = false,
                            ["k"] = "list_down",
                            ["l"] = "list_up",
                        },
                    },
                },
                layouts = {
                    default = {
                        layout = {
                            width = 0, -- fullscreen
                            height = 0,
                            -- [2] is snacks' preview box; keep it keyed so the
                            -- merge extends the default layout instead of replacing it
                            [2] = { width = 0.6 },
                        },
                    },
                    -- snacks' default preset falls back to `vertical` below 120 columns
                    vertical = { layout = { width = 0, height = 0 } },
                },
            },
            terminal = {
                win = {
                    keys = require("config.nav").snacks_terminal_keys(),
                },
            },
            styles = {
                terminal = {
                    height = 20,
                },
                lazygit = {
                    width = 0, -- fullscreen
                    height = 0,
                },
            },
        },
    },
}
