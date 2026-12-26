-- With the desktop theme "mono" (Black & White) Catppuccin turns gray too and
-- keeps soft colors for code only. Read when Neovim starts.
local ok, palette = pcall(function()
  return vim.json.decode(table.concat(vim.fn.readfile(vim.fn.expand("~/.config/matugen/palette.json")), "\n"))
end)
if not ok or palette.theme ~= "mono" then
  return {}
end

local function c(name)
  return palette.colors[name].default.color
end

return {
  "catppuccin/nvim",
  opts = {
    color_overrides = {
      mocha = {
        base = c("surface"), mantle = c("surface_dim"), crust = c("surface_container_lowest"),
        surface0 = c("surface_container_highest"), surface1 = "#4a4a4a", surface2 = "#5f5f5f",
        overlay0 = "#6f6f6f", overlay1 = c("outline"), overlay2 = "#8f8f8f",
        subtext0 = c("on_surface_variant"), subtext1 = c("secondary"), text = c("on_surface"),
        -- the frame of the editor: borders, status line, folders
        blue = c("primary"), lavender = c("primary"), sapphire = c("secondary"), rosewater = c("primary"),
        -- code
        mauve = c("ansi5"), pink = c("ansi13"), flamingo = c("ansi9"),
        red = c("ansi1"), maroon = c("ansi9"), peach = c("ansi11"), yellow = c("ansi3"),
        green = c("ansi2"), teal = c("ansi6"), sky = c("ansi14"),
      },
    },
  },
}
