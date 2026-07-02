local function cwd()
  return vim.fn.getcwd()
end

return {
  {
    "stevearc/oil.nvim",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      {
        "<leader>e",
        function()
          require("oil").open(cwd())
        end,
        desc = "Open file explorer in CWD",
      },
    },
    opts = {
      default_file_explorer = true,
      columns = {
        "icon",
      },
      keymaps = {
        ["q"] = { "actions.close", mode = "n" },
      },
    },
  },
}
