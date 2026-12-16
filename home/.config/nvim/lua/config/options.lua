-- Loaded before LazyVim's defaults are applied. See :h lazyvim-options
local opt = vim.opt

opt.relativenumber = true
opt.scrolloff = 8
opt.wrap = false
opt.foldenable = false -- start with all folds open

vim.g.snacks_animate = false -- no UI animations: snappier on every machine
