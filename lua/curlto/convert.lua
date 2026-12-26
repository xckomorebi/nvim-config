-- Rewrite the URL and API key header of a curl command using a preset.
--
-- Only the URL and the auth header (Authorization / x-api-key) are changed.
-- Everything else, including the request body, is left untouched.
--
-- This module is pure string logic; preset loading lives in presets.lua.

local M = {}

local FORMAT_ALIASES = {
    ["chat/completions"] = "chat/completions",
    chat = "chat/completions",
    completions = "chat/completions",
    ["chat-completions"] = "chat/completions",
    responses = "responses",
    resp = "responses",
    response = "responses",
    messages = "messages",
    anthropic = "messages",
}

local DEFAULT_PATHS = {
    ["chat/completions"] = "/v1/chat/completions",
    ["responses"] = "/v1/responses",
    ["messages"] = "/v1/messages",
}

-- curl options that consume the following token as their value.
local VALUE_OPTIONS = {
    ["-X"] = true,
    ["--request"] = true,
    ["-H"] = true,
    ["--header"] = true,
    ["-d"] = true,
    ["--data"] = true,
    ["--data-raw"] = true,
    ["--data-binary"] = true,
    ["--data-urlencode"] = true,
    ["--data-ascii"] = true,
    ["--json"] = true,
    ["-u"] = true,
    ["--user"] = true,
    ["-A"] = true,
    ["--user-agent"] = true,
    ["-e"] = true,
    ["--referer"] = true,
    ["-b"] = true,
    ["--cookie"] = true,
    ["-c"] = true,
    ["--cookie-jar"] = true,
    ["-o"] = true,
    ["--output"] = true,
    ["-F"] = true,
    ["--form"] = true,
    ["--form-string"] = true,
    ["-T"] = true,
    ["--upload-file"] = true,
    ["-x"] = true,
    ["--proxy"] = true,
    ["-w"] = true,
    ["--write-out"] = true,
    ["-m"] = true,
    ["--max-time"] = true,
    ["--connect-timeout"] = true,
    ["--url"] = true,
    ["--resolve"] = true,
    ["--cacert"] = true,
    ["--capath"] = true,
    ["--cert"] = true,
    ["-E"] = true,
    ["--key"] = true,
    ["--retry"] = true,
    ["--retry-delay"] = true,
    ["--retry-max-time"] = true,
    ["--interface"] = true,
    ["--dns-servers"] = true,
    ["--max-redirs"] = true,
    ["--limit-rate"] = true,
    ["--output-dir"] = true,
    ["--proto"] = true,
    ["--proto-redir"] = true,
    ["--connect-to"] = true,
    ["-K"] = true,
    ["--config"] = true,
    ["-D"] = true,
    ["--dump-header"] = true,
    ["-U"] = true,
    ["--proxy-user"] = true,
    ["--proxy-header"] = true,
    ["--oauth2-bearer"] = true,
    ["-r"] = true,
    ["--range"] = true,
    ["-C"] = true,
    ["--continue-at"] = true,
    ["-z"] = true,
    ["--time-cond"] = true,
    ["-y"] = true,
    ["-Y"] = true,
    ["--speed-limit"] = true,
    ["--speed-time"] = true,
    ["--max-filesize"] = true,
    ["--expect"] = true,
    ["--ciphers"] = true,
    ["--tls-max"] = true,
    ["--keepalive-time"] = true,
}

