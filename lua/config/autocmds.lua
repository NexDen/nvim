vim.api.nvim_create_autocmd("FileType", {
  pattern = "snacks_picker_preview",
  callback = function(args)
    vim.bo[args.buf].fileformat = "dos" -- i dont like seeing ^M in the preview
  end,
})


vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged", "FocusGained" }, {
  callback = function()
    require("config.statusline").refresh_git_branch()
  end,
})

vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argc() == 0 then
      require("persistence").load() -- load previous windows and buffers on startup
    end
  end,
  nested = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local bufnr = args.buf
    vim.keymap.set({ "n", "v" }, "<A-CR>", vim.lsp.buf.code_action, {
      buffer = bufnr,
      desc = "Apply code action", -- rider ahh feature
    })
  end,
})
