"
" Neovim configuration file
"
" This works on both Linux and Windows.
"

"-- PLUGINS ------------------------------------------------------------------

" load vim-plug if available
if !v:vim_did_enter
  runtime autoload/plug.vim
  if exists('*plug#begin')
    call plug#begin()
    Plug 'preservim/nerdtree'
    Plug 'neovim/nvim-lspconfig'
    "Plug 'pangloss/vim-javascript'
    Plug 'alvan/vim-closetag'
    "Plug 'HerringtonDarkholme/yats.vim'
    Plug 'brianhuster/live-preview.nvim'
    call plug#end()
  endif
endif

function s:install_vim_plug()
  " https://github.com/junegunn/vim-plug
  let path = stdpath('data') .. '/site/autoload/plug.vim'
  execute '!curl -Lf -o' shellescape(path, 1) '--create-dirs'
        \ '"https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim"'
endfunction

command! PlugSetup call s:install_vim_plug()

"-- OPTIONS ------------------------------------------------------------------

" indentation
set et sw=2 sts=2 sta ai si
" automatically re-read a file if it's changed externally
set autoread
" don't indent braces after case label
set cinoptions=l1
" insert mode completion
set completeopt=menu,preview,longest
" always use unix line endings
set fileformats=unix
" formatting
set fo=tcqroj
" gui font
set guifont=Cascadia\ Mono:h10
" hide buffers when switching to another buffer
set hidden
" incremental search
set incsearch
" never insert two spaces after punctuation
set nojs
" break lines at 'breakat' if wrapping is enabled
set linebreak
" enable the mouse in all modes
set mouse=a
" show line numbers
set number
" this gets annoying with the j/k bindings below
set noshowcmd
" show some context around the cursor
set so=3 siso=6
" vsplit appears on right
set splitright
" always use cterm attributes on terminals
set notermguicolors
" set terminal/gui title
set title
" command line completion
set wildmenu wildmode=longest:full,full
" disable text wrapping
set nowrap

"-- KEYBINDINGS --------------------------------------------------------------

" See :h map-table for all map modes in a convenient table.

" In Normal mode, CTRL-X clears search highlighting (:nohlsearch) and clears
" the screen (CTRL-L), which has the side effect of removing any cruft left
" in the command-line area. Otherwise, CTRL-X acts as a general escape key,
" even in the terminal as I don't know many programs that use it.
nnoremap <C-X> <Cmd>noh<Bar>mode<CR>
inoremap <C-X> <Esc>
cnoremap <C-X> <C-C>
xnoremap <C-X> <Esc>
snoremap <C-X> <Esc>
onoremap <C-X> <Esc>
tnoremap <C-X> <C-\><C-N>

" space and backspace scroll the window, like info
nnoremap <Space> <C-F>
xnoremap <Space> <C-F>
nnoremap <BS> <C-B>
xnoremap <BS> <C-B>

" j and k operate in screen lines (gj and gk),
" while CTRL-J and CTRL-K do this but faster
" this is useful for wrapped text
nnoremap j gj
xnoremap j gj
nnoremap k gk
xnoremap k gk
nnoremap <C-J> 10gj
xnoremap <C-J> 10gj
nnoremap <C-K> 10gk
xnoremap <C-K> 10gk

" Save the file. Note that in Insert and Command-line modes,
" the mode is exited before saving the file. This makes a difference
" eg. when using s in Visual-block mode: exiting Insert mode
" causes the edits to propagate to the other rows in the selection.
nnoremap <C-S> <Cmd>up<CR>
xnoremap <C-S> <Cmd>up<CR>
inoremap <C-S> <Esc><Cmd>up<CR>
cnoremap <C-S> <C-C><Cmd>up<CR>

" H, M, and L scroll the window so that the cursor is at the top, middle, or
" bottom of the window, respectively
nnoremap H zt
xnoremap H zt
nnoremap M zz
xnoremap M zz
nnoremap L zb
xnoremap L zb

nnoremap z<BS> H
xnoremap z<BS> H
nnoremap z<CR> M
xnoremap z<CR> M
nnoremap z<Space> L
xnoremap z<Space> L

" save a few keystrokes for (un)indenting
nnoremap < <<
nnoremap > >>
xnoremap < <gv
xnoremap > >gv

" compensate for CTRL-X binding
nnoremap + <C-A>
xnoremap + <C-A>
xnoremap g+ g<C-A>
nnoremap - <C-X>
xnoremap - <C-X>
xnoremap g- g<C-X>

" readline key bindings for command-line mode
cnoremap <C-A> <Home>
cnoremap <C-E> <End>
cnoremap <C-D> <Del>
cnoremap <C-B> <Left>
cnoremap <C-F> <Right>
cnoremap <C-P> <Up>
cnoremap <C-N> <Down>
cnoremap <Esc>b <S-Left>
cnoremap <Esc>f <S-Right>

" NERDTree bindings
nnoremap <C-T> <Cmd>NERDTreeToggle<CR>

" nvim diagnostics
nnoremap # <Cmd>lua vim.diagnostic.open_float()<CR>

" simpler copy and paste
vnoremap <C-S-C> "+y
inoremap <C-S-V> <C-R><C-O>+

nnoremap ! :tab terminal<Space>

"-- AUTOCOMMANDS -------------------------------------------------------------

augroup init
  " clear previously defined autocommands
  au!
  au BufWinEnter,TermOpen,WinNew * call s:highlight_whitespace()
  au FileType asciidoc setlocal nosi comments=fb:-,fb:*,fb://
  au FileType cs,groovy,java,kotlin setlocal et sw=4 sts=4
  au FileType html setlocal indentexpr=
  au FileType make setlocal noet sw=8 sts=8
  au FileType markdown setlocal et sw=2 sts=2 tw=80
  au FileType python,sh setlocal fo-=t
  au LspAttach * inoremap <buffer> <C-N> <C-X><C-O>
  au TermOpen * startinsert

  if $LABWC_PID !=# ''
    au BufWritePost ~/.config/labwc/* silent !labwc --reconfigure
  endif
  if $WAYLAND_DISPLAY !=# ''
    au BufWritePost ~/.config/waybar/* silent !pkill -USR2 -x waybar
  endif
augroup END

"-- OTHER SETTINGS -----------------------------------------------------------

let g:is_bash = 1

let g:java_ignore_javadoc = 1

" Highlight trailing whitespace. I really hate trailing whitespace.
" Although we have to be careful not to mess up terminal buffers.
" This function must also be called on TermOpen because for some reason
" during BufEnter/BufWinEnter the buftype is not set correctly.

function s:highlight_whitespace()
  if &buftype !=# 'terminal'
    " Set priority less than zero to not override hlsearch
    silent! call matchadd('Whitespace', '\s\+$', -1, 25)
  else
    silent! call matchdelete(25)
  endif
endfunction

colorscheme gale

if has('gui_running')
  lua vim.lsp.enable('ts_ls')
endif

let g:NERDTreeHijackNetrw = 0

"-- NEOVIDE ------------------------------------------------------------------

" One of the reasons why I originally wanted to use Neovide is because it
" supports ligatures. But now I think it looks better without them.

let g:neovide_cursor_animation_length = 0.05
let g:neovide_cursor_trail_size = 0.5
