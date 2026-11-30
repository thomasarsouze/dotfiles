local notes_dir = "/Users/arsouze/test_notes/"

local function download_webpage(url)
  if not url or url == "" then
    print("Usage: :DownloadWebPage <url>")
    return
  end

  local convert = vim.fn.expand("convert_html")

  local cmd = vim.fn.shellescape(convert) .. " " .. vim.fn.shellescape(url) .. " -o " .. vim.fn.shellescape(notes_dir)
  local output = vim.fn.systemlist(cmd)

  if vim.v.shell_error ~= 0 then
    print("Shell error: " .. vim.v.shell_error)
    print(vim.inspect(output))
    return
  end

  local filepath = nil
  for _, line in ipairs(output) do
    local path = line:match("Markdown généré : (.+)")
    if path then
      filepath = vim.fn.expand(path)
      break
    end
  end

  if not filepath then
    print("Could not locate generated markdown file")
    print(vim.inspect(output))
    return
  end

  vim.cmd("edit " .. vim.fn.fnameescape(filepath))
  print("Saved to " .. filepath)
end

-- Create command
vim.api.nvim_create_user_command("DownloadWebPage", function(opts)
  download_webpage(opts.args)
end, {
  nargs = 1,
})
