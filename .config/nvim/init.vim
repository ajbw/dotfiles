set runtimepath^=~/.vim runtimepath+=~/.vim/after
let &packpath = &runtimepath
source ~/.vimrc

nmap T :split term://zsh<CR>

au TermOpen * setl winfixheight nobuflisted
au TermOpen * startinsert

colorscheme jellybeans

hi Normal guifg=#e8e8d3 guibg=none
hi Comment guifg=#005faf gui=italic
hi Statement guifg=Magenta
