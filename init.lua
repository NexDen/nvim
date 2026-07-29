require("config.lazy")
vim.cmd.colorscheme("catppuccin")
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4 
vim.opt.expandtab = true 
vim.keymap.set("n", "<C-m>", "<cmd>popup PopUp<cr>", { desc = "Open context menu" })
vim.keymap.set("n", "<C-n>", function()
  vim.diagnostic.open_float()
  end, { desc = "Open diagnostic menu" })


vim.keymap.set({ "n", "v" }, "<C-Right>", "<Plug>WordMotion_w", { desc = "Move by code element" })
vim.keymap.set({ "n", "v" }, "<C-Left>", "<Plug>WordMotion_b", { desc = "Move by code element" })
vim.keymap.set("i", "<C-Right>", "<Esc>l<Plug>WordMotion_wi", { desc = "Move by code element (insert)" })
vim.keymap.set("i", "<C-Left>", "<Esc><Plug>WordMotion_bi", { desc = "Move by code element (insert)" })
vim.opt.fileformats = { "unix", "dos", "mac" }
vim.opt.splitright = true
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
vim.o.statusline = table.concat({
  [[%<%f %h%w%m%r ]],
  [[%{% v:lua.require('vim._core.util').term_exitcode() %}]],
  [[%=]],
  [[%{% luaeval('(package.loaded[''vim.ui''] and vim.api.nvim_get_current_win() == tonumber(vim.g.actual_curwin or -1) and vim.ui.progress_status()) or '''' ')%}]],
  [[%{% &showcmdloc == 'statusline' ? '%-10.S ' : '' %}]],
  [[%{% exists('b:keymap_name') ? '<'..b:keymap_name..'> ' : '' %}]],
  [[%{% &busy > 0 ? '◐ ' : '' %}]],
  [[%{%luaeval('require("config.statusline").workspace_diagnostics()')%} ]],
  [[%{% &ruler ? ( &rulerformat == '' ? '%-14.(%l,%c%V%) %P' : &rulerformat ) : '' %}]],
})

vim.keymap.set("i", "<C-w><Left>", "<Esc><C-w>h", { desc = "Window left (insert)" })
vim.keymap.set("i", "<C-w><Right>", "<Esc><C-w>l", { desc = "Window right (insert)" })
vim.keymap.set("i", "<C-w><Up>", "<Esc><C-w>k", { desc = "Window up (insert)" })
vim.keymap.set("i", "<C-w><Down>", "<Esc><C-w>j", { desc = "Window down (insert)" })
