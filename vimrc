augroup vimrc
  autocmd!
augroup END

" OPTIONS "
syntax enable
filetype plugin indent on
set encoding=utf-8
scriptencoding utf-8
" appearance
set termguicolors
set number
set relativenumber
set cursorline
set colorcolumn=80
set visualbell
set list
set listchars=tab:>\ ,trail:-,extends:>,precedes:<
" indent line
autocmd vimrc FileType * let &l:listchars = &g:listchars
      \ . ',leadmultispace:▏' . repeat(' ', shiftwidth() - 1)
" Cursor shape: bar in insert mode, block otherwise.
let &t_SI = "\<Esc>[6 q"
let &t_EI = "\<Esc>[2 q"
" softwrap
set nowrap
set breakindent
set display=lastline
" tab, indent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set smarttab
set autoindent
set smartindent
" editing
set backspace=indent,eol,start
" Disable mouse.
set mouse=
" searching
set hlsearch
set incsearch
set ignorecase
set smartcase
" file handling
set hidden
set confirm
set noswapfile
" command line
set history=200
set wildmenu
" completion
set completeopt=menu,menuone,noselect,popup,fuzzy
set pumborder=round

" KEYMAPPINGS "
let g:mapleader = ' '
inoremap jj <Esc>
nnoremap <Esc><Esc> <cmd>nohlsearch<CR><Esc>
nnoremap <Leader>r <cmd>edit %<CR>  " Reload current buffer.
" tabs
nnoremap <Leader>t <cmd>tabnew<CR>
nnoremap <C-n> <cmd>tabnext<CR>
nnoremap <C-p> <cmd>tabprev<CR>
" Move window.
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <C-h> <C-w>h
" Resize window.
nnoremap = <cmd>vertical resize +5<CR>
nnoremap - <cmd>vertical resize -5<CR>
" Toggle relativenumber.
nnoremap <Leader>n <cmd>set relativenumber!<CR>
" Toggle soft wrap.
nnoremap <Leader>w <cmd>set wrap!<CR>

if executable('wl-copy')
  " Copy yanked text to the system clipboard.
  autocmd vimrc TextYankPost * if v:event.operator ==# 'y'
        \ | call system('wl-copy', getreg('"')) | endif

  " Copy the current file path (relative to cwd) to the system clipboard.
  function! s:copy_path() abort
    call system('wl-copy', expand('%:.'))
  endfunction
  nnoremap <Leader>c <cmd>call <SID>copy_path()<CR>
endif

" PLUGINS "
" Bootstrap vim-plug plugin manager.
" (ref: https://github.com/junegunn/vim-plug/wiki/tips)
let s:plug_path = split(&runtimepath, ',')[0] . '/autoload/plug.vim'
if empty(glob(s:plug_path))
  silent execute '!curl -fLo ' . s:plug_path . ' --create-dirs '
        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd vimrc VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin()
Plug 'bluz71/vim-moonfly-colors', { 'as': 'moonfly' }
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'yegappan/lsp'
call plug#end()

" Colorscheme
let g:moonflyWinSeparator = 2
" silent!: the colorscheme is not installed yet on the very first startup.
silent! colorscheme moonfly
highlight VertSplit cterm=none  " Thin window separator.
highlight SpecialKey guifg=#323437  " Dim listchars.

" Fuzzy finder
nnoremap <Leader>f <cmd>GFiles<CR>
nnoremap <Leader>F <cmd>Files<CR>
nnoremap <Leader>l <cmd>Buffers<CR>

" LSP
function! s:lsp_setup() abort
  call LspOptionsSet(#{
        \   autoComplete: v:false,
        \   omniComplete: v:true,
        \   popupBorderHover: v:true,
        \ })
  call LspAddServer([
        \   #{
        \     name: 'clangd',
        \     filetype: ['c', 'cpp'],
        \     path: 'clangd',
        \     args: ['--background-index'],
        \   },
        \   #{
        \     name: 'tailwindcss',
        \     filetype: ['html', 'css', 'scss', 'javascript', 'typescript', 'eruby'],
        \     path: 'tailwindcss-language-server',
        \     args: ['--stdio'],
        \     rootSearch: ['tailwind.config.js', 'tailwind.config.ts', 'package.json'],
        \     runIfSearch: ['tailwind.config.js', 'tailwind.config.ts', 'app/assets/tailwind/'],
        \     workspaceConfig: #{
        \       tailwindCSS: #{
        \         includeLanguages: #{ eruby: 'erb' },
        \       },
        \     },
        \   },
        \ ])
endfunction
autocmd vimrc User LspSetup call s:lsp_setup()

" Buffer-local mappings, defined only where a language server is attached.
function! s:lsp_on_attach() abort
  nnoremap <buffer> <Leader>d <cmd>LspDiag show<CR>
  nnoremap <buffer> ]d <cmd>LspDiag next<CR>
  nnoremap <buffer> [d <cmd>LspDiag prev<CR>
  nnoremap <buffer> K <cmd>LspHover<CR>
  nnoremap <buffer> gd <cmd>LspGotoDefinition<CR>
endfunction
autocmd vimrc User LspAttached call s:lsp_on_attach()

" File explorer (netrw)
nnoremap <Leader>e <cmd>Explore<CR>
let g:netrw_banner = 0  " disable annoying banner
let g:netrw_list_hide = '\(^\|\s\s\)\zs\.\S\+'
let g:netrw_hide = 1
