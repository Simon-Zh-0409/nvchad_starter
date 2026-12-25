require("nvchad.configs.lspconfig").defaults()

local function goto_definition()
  vim.lsp.buf.definition {
    on_list = function(list)
      vim.fn.setqflist({}, " ", list)
      if #list.items == 1 then
        -- Keep only the source position, even if FileType hooks move the cursor.
        vim.cmd("normal! m'")
        vim.cmd("keepjumps cfirst")
      else
        vim.cmd("botright copen")
      end
    end,
  }
end

vim.api.nvim_create_autocmd({ "FileType", "LspAttach" }, {
  callback = function(event)
    if vim.tbl_contains({ "rust", "c", "cpp" }, vim.bo[event.buf].filetype) then
      local opts = { buffer = event.buf, desc = "LSP Go to definition" }
      vim.keymap.set("n", "gd", goto_definition, opts)
      vim.keymap.set("n", "<C-]>", goto_definition, opts)
    end
  end,
})

-- mason bin path (NvChad sets PATH = "skip" so we need to add it manually)
local mason_bin = vim.fn.stdpath "data" .. "/mason/bin"
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly",
        typeCheckingMode = "off",
      },
    },
  },
})

local servers = { "html", "cssls", "ts_ls", "clangd", "rust_analyzer", "basedpyright" }
vim.lsp.enable(servers)
