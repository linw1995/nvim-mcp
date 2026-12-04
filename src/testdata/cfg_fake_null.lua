-- Fake LSP returning `result: null` for every request
-- (fake_null_lsp.py)
vim.filetype.add({ extension = { mcpnull = "mcpnull" } })
vim.lsp.config.fake_null = {
    cmd = { "python3", "src/testdata/fake_null_lsp.py" },
    filetypes = { "mcpnull" },
    root_markers = { ".root" },
}
vim.lsp.enable("fake_null")
