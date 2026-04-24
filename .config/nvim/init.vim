set runtimepath^=~/.vim runtimepath+=~/.vim/after
let &packpath = &runtimepath
source ~/.vimrc

set undodir=~/.config/nvim/undo

nmap T :25split term://zsh\ -l<CR>

au TermOpen * setl winfixheight nobuflisted
au TermOpen * startinsert

colorscheme jellybeans

hi Normal guifg=#e8e8d3 guibg=none
hi Comment guifg=#005faf gui=italic
hi Statement guifg=Magenta