-- Split text into tokens while remembering exact byte spans, so only the
-- needed spans can be replaced and the rest stays byte-for-byte identical.
local function tokenize(s)
    local tokens = {}
    local cur = {}
    local has_token = false
    local tok_start = nil
    local state = "plain"
    local i = 1
    local n = #s

    local function start_token(pos)
        if not has_token then
            has_token = true
            tok_start = pos
        end
    end

    local function push_token(finish)
        if has_token then
            tokens[#tokens + 1] = {
                value = table.concat(cur),
                start = tok_start,
                finish = finish,
            }
            cur = {}
            has_token = false
            tok_start = nil
        end
    end

    while i <= n do
        local c = s:sub(i, i)

        if state == "single" then
            if c == "'" then
                state = "plain"
            else
                cur[#cur + 1] = c
            end
            i = i + 1
        elseif state == "double" then
            if c == '"' then
                state = "plain"
                i = i + 1
            elseif c == "\\" then
                local nxt = s:sub(i + 1, i + 1)
                if nxt == "\n" then
                    i = i + 2
                elseif nxt == "\r" and s:sub(i + 2, i + 2) == "\n" then
                    i = i + 3
                elseif nxt == '"' or nxt == "\\" or nxt == "$" or nxt == "`" then
                    cur[#cur + 1] = nxt
                    i = i + 2
                else
                    cur[#cur + 1] = c
                    i = i + 1
                end
            else
                cur[#cur + 1] = c
                i = i + 1
            end
        else
            if c == "'" then
                start_token(i)
                state = "single"
                i = i + 1
            elseif c == '"' then
                start_token(i)
                state = "double"
                i = i + 1
            elseif c == "$" and s:sub(i + 1, i + 1) == "'" then
                start_token(i)
                i = i + 2
                while i <= n do
                    local ch = s:sub(i, i)
                    if ch == "'" then
                        i = i + 1
                        break
                    elseif ch == "\\" then
                        local e = s:sub(i + 1, i + 1)
                        local map = {
                            n = "\n",
                            t = "\t",
                            r = "\r",
                            a = "\a",
                            b = "\b",
                            f = "\f",
                            v = "\v",
                            ["\\"] = "\\",
                            ["'"] = "'",
                            ['"'] = '"',
                            ["0"] = "\0",
                        }
                        if map[e] then
                            cur[#cur + 1] = map[e]
                            i = i + 2
                        elseif e == "x" then
                            local num = tonumber(s:sub(i + 2, i + 3), 16)
                            if num then
                                cur[#cur + 1] = string.char(num)
                                i = i + 4
                            else
                                cur[#cur + 1] = e
                                i = i + 2
                            end
                        else
                            cur[#cur + 1] = "\\"
                            cur[#cur + 1] = e
                            i = i + 2
                        end
                    else
                        cur[#cur + 1] = ch
                        i = i + 1
                    end
                end
            elseif c == "\\" then
                local nxt = s:sub(i + 1, i + 1)
                if nxt == "\n" then
                    i = i + 2
                elseif nxt == "\r" and s:sub(i + 2, i + 2) == "\n" then
                    i = i + 3
                else
                    start_token(i)
                    if nxt ~= "" then
                        cur[#cur + 1] = nxt
                    end
                    i = i + 2
                end
            elseif c == " " or c == "\t" or c == "\n" or c == "\r" then
                push_token(i - 1)
                i = i + 1
            elseif c == "#" and not has_token then
                local nl = s:find("\n", i, true)
                if nl then
                    i = nl + 1
                else
                    break
                end
            else
                start_token(i)
                cur[#cur + 1] = c
                i = i + 1
            end
        end
    end

    -- A selection may end mid-quote (e.g. only the head of a curl command was
    -- selected). Keep the trailing partial token instead of failing; it can
    -- only be rewritten if it is a URL or auth header, which are never quoted
    -- across lines in practice.
    push_token(n)

    return tokens
end

local function safe_unquoted(s)
    return s ~= "" and s:match("^[%w%-%._/:+=@,%%]+$") ~= nil
end

local function shell_quote(s)
    if safe_unquoted(s) then
        return s
    end
    return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function join_url(base, path)
    if type(base) ~= "string" or base == "" then
        error("preset is missing base_url")
    end
    if path == nil or path == "" then
        return base
    end
    if path:match("^https?://") then
        return path
    end
    base = base:gsub("/+$", "")
    path = path:gsub("^/+", "")
    return base .. "/" .. path
end

local function resolve_path(preset, format)
    if type(preset.paths) == "table" and preset.paths[format] ~= nil then
        return preset.paths[format]
    end
    if preset.path ~= nil then
        return preset.path
    end
    local default = DEFAULT_PATHS[format]
    if not default then
        error("no default URL path for format '" .. format .. "'")
    end
    return default
end

local function is_url_token(value)
    return value:lower():match("^https?://") ~= nil
end

local function header_name(value)
    return value:match("^%s*([^:]+):")
end

-- Build the quoted auth header for a preset.
-- Returns the shell-quoted header argument and the header name.
local function build_auth(preset, preset_name)
    local header, prefix
    if type(preset.auth) == "string" then
        header = preset.auth
    elseif type(preset.auth) == "table" then
        header = preset.auth.header
        prefix = preset.auth.prefix
    elseif preset.auth ~= nil then
        error("preset '" .. preset_name .. "' has invalid auth (expected string or object)")
    end
    header = header or "Authorization"
    if type(header) ~= "string" or not header:match("^[%w%-]+$") then
        error("preset '" .. preset_name .. "' has invalid auth header: " .. tostring(header))
    end
    if prefix == nil then
        prefix = header:lower() == "authorization" and "Bearer " or ""
    end
    if type(prefix) ~= "string" or prefix:find("[\"'\\$\n\r`]") then
        error("preset '" .. preset_name .. "' has invalid auth prefix: " .. tostring(prefix))
    end

    local env_name = preset.api_key_env
    if type(env_name) == "string" and env_name ~= "" then
        if not env_name:match("^[A-Za-z_][A-Za-z0-9_]*$") then
            error("preset '" .. preset_name .. "' has invalid api_key_env: " .. env_name)
        end
        return '"' .. header .. ": " .. prefix .. "$" .. env_name .. '"', header
    end
    if type(preset.api_key) == "string" and preset.api_key ~= "" then
        if preset.api_key:find("[\n\r]") then
            error("preset '" .. preset_name .. "' has invalid api_key")
        end
        return shell_quote(header .. ": " .. prefix .. preset.api_key), header
    end
    error("preset '" .. preset_name .. "' needs api_key_env or api_key")
end

local function is_auth_header_name(name, target_header)
    local lname = name:lower()
    return lname == "authorization"
        or lname == "x-api-key"
        or (target_header ~= nil and lname == target_header:lower())
end

local function starts_curl(line)
    local trimmed = line:match("^%s*(.-)%s*$")
    if trimmed == "curl" or trimmed:match("^curl[%s]") then
        return true
    end
    return trimmed:match("^[%$>%%]%s+curl[%s]") ~= nil or trimmed:match("^[%$>%%]%s+curl$") ~= nil
end

-- Find the last line of the curl command starting at start_idx, following
-- line continuations and open quotes across lines.
local function scan_block_end(lines, start_idx)
    local state = "plain"
    local idx = start_idx
    local end_idx = start_idx

    while idx <= #lines do
        local rline = lines[idx]:gsub("%s+$", "")
        local line_cont = false
        local i = 1
        local n = #rline

        while i <= n do
            local c = rline:sub(i, i)

            if state == "single" then
                if c == "'" then
                    state = "plain"
                end
                i = i + 1
            elseif state == "double" then
                if c == '"' then
                    state = "plain"
                    i = i + 1
                elseif c == "\\" then
                    if i == n then
                        line_cont = true
                        i = i + 1
                    else
                        i = i + 2
                    end
                else
                    i = i + 1
                end
            elseif state == "ansi" then
                if c == "\\" then
                    i = i + 2
                elseif c == "'" then
                    state = "plain"
                    i = i + 1
                else
                    i = i + 1
                end
            else
                if c == "'" then
                    state = "single"
                    i = i + 1
                elseif c == '"' then
                    state = "double"
                    i = i + 1
                elseif c == "$" and rline:sub(i + 1, i + 1) == "'" then
                    state = "ansi"
                    i = i + 2
                elseif c == "\\" then
                    if i == n then
                        line_cont = true
                        i = i + 1
                    else
                        i = i + 2
                    end
                elseif c == "#" and (i == 1 or rline:sub(i - 1, i - 1):match("%s")) then
                    break
                else
                    i = i + 1
                end
            end
        end

        end_idx = idx
        if state == "plain" and not line_cont then
            break
        end
        idx = idx + 1
    end

    return end_idx
end

-- Return every curl command block in the buffer lines, as
-- { line1 = ..., line2 = ..., text = ... } with 1-based inclusive lines.
function M.find_curl_candidates(lines)
    local candidates = {}
    local i = 1
    while i <= #lines do
        if starts_curl(lines[i]) then
            local last = scan_block_end(lines, i)
            local block = {}
            for j = i, last do
                block[#block + 1] = lines[j]
            end
            candidates[#candidates + 1] = {
                line1 = i,
                line2 = last,
                text = table.concat(block, "\n"),
            }
            i = last + 1
        else
            i = i + 1
        end
    end
    return candidates
end

function M.normalize_format(format_arg)
    return FORMAT_ALIASES[tostring(format_arg):lower()]
end

function M.format_candidates()
    return { "chat/completions", "responses", "messages" }
end

function M.convert(selection, preset_name, preset, format_arg)
    local format = M.normalize_format(format_arg or "chat/completions")
    if not format then
        error(
            "unknown API format '"
                .. tostring(format_arg)
                .. "'. Use chat/completions, responses (resp), or messages"
        )
    end

    local auth_header_quoted, auth_header = build_auth(preset, preset_name)
    local target_url = join_url(preset.base_url, resolve_path(preset, format))

    local tokens = tokenize(selection)
    local replacements = {}
    local found_url = false
    local found_auth = false

    local function replace_url(tok)
        replacements[#replacements + 1] = {
            start = tok.start,
            finish = tok.finish,
            text = shell_quote(target_url),
        }
        found_url = true
    end

    local function replace_auth(tok, prefix)
        replacements[#replacements + 1] = {
            start = tok.start,
            finish = tok.finish,
            text = (prefix or "") .. auth_header_quoted,
        }
        found_auth = true
    end

    local i = 1
    while i <= #tokens do
        local tok = tokens[i]
        local value = tok.value

        if value == "-H" or value == "--header" then
            local htok = tokens[i + 1]
            if htok then
                local name = header_name(htok.value)
                if name and is_auth_header_name(name, auth_header) then
                    replace_auth(htok)
                end
            end
            i = i + 2
        elseif value:match("^%-%-header=") then
            local header = value:sub(#"--header=" + 1)
            local name = header_name(header)
            if name and is_auth_header_name(name, auth_header) then
                replace_auth(tok, "--header=")
            end
            i = i + 1
        elseif value:sub(1, 2) == "-H" and #value > 2 then
            local header = value:sub(3):gsub("^=", "", 1)
            local name = header_name(header)
            if name and is_auth_header_name(name, auth_header) then
                replace_auth(tok, "-H")
            end
            i = i + 1
        elseif value == "--url" then
            if tokens[i + 1] then
                replace_url(tokens[i + 1])
            end
            i = i + 2
        elseif value:match("^%-%-url=") then
            replacements[#replacements + 1] = {
                start = tok.start,
                finish = tok.finish,
                text = "--url=" .. shell_quote(target_url),
            }
            found_url = true
            i = i + 1
        elseif VALUE_OPTIONS[value] then
            i = i + 2
        elseif value:sub(1, 1) == "-" and value ~= "-" then
            i = i + 1
        elseif is_url_token(value) then
            replace_url(tok)
            i = i + 1
        else
            local name = header_name(value)
            if name and is_auth_header_name(name, auth_header) then
                replace_auth(tok)
            end
            i = i + 1
        end
    end

    if not found_url and not found_auth then
        error("nothing to convert: no URL or x-api-key/Authorization header found in selection")
    end

    table.sort(replacements, function(a, b)
        return a.start > b.start
    end)
    for _, r in ipairs(replacements) do
        selection = selection:sub(1, r.start - 1) .. r.text .. selection:sub(r.finish + 1)
    end

    return selection
end

return M
