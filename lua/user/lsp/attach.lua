vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ctx)
    local client = vim.lsp.get_client_by_id(ctx.data.client_id)
    assert(client, "No client found")
    local bufnr = ctx.buf

    if Args.lsp.inlay_hint then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end

    if client.name == "copilot" then
      return
    end

    if client.server_capabilities.documentSymbolProvider then
      require("nvim-navic").attach(client, bufnr)
    end

    local function buf_map(lhs, rhs, desc, mode)
      map(mode or "n", lhs, rhs, { buf = bufnr, desc = desc })
    end

    buf_map("gi", function()
      vim.lsp.buf.implementation()
    end, "[LSP] Go implementation")
    buf_map("gd", "<cmd>Glance definitions<CR>", "[LSP] Go definitions")
    buf_map("gD", vim.lsp.buf.definition, "[LSP] Go definitions using builtin func")
    buf_map("gr", "<cmd>Glance references<CR>", "[LSP] Go references")
    buf_map("K", function()
      vim.lsp.buf.hover { border = "rounded" }
    end, "[LSP] Hover")
    buf_map("<C-s>", function()
      vim.lsp.buf.signature_help { border = "rounded" }
    end, "[LSP] Signature help", { "n", "i" })
    buf_map("<leader>rn", vim.lsp.buf.rename, "[LSP] Rename")
    buf_map("<leader>ca", function()
      require("actions-preview").code_actions()
    end, "[LSP] Code actions", { "n", "v" })
    buf_map("<leader>e", function()
      vim.diagnostic.open_float(0, { border = "rounded" })
    end, "[LSP] Show diagnostics")
    buf_map("<leader>q", vim.diagnostic.setloclist, "[LSP] Set loclist")
  end,
})
