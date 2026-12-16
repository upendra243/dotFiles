-- Extra keymaps on top of LazyVim's (<space> is the leader; press it to see everything).
local map = vim.keymap.set

map("i", "jj", "<Esc>", { desc = "Escape" })

-- Buffer shortcuts carried over from the old .vimrc
map("n", "<leader>bs", ":b ", { desc = "Switch to buffer by name" })
map("n", "<leader>bl", function()
  local snacks = rawget(_G, "Snacks")
  if snacks and snacks.picker then
    snacks.picker.buffers()
  else
    vim.cmd("buffers")
  end
end, { desc = "List buffers" })
