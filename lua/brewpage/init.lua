-- brewpage/init.lua - Main brewpage module for Neovim

local M = {}

local config = {
  endpoint = "https://brewpage.app/api/html",
  default_ns = "public",
}

local last_url = nil

--- Setup brewpage configuration
---@param opts? table Configuration options
function M.setup(opts)
  if opts then
    config = vim.tbl_deep_extend("force", config, opts)
  end
end

--- Publish content to brewpage.app
---@param content string Content to publish
---@param ns? string Namespace (defaults to config.default_ns)
local function publish(content, ns)
  ns = ns or config.default_ns

  local payload = vim.json.encode({ content = content, ns = ns })
  local cmd = {
    "curl",
    "-sfL",
    "-X", "POST",
    "-H", "Content-Type: application/json",
    "-d", payload,
    config.endpoint,
  }

  local result = vim.fn.system(cmd)

  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to publish to brewpage: " .. result, vim.log.levels.ERROR)
    return nil
  end

  local ok, response = pcall(vim.json.decode, result)
  if not ok then
    vim.notify("Failed to parse brewpage response", vim.log.levels.ERROR)
    return nil
  end

  if response.shortId and response.ns then
    last_url = ("https://brewpage.app/%s/%s"):format(response.ns, response.shortId)
    vim.fn.setreg("+", last_url)
    vim.notify(("Published to: %s"):format(last_url), vim.log.levels.INFO)
    return last_url
  else
    vim.notify("Invalid response from brewpage", vim.log.levels.ERROR)
    return nil
  end
end

--- Publish current buffer to brewpage
function M.publish_buffer()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, true)
  local content = table.concat(lines, "\n")
  publish(content)
end

--- Publish selection (line1, line2 are 1-indexed, inclusive)
---@param line1 integer First line of range
---@param line2 integer Last line of range
function M.publish_selection(line1, line2)
  local lines = vim.api.nvim_buf_get_lines(0, line1 - 1, line2, true)
  local content = table.concat(lines, "\n")
  publish(content)
end

--- Copy last published URL to clipboard
function M.copy_last_url()
  if last_url then
    vim.fn.setreg("+", last_url)
    vim.notify(("Copied: %s"):format(last_url), vim.log.levels.INFO)
  else
    vim.notify("No URL published yet", vim.log.levels.WARN)
  end
end

return M
