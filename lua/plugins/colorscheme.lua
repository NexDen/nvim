return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      integrations = {
        treesitter = true,
        native_lsp = { enabled = true },
      },
    },
  },
}
