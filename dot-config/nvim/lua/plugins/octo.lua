return {
  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    event = { { event = "BufReadCmd", pattern = "octo://*" } },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      enable_builtin = true,
      default_to_projects_v2 = true,
      default_merge_method = "squash",
      picker = "snacks",
    },
    keys = {
      -- issues / PRs (same as snacks.gh)
      { "<leader>gi", "<cmd>Octo issue list<CR>", desc = "Issues (open)" },
      { "<leader>gI", "<cmd>Octo issue search<CR>", desc = "Issues (all)" },
      { "<leader>gp", "<cmd>Octo pr list<CR>", desc = "Pull Requests (open)" },
      { "<leader>gP", "<cmd>Octo pr search<CR>", desc = "Pull Requests (all)" },
      -- additional octo features
      { "<leader>gr", "<cmd>Octo repo list<CR>", desc = "Repos (Octo)" },
      { "<leader>gS", "<cmd>Octo search<CR>", desc = "GitHub Search (Octo)" },
      { "<leader>gN", "<cmd>Octo notification list<CR>", desc = "Notifications (Octo)" },
      { "<leader>gC", "<cmd>Octo issue create<CR>", desc = "Create Issue (Octo)" },
      { "<leader>gO", "<cmd>Octo pr create<CR>", desc = "Create PR (Octo)" },
      { "<leader>gX", "<cmd>Octo run list<CR>", desc = "Workflow Runs (Octo)" },
      -- which-key groups inside octo buffers
      { "<localleader>a", "", desc = "+assignee (Octo)", ft = "octo" },
      { "<localleader>c", "", desc = "+comment/code (Octo)", ft = "octo" },
      { "<localleader>l", "", desc = "+label (Octo)", ft = "octo" },
      { "<localleader>i", "", desc = "+issue (Octo)", ft = "octo" },
      { "<localleader>r", "", desc = "+react (Octo)", ft = "octo" },
      { "<localleader>p", "", desc = "+pr (Octo)", ft = "octo" },
      { "<localleader>pr", "", desc = "+rebase (Octo)", ft = "octo" },
      { "<localleader>ps", "", desc = "+squash (Octo)", ft = "octo" },
      { "<localleader>v", "", desc = "+review (Octo)", ft = "octo" },
      { "<localleader>g", "", desc = "+goto_issue (Octo)", ft = "octo" },
      -- completion for mentions / labels in octo buffers
      { "@", "@<C-x><C-o>", mode = "i", ft = "octo", silent = true },
      { "#", "#<C-x><C-o>", mode = "i", ft = "octo", silent = true },
    },
    config = function(_, opts)
      vim.treesitter.language.register("markdown", "octo")
      require("octo").setup(opts)

      -- Keep octo windows open when exiting to save sessions
      vim.api.nvim_create_autocmd("ExitPre", {
        group = vim.api.nvim_create_augroup("octo_exit_pre", { clear = true }),
        callback = function()
          local keep = { "octo" }
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.tbl_contains(keep, vim.bo[buf].filetype) then
              vim.bo[buf].buftype = ""
            end
          end
        end,
      })
    end,
  },
}
