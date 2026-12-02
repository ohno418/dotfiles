vim9script

augroup vimrc
  autocmd!
augroup END

# OPTIONS
syntax enable
filetype plugin indent on
set encoding=utf-8
scriptencoding utf-8
# appearance
set termguicolors
set number
set relativenumber
set cursorline
set colorcolumn=80
set visualbell
set list
set listchars=tab:>\ ,trail:-,extends:>,precedes:<
# Cursor shape: bar in insert mode, block otherwise.
&t_SI = "\<Esc>[6 q"
&t_EI = "\<Esc>[2 q"
# softwrap
set nowrap
set breakindent
set display=lastline
# tab, indent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
autocmd vimrc FileType vim setlocal tabstop=2 shiftwidth=2 softtabstop=2
# indent line
autocmd vimrc FileType * {
  var spaces = repeat(' ', shiftwidth() - 1)
  &l:listchars = &g:listchars .. ',leadmultispace:▏' .. spaces
}
set smarttab
set autoindent
set smartindent
# editing
set backspace=indent,eol,start
# Disable mouse.
set mouse=
# searching
set hlsearch
set incsearch
set ignorecase
set smartcase
# file handling
set hidden
set confirm
set noswapfile
# command line
set history=200
set wildmenu
# completion
set completeopt=menu,menuone,noselect,popup,fuzzy
set pumborder=round

# KEYMAPPINGS
g:mapleader = ' '
inoremap jj <Esc>
nnoremap <Esc><Esc> <cmd>nohlsearch<CR><Esc>
# Reload current buffer.
nnoremap <Leader>r <cmd>edit %<CR>
# Toggle relativenumber.
nnoremap <Leader>n <cmd>set relativenumber!<CR>
# Toggle soft wrap.
nnoremap <Leader>w <cmd>set wrap!<CR>
# tabs
nnoremap <Leader>t <cmd>tabnew<CR>
nnoremap <C-n> <cmd>tabnext<CR>
nnoremap <C-p> <cmd>tabprev<CR>
# Move window.
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <C-h> <C-w>h
# Resize window.
nnoremap = <cmd>vertical resize +5<CR>
nnoremap - <cmd>vertical resize -5<CR>

if executable('wl-copy')
  # Copy yanked text to the system clipboard.
  autocmd vimrc TextYankPost * {
    if v:event.operator == 'y'
      system('wl-copy', getreg('"'))
    endif
  }

  # Copy the current file path (relative to cwd) to the system clipboard.
  nnoremap <Leader>c <ScriptCmd>system('wl-copy', expand('%:.'))<CR>
endif

# PLUGINS
# Bootstrap vim-plug plugin manager.
# (ref: https://github.com/junegunn/vim-plug/wiki/tips)
const plug_path = $'{split(&runtimepath, ',')[0]}/autoload/plug.vim'
const plug_url = 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
if !filereadable(plug_path)
  silent execute $'!curl -fLo {plug_path} --create-dirs {plug_url}'
  autocmd vimrc VimEnter * PlugInstall --sync | source $MYVIMRC
endif

plug#begin()
Plug 'bluz71/vim-moonfly-colors', { 'as': 'moonfly' }
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'mhinz/vim-signify'
Plug 'yegappan/lsp'
plug#end()

# Colorscheme
g:moonflyWinSeparator = 2
# silent!: the colorscheme is not installed yet on the very first startup.
silent! colorscheme moonfly
highlight VertSplit cterm=none  # Thin window separator.
highlight SpecialKey guifg=#323437  # Dim listchars.

# Fuzzy finder
nnoremap <Leader>f <cmd>GFiles<CR>
nnoremap <Leader>F <cmd>Files<CR>
nnoremap <Leader>l <cmd>Buffers<CR>

# LSP
def LspSetup()
  g:LspOptionsSet({
    autoComplete: false,
    omniComplete: true,
    popupBorderHover: true,
  })
  g:LspAddServer([
    {
      name: 'clangd',
      filetype: ['c', 'cpp'],
      path: 'clangd',
      args: ['--background-index'],
    },
    {
      name: 'tailwindcss',
      filetype: ['html', 'css', 'scss', 'javascript', 'typescript', 'eruby'],
      path: 'tailwindcss-language-server',
      args: ['--stdio'],
      rootSearch: ['tailwind.config.js', 'tailwind.config.ts', 'package.json'],
      runIfSearch: ['tailwind.config.js', 'tailwind.config.ts', 'app/assets/tailwind/'],
      workspaceConfig: {
        tailwindCSS: {
          includeLanguages: { eruby: 'erb' },
        },
      },
    },
  ])
enddef
autocmd vimrc User LspSetup LspSetup()

# Buffer-local mappings, defined only where a language server is attached.
def LspOnAttach()
  nnoremap <buffer> <Leader>d <cmd>LspDiag show<CR>
  nnoremap <buffer> ]d <cmd>LspDiag next<CR>
  nnoremap <buffer> [d <cmd>LspDiag prev<CR>
  nnoremap <buffer> K <cmd>LspHover<CR>
  nnoremap <buffer> gd <cmd>LspGotoDefinition<CR>
enddef
autocmd vimrc User LspAttached LspOnAttach()

# File explorer (netrw)
nnoremap <Leader>e <cmd>Explore<CR>
g:netrw_banner = 0  # disable annoying banner
g:netrw_list_hide = '\(^\|\s\s\)\zs\.\S\+'
g:netrw_hide = 1
