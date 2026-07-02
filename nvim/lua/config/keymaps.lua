local map = vim.keymap.set

local function close_tab()
  if vim.fn.tabpagenr("$") > 1 then
    vim.cmd.tabclose()
  else
    vim.notify("Only one tab is open", vim.log.levels.INFO)
  end
end

map("n", "<leader>ta", "<cmd>tabnew<cr>", { desc = "New tab", silent = true })
map("n", "<leader>tc", close_tab, { desc = "Close tab", silent = true })
map("n", "<leader>tn", "<cmd>tabnext<cr>", { desc = "Next tab", silent = true })
map("n", "<leader>to", "<cmd>tabonly<cr>", { desc = "Close other tabs", silent = true })
map("n", "<leader>tp", "<cmd>tabprevious<cr>", { desc = "Previous tab", silent = true })
map("n", "<leader>h", "<cmd>tabprevious<cr>", { desc = "Previous tab", silent = true })
map("n", "<leader>l", "<cmd>tabnext<cr>", { desc = "Next tab", silent = true })
map("n", "<leader>x", close_tab, { desc = "Close tab", silent = true })
