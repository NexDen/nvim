return {
  "supermaven-inc/supermaven-nvim",
  config = function()
    require("supermaven-nvim").setup({
    -- the color of the suggestion text used to be the same as the comment color, making it
    -- hard to read while deleting a comment.
      color = {
        suggestion_color = "#ffffff",
        cterm = 244,
      },
    })
  end,
}
