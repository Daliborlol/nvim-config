-- lua/plugins/supermaven.lua
-- AI inline completion (ghost text). Independent of blink's popup; the only key
-- clash was <C-k>, which blink yields to us (see lua/plugins/completion.lua).
return {
  "supermaven-inc/supermaven-nvim",
  event = "InsertEnter",
  opts = {
    keymaps = {
      accept_suggestion = "<C-k>",
      clear_suggestion = "<C-]>",
      accept_word = "<C-j>",
    },
  },
}
