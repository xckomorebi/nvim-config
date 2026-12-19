return {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    build = "make install_jsregexp",
    dependencies = {
        "rafamadriz/friendly-snippets",
        "saadparwaiz1/cmp_luasnip",
    },
    config = function()
        local luasnip = require("luasnip")

        -- Load all standalone VS Code snippets from the current project.
        for _, path in ipairs(vim.fn.glob(".vscode/*.code-snippets", false, true)) do
            require("luasnip.loaders.from_vscode").load_standalone({
                path = vim.fn.fnamemodify(path, ":p"),
            })
        end
        -- LuaSnip splits VS Code's "go.mod" scope into "go" and "mod".
        luasnip.filetype_extend("gomod", { "mod" })
        -- Load lua-style snippets from ~/.config/nvim/snippets/
        require("luasnip.loaders.from_lua").lazy_load({ paths = vim.fn.stdpath("config") .. "/snippets" })

        luasnip.config.set_config({
            history = true,
            updateevents = "TextChanged,TextChangedI",
            enable_autosnippets = true,
        })
    end,
}
