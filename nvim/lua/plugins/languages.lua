local lsp_servers = {
  "pyright",
  "ts_ls",
  "yamlls",
  "docker_language_server",
}

local custom_lsp_servers = {
  "json_file_ls",
}

local mason_packages = {
  "pyright",
  "typescript-language-server",
  "yaml-language-server",
  "json-lsp",
  "docker-language-server",
}

local treesitter_parsers = {
  "dockerfile",
  "javascript",
  "json",
  "python",
  "typescript",
  "yaml",
}

local treesitter_filetypes = {
  "dockerfile",
  "javascript",
  "javascriptreact",
  "json",
  "jsonc",
  "jsonl",
  "python",
  "typescript",
  "typescriptreact",
  "yaml",
}

local function configure_lsp_keymaps(event)
  local opts = { buffer = event.buf, silent = true }

  vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
  vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
  vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
  vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
  vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = function()
      package.loaded["nvim-treesitter"] = nil
      package.loaded["nvim-treesitter.install"] = nil

      local treesitter = require("nvim-treesitter")

      treesitter.install(treesitter_parsers):wait(300000)
      treesitter.update(treesitter_parsers):wait(300000)
    end,
    lazy = false,
    config = function()
      require("nvim-treesitter").setup({
        install_dir = vim.fn.stdpath("data") .. "/site",
      })

      pcall(vim.treesitter.language.register, "json", "jsonc")
      pcall(vim.treesitter.language.register, "json", "jsonl")

      vim.api.nvim_create_autocmd("FileType", {
        pattern = treesitter_filetypes,
        callback = function(event)
          pcall(vim.treesitter.start, event.buf)
          vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },
  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = {},
  },
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = lsp_servers,
      automatic_enable = lsp_servers,
    },
    config = function(_, opts)
      vim.diagnostic.config({
        severity_sort = true,
        signs = true,
        underline = true,
        update_in_insert = false,
        virtual_text = true,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(event)
          configure_lsp_keymaps(event)

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and vim.lsp.completion and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
          end
        end,
      })

      vim.lsp.config("json_file_ls", {
        cmd = { "vscode-json-language-server", "--stdio" },
        filetypes = { "json", "jsonc" },
        init_options = {
          provideFormatter = true,
        },
        root_markers = { ".git" },
      })

      require("mason-lspconfig").setup(opts)
      vim.lsp.enable(lsp_servers)
      vim.lsp.enable(custom_lsp_servers)
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
      "mason-org/mason.nvim",
    },
    opts = {
      ensure_installed = mason_packages,
      run_on_start = true,
      start_delay = 0,
    },
  },
}
