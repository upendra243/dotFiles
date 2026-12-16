" Minimal plain-Vim config for machines without Neovim (servers, containers).
" The full editor setup is Neovim + LazyVim in ~/.config/nvim.

set nocompatible
syntax on
filetype plugin indent on
set number relativenumber
set scrolloff=8
set ignorecase smartcase incsearch hlsearch
set expandtab shiftwidth=2 tabstop=2
set hidden
set nofoldenable
set splitright splitbelow
set mouse=a
set clipboard=unnamed,unnamedplus
silent! colorscheme habamax

let mapleader = " "
inoremap jj <Esc>
nnoremap <leader>bs :b<Space>
nnoremap <leader>bl :buffers<CR>
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <Esc><Esc> :nohlsearch<CR>
