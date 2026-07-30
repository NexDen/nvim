return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  lazy = false,
  keys = {
    { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file explorer" },
  },
  opts = {
    view = { width = 50 },
    diagnostics = {
      enable = true,
      show_on_dirs = true,
      show_on_open_dirs = true,
      severity = {
        min = vim.diagnostic.severity.ERROR,
        max = vim.diagnostic.severity.ERROR,
      },
    },
    renderer = {
        group_empty = true,
        icons = {
            show = {
                git = true,
            },
            glyphs = {
                git = {
                    unstaged = "U"
                }
            }


        }

    },

    filters = { dotfiles = false },
    on_attach = function(bufnr)
      require("nvim-tree.api").map.on_attach.default(bufnr)
      vim.keymap.del("n", ".", { buffer = bufnr }) -- disable ".." binding on tree view
    end,
  },
  config = function(_, opts)
    require("nvim-tree").setup(opts)

    -- auto-open on startup
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        require("nvim-tree.api").tree.open()
      end,
    })
  end,
}
