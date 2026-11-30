return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        hidden = true,
        sources = {
          files = {
            hidden = true, -- Show hidden/dotfiles
          },
        },
      },
    },
    keys = { -- disable snacks.gh picker keymaps (replaced by octo.nvim)
      { "<leader>gi", false },
      { "<leader>gI", false },
      { "<leader>gp", false },
      { "<leader>gP", false },
      { "<leader>gS", false }, -- Git Stash -> replaced by Octo search
    },
  },
}
