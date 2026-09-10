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

  -- The API takes the namespace as a query parameter; the body carries only content.
  local payload = vim.json.encode({ content = content })
  local cmd = {
    "curl",
    "-sS",
    "-X", "POST",
    "-H", "Content-Type: application/json",
    "-w", "\n%{http_code}",
    "--data-binary", payload,
    ("%s?ns=%s"):format(config.endpoint, vim.uri_encode(ns)),
  }

  local result = vim.fn.system(cmd)

  if vim.v.shell_error ~= 0 then
    vim.notify("Failed to reach brewpage: " .. result, vim.log.levels.ERROR)
    return nil
  end

  -- curl appends the status code on its own trailing line via -w
  local body, status = result:match("^(.*)\n(%d+)%s*$")
  local ok, response = pcall(vim.json.decode, body or "")

  if status ~= "200" and status ~= "201" then
    local detail = ok and response.message or vim.trim(result)
    vim.notify(("brewpage returned HTTP %s: %s"):format(status or "?", detail), vim.log.levels.ERROR)
    return nil
  end

  if not ok then
    vim.notify("Failed to parse brewpage response", vim.log.levels.ERROR)
    return nil
  end

  if not response.link then
    vim.notify("Invalid response from brewpage", vim.log.levels.ERROR)
    return nil
  end

  last_url = response.link
  vim.fn.setreg("+", last_url)
  vim.notify(("Published to: %s"):format(last_url), vim.log.levels.INFO)
  return last_url
end

--- Publish current buffer to brewpage
---@return string? url Published page URL, or nil on failure
function M.publish_buffer()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, true)
  local content = table.concat(lines, "\n")
  return publish(content)
end

--- Publish selection (line1, line2 are 1-indexed, inclusive)
---@param line1 integer First line of range
---@param line2 integer Last line of range
---@return string? url Published page URL, or nil on failure
function M.publish_selection(line1, line2)
  local lines = vim.api.nvim_buf_get_lines(0, line1 - 1, line2, true)
  local content = table.concat(lines, "\n")
  return publish(content)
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
