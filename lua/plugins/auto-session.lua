return {
    "rmagatti/auto-session",
    lazy = false,

    keys = {
        -- Will use Telescope if installed or a vim.ui.select picker otherwise
        { "<leader>wr", "<cmd>AutoSession search<CR>", desc = "Session search" },
        { "<leader>ws", "<cmd>AutoSession save<CR>",   desc = "Save session" },
        { "<leader>wa", "<cmd>AutoSession toggle<CR>", desc = "Toggle autosave" },
        { "<leader>wd", "<cmd>AutoSession delete<CR>", desc = "Delete session" },
    },

    opts = {
        suppressed_dirs = { "~/" },
        purge_after_minutes = 4320, -- auto-purge sessions older than 3 days

        close_filetypes_on_save = {
            "NvimTree",
        },
        session_lens = {
            picker = "telescope",
            load_on_setup = true,
        },
    },
}
