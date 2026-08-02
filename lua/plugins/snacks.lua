-- mm snacks
local open_smart, open_grep

open_smart = function(query)
  require("snacks").picker.smart({
    multi = { "buffers", "recent", "files" },
    pattern = query,
    win = {
      input = {
        keys = {
          ["<c-g>"] = { "grep_contents", mode = { "i", "n" } },
        },
      },
    },
    actions = {
      grep_contents = function(picker)
        local q = picker.input:get()
        picker:close()
        open_grep(q)
      end,
    },
  })
end

open_grep = function(query)
  require("snacks").picker.grep({
    search = query,
    win = {
      input = {
        keys = {
          ["<c-g>"] = { "smart_mode", mode = { "i", "n" } },
        },
      },
    },
    actions = {
      smart_mode = function(picker)
        local q = picker.input:get()
        picker:close()
        open_smart(q)
      end,
    },
  })
end

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    picker = {},
    image = {enabled = true}
  },
  keys = {
    {
      "<leader><leader>",
      function()
        open_smart()
      end,
      desc = "Search everywhere (<C-g> to toggle file-contents search)",
    },
  },
}
