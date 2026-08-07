return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  lazy = false,
  keys = {
    { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file explorer" },
    {
      "<leader>cd",
      function()
        require("nvim-tree.api").tree.change_root(vim.fn.expand("%:p:h"))
      end,
      desc = "Rebase current directory",
    },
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
                    unstaged = "U" -- U is better frfr
                }
            }


        }

    },

    filters = { 
        dotfiles = false,
        git_ignored = false
    },
    on_attach = function(bufnr)
      require("nvim-tree.api").map.on_attach.default(bufnr)
      vim.keymap.del("n", ".", { buffer = bufnr }) -- disable ".." binding on tree view
    end,
  },
  config = function(_, opts)
    require("nvim-tree").setup(opts)

    -- pin the tree's width so opening/closing other splits (e.g. dapui) can't
    -- shrink or grow it via 'equalalways'
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "NvimTree",
      callback = function()
        vim.opt_local.winfixwidth = true
      end,
    })

    -- if the tree is open, close it when leaving nvim
    vim.api.nvim_create_autocmd("VimLeavePre", {
      callback = function()
        if require("nvim-tree.view").is_visible() then
          require("nvim-tree.api").tree.close()
        end
      end,
    })

    -- reopen the tree once a session has been restored
    vim.api.nvim_create_autocmd("User", {
      pattern = "PersistenceLoadPost",
      callback = function()
        require("nvim-tree.api").tree.open()
      end,
    })

    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        if vim.fn.argc() == 0 and vim.fn.filereadable(require("persistence").current()) == 1 then
          return
        end
        require("nvim-tree.api").tree.open()
      end,
    })
  end,
}
