#!/bin/bash

# emacs
ln -s ${HOME}/.emacs.d ~/.emacs.d
ln -s ${HOME}/.emacs ~/.emacs

# go
ln -sf "$(cd "$(dirname "$0")" && pwd)/.goconfig" ~/.goconfig
