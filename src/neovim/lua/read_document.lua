local params_raw = ...
local params = vim.json.decode(params_raw)

local start_line = params.start_line
local end_line = params.end_line

if params.buffer_id ~= nil then
    local lines = vim.api.nvim_buf_get_lines(params.buffer_id, start_line, end_line, false)
    return vim.json.encode({ result = table.concat(lines, "\n") })
end

local lines = vim.fn.readfile(params.file_path)
local len = #lines

-- Mirror nvim_buf_get_lines indexing: 0-based, end-exclusive, negative
-- indices resolve as len + i + 1.
local function normalize(i)
    if i < 0 then
        i = len + i + 1
    end
    return math.max(0, math.min(i, len))
end

local result = {}
for i = normalize(start_line) + 1, math.min(normalize(end_line), len) do
    result[#result + 1] = lines[i]
end

return vim.json.encode({ result = table.concat(result, "\n") })
