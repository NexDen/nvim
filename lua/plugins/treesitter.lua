return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install({ "c_sharp", "lua", "vim", "vimdoc", "markdown" })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "cs", "lua", "vim", "help", "markdown" },
      callback = function()
        vim.treesitter.start()
      end,
    })
  end,
}
