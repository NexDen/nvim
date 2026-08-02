return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    signs = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
      untracked = { text = "┆" },
    },
    on_attach = function(bufnr)
      local gitsigns = require("gitsigns")

      local function map(mode, l, r, desc, opts)
        opts = vim.tbl_extend("force", { buffer = bufnr, desc = desc }, opts or {})
        vim.keymap.set(mode, l, r, opts)
      end

      map("n", "]c", function()
        if vim.wo.diff then
          return "]c"
        end
        vim.schedule(gitsigns.next_hunk)
        return "<Ignore>"
      end, "Next git hunk", { expr = true })

      map("n", "[c", function()
        if vim.wo.diff then
          return "[c"
        end
        vim.schedule(gitsigns.prev_hunk)
        return "<Ignore>"
      end, "Prev git hunk", { expr = true })

      map("n", "<leader>hp", gitsigns.preview_hunk, "Preview git hunk")
      map("n", "<leader>hs", gitsigns.stage_hunk, "Stage git hunk")
      map("n", "<leader>hr", gitsigns.reset_hunk, "Reset git hunk")
      map("n", "<leader>hb", gitsigns.blame_line, "Blame line")
    end,
  },
}
