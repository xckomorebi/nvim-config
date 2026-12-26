vim.api.nvim_create_user_command("ToggleSonokaiTransparency", function()
    if vim.g.sonokai_transparent_background == 1 then
        vim.g.sonokai_transparent_background = 0
    else
        vim.g.sonokai_transparent_background = 1
    end

    vim.cmd.colorscheme("sonokai")
end, {})

vim.api.nvim_create_user_command("FormatJSON", function(opts)
    local lines = vim.api.nvim_buf_get_lines(0, opts.line1 - 1, opts.line2, false)
    local input = table.concat(lines, "\n")

    local prefix, json, suffix = input:match("(.-)'([{%[].-[%]}])'(.*)")
    local target = json or input

    -- With no args, default to `jq .`; otherwise run the given command.
    local cmd = { "jq", "." }
    if opts.args ~= "" then
        cmd = {}
        for word in opts.args:gmatch("%S+") do
            table.insert(cmd, word)
        end
    end

    local result = vim.fn.system(cmd, target)

    if vim.v.shell_error == 0 then
        if result:sub(-1) == "\n" then
            result = result:sub(1, -2)
        end

        local output = json and (prefix .. "'" .. result .. "'" .. suffix) or result
        local formatted = vim.split(output, "\n")
        vim.api.nvim_buf_set_lines(0, opts.line1 - 1, opts.line2, false, formatted)
    else
        vim.notify("Invalid JSON:\n" .. result, vim.log.levels.ERROR)
    end
end, { range = true, nargs = "*", complete = "shellcmd" })

require("curlto").setup()

vim.api.nvim_create_user_command("RestartLsp", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local clients = vim.lsp.get_clients({ bufnr = bufnr })

    if #clients == 0 then
        vim.notify("No LSP clients attached to current buffer", vim.log.levels.WARN)
        return
    end

    local names = {}
    for _, client in ipairs(clients) do
        table.insert(names, client.name)
        client:stop(true)
    end

    vim.defer_fn(function()
        vim.api.nvim_exec_autocmds("FileType", { buffer = bufnr })
        vim.notify("Reattached LSP client(s): " .. table.concat(names, ", "))
    end, 100)
end, {})

vim.api.nvim_create_user_command("CloseOtherBuffers", function()
    local current_buf = vim.api.nvim_get_current_buf()
    local buffers = vim.api.nvim_list_bufs()
    local skip_filetypes = {
        "NvimTree",
        "qf",
        "toggleterm"
    }

    local delete_count = 0

    for _, buf in ipairs(buffers) do
        -- if buf ~= current_buf and vim.api.nvim_buf_is_loaded(buf) then
        if buf ~= current_buf then
            local filetype = vim.bo[buf].filetype
            local buftype = vim.bo[buf].buftype
            local buf_name = vim.api.nvim_buf_get_name(buf)

            if vim.tbl_contains(skip_filetypes, filetype) then
                -- skip certain filetypes
            elseif buftype == "terminal" and buf_name:match("claude") then
                -- skip Claude Code terminal buffers
            elseif vim.bo[buf].modified then
                local full_path = vim.api.nvim_buf_get_name(buf)
                local relative_path = vim.fn.fnamemodify(full_path, ':.')
                print("Buffer " .. relative_path .. " has unsaved changes. Skipping.")
            else
                vim.api.nvim_buf_delete(buf, {})
                delete_count = delete_count + 1
            end
        end
    end

    if delete_count > 0 then
        print(delete_count .. (delete_count == 1 and " buffer has" or " buffers have") .. " been closed!")
    end
end, {})
