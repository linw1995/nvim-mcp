-- Fake LSP returning `result: null` for formatting (fake_formatting_lsp.py)
vim.filetype.add({ extension = { mcpnull = "mcpnull" } })
vim.lsp.config.fake_fmt = {
    cmd = { "python3", "src/testdata/fake_formatting_lsp.py" },
    filetypes = { "mcpnull" },
    root_markers = { ".root" },
}
vim.lsp.enable("fake_fmt")
