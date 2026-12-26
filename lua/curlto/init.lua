-- :CurlTo <preset> [format] — rewrite a curl command's URL and auth header
-- using a preset from the user-level preset file (see presets.lua).

local convert = require("curlto.convert")
local presets = require("curlto.presets")

local M = {}

M.find_curl_candidates = convert.find_curl_candidates

function M.convert(selection, args)
    if #args == 0 or #args > 2 then
        error("usage: CurlTo <preset> [format]")
    end
    local preset_name = args[1]
    local preset = presets.load_preset(preset_name)
    return convert.convert(selection, preset_name, preset, args[2])
end

function M.complete(arg_lead, cmd_line, cursor_pos)
    local before = cmd_line:sub(1, cursor_pos)
    local after_cmd = before:match("^%s*%S+%s+(.*)$") or ""

    local words = {}
    for w in after_cmd:gmatch("%S+") do
        words[#words + 1] = w
    end

    local arg_index = #words + 1
    if after_cmd ~= "" and not after_cmd:match("%s$") then
        arg_index = #words
    end

    local candidates
    if arg_index <= 1 then
        local ok, names = pcall(presets.list_presets)
        candidates = ok and names or {}
    elseif arg_index == 2 then
        candidates = convert.format_candidates()
    else
        return {}
    end

    table.sort(candidates)
    return vim.tbl_filter(function(c)
        return vim.startswith(c, arg_lead)
    end, candidates)
end

function M.setup()
    vim.api.nvim_create_user_command("CurlTo", function(opts)
        local line1, line2, selection

        if opts.range and opts.range > 0 then
            line1, line2 = opts.line1, opts.line2
            selection = table.concat(vim.api.nvim_buf_get_lines(0, line1 - 1, line2, false), "\n")
        else
            local buf_lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
            local candidates = convert.find_curl_candidates(buf_lines)
            if #candidates == 0 then
                vim.notify("CurlTo: no curl command found in buffer", vim.log.levels.ERROR)
                return
            elseif #candidates > 1 then
                local ranges = {}
                for _, c in ipairs(candidates) do
                    ranges[#ranges + 1] = c.line1 .. "-" .. c.line2
                end
                vim.notify(
                    "CurlTo: multiple curl commands found (lines "
                        .. table.concat(ranges, ", ")
                        .. "); select one in visual mode",
                    vim.log.levels.ERROR
                )
                return
            end
            line1, line2, selection = candidates[1].line1, candidates[1].line2, candidates[1].text
        end

        local ok, converted = pcall(M.convert, selection, opts.fargs)
        if not ok then
            vim.notify("CurlTo: " .. tostring(converted), vim.log.levels.ERROR)
            return
        end

        vim.api.nvim_buf_set_lines(0, line1 - 1, line2, false, vim.split(converted, "\n", { plain = true }))
    end, {
        range = true,
        nargs = "+",
        complete = function(arg_lead, cmd_line, cursor_pos)
            return M.complete(arg_lead, cmd_line, cursor_pos)
        end,
        desc = "Convert selected curl command using a preset",
    })
end

return M
