-- Run from the repo root: nvim --headless -u NONE -l tests/publish_spec.lua
vim.opt.rtp:prepend(vim.fn.getcwd())

local LINK = "https://brewpage.app/x/a1b2c3d4e5"
local MANAGE = "https://brewpage.app/manage/html/x/a1b2c3d4e5#k=secret"
local API = "https://brewpage.app/api/html"
local HINT = " (edit or delete: :BrewPageCopyManageURL)"

local cases = {
  {
    name = "GIVEN default config WHEN a buffer is published THEN the link is unlisted and the management link is copied on request",
    answer = { link = LINK, listed = false, manageUrl = MANAGE },
    want = {
      url = API,
      link = LINK,
      copied = { LINK, MANAGE },
      messages = { "Published (unlisted link): " .. LINK .. HINT, "Copied the management link. Keep it private." },
    },
  },
  {
    name = "GIVEN default_ns = public WHEN a buffer is published THEN it is listed and the message says so",
    opts = { default_ns = "public" },
    answer = { link = LINK, listed = true, manageUrl = MANAGE },
    want = {
      url = API .. "?ns=public",
      link = LINK,
      copied = { LINK, MANAGE },
      messages = {
        "Published (public, listed in the gallery): " .. LINK .. HINT,
        "Copied the management link. Keep it private.",
      },
    },
  },
  {
    name = "GIVEN an answer without a management link WHEN it is requested THEN the previous page's link is not copied",
    answer = { link = LINK, listed = false },
    want = {
      url = API,
      link = LINK,
      copied = { LINK },
      messages = { "Published (unlisted link): " .. LINK, "No management link for the last published page" },
    },
  },
}

for _, case in ipairs(cases) do
  package.loaded.brewpage = nil
  local brewpage = require("brewpage")
  brewpage.setup(case.opts)
  local answer = { link = LINK, listed = false, manageUrl = "https://brewpage.app/manage/html/x/previous00#k=old" }
  local got
  vim.fn.system = function(cmd)
    got.url = cmd[#cmd]
    return vim.json.encode(answer) .. "\n201"
  end
  vim.fn.setreg = function(_, value)
    table.insert(got.copied, value)
  end
  vim.notify = function(message)
    table.insert(got.messages, message)
  end
  got = { copied = {}, messages = {} }
  brewpage.publish_buffer()

  got = { copied = {}, messages = {} }
  answer = case.answer
  got.link = brewpage.publish_buffer()
  brewpage.copy_manage_url()

  assert(vim.deep_equal(case.want, got), case.name .. "\nwant " .. vim.inspect(case.want) .. "\ngot " .. vim.inspect(got))
  print("ok - " .. case.name)
end
