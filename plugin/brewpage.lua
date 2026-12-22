-- brewpage.lua - Neovim plugin for brewpage.app integration
-- Registers user commands on plugin load

if vim.g.loaded_brewpage then
  return
end
vim.g.loaded_brewpage = true

local brewpage = require("brewpage")

vim.api.nvim_create_user_command("BrewPagePublish", function()
  brewpage.publish_buffer()
end, { desc = "Publish current buffer to brewpage.app" })

vim.api.nvim_create_user_command("BrewPagePublishSelection", function(opts)
  brewpage.publish_selection(opts.line1, opts.line2)
end, {
  desc = "Publish visual selection to brewpage.app",
  range = true,
})

vim.api.nvim_create_user_command("BrewPageCopyURL", function()
  brewpage.copy_last_url()
end, { desc = "Copy last published brewpage URL to clipboard" })

vim.api.nvim_create_user_command("BrewPageCopyManageURL", function()
  brewpage.copy_manage_url()
end, { desc = "Copy the private management link of the last published brewpage page" })
