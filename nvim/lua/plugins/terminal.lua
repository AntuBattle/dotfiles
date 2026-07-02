return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    cmd = {
      "ToggleTerm",
      "ToggleTermSetName",
      "ToggleTermToggleAll",
    },
    keys = {
      {
        "<leader>j",
        "<cmd>ToggleTerm direction=float<cr>",
        mode = { "n", "t" },
        desc = "Toggle floating terminal",
      },
      {
        "<leader>T",
        "<cmd>ToggleTerm direction=float<cr>",
        mode = { "n", "t" },
        desc = "Toggle floating terminal",
      },
    },
    opts = {
      direction = "float",
      hide_numbers = true,
      persist_mode = true,
      persist_size = true,
      shade_terminals = false,
      start_in_insert = true,
      close_on_exit = true,
      float_opts = {
        border = "rounded",
        height = function()
          return math.floor(vim.o.lines * 0.45)
        end,
        width = function()
          return math.floor(vim.o.columns * 0.9)
        end,
      },
    },
    config = function(_, opts)
      require("toggleterm").setup(opts)

      vim.api.nvim_create_autocmd("TermOpen", {
        pattern = "term://*toggleterm#*",
        callback = function(event)
          local function terminal_map(lhs, rhs, desc)
            vim.keymap.set("t", lhs, rhs, { buffer = event.buf, desc = desc, silent = true })
          end

          terminal_map("<esc>", [[<C-\><C-n>]], "Leave terminal mode")
          terminal_map("<C-h>", [[<cmd>wincmd h<cr>]], "Move to left window")
          terminal_map("<C-j>", [[<cmd>wincmd j<cr>]], "Move to lower window")
          terminal_map("<C-k>", [[<cmd>wincmd k<cr>]], "Move to upper window")
          terminal_map("<C-l>", [[<cmd>wincmd l<cr>]], "Move to right window")
        end,
      })
    end,
  },
}
