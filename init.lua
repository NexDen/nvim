require("config.lazy")
require("config.autocmds")
vim.cmd.colorscheme("catppuccin")
vim.opt.number = true
vim.opt.relativenumber = false
vim.opt.ignorecase = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4 
vim.opt.expandtab = true
vim.opt.wrap = false
vim.keymap.set("n", "<C-m>", "<cmd>popup PopUp<cr>", { desc = "Open context menu" })
vim.keymap.set("n", "<C-n>", function()
  vim.diagnostic.open_float()
  end, { desc = "Open diagnostic menu" })

-- Go to implementation
local function goto_implementation()
  Snacks.picker.lsp_implementations()
end
vim.keymap.set("n", "gri", goto_implementation, { desc = "Go to implementation" })

vim.keymap.set({ "n", "v" }, "<C-Right>", "<Plug>WordMotion_w", { desc = "Move by code element" })
vim.keymap.set({ "n", "v" }, "<C-Left>", "<Plug>WordMotion_b", { desc = "Move by code element" })
vim.keymap.set("i", "<C-Right>", "<Cmd>call wordmotion#motion(1, 'n', '', 0, [])<CR>", { desc = "Move by code element (insert)" })
vim.keymap.set("i", "<C-Left>", "<Cmd>call wordmotion#motion(1, 'n', 'b', 0, [])<CR>", { desc = "Move by code element (insert)" })
vim.opt.fileformats = { "unix", "dos", "mac" } -- support CRLF
vim.opt.splitright = true
vim.opt.equalalways = false
vim.opt.clipboard = "unnamedplus" -- support Zorin
vim.keymap.set("i", "<S-Tab>", "<C-d>", { desc = "Unindent" })
vim.keymap.set("v", "<Tab>", ">gv", { desc = "Indent selection" })
vim.keymap.set("v", "<S-Tab>", "<gv", { desc = "Unindent selection" })
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
-- had to rewrite the statusline from scratch
vim.o.statusline = table.concat({
  [[%<%f %h%w%m%r ]],
  [[%{%luaeval('require("config.statusline").git_branch()')%} ]],
  [[%{% luaeval('(require(''vim._core.util'').term_exitcode and require(''vim._core.util'').term_exitcode()) or '''' ')%}]],
  [[%=]],
  [[%{% luaeval('(package.loaded[''vim.ui''] and vim.ui.progress_status and vim.api.nvim_get_current_win() == tonumber(vim.g.actual_curwin or -1) and vim.ui.progress_status()) or '''' ')%}]],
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

vim.keymap.set("n", "<A-Down>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-Up>", ":m .-2<CR>==", { desc = "Move line up" })
vim.keymap.set("i", "<A-Down>", "<Esc>:m .+1<CR>==gi", { desc = "Move line down" })
vim.keymap.set("i", "<A-Up>", "<Esc>:m .-2<CR>==gi", { desc = "Move line up" })
vim.keymap.set("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- TODO: these don't work atm
vim.keymap.set("n", "<k4>", "<C-w><", { desc = "Shrink window width" })
vim.keymap.set("n", "<k6>", "<C-w>>", { desc = "Expand window width" })

-- make "vr" turn into "vertical resize"
vim.cmd([[cnoreabbrev <expr> vr (getcmdtype() ==# ':' && getcmdline() ==# 'vr') ? 'vertical resize' : 'vr']])
vim.cmd([[cnoreabbrev <expr> vst (getcmdtype() ==# ':' && getcmdline() ==# 'vst') ? 'vsplit \| terminal' : 'vst']])

