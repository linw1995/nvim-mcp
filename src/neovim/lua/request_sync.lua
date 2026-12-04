-- Shared prelude for LSP request_sync calls. Prepended by the
-- lua_lsp_request! macro in client.rs, which also generates the
-- per-method wrapper that calls request_sync_lsp with the LSP method
-- name — no per-method .lua files exist.
--
-- request_sync_lsp performs the client lookup, JSON param decode,
-- request_sync call, and result encoding that used to be duplicated
-- across every script. It returns the JSON envelope expected by
-- NvimExecuteLuaResult: { result = ... }, { err = ... }, or
-- { err_msg = ... }.
--
-- A null/empty result is normalized to { result = vim.NIL } so it
-- deserializes as Ok(None) instead of failing NvimExecuteLuaResult
-- parsing. An { err = ... } envelope is preserved so real JSON-RPC
-- errors still surface as NeovimError::Lsp.
local function request_sync_lsp(client_name, method, params_raw, timeout_ms, bufnr)
    local clients = vim.lsp.get_clients()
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
    local result, err = client:request_sync(method, params, timeout_ms, bufnr)
    if err then
        return vim.json.encode({
            err_msg = string.format(
                "LSP client %s request_sync error: %s",
                vim.json.encode(client_name),
                vim.json.encode(err)
            ),
        })
    end

    if result == nil or (result.result == nil and result.err == nil) then
        return vim.json.encode({ result = vim.NIL })
    end

    return vim.json.encode(result)
end
