" ---------------------------------
" vim-plug setup (auto-bootstraps if missing)
" ---------------------------------
set nocompatible
filetype off

if empty(glob('~/.vim/autoload/plug.vim'))
  silent !curl -fLo ~/.vim/autoload/plug.vim --create-dirs
        \ https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')

" UI & navigation (lazy-load NERDTree until its command is called)
Plug 'preservim/nerdtree',  { 'on': ['NERDTreeToggle', 'NERDTree'] }
Plug 'ctrlpvim/ctrlp.vim',  { 'on': ['CtrlP', 'CtrlPBuffer', 'CtrlPMRU'] }
Plug 'pseewald/vim-anyfold'

" Completion, linting, language tooling
Plug 'ycm-core/YouCompleteMe'
Plug 'dense-analysis/ale'
Plug 'fatih/vim-go',        { 'for': 'go' }

" Snippets
Plug 'SirVer/ultisnips'
Plug 'honza/vim-snippets'

" YAML / Kubernetes
Plug 'stephpy/vim-yaml',           { 'for': ['yaml', 'yml'] }
Plug 'andrewstuart/vim-kubernetes', { 'for': ['yaml', 'yml'] }

" Docker
Plug 'ekalinin/Dockerfile.vim'

" Git (tig TUI integrated with Vim — :Tig, :TigBlame, :TigStatus, ...)
Plug 'rbgrouleff/bclose.vim'
Plug 'iberianpig/tig-explorer.vim'

call plug#end()

" ---------------------------------
" Leader (must come before any <leader> mapping)
" ---------------------------------
let mapleader = " "

" ---------------------------------
" General Settings
" ---------------------------------
set tabstop=4 shiftwidth=4 softtabstop=4 expandtab
set autoindent ruler nu encoding=utf-8
set updatetime=300
set signcolumn=yes
if has('termguicolors') | set termguicolors | endif
syntax on
colorscheme desert

