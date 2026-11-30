# brewpage-nvim

Neovim plugin to publish buffer and selection content to [brewpage.app](https://brewpage.app) with a single command.

## Installation

### lazy.nvim
```lua
{
  "kochetkov-ma/brewpage-nvim",
  cmd = { "BrewPagePublish", "BrewPagePublishSelection", "BrewPageCopyURL" },
  config = function()
    require("brewpage").setup({
      endpoint = "https://brewpage.app/api/html",
      default_ns = "public",
    })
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

A successful publish reports the page URL and copies it to the `+` register, so
`:BrewPageCopyURL` is only needed to recover it later.

### Configuration

```lua
require("brewpage").setup({
  endpoint = "https://brewpage.app/api/html",  -- brewpage API endpoint
  default_ns = "public",                        -- default namespace
})
```

### Example: Key Mappings

```lua
local brewpage = require("brewpage")
vim.keymap.set("n", "<leader>bp", brewpage.publish_buffer, { noremap = true, silent = true })
vim.keymap.set("v", "<leader>bp", function() vim.cmd.BrewPagePublishSelection() end, { noremap = true, silent = true })
vim.keymap.set("n", "<leader>bc", brewpage.copy_last_url, { noremap = true, silent = true })
```

## Requirements

- Neovim ≥ 0.10 (for `vim.json.encode`)
- `curl` available in `$PATH`

## License

MIT © Maksim Kochetkov 2026

---

Also by the author: [Yasna](https://yasna.bot) — personal AI assistant for work and family: reminders, shopping, budget and plans in one chat on Telegram and MAX.
