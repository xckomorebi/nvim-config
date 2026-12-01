-- Patterns without a "/" match the basename; patterns with one match the full path.
vim.filetype.add({
    extension = {
        ["code-snippets"] = "jsonc",
    },
    filename = {
        ["skipped_tests.txt"] = "gitignore",
    },
    pattern = {
        ["dockerfile%..*"] = "dockerfile",
        [".*/%.vscode/.*%.json"] = "jsonc",
        [".*%.code%-workspace"] = "jsonc"
    },
})
