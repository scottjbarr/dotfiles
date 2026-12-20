#!/bin/bash

# emacs (a real ~/.emacs.d is moved aside first; ln would otherwise link inside it)
[ -d ~/.emacs.d ] && [ ! -L ~/.emacs.d ] && mv ~/.emacs.d ~/.emacs.d.bak-$(date +%Y%m%d%H%M%S)
ln -sfn "$(cd "$(dirname "$0")" && pwd)/.emacs.d" ~/.emacs.d

# go
ln -sf "$(cd "$(dirname "$0")" && pwd)/.goconfig" ~/.goconfig

# ghostty (a real config file is moved aside first)
mkdir -p ~/.config/ghostty
[ -f ~/.config/ghostty/config ] && [ ! -L ~/.config/ghostty/config ] && mv ~/.config/ghostty/config ~/.config/ghostty/config.bak-$(date +%Y%m%d%H%M%S)
ln -sf "$(cd "$(dirname "$0")" && pwd)/ghostty/config" ~/.config/ghostty/config
