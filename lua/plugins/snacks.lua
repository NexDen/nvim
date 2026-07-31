-- mm snacks
-- TODO: make this search for text in all files in the project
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
        require("snacks").picker.smart({ finders = { "buffers", "recent", "files", "grep" } })
      end,
      desc = "Search everywhere",
    },    
  },
}
