return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  lazy = false,
  keys = {
    { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file explorer" },
  },
  opts = {
    view = { width = 50 },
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
