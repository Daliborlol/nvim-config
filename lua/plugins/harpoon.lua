-- lua/plugins/harpoon.lua
-- Quick file marks/jumps. setup() + keymaps moved here from the old mappings.lua.
-- NOTE: <C-1>..<C-4> and <C-S-p>/<C-S-n> only work in terminals that transmit
-- those codes (kitty/wezterm/foot/ghostty are fine). If a slot key does nothing,
-- that's the cause.
return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = {
    {
      "<leader>a",
      function()
        require("harpoon"):list():add()
      end,
      desc = "Harpoon add file",
    },
    {
      "<C-e>",
      function()
        local h = require "harpoon"
        h.ui:toggle_quick_menu(h:list())
      end,
      desc = "Harpoon quick menu",
    },
    {
      "<C-1>",
      function()
        require("harpoon"):list():select(1)
      end,
      desc = "Harpoon slot 1",
    },
    {
      "<C-2>",
      function()
        require("harpoon"):list():select(2)
      end,
      desc = "Harpoon slot 2",
    },
    {
      "<C-3>",
      function()
        require("harpoon"):list():select(3)
      end,
      desc = "Harpoon slot 3",
    },
    {
      "<C-4>",
      function()
        require("harpoon"):list():select(4)
      end,
      desc = "Harpoon slot 4",
    },
    {
      "<C-S-p>",
      function()
        require("harpoon"):list():prev()
      end,
      desc = "Harpoon prev",
    },
    {
      "<C-S-n>",
      function()
        require("harpoon"):list():next()
      end,
      desc = "Harpoon next",
    },
  },
  config = function()
    require("harpoon"):setup()
  end,
}
