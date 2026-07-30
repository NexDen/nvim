vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_picker_preview",
  callback = function(args)
    vim.bo[args.buf].fileformat = "dos"
  end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged", "FocusGained" }, {
  callback = function()
    require("config.statusline").refresh_git_branch()
  end,
})
