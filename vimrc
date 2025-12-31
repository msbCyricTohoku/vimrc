" --- Plugins via vim-plug ---
call plug#begin('~/.vim/plugged')
Plug 'tpope/vim-sensible'
Plug 'neoclide/coc.nvim', {'branch': 'release'}
Plug 'tpope/vim-surround'
Plug 'tpope/vim-commentary'
Plug 'andymass/vim-matchup'
Plug 'airblade/vim-gitgutter'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'psf/black', { 'branch': 'stable' }
Plug 'lervag/vimtex' " Essential for LaTeX
call plug#end()


" ---------- Core ----------
set nocompatible
set encoding=utf-8

set number                  " absolute line numbers
"set relativenumber          " relative numbers (toggle with <leader>rn)
syntax on
filetype plugin indent on

set termguicolors
set mouse=a
set clipboard=unnamedplus

" When pasting (e.g. from st with Ctrl+V), toggle paste mode with F2
set pastetoggle=<F2>

" ---------- Search ----------
set ignorecase
set smartcase
set incsearch
set hlsearch

" ---------- Indent / Tabs (defaults) ----------
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set smartindent
set autoindent

" ---------- UI ----------
set ruler
set cursorline
set signcolumn=yes
set scrolloff=4
set splitbelow
set splitright
set nowrap
set linebreak
set colorcolumn=80
set laststatus=2
set updatetime=300
set wildmenu
set wildmode=longest:full,full
set showmatch

" Minimal statusline
set statusline=%f%m%r%h%w\ [%{&ff}][%{&fileencoding}]\ %Y\ %=\ %p%%\ %l:%c

" Colorscheme (safe fallback)
silent! colorscheme desert

" ---------- Persistent undo / swap / backup ----------
set undofile
set undodir=~/.vim/undo//
set directory=~/.vim/swap//
set backupdir=~/.vim/backup//

" ---------- Whitespace helpers ----------
highlight ExtraWhitespace ctermbg=DarkRed guibg=#552222
augroup trim_ws
  autocmd!
  autocmd BufWinEnter * match ExtraWhitespace /\s\+$/
  autocmd InsertEnter * call matchdelete(1)
  autocmd InsertLeave * match ExtraWhitespace /\s\+$/
augroup END

" ---------- Filetype-specific ----------
augroup myft
  autocmd!
  " Python (PEP8-ish)
  autocmd FileType python setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
  autocmd FileType python setlocal textwidth=88 colorcolumn=88 formatoptions+=cro

  " C / C++
  autocmd FileType c,cpp setlocal cindent
  autocmd FileType c,cpp setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
  autocmd FileType c,cpp setlocal cinoptions=:0,l1,g0,t0,(0

  " Makefiles: real tabs only
  autocmd FileType make setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0

  " JSON / YAML: 2 spaces feels right
  autocmd FileType json,yaml,yml setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2
augroup END

" ---------- Folding ----------
set foldmethod=indent
set foldlevelstart=99

" ---------- Mappings ----------
let mapleader="\<Space>"
nnoremap <leader><space> :nohlsearch<CR>
nnoremap <leader>rn :set relativenumber!<CR>
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>

" ---------- Restore last cursor position ----------
augroup resume_cursor
  autocmd!
  autocmd BufReadPost *
        \ if line("'\"") > 1 && line("'\"") <= line("$") &&
        \    &filetype !~# 'commit\|gitrebase\|svn\|hgcommit' |
        \   execute "normal! g`\"" |
        \ endif
augroup END


" =========================
" Completion & LSP (coc.nvim)
" =========================
set completeopt=menuone,noinsert,noselect
set shortmess+=c

let g:coc_global_extensions = [
      \ 'coc-go','coc-pyright','coc-clangd',
      \ 'coc-json','coc-yaml','coc-sh','coc-git',
      \ 'coc-texlab'
      \ ]

" Popup navigation
inoremap <silent><expr> <TAB>   coc#pum#visible() ? coc#pum#next(1)  : <SID>check_back_space() ? "\<TAB>" : coc#refresh()
inoremap <expr> <S-TAB>         coc#pum#visible() ? coc#pum#prev(1)  : "\<C-h>"
inoremap <silent><expr> <CR>    coc#pum#visible() ? coc#pum#confirm() : "\<CR>"
inoremap <silent><expr> <C-Space> coc#refresh()
function! s:check_back_space() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1] =~# '\s'
endfunction

" LSP actions
nmap <silent> gd  <Plug>(coc-definition)
nmap <silent> gy  <Plug>(coc-type-definition)
nmap <silent> gi  <Plug>(coc-implementation)
nmap <silent> gr  <Plug>(coc-references)
nnoremap K        :call CocActionAsync('doHover')<CR>
nmap <silent> [g  <Plug>(coc-diagnostic-prev)
nmap <silent> ]g  <Plug>(coc-diagnostic-next)
nmap <leader>cr   <Plug>(coc-rename)
nmap <leader>ca   <Plug>(coc-codeaction)
xmap <leader>ca   <Plug>(coc-codeaction-selected)
nnoremap <leader>f :call CocActionAsync('format')<CR>

" Highlight symbol under cursor
autocmd CursorHold * silent call CocActionAsync('highlight')

" Format on save
autocmd BufWritePre *.py  silent! Black
autocmd BufWritePre *.go,*.c,*.h,*.cpp,*.hpp  silent! call CocAction('format')

" =========================
" FZF shortcuts
" =========================
nnoremap <leader>ff :Files<CR>
nnoremap <leader>fb :Buffers<CR>
if executable('rg')
  nnoremap <leader>rg :Rg<Space>
  let $FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
endif

" =========================
" Quick run current file (Go/Py/C/C++)
" =========================
function! s:RunFile()
  write
  if &filetype ==# 'python'
    execute '!python3 %'
  elseif &filetype ==# 'go'
    execute '!go run %'
  elseif &filetype =~# 'cpp'
    execute '!g++ -std=c++17 -O2 % -o %:r && ./%:r'
  elseif &filetype ==# 'c'
    execute '!cc -O2 % -o %:r && ./%:r'
  else
    echo 'No runner for ' . &filetype
  endif
endfunction
nnoremap <leader>x :call <SID>RunFile()<CR>
