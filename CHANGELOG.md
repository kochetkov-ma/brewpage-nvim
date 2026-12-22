# Changelog

## 2026-12-22

- New command `:BrewPageCopyManageURL`: copies the private management link of the last published page, so you can edit or delete it. The link is held in memory only and never shown.
- **Changed default:** published pages are now unlisted, only people with the link can open them. Before, the plugin listed every page in the public BrewPage gallery without saying so. To keep listing your pages, set `default_ns = "public"` in `setup()`.
- If your config already sets `default_ns = "public"` (the old install example did), your pages are still listed. Remove that line to get unlisted links.
- README: the visual-mode key mapping published only the cursor line; the new one publishes the whole selection.
- The message after a publish says whether the page is an unlisted link or public and listed in the gallery.
