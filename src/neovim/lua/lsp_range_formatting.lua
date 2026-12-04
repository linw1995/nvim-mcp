local clients = vim.lsp.get_clients()
local client_name, params_raw, timeout_ms = unpack({ ... })
local client
for _, v in ipairs(clients) do
    if v.name == client_name then
        client = v
    end
end
if client == nil then
    return vim.json.encode({
        err_msg = string.format("LSP client %s not found", vim.json.encode(client_name)),
    })
end

local params = vim.json.decode(params_raw)
local result, err = client:request_sync("textDocument/rangeFormatting", params, timeout_ms)
if err then
    return vim.json.encode({
        err_msg = string.format(
            "LSP client %s request_sync error: %s",
            vim.json.encode(client_name),
            vim.json.encode(err)
        ),
    })
end

-- a null result decodes to {}, which vim.json.encode emits as "[]"
return vim.json.encode(result and result.result and result or { result = vim.NIL })
