-- Servidores LSP. Mason los instala; sourcekit (Swift) viene con Xcode, jdtls (Java) lo arranca java.lua
-- y rust-analyzer lo arranca rustaceanvim.
local servers = {
  -- JavaScript, TypeScript, React y React Native
  vtsls = {
    settings = {
      vtsls = { autoUseWorkspaceTsdk = true },
      typescript = {
        updateImportsOnFileMove = { enabled = "always" },
        inlayHints = {
          parameterNames = { enabled = "literals" },
          functionLikeReturnTypes = { enabled = true },
        },
      },
    },
  },
  eslint = {},

  -- Web
  html = { filetypes = { "html", "blade" } },
  cssls = {},
  tailwindcss = {
    settings = {
      tailwindCSS = { classFunctions = { "cn", "cva", "clsx", "tw" } },
    },
  },
  emmet_language_server = {
    filetypes = { "html", "blade", "css", "scss", "javascriptreact", "typescriptreact" },
  },

  -- Datos y configuración
  jsonls = {
    settings = {
      json = { validate = { enable = true } },
    },
    before_init = function(_, config) config.settings.json.schemas = require("schemastore").json.schemas() end,
  },
  yamlls = {
    settings = {
      yaml = { schemaStore = { enable = false, url = "" } },
    },
    before_init = function(_, config) config.settings.yaml.schemas = require("schemastore").yaml.schemas() end,
  },
  taplo = {},
  dockerls = {},
  docker_compose_language_service = {},
  bashls = {},

  -- PHP y Laravel
  intelephense = {
    init_options = { globalStoragePath = vim.fn.stdpath("cache") .. "/intelephense" },
    settings = {
      intelephense = { files = { maxSize = 5000000 } },
    },
  },
  -- Rutas, vistas, config y .env. Sin un archivo artisan arranca sin raíz y se cae.
  laravel_ls = { workspace_required = true },

  -- Go
  gopls = {
    settings = {
      gopls = {
        gofumpt = true,
        staticcheck = true,
        semanticTokens = true,
        analyses = { unusedparams = true, unusedwrite = true, shadow = true },
        hints = { parameterNames = true, assignVariableTypes = true },
      },
    },
  },

  -- Kotlin
  kotlin_lsp = {},

  -- Lua
  lua_ls = {
    settings = {
      Lua = { completion = { callSnippet = "Replace" }, workspace = { checkThirdParty = false } },
    },
  },
}

local function on_attach(ev)
  local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc }) end

  map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Ir a la definición")
  map("n", "gD", vim.lsp.buf.declaration, "Ir a la declaración")
  map("n", "grr", function() Snacks.picker.lsp_references() end, "Ver referencias")
  map("n", "gri", function() Snacks.picker.lsp_implementations() end, "Ir a la implementación")
  map("n", "grt", function() Snacks.picker.lsp_type_definitions() end, "Ir al tipo")
  map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Acciones de código")
  map("n", "<leader>cr", vim.lsp.buf.rename, "Renombrar símbolo")
  map("n", "<F2>", vim.lsp.buf.rename, "Renombrar símbolo")
  map("n", "<leader>cd", vim.diagnostic.open_float, "Ver problema de la línea")
  map("n", "<leader>cs", function() Snacks.picker.lsp_symbols() end, "Símbolos del archivo")
  map("n", "<leader>cS", function() Snacks.picker.lsp_workspace_symbols() end, "Símbolos del proyecto")
  map("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", "Estado de LSP")
end

return {
  { "b0o/SchemaStore.nvim" },

  {
    "mrcjkb/rustaceanvim",
    lazy = false,
    init = function()
      vim.g.rustaceanvim = function()
        return {
          server = {
            capabilities = require("blink.cmp").get_lsp_capabilities(),
            default_settings = {
              ["rust-analyzer"] = { check = { command = "clippy" } },
            },
          },
        }
      end
    end,
  },

  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = {},
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      run_on_start = not vim.env.CI,
      ensure_installed = {
        -- LSP
        "vtsls",
        "eslint-lsp",
        "html-lsp",
        "css-lsp",
        "tailwindcss-language-server",
        "emmet-language-server",
        "json-lsp",
        "yaml-language-server",
        "taplo",
        "dockerfile-language-server",
        "docker-compose-language-service",
        "bash-language-server",
        "intelephense",
        "laravel-ls",
        "gopls",
        "rust-analyzer",
        "kotlin-lsp",
        "lua-language-server",
        "jdtls",
        -- Formato
        "prettierd",
        "stylua",
        "goimports",
        "gofumpt",
        "pint",
        "blade-formatter",
        "ktlint",
        -- Lint
        "golangci-lint",
        "hadolint",
        -- Debug
        "js-debug-adapter",
        "php-debug-adapter",
        "delve",
        "java-debug-adapter",
        "java-test",
        "kotlin-debug-adapter",
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "b0o/SchemaStore.nvim", "saghen/blink.cmp" },
    config = function()
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
        callback = on_attach,
      })

      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      vim.lsp.config("sourcekit", { cmd = { "xcrun", "sourcekit-lsp" } })
      vim.lsp.enable("sourcekit")

      for name, config in pairs(servers) do
        vim.lsp.config(name, config)
        vim.lsp.enable(name)
      end
    end,
  },
}
