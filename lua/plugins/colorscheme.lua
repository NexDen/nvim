-- catpuccin colorscheme
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      transparent_background = true,
      integrations = {
        treesitter = true,
        native_lsp = { enabled = true },
      },
    },
  },
}
