local function cwd()
  return vim.fn.getcwd()
end

return {
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
      },
    },
    cmd = "Telescope",
    keys = {
      {
        "<leader>f",
        function()
          require("telescope.builtin").find_files({ cwd = cwd() })
        end,
        desc = "Find files in CWD",
      },
      {
        "<leader>s",
        function()
          require("telescope.builtin").live_grep({ cwd = cwd() })
        end,
        desc = "Search words in CWD",
      },
    },
    config = function()
      local telescope = require("telescope")

      telescope.setup({})
      pcall(telescope.load_extension, "fzf")
    end,
  },
}
