# brewpage-nvim

Neovim plugin to publish buffer and selection content to [brewpage.app](https://brewpage.app) with a single command.

## Installation

### lazy.nvim
```lua
{
  "kochetkov-ma/brewpage-nvim",
  cmd = { "BrewPagePublish", "BrewPagePublishSelection", "BrewPageCopyURL", "BrewPageCopyManageURL" },
  config = function()
    require("brewpage").setup()
  end,
}
```

### packer.nvim
```lua
use {
  "kochetkov-ma/brewpage-nvim",
  config = function()
    require("brewpage").setup()
  end,
}
```

### vim-plug
```vim
Plug "kochetkov-ma/brewpage-nvim"
```

Then add to your init.lua:
```lua
require("brewpage").setup()
```

## Usage

### Commands

- `:BrewPagePublish` — Publish entire current buffer
- `:BrewPagePublishSelection` — Publish visual selection (or line range with `:line1,line2BrewPagePublishSelection`)
- `:BrewPageCopyURL` — Copy last published URL to clipboard
- `:BrewPageCopyManageURL` — Copy the management link of the last published page: open it in a browser to edit or delete the page. Keep it private, anyone who has it can do the same. The plugin holds it in memory only, so copy it before you quit Neovim or publish another page.

A successful publish reports the page URL and copies it to the `+` register, so
`:BrewPageCopyURL` is only needed to recover it later.

### Who can see a page

Pages are unlisted by default: only people with the link can open them. To list your pages in the public BrewPage gallery, where anyone and search engines can find them, set `default_ns = "public"`. The message after each publish says which one you got.

### Configuration

```lua
require("brewpage").setup({
  endpoint = "https://brewpage.app/api/html",  -- brewpage API endpoint
  -- default_ns = "public",                     -- list pages in the public gallery (default: unlisted)
})
```

### Example: Key Mappings

```lua
local brewpage = require("brewpage")
vim.keymap.set("n", "<leader>bp", brewpage.publish_buffer, { noremap = true, silent = true })
vim.keymap.set("v", "<leader>bp", ":BrewPagePublishSelection<CR>", { noremap = true, silent = true })
vim.keymap.set("n", "<leader>bc", brewpage.copy_last_url, { noremap = true, silent = true })
```

## Requirements

- Neovim ≥ 0.10 (for `vim.uri_encode`)
- `curl` available in `$PATH`

## License

MIT © Maksim Kochetkov 2026

---

[brewpage-templates](https://github.com/kochetkov-ma/brewpage-templates) has the code of the 27 official templates, one HTML file each, such as games, forms, polls and planners that save what visitors enter.

Also by the author: [Yasna](https://yasna.bot) — personal AI assistant for work and family: reminders, shopping, budget and plans in one chat on Telegram and MAX.
