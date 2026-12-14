" Types a scripted demo into Vim. Started by record.sh with $SCENE set.
" Each step is [pause before typing (ms), keys]. Text is typed one character at
" a time; a list, or anything with a special key, is sent at once (mappings).
let s:scenes = {
      \ 'navigation': [
      \   [1500, "\<C-p>"], [1000, 'inven'], [1200, "\<CR>"], [1500, ['zM']],
      \   [1200, ['zR']], [1200, "\<C-n>"], [1800, '']],
      \ 'completion': [
      \   [5000, 'Gostock.'], [2500, "\<Tab>"], [900, "\<CR>"],
      \   [600, '("pear")'], [700, "\<Esc>"], [600, ":w\<CR>"], [900, '4G7|'],
      \   [600, 'K'], [2500, ":pclose\<CR>"], [900, ['gr']], [3000, '']],
      \ 'lint': [
      \   [1500, ":w\<CR>"], [3500, [' af']], [3000, ":w\<CR>"], [3000, ['1G', 'dd']],
      \   [900, ":w\<CR>"], [3000, '']],
      \ 'kubernetes': [
      \   [1500, ":w\<CR>"], [10000, '7G'], [700, ['ci"']], [300, "\<BS>"],
      \   [300, "\<Del>3\<Esc>"], [900, ":w\<CR>"], [10000, '']],
      \ 'snippets': [
      \   [1500, 'Goclass'], [900, "\<C-j>"], [1500, 'Cart'], [2500, "\<Esc>"], [1200, '']],
      \ }

let s:queue = []
for [s:pause, s:keys] in s:scenes[$SCENE]
  if type(s:keys) == v:t_list
    let s:list = copy(s:keys)
  else
    let s:list = s:keys =~# "\x80" ? [s:keys] : split(s:keys, '\zs')
  endif
  unlet s:keys
  call add(s:queue, [s:pause, s:list])
endfor

function! s:Next(timer) abort
  if empty(s:queue)
    call timer_start(300, {-> execute('qall!')})
    return
  endif
  let l:step = s:queue[0]
  if !empty(l:step[1])
    call feedkeys(remove(l:step[1], 0), 't')
  endif
  if empty(l:step[1])
    call remove(s:queue, 0)
    call timer_start(empty(s:queue) ? 300 : s:queue[0][0], function('s:Next'))
  else
    call timer_start(90, function('s:Next'))
  endif
endfunction
autocmd VimEnter * call timer_start(s:queue[0][0], function('s:Next'))
