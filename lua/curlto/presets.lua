-- Load :CurlTo presets from a user-level JSON file, decoupled from this
-- Neovim config.
--
-- Resolution order:
--   1. $CURLTO_PRESETS (path to a JSON file)
--   2. $XDG_CONFIG_HOME/curlto/presets.json
--   3. ~/.config/curlto/presets.json
--
-- Each preset:
--   base_url     required, e.g. "https://api.deepseek.com"
--   api_key_env  env var name emitted in the auth header
--   api_key      raw API key fallback (ignored when api_key_env is set)
--   auth         optional, string header name or { header = "...", prefix = "..." }
--                default header "Authorization", prefix "Bearer "
--                (empty prefix for non-Authorization headers)
--   paths        optional per-format URL path overrides
--   path         optional single URL path fallback

local M = {}

local function config_home()
    local xdg = vim.env.XDG_CONFIG_HOME
    if type(xdg) == "string" and xdg ~= "" then
        return xdg
    end
    local home = vim.env.HOME
    if type(home) ~= "string" or home == "" then
        home = vim.fn.expand("~")
    end
    return vim.fs.joinpath(home, ".config")
end

function M.preset_file()
    local override = vim.env.CURLTO_PRESETS
    if type(override) == "string" and override ~= "" then
        return vim.fn.expand(override)
    end
    return vim.fs.joinpath(config_home(), "curlto", "presets.json")
end

function M.load_presets()
    local file = M.preset_file()
    if vim.fn.filereadable(file) == 0 then
        error("preset file not found: " .. file)
    end
    local lines = vim.fn.readfile(file)
    local text = table.concat(lines, "\n")
    if text:match("^%s*$") then
        return {}
    end
    local ok, presets = pcall(vim.json.decode, text)
    if not ok then
        error("failed to parse preset file '" .. file .. "': " .. tostring(presets))
    end
    if type(presets) ~= "table" then
        error("preset file '" .. file .. "' must contain a JSON object of presets")
    end
    return presets
end

function M.list_presets()
    local names = vim.tbl_keys(M.load_presets())
    table.sort(names)
    return names
end

function M.load_preset(name)
    local presets = M.load_presets()
    local preset = presets[name]
    if type(preset) ~= "table" then
        local names = vim.tbl_keys(presets)
        table.sort(names)
        error("unknown preset '" .. name .. "' (available: " .. table.concat(names, ", ") .. ")")
    end
    return preset
end

return M
