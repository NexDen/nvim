local M = {}

local git_branch_cache = ""

local function compute_git_branch()
  local root = vim.fs.root(0, ".git")
  if not root then
    return ""
  end

  local f = io.open(root .. "/.git/HEAD", "r")
  if not f then
    return ""
  end

  local content = f:read("*l")
  f:close()
  if not content then
    return ""
  end

  return content:match("ref: refs/heads/(.+)") or content:sub(1, 7)
end

function M.refresh_git_branch()
  git_branch_cache = compute_git_branch()
end

function M.git_branch()
  if git_branch_cache == "" then
    return ""
  end
  return " " .. git_branch_cache
end

-- show diagnostics in statusline
function M.workspace_diagnostics()
  local diagnostics = vim.diagnostic.get(nil, { severity = vim.diagnostic.severity.ERROR })

  if #diagnostics == 0 then
    return ""
  end

  local files = {}
  for _, d in ipairs(diagnostics) do
    files[d.bufnr] = true
  end

  local file_count = vim.tbl_count(files)
  local error_word = #diagnostics == 1 and "error" or "errors"
  local file_word = file_count == 1 and "file" or "files"

  return string.format("%d %s in %d %s", #diagnostics, error_word, file_count, file_word)
end

return M
