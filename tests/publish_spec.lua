-- Run from the repo root: nvim --headless -u NONE -l tests/publish_spec.lua
vim.opt.rtp:prepend(vim.fn.getcwd())

local LINK = "https://brewpage.app/x/a1b2c3d4e5"
local API = "https://brewpage.app/api/html"

local cases = {
  {
    name = "GIVEN default config WHEN a buffer is published THEN no namespace is sent and the link is unlisted",
    listed = false,
    want = { url = API, link = LINK, copied = LINK, message = "Published (unlisted link): " .. LINK },
  },
  {
    name = "GIVEN default_ns = public WHEN a buffer is published THEN it is listed and the message says so",
    opts = { default_ns = "public" },
    listed = true,
    want = {
      url = API .. "?ns=public",
      link = LINK,
      copied = LINK,
      message = "Published (public, listed in the gallery): " .. LINK,
    },
  },
}

for _, case in ipairs(cases) do
  package.loaded.brewpage = nil
  local brewpage = require("brewpage")
  brewpage.setup(case.opts)
  local got = {}
  vim.fn.system = function(cmd)
    got.url = cmd[#cmd]
    return vim.json.encode({ link = LINK, listed = case.listed }) .. "\n201"
  end
  vim.fn.setreg = function(_, value)
    got.copied = value
  end
  vim.notify = function(message)
    got.message = message
  end

  got.link = brewpage.publish_buffer()

  assert(vim.deep_equal(case.want, got), case.name .. "\nwant " .. vim.inspect(case.want) .. "\ngot " .. vim.inspect(got))
  print("ok - " .. case.name)
end
