vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_picker_preview",
  callback = function(args)
    vim.bo[args.buf].fileformat = "dos"
  end,
})
