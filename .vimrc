" ~/.vimrc - vim configuration file
" Language:     Vim 6.1 script
" Author:       Alexandra Walford <alexandra@walford.id.au>

" handy:
"   :v/./.,/./-1join - squeeze > 2 blank lines into one

" options {{{

set autoindent
set background=dark
set backspace=2
set balloonevalterm
set clipboard=unnamed
set commentstring=\ /*\ %s\ */
set complete=.,w,b,u,t
set cursorline
set diffopt+=indent-heuristic,algorithm:patience
set esckeys
set expandtab
set fileformat=unix
set fillchars=vert:\|,fold:\ 
set foldlevelstart=0
set foldmethod=marker
set formatoptions=crql
set gdefault
set guifont=VictorMono\ Nerd\ Font
set hidden
set history=50
set hlsearch
set laststatus=2
set lazyredraw
set list
set listchars=tab:>-,trail:-,extends:>,precedes:<
set matchtime=2
set more
set nocompatible
set nomodeline
set nostartofline
set number
set report=0
set runtimepath+=/opt/share/vim
set runtimepath+=/opt/homebrew/opt/fzf
set scrolljump=1
set scrolloff=6
set shell=/bin/zsh
set shiftwidth=2
set shortmess=a
set showmatch
set showmode
set sidescroll=10
set smarttab
set softtabstop=2
set tabstop=2
set terse
set textwidth=0
set title
set titleold=
set ttyfast
set ttymouse=sgr
set undodir=~/.vim/undo
set undofile
set visualbell
set wildmode=longest:full
set wrap
set wrapmargin=10

