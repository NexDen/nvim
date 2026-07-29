return {
  "chaoren/vim-wordmotion",
  init = function()
    -- use a custom prefix so it doesn't silently override w/b/e globally
    vim.g.wordmotion_prefix = "<LocalLeader>"
  end,
}
