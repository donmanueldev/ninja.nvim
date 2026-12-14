return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "bash",
        "blade",
        "css",
        "diff",
        "dockerfile",
        "git_config",
        "git_rebase",
        "gitcommit",
        "gitignore",
        "go",
        "gomod",
        "gosum",
        "gowork",
        "html",
        "java",
        "javascript",
        "jsdoc",
        "json",
        "kotlin",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "php",
        "php_only",
        "phpdoc",
        "query",
        "regex",
        "rust",
        "scss",
        "sql",
        "swift",
        "toml",
        "tsx",
        "typescript",
        "vim",
        "vimdoc",
        "xml",
        "yaml",
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(ev)
          if pcall(vim.treesitter.start, ev.buf) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  { "windwp/nvim-ts-autotag", event = { "BufReadPre", "BufNewFile" }, opts = {} },
  { "folke/ts-comments.nvim", event = "VeryLazy", opts = {} },

  {
    "nvim-mini/mini.nvim",
    event = "VeryLazy",
    config = function()
      require("mini.ai").setup()
      require("mini.pairs").setup()
      require("mini.surround").setup()
    end,
  },

  -- Multicursor: <C-n> añade la siguiente coincidencia, como Cmd+D en VS Code
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    keys = {
      {
        "<C-n>",
        function() require("multicursor-nvim").matchAddCursor(1) end,
        mode = { "n", "x" },
        desc = "Cursor en la siguiente coincidencia",
      },
      {
        "<leader>mA",
        function() require("multicursor-nvim").matchAllAddCursors() end,
        mode = { "n", "x" },
        desc = "Cursor en todas las coincidencias",
      },
      {
        "<C-LeftMouse>",
        function() require("multicursor-nvim").handleMouse() end,
        desc = "Añadir cursor con el ratón",
      },
    },
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()
      mc.addKeymapLayer(function(set)
        set({ "n", "x" }, "<C-x>", function() mc.matchSkipCursor(1) end, { desc = "Saltar esta coincidencia" })
        set("n", "<Esc>", function()
          if mc.cursorsEnabled() then
            mc.clearCursors()
          else
            mc.enableCursors()
          end
        end)
      end)
    end,
  },

  {
    "MagicDuck/grug-far.nvim",
    cmd = "GrugFar",
    keys = {
      { "<leader>fs", function() require("grug-far").open() end, desc = "Buscar y reemplazar en el proyecto" },
      {
        "<leader>fS",
        function() require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } }) end,
        desc = "Buscar y reemplazar en este archivo",
      },
      {
        "<leader>fs",
        function() require("grug-far").with_visual_selection() end,
        mode = "x",
        desc = "Reemplazar la selección en el proyecto",
      },
    },
    opts = { headerMaxWidth = 80 },
  },

  -- Sesión por carpeta y rama: cada worktree recuerda sus archivos abiertos
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = { branch = true },
    keys = {
      { "<leader>Sr", function() require("persistence").load() end, desc = "Restaurar sesión de esta carpeta" },
      {
        "<leader>Sl",
        function() require("persistence").load({ last = true }) end,
        desc = "Restaurar la última sesión",
      },
      { "<leader>Ss", function() require("persistence").select() end, desc = "Elegir sesión" },
      { "<leader>Sd", function() require("persistence").stop() end, desc = "No guardar esta sesión" },
    },
  },

  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = { completions = { blink = { enabled = true } } },
    keys = {
      { "<leader>um", "<Cmd>RenderMarkdown toggle<CR>", ft = "markdown", desc = "Vista de Markdown" },
    },
  },
}