set t_vb=
"set t_ts=k
"set t_fs=\\
set t_ZH=[3m
set t_ZR=[23m
"
"set statusline=%<%f\ %h\ %m%r\ %y\ 0x%B\ \(%bd\)%=%l,%c%V\ %P

if &term =~ "screen-256color"
  "set t_ts=k t_fs=\\
endif

" if &term =~ "xterm"
"   set t_Co=8
" endif
"
" if has ("terminfo")
"   if &term =~ "screen"
"     set t_AB=[%?%p1%{8}%<%t25;%p1%{40}%+%e5;%p1%{32}%+%;%dm
"     set t_AF=[%?%p1%{8}%<%t22;%p1%{30}%+%e1;%p1%{22}%+%;%dm
"     set t_ts=k t_fs=\\
"   endif
"   set t_Sf=[3%p1%dm t_Sb=[4%p1%dm
"   " set t_ti=7[r[?47h t_te=[?47l8
" else
"   set t_Sf=[3%dm    t_Sb=[4%dm
" endif

if &term =~ "xterm-color"
  set t_Co=16
  set t_AB=[%?%p1%{8}%<%t%p1%{40}%+%e%p1%{92}%+%;%dm
  set t_AF=[%?%p1%{8}%<%t%p1%{30}%+%e%p1%{82}%+%;%dm
endif

if &term =~ "screen"
  set t_Co=256
endif

if &term =~ "xterm-256color"
  set mouse=a
endif

if &term =~ "screen-256color"
  set mouse=a
endif

if &term =~ "xterm-kitty"
  set mouse=a
  let &t_SI = "\<Esc>[6 q"
  let &t_SR = "\<Esc>[4 q"
  let &t_EI = "\<Esc>[2 q"
endif

if has ("cmdline_info")
  set ru sc
endif

if has ("folding")
  set fdm=marker
endif

if has ("quickfix")
"   set sp=2>&1\ >
"   set sp=1>/dev/null\ 2>
"   set sp=&>
endif

if has ("windows")
  set sb spr wmh=0
endif

if has ("viminfo")
  set vi='20,\"50,h,n~/.viminfo
"   set vi='20,\"50,%
endif
" }}}

" runtime bundle/vim-pathogen/autoload/pathogen.vim
" execute pathogen#infect()
" execute pathogen#helptags()

let g:ale_set_balloons = 1

let g:vimspector_enable_mappings = 'HUMAN'

packloadall | silent! helptags ALL

ru indent.vim
ru ftplugin/man.vim
"ru minibufexpl.vim

let NERDTreeWinPos = "right"

let g:indentLine_color_term = 236
let g:indentLine_char = '│'

let g:ruby_foldable_groups = 'def do'

let g:ale_echo_msg_error_str = 'E'
let g:ale_echo_msg_warning_str = 'W'
let g:ale_echo_msg_format = '[%linter%] %s [%severity%]'

let g:ale_fixers = { 'ruby': [ 'rubocop' ], 'python': ['autopep8', 'yapf'], 'typescript': [ 'eslint' ] }
let g:ale_linters = { 'python': ['flake8', 'pylint'], 'sh': [ 'shellcheck' ] }

let g:ale_sign_error = 'E>'
let g:ale_sign_warning = '>>'

let g:ale_lint_on_text_changed = 'never'
let g:ale_lint_on_insert_leave = 0
let g:ale_lint_on_enter = 0
let g:ale_lint_on_save = 1

let g:ale_popup_menu_enabled = 1
let g:ale_floating_preview = 1
let g:ale_hover_to_floating_preview = 1
let g:ale_hover_cursor = 1

let g:airline#extensions#ale#enabled = 1
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#show_buffers = 1
let g:airline#extensions#tabline#show_splits = 1
let g:airline#extensions#tabline#formatter = 'unique_tail_improved'

let g:markdown_folding = 1

let test#strategy = 'vimterminal'

" maps and abbrevs {{{

let mapleader="\""
" let maplocalleader=",,"

map			[1~		<Home>
map			[4~		<End>
map!		[1~		<Home>
map!		[4~		<End>

map			<Esc>[1;5D	<C-Left>
map			<Esc>[1;5C	<C-Right>
map			<Esc>[1;2D	<S-Left>
map			<Esc>[1;2C	<S-Right>

map!		<Esc>[1;5D	<C-Left>
map!		<Esc>[1;5C	<C-Right>
map!		<Esc>[1;2D	<S-Left>
map!		<Esc>[1;2C	<S-Right>

nnoremap K           :ALEHover<CR>
nnoremap <C-n>       :ALENextWrap<CR>
nnoremap <C-i>       :ALEImport<CR>
nnoremap <C-q>       :ALECodeAction<CR>
vnoremap <C-q>       :ALECodeAction<CR>
nnoremap <C-m>       :ALERename<CR>
nnoremap <leader>rn  :ALERename<CR>
nnoremap <leader>qf  :ALECodeAction<CR>
vnoremap <leader>qf  :ALECodeAction<CR>
nnoremap <leader>re  :ALEFindReferences<CR>
nnoremap <leader>im  :ALEImport<CR>

inoremap	<Tab>		<C-R>=InsertTabWrapper()<CR>
inoremap <Tab> <C-N>
inoremap <S-Tab> <C-P>

vnoremap	<C-X>		<Esc>`.``gvP``P

cnorea		man			Man

noremap		<MouseUp>	<MouseUp><MouseUp>
noremap!	<MouseUp>	<MouseUp><MouseUp>
noremap		<MouseDown>	<MouseDown><MouseDown>
noremap!	<MouseDown>	<MouseDown><MouseDown>

map			<Leader>b	:MiniBufExplorer<CR>
map			<Leader>t	:TMiniBufExplorer<CR>:set list!<CR>
map			<Insert>	:TMiniBufExplorer<CR>:set list!<CR>

map			<Esc>[Z		<S-Tab>
map!		<Esc>[Z		<S-Tab>

" specific/next buffer
nmap		<Tab>		:<C-U>call NormalTabWrapper(v:count, 0)<CR>
" previous buffer
nmap		<S-Tab>		:<C-U>call NormalTabWrapper(v:count, 1)<CR>

" easy fold control
nmap		+			za
noremap		<RightMouse> <LeftMouse>za
noremap!	<RightMouse> <C-O><LeftMouse><C-O>za

" 3-way diffs
nmap    dR :diffg REMOTE<CR>
nmap    dB :diffg BASE<CR>
nmap    dL :diffg LOCAL<CR>

" easier yank to system clipboard
vmap Y "*y

" remove annoying insert mode C-U mapping
"imap		<C-U>		<Esc>d0i

nmap ,, :FZF<CR>
nnoremap <C-f> :Buffers<cr>
nmap ,. :Buffers<CR>
nmap ,' :Rg 

nmap <silent> <leader>t :TestNearest<CR>
nmap <silent> <leader>T :TestFile<CR>
nmap <silent> <leader>a :TestSuite<CR>
nmap <silent> <leader>l :TestLast<CR>
nmap <silent> <leader>g :TestVisit<CR>

" foo[bar]  ->  bar
nmap X dw%x``x

nnoremap <cr> o<esc>

" }}}

if has ("eval") " {{{
  let $PARBODY  = ".,?_A_a"         " par environment variables
  let $PARINIT  = "78g"
  let $PARQUOTE = "_s>|"
  let $MANPAGER = "/usr/bin/less"   " make :Man play nice
"  let g:cvimsyn = "/home/ajbw/.vim"
  let g:miniBufExplSplitToEdge = 1
  let g:miniBufExplSplitBelow = 0  " Put new window above
  let g:miniBufExplMapCTabSwitchBufs = 1
  "let g:miniBufExplVSplit = 20   " column width in chars
  let g:miniBufExplModSelTarget = 1
  let g:miniBufExplUseSingleClick = 1
endif " }}}

if has ("autocmd") " {{{
  au!
  filetype plugin on
  autocmd bufenter * if (winnr("$") == 1 && exists("b:NERDTreeType") && b:NERDTreeType == "primary") | q | endif
  au BufNewFile,BufRead           *.cls                     set filetype=plaintex nospell
  au FileType                     c,css,html,perl,sh,vim    setl ep&
"   au FileType                     html,xhtml                inoremap · &middot;
"   au FileType                     html,xhtml                inoremap & &amp;
  au FileType                     make                      setl noet
"  au FileType                     mail                      setl ep=par-wrapper\ T2bgqw65bEe tw=65 fo-=l
  au FileType                     mail                      setl sp& fo+=tcq tw=80 nolist lbr spell spelllang=en_au dy=lastline
  au FileType                     mail                      map k gk
  au FileType                     mail                      map j gj
  au FileType                     mail                      map $ g$
  au FileType                     mail                      map 0 g0
  au FileType                     man                       call SwitchTitle ()
  au FileType                     perl                      compiler perl
  au FileType                     perl                      let perl_fold = 1
  au FileType                     perl                      let perl_include_fold = 1
  au FileType                     perl                      set fdl=1
  au FileType                     perl                      let g:syntastic_perl_checkers = ['perl']
  au FileType                     perl                      let g:syntastic_enable_perl_checker = 1
  au FileType                     procmail                  set fmr={,}
  au FileType                     tex,plaintex,bib          setl sp& fo+=tcq tw=80 nolist lbr spell spelllang=en_us,en_au dy=lastline sw=2 isk+=:
  au FileType                     tex,plaintex,bib          setl sts=2 sw=2 ts=2
  au FileType                     tex,plaintex,bib          imap ä \"a
  au FileType                     tex,plaintex,bib          imap Ä \"A
  au FileType                     tex,plaintex,bib          imap ü \"u
  au FileType                     tex,plaintex,bib          imap Ü \"U
  au FileType                     tex,plaintex,bib          imap ö \"o
  au FileType                     tex,plaintex,bib          imap Ö \"O
  au FileType                     tex,plaintex,bib          imap ß \ss{}
  au FileType                     tex,plaintex,bib          map k gk
  au FileType                     tex,plaintex,bib          map j gj
  au FileType                     tex,plaintex,bib          map $ g$
  au FileType                     tex,plaintex,bib          map 0 g0
  au FileType                     tex,plaintex,bib          filetype indent plugin on
  au FileType                     tex,plaintex,bib          set grepprg=grep\ -nH\ $*
  au FileType                     tex,plaintex,bib          let g:tex_flavor = "latex"
  au FileType                     tex,plaintex,bib          let g:Tex_Com_citep = "\\citep{<++>}<++>"
  au FileType                     tex,plaintex,bib          let g:Tex_Com_citet = "\\citet{<++>}<++>"
  au FileType                     tex,plaintex,bib          let g:Tex_Com_ref = "\\ref{<++>}<++>"
  au FileType                     tex,plaintex,bib          let g:Tex_PromptedCommands = "citep,citet,ref,label"
  au FileType                     crontab                   set nobackup nowritebackup
  au FileType                     mvn_pom                   set sts=2 sw=2 ts=2
  au FileType                     java                      set sts=4 sw=4 ts=4
  au FileType                     java                      filetype indent plugin on
  au FileType                     java                      let g:syntastic_java_javac_classpath = "/Users/aspillane/git/exp/aws-resource-destroyer-lambda/target/classes/com/expedia/www/aws/resource/destroyer:/Users/aspillane/.m2/repository/"
  au FileType                     puppet                    filetype indent plugin on
  au FileType                     ruby,python,yaml,eruby    filetype indent plugin on
  au FileType                     python,yaml               :setl tw=150 fdm=syntax
  au FileType                     ruby                      :setl sts=2 sw=2 ts=2 tw=150 fdls=2
  au FileType                     ruby                      let ruby_fold = 1
  au FileType                     ruby                      let g:syntastic_ruby_checkers = ['rubocop']
  au FileType                     ruby                      let g:syntastic_enable_ruby_checker = 1
  au FileType                     ruby                      let g:syntastic_always_populate_loc_list = 1
  au FileType                     ruby                      set path+=.,**
  au FileType                     ruby                      nmap _ ggOrequire 'pry'<Esc><C-O>Obinding.pry<Esc>
  au FileType                     ruby                      nmap d_ :g/^\(require 'pry'\\| *binding\.pry\)$/d<CR>

  au BufRead,BufNewFile           manage_cluster.rb         let g:fastfold_savehook = 0
"  au BufRead,BufNewFile           session.rb                filetype plugin off
  au BufRead,BufNewFile           session.rb                let ruby_fold = 0
  au BufRead,BufNewFile           session.rb                let g:fastfold_savehook = 0
  au BufRead,BufNewFile           session.rb                set re=1
  au BufRead,BufNewFile           session.rb                let b:ale_enabled = 0
"  au BufRead,BufNewFile           session.rb                let g:syntastic_enable_ruby_checker = 0
"  au BufRead,BufNewFile           session.rb                let g:syntastic_ruby_checkers = []
  au FileType                     eruby                     let g:syntastic_eruby_checkers = ['ruby']
  au FileType                     eruby                     let g:syntastic_enable_eruby_checker = 1
  au FileType                     eruby                     let g:syntastic_always_populate_loc_list = 1
  au BufRead,BufNewFile           *.pp                      :set ft=puppet
  au BufRead,BufNewFile           *.md                      :set ft=markdown tw=120 spell
  au BufRead,BufNewFile           *.vcl                     :set ft=vcl
  au BufRead,BufNewFile           *.eyaml                   :set ft=yaml nowrap
  au FileType                     json                      setl foldmethod=syntax sts=2 sw=2 ts=2
  au! Syntax                      vcl                       source ~/.vim/syntax/vcl.vim
  au FileType                     conf,sh                   setl fdm=expr foldexpr=getline(v:lnum)[0]==\"#\"
  au FileType                     javascript                let g:jsx_ext_required = 0
  au FileType                     javascript                let g:syntastic_javascript_checkers = ['eslint']
  au FileType                     javascript,typescript     let g:ale_fix_on_save = 1
  au FileType                     javascript,typescript     map <buffer> <c-]> :ALEGoToDefinition<CR>
  au FileType                     javascript,typescript     map <buffer> <c-[> :ALEGoToDefinition -vsplit<CR>
  au FileType                     javascript,typescript     map <buffer> <c-=> :ALEGoToDefinition -split<CR>
  au FileType                     javascript,typescript     map <buffer> <c-i> :ALEImport<CR>
  au FileType                     gitcommit                 setl fo+=n flp=^\\s*\\d\\+\\.\\s\\+\\\|^[-*+]\\s\\+\\\|^\\[^\\ze[^\\]]\\+\\]:
  au BufEnter                     *                         call SwitchTitle ()
  au BufRead                      !/notes.md                setl tw=200 sts=2 ts=2 sw=2
  au BufRead                      !/notes.md                let g:markdown_recommended_style = 0
  au BufWritePost                 !/notes.md                call UpdateNotes ()
  au BufRead,BufNewFile,BufEnter  .github/workflows/*.yml   let g:ale_linters = { 'yaml': ['actionlint'] }

  au BufRead,BufEnter,BufNewFile  montu-web                      let test#typescript#jest#executable = 'pnpm test'
  au BufRead,BufEnter,BufNewFile  montu-web                      let test#javascript#jest#executable = 'pnpm test'
  au BufRead,BufEnter,BufNewFile  montu-web                      let g:test#typescript#runner = 'jest'
  au BufRead,BufEnter,BufNewFile  montu-web                      let g:test#javascript#runner = 'jest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/forms           let g:test#typescript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/forms           let g:test#javascript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/pms             let g:test#typescript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/pms             let g:test#javascript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/supplier-portal let g:test#typescript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/supplier-portal let g:test#javascript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/umeds-chatbot   let g:test#typescript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/apps/umeds-chatbot   let g:test#javascript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/packages             let g:test#typescript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/packages             let g:test#javascript#runner = 'vitest'
  au BufRead,BufEnter,BufNewFile  montu-web/packages/infra       let g:test#typescript#runner = 'jest'
  au BufRead,BufEnter,BufNewFile  montu-web/packages/infra       let g:test#javascript#runner = 'jest'

  au BufRead,BufEnter,BufNewFile  montu-group-services      let test#typescript#jest#executable = 'yarn test'
  au BufRead,BufEnter,BufNewFile  montu-group-services      let test#javascript#jest#executable = 'yarn test'
  au BufRead,BufEnter,BufNewFile  montu-group-services      let g:test#typescript#runner = 'jest'
  au BufRead,BufEnter,BufNewFile  montu-group-services      let g:test#javascript#runner = 'jest'

  augroup gpg " automatically decrypt gpg files and then re-encrypt them
    au!
    au BufReadPre,FileReadPre     *.gpg                     set bin
    au BufReadPost,FileReadPost   *.gpg                     set ch=2
    au BufReadPost,FileReadPost   *.gpg                     '[,']!gpg -q -d
    au BufReadPost,FileReadPost   *.gpg                     set nobin ch=1
    " au BufReadPost,FileReadPost   *.gpg                     1,2d
    au BufReadPost,FileReadPost   *.gpg                     execute ":doautocmd BufReadPost " . expand ("%:r")
    au BufWritePost,FileWritePost *.gpg                     !mv <afile> <afile>:r
    au BufWritePost,FileWritePost *.gpg                     !gpg -q -e -r 0599BB41D50DC9817B8FBA67B56A9678CD5963C7 <afile>:r
    au BufWritePost,FileWritePost *.gpg                     !rm <afile>:r
  augroup END
endif " }}}

if has ("syntax") " {{{
  syn on
  "et base16colorspace=256
  "colorscheme base16-atelierdune
  " jellybeans, devbox-dark-256, wombat256mod, xoria256
  colorscheme jellybeans
  hi Normal     ctermfg=188 ctermbg=none guifg=#e8e8d3 guibg=#151515
  hi NonText    term=bold ctermfg=240 ctermbg=none guifg=#606060 guibg=#151515
  hi SpellBad   ctermfg=Red ctermbg=none
  hi SpellCap   ctermfg=12  ctermbg=none
  hi SpellRare  ctermfg=13  ctermbg=none
  hi SpellLocal ctermfg=14  ctermbg=none
  hi SpecialKey guifg=#000000
  hi Comment term=bold ctermfg=25 guifg=#005faf gui=italic cterm=italic
  hi Statement term=bold ctermfg=Magenta guifg=#20201d
  hi Folded term=standout ctermfg=145 ctermbg=234 gui=italic guifg=#a0a8b0 guibg=#384048
  hi VertSplit term=reverse ctermfg=231 ctermbg=59 guifg=#777777 guibg=#403c41
  let g:airline_theme='cool'
  syn sync fromstart
endif " }}}

" functions {{{

function! SwitchTitle () " {{{
  if &filetype == "man"
    let &titlestring = "MAN " . expand('%:t:r:r') . " - VIM"
    setl noma nolist
  else
    set titlestring=[%{substitute(getcwd(),'/Users/aspillane','~','')}]\ %f
  endif
endfunction " }}}

function InsertTabWrapper() " {{{
  let col = col('.') - 1
  if !col || getline('.')[col - 1] !~ '\k'
    return "\<tab>"
  else
    return "\<c-p>"
  endif
endfunction " }}}

function! NormalTabWrapper(tab_count, is_shifted) " {{{
	if ! a:tab_count
		if a:is_shifted
			execute "bp"
		else
			execute "bn"
		endif
	else
		execute a:tab_count."b"
	endif
endfunction " }}}

function UpdateNotes() " {{{
  Gw
  execute ":Git commit -m " . strftime("%Y-%m-%d")
  Git push
endfunction " }}}

" }}}
