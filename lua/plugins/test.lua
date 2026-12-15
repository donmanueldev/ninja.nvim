local function run(fn)
  return function() fn(require("neotest")) end
end

return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "V13Axel/neotest-pest",
      "olimorris/neotest-phpunit",
      "marilari88/neotest-vitest",
      "nvim-neotest/neotest-jest",
      { "fredrikaverpil/neotest-golang", version = "*" },
      "mrcjkb/rustaceanvim",
    },
    keys = {
      { "<leader>tr", run(function(nt) nt.run.run() end), desc = "Test más cercano" },
      { "<leader>tt", run(function(nt) nt.run.run(vim.fn.expand("%")) end), desc = "Tests del archivo" },
      { "<leader>tT", run(function(nt) nt.run.run(vim.uv.cwd()) end), desc = "Todos los tests" },
      { "<leader>tl", run(function(nt) nt.run.run_last() end), desc = "Repetir último" },
      { "<leader>td", run(function(nt) nt.run.run({ strategy = "dap" }) end), desc = "Depurar test" },
      { "<leader>tS", run(function(nt) nt.run.stop() end), desc = "Detener" },
      { "<leader>tw", run(function(nt) nt.watch.toggle(vim.fn.expand("%")) end), desc = "Vigilar archivo" },
      { "<leader>ts", run(function(nt) nt.summary.toggle() end), desc = "Panel de tests" },
      { "<leader>to", run(function(nt) nt.output.open({ enter = true, auto_close = true }) end), desc = "Ver salida" },
      { "<leader>tO", run(function(nt) nt.output_panel.toggle() end), desc = "Panel de salida" },
      { "]t", run(function(nt) nt.jump.next({ status = "failed" }) end), desc = "Siguiente test fallido" },
      { "[t", run(function(nt) nt.jump.prev({ status = "failed" }) end), desc = "Test fallido anterior" },
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-pest"),
          require("neotest-phpunit")({
            root_ignore_files = { "tests/Pest.php" },
          }),
          require("neotest-vitest"),
          require("neotest-jest")({ jestCommand = "npx jest" }),
          require("neotest-golang")(),
          require("rustaceanvim.neotest"),
        },
        status = { virtual_text = true },
        output = { open_on_run = false },
        quickfix = { open = false },
      })
    end,
  },
}
