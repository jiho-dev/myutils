""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" plugin 에 관련한 정의
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set rtp+=~/.vim/bundle/vundle
call vundle#rc()
"""""""""""""""""""""
Plugin 'gmarik/vundle'

"Plugin 'Chiel92/vim-autoformat'

"Plugin 'indexer.tar.gz'
"Plugin 'vimprj'
"Plugin 'DfrankUtil'
"Plugin 'The-NERD-tree'
Plugin 'preservim/nerdtree'
"Plugin 'francoiscabrol/ranger.vim'
"Plugin 'git://github.com/klen/python-mode.git'
"Plugin 'scrooloose/syntastic'
"

Plugin 'hashivim/vim-terraform'
"Plugin 'jvirtanen/vim-hcl'

" use v1.28: git checkout tags/v1.28 -b tag-v1.28
Plugin 'fatih/vim-go'
"Plugin 'Valloric/YouCompleteMe'
"Plugin 'ycm-core/YouCompleteMe'

" for PlantUml
"Plugin 'scrooloose/vim-slumlord'
"Plugin 'tyru/open-browser.vim'
"Plugin 'weirongxu/plantuml-previewer.vim'
"
"
"Plugin 'sheerun/vim-polyglot'
"
"Plugin 'drewipson/glowing-vim-markdown-preview'

Plugin 'cespare/vim-toml'

"Plugin 'jclsn/glow.vim'

"
"
":BundleSearch
":BundleInstall
":BundleClean
":GoInstallBinaries
":GoUpdateBinaries

"""""""""""""""""""""
call vundle#end()            " required

let g:vundle#lazy_load = 1

