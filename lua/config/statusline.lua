local M = {}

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