" ---------------------------------
" Editor UX
" ---------------------------------
set clipboard=unnamedplus
" Vim built without +clipboard (e.g. Fedora's terminal vim): use wl-clipboard.
if !has('clipboard') && has('clipboard_provider')
      \ && !empty($WAYLAND_DISPLAY) && executable('wl-copy')
  let s:clip = {'lines': [], 'type': 'v'}
  function! s:ClipCopy(reg, type, lines) abort
    let s:clip = {'lines': copy(a:lines), 'type': a:type}
    let l:text = join(a:lines, "\n") . (a:type ==# 'V' ? "\n" : '')
    call system('wl-copy >/dev/null 2>&1', l:text)
  endfunction
  function! s:ClipPaste(reg) abort
    let l:text = system('wl-paste --no-newline 2>/dev/null')
    let l:lines = split(l:text, "\n", 1)
    let l:type = 'v'
    if len(l:lines) > 1 && l:lines[-1] ==# ''
      call remove(l:lines, -1)
      let l:type = 'V'
    endif
    " Our own yank: keep its exact type (blockwise is lost in plain text).
    return l:lines ==# s:clip.lines ? [s:clip.type, l:lines] : [l:type, l:lines]
  endfunction
  let v:clipproviders['wlclip'] = {
        \ 'copy':  {'+': function('s:ClipCopy'),  '*': function('s:ClipCopy')},
        \ 'paste': {'+': function('s:ClipPaste'), '*': function('s:ClipPaste')},
        \ }
  set clipmethod^=wlclip
endif
set ignorecase smartcase incsearch hlsearch
set hidden
set splitbelow splitright
set scrolloff=8 sidescrolloff=8
set wildmenu wildmode=longest:full,full
set list listchars=tab:→\ ,trail:·,nbsp:␣

" Persistent undo across sessions
set undofile
set undodir=~/.vim/undo
if !isdirectory(expand('~/.vim/undo'))
  call mkdir(expand('~/.vim/undo'), 'p')
endif

" ---------------------------------
" Folding
" ---------------------------------
" anyfold can be slow on huge files — skip it past 5k lines
function! s:MaybeAnyFold() abort
  if line('$') < 5000 && exists(':AnyFoldActivate')
    AnyFoldActivate
  endif
endfunction
augroup anyfold_activate
  autocmd!
  autocmd FileType * call s:MaybeAnyFold()
augroup END
set foldlevel=99

" ---------------------------------
" File tree (NERDTree)
" ---------------------------------
nnoremap <C-n> :NERDTreeToggle<CR>
" Fuzzy finder (mapped here because CtrlP itself is lazy-loaded)
nnoremap <silent> <C-p> :CtrlP<CR>
nnoremap <silent> <leader>b :CtrlPBuffer<CR>

" Open NERDTree on bare `vim` (no args, not piped via stdin).
" Wrapped in a function because vim-plug's lazy-load hook consumes
" the rest of the line, breaking a single-line `if ... | endif`.
function! s:NERDTreeOnEmpty() abort
  if argc() == 0 && !exists('s:std_in')
    NERDTree
  endif
endfunction
augroup nerdtree_auto
  autocmd!
  autocmd StdinReadPre * let s:std_in=1
  autocmd VimEnter * call s:NERDTreeOnEmpty()
  autocmd BufEnter * call s:CloseIfOnlyNERDTree()
augroup END

" Close Vim if the only window left is a NERDTree tab.
function! s:CloseIfOnlyNERDTree() abort
  if winnr('$') == 1 && exists('b:NERDTree') && b:NERDTree.isTabTree()
    quit
  endif
endfunction

" ---------------------------------
" Completion UX (all languages)
" ---------------------------------
set completeopt=menu,menuone,noselect
set shortmess+=c
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
if exists('*complete_info')
  inoremap <expr> <CR> pumvisible()
        \ ? (complete_info().selected == -1 ? "\<C-e>\<CR>" : "\<C-y>")
        \ : "\<CR>"
else
  inoremap <expr> <CR> pumvisible() ? "\<C-e>\<CR>" : "\<CR>"
endif

" ---------------------------------
" YouCompleteMe
" ---------------------------------
let g:ycm_confirm_extra_conf = 0
" Optional machine-local YCM config (e.g. project roots for a monorepo)
if filereadable(expand('~/.vim/ycm_global_extra_conf.py'))
  let g:ycm_global_ycm_extra_conf = expand('~/.vim/ycm_global_extra_conf.py')
endif
let g:ycm_show_diagnostics_ui = 0
let g:ycm_filetype_whitelist = { '*': 1 }
let g:ycm_auto_hover = ''

function! s:ScrollGoDocPopup(down) abort
  let l:wins = popup_list()
  if empty(l:wins) | return "\<C-" . (a:down ? 'd' : 'u') . ">" | endif
  let l:id = l:wins[0]
  let l:pos = popup_getpos(l:id)
  call popup_setoptions(l:id, {'firstline': max([1, l:pos.firstline + (a:down ? 3 : -3)])})
  return ''
endfunction

nnoremap <expr> <C-d> <SID>ScrollGoDocPopup(1)
nnoremap <expr> <C-u> <SID>ScrollGoDocPopup(0)

" gopls via YCM (Go)
let g:ycm_language_server = [
\ { 'name': 'gopls',
\   'cmdline': ['gopls'],
\   'filetypes': ['go'],
\   'project_root_files': ['go.work', 'go.mod', '.git']
\ }
\]

" ---------------------------------
" ALE (lint on save, fix on demand with <leader>af)
" ---------------------------------
let g:ale_linters_explicit = 1
let g:ale_lint_on_text_changed = 'never'
let g:ale_lint_on_insert_leave = 0
let g:ale_lint_on_save = 1
let g:ale_lint_on_enter = 0
let g:ale_open_list = 1
let g:ale_keep_list_window_open = 0

let g:ale_linters = {
\ 'python':     ['flake8'],
\ 'go':         ['gopls', 'staticcheck', 'govet'],
\ 'yaml':       ['yamllint'],
\ 'sh':         ['shellcheck'],
\ 'bash':       ['shellcheck'],
\ 'zsh':        ['shellcheck'],
\ 'dockerfile': ['hadolint'],
\}
let g:ale_fixers = {
\ 'python':     ['black', 'isort'],
\ 'go':         ['gofmt', 'goimports'],
\ 'sh':         ['shfmt'],
\ 'bash':       ['shfmt'],
\ 'yaml':       ['trim_whitespace', 'remove_trailing_lines'],
\ '*':          ['trim_whitespace', 'remove_trailing_lines'],
\}

let g:ale_sign_error = '✗'
let g:ale_sign_warning = '!'

" shfmt: indent with 4 spaces, follow Google shell style
let g:ale_sh_shfmt_options = '-i 4 -bn -ci'

nnoremap <silent> <leader>af :ALEFix<CR>

highlight clear SignColumn

" ---------------------------------
" YAML / Kubernetes
" ---------------------------------
" 2-space indent — K8s/YAML standard
augroup yaml_indent
  autocmd!
  autocmd FileType yaml setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
augroup END

" Detect Kubernetes manifests (apiVersion: / kind: present) and enable
" kubeconform linting only for those files.
" ALE ships no kubeconform linter, so define one here.
function! KubeconformHandle(buffer, lines) abort
  try
    let l:resources = get(json_decode(join(a:lines, '')), 'resources', [])
  catch
    return []
  endtry
  let l:text = getbufline(a:buffer, 1, '$')
  let l:items = []
  for l:res in l:resources
    " kubeconform gives no line numbers: find the resource's name, then the
    " offending key below it.
    let l:name = match(l:text, '\V\^\s\*name:\s\*\["'']\?'
          \ . escape(get(l:res, 'name', ''), '\') . '\["'']\?\s\*\$')
    let l:errors = get(l:res, 'validationErrors', [])
    if empty(l:errors)
      let l:errors = [{'path': '', 'msg': l:res.msg}]
    endif
    for l:err in l:errors
      let l:keys = filter(split(l:err.path, '/'), 'v:val !~# "^\\d\\+$"')
      let l:lnum = empty(l:keys) ? -1
            \ : match(l:text, '\V\^\s\*\(- \)\?' . escape(l:keys[-1], '\') . ':', max([0, l:name]))
      call add(l:items, {
            \ 'lnum': max([1, (l:lnum >= 0 ? l:lnum : l:name) + 1]),
            \ 'type': 'E',
            \ 'text': (empty(l:err.path) ? '' : l:err.path . ': ') . l:err.msg})
    endfor
  endfor
  return l:items
endfunction

function! s:DefineKubeconform() abort
  if exists('s:kubeconform_defined') || !exists(':ALELint') | return | endif
  let s:kubeconform_defined = 1
  call ale#linter#Define('yaml', {
        \ 'name': 'kubeconform',
        \ 'executable': 'kubeconform',
        \ 'command': '%e -strict -ignore-missing-schemas -output json -',
        \ 'callback': 'KubeconformHandle',
        \ })
endfunction

function! s:DetectKubernetes() abort
  if search('\v^apiVersion:\s', 'nw') > 0 && search('\v^kind:\s', 'nw') > 0
    call s:DefineKubeconform()
    let b:ale_linters = ['yamllint', 'kubeconform']
  endif
endfunction

augroup kubernetes_detect
  autocmd!
  autocmd BufRead,BufNewFile,BufWritePre *.yaml,*.yml call s:DetectKubernetes()
augroup END

function! s:KubectlDelete() abort
  let l:context = trim(system('kubectl config current-context 2>/dev/null'))
  if confirm('Delete ' . expand('%') . ' from context "' . l:context . '"?', "&Yes\n&No", 2) == 1
    execute '!kubectl delete -f ' . shellescape(expand('%'), 1)
  endif
endfunction

" K8s keybindings (YAML buffers)
augroup kubernetes_keys
  autocmd!
  " <leader>ka  — kubectl apply current file
  autocmd FileType yaml nnoremap <buffer> <leader>ka
        \ :w<CR>:!kubectl apply -f %:S<CR>
  " <leader>kd  — kubectl delete current file (asks first)
  autocmd FileType yaml nnoremap <buffer> <leader>kd
        \ :w<CR>:call <SID>KubectlDelete()<CR>
  " <leader>kD  — kubectl dry-run (server) current file
  autocmd FileType yaml nnoremap <buffer> <leader>kD
        \ :w<CR>:!kubectl apply --dry-run=server -f %:S<CR>
  " <leader>kv  — validate with kubeconform
  autocmd FileType yaml nnoremap <buffer> <leader>kv
        \ :w<CR>:!kubeconform -strict -summary %:S<CR>
  " <leader>ke  — kubectl explain word under cursor
  autocmd FileType yaml nnoremap <buffer> <leader>ke
        \ :!kubectl explain <cword><CR>
augroup END

" ---------------------------------
" Docker / docker-compose
" ---------------------------------
augroup docker_ft
  autocmd!
  " Treat docker-compose*.yml as YAML (inherits 2-space indent)
  autocmd BufRead,BufNewFile docker-compose*.yml setlocal filetype=yaml
  autocmd BufRead,BufNewFile docker-compose*.yaml setlocal filetype=yaml
  " Dockerfile variants
  autocmd BufRead,BufNewFile Dockerfile*,*.dockerfile setlocal filetype=dockerfile
augroup END

" ---------------------------------
" Shell scripts
" ---------------------------------
augroup shell_ft
  autocmd!
  " Ensure *.sh files are treated as sh (shellcheck works on sh/bash)
  autocmd BufRead,BufNewFile *.sh setlocal filetype=sh
  autocmd BufRead,BufNewFile *.bash setlocal filetype=bash
  " <leader>sr  — run current shell script
  autocmd FileType sh,bash nnoremap <buffer> <leader>sr
        \ :w<CR>:!bash %:S<CR>
  " <leader>sc  — shellcheck current file (explicit, without ALE)
  autocmd FileType sh,bash nnoremap <buffer> <leader>sc
        \ :w<CR>:!shellcheck %:S<CR>
augroup END

" ---------------------------------
" Go setup (vim-go + gopls)
" ---------------------------------
let g:go_def_mapping_enabled = 0
let g:go_gopls_enabled = 1
let g:go_code_completion_enabled = 0
let g:go_imports_autosave = 1
let g:go_fmt_command = 'goimports'
let g:go_doc_popup_window = 1
let g:go_echo_go_info = 0

augroup go_keys
  autocmd!
  autocmd FileType go nmap <buffer> gd <Plug>(go-def)
  autocmd FileType go nmap <buffer> gr <Plug>(go-referrers)
  autocmd FileType go nmap <buffer> K  <Plug>(go-doc)
  " <leader>rn  — rename the symbol under the cursor (asks for the name)
  autocmd FileType go nmap <buffer> <leader>rn <Plug>(go-rename)
augroup END

" ---------------------------------
" Python (YCM-based)
" ---------------------------------
function! s:YcmRename() abort
  let l:old = expand('<cword>')
  let l:new = trim(input('Rename ' . l:old . ' to: ', l:old))
  redraw
  if !empty(l:new) && l:new !=# l:old
    execute 'YcmCompleter RefactorRename ' . l:new
  endif
endfunction

augroup python_keys
  autocmd!
  autocmd FileType python nnoremap <buffer> gd :YcmCompleter GoTo<CR>
  autocmd FileType python nnoremap <buffer> gr :YcmCompleter GoToReferences<CR>
  autocmd FileType python nnoremap <buffer> K  :YcmCompleter GetDoc<CR>
  " <leader>rn  — rename the symbol under the cursor (asks for the name)
  autocmd FileType python nnoremap <buffer> <silent> <leader>rn :call <SID>YcmRename()<CR>
augroup END

" ---------------------------------
" Python host (optional, if using pyenv)
" ---------------------------------
if executable('pyenv')
  let g:python3_host_prog = trim(system('pyenv which python3'))
endif

" ---------------------------------
" tig-explorer (Git TUI)
" ---------------------------------
" <leader>gt  — tig on current file
" <leader>gp  — tig at project root
" <leader>gs  — tig status view
" <leader>gb  — tig blame on current file
" <leader>gg  — tig grep (prompts for pattern)
nnoremap <silent> <leader>gt :TigOpenCurrentFile<CR>
nnoremap <silent> <leader>gp :TigOpenProjectRootDir<CR>
nnoremap <silent> <leader>gs :TigStatus<CR>
nnoremap <silent> <leader>gb :TigBlame<CR>
nnoremap <silent> <leader>gg :TigGrep<CR>

" ---------------------------------
" UltiSnips triggers (avoid Tab conflict)
" ---------------------------------
let g:UltiSnipsExpandTrigger='<c-j>'
let g:UltiSnipsJumpForwardTrigger='<c-j>'
let g:UltiSnipsJumpBackwardTrigger='<c-k>'

" Resize splits with Ctrl + Arrow keys
nnoremap <C-Up>    :resize -2<CR>
nnoremap <C-Down>  :resize +2<CR>
nnoremap <C-Left>  :vertical resize -2<CR>
nnoremap <C-Right> :vertical resize +2<CR>


" Show a per-window statusline (used as the horizontal separator)
set laststatus=2

" Function: dashed line only for windows that have another window below
function! s:UpdateDashedSeparators() abort
  " Never switch windows here (no `wincmd w`): this runs from WinEnter /
  " BufWinEnter, and hopping windows while e.g. YCM opens the quickfix list
  " fails with E788 and breaks gr / GoToReferences.
  for l:w in range(1, winnr('$'))
    let l:id = win_getid(l:w)
    let l:has_below = trim(win_execute(l:id, "echon winnr('j') != winnr()")) ==# '1'
    call setwinvar(l:w, '&statusline',
          \ l:has_below ? "%{repeat('-',winwidth(0))}" : '')
  endfor
endfunction

augroup OnlyMiddleDashed
  autocmd!
  autocmd VimEnter,WinEnter,WinLeave,BufWinEnter,VimResized * call s:UpdateDashedSeparators()
  " WinClosed fires before the window is gone, so update once it has closed
  if exists('##WinClosed')
    autocmd WinClosed * call timer_start(0, {-> s:UpdateDashedSeparators()})
  endif
augroup END

" No colors; keep separators plain
highlight StatusLine   term=NONE cterm=NONE ctermfg=NONE ctermbg=NONE gui=NONE guifg=NONE guibg=NONE
highlight StatusLineNC term=NONE cterm=NONE ctermfg=NONE ctermbg=NONE gui=NONE guifg=NONE guibg=NONE
