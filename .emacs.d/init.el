;;; init.el --- Emacs config -*- lexical-binding: t; -*-

;; package config
(require 'package)
(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; This is only needed once, near the top of the file
(eval-when-compile
  ;; Following line is not needed if use-package.el is in ~/.emacs.d
  ;; (add-to-list 'load-path "<path where use-package is installed>")
  (require 'use-package))

;; any custom packages (things that can't be downloaded from melpa etc) can be placed here any
;; manually required (add-to-list 'load-path "~/.emacs.d/custom/")
;; (require 'gotests)

;; basic stuff
(setq-default tab-width 4)
(setq require-final-newline 't)
(setq column-number-mode t)
(global-auto-revert-mode 1)
(setq-default indent-tabs-mode nil)
(setq-default fill-column 100)

(setq inhibit-splash-screen t)
(setq inhibit-startup-message t)

;; 2021-05030 disable lockfiles for now so react server doesn't keep crashing.
(setq create-lockfiles nil)

;; disable backup
(setq backup-inhibited t)

;; disable auto save
(setq auto-save-default nil)

;; show trailing whitespace
(setq-default show-trailing-whitespace t)

;; delete trailing whitespace on save
(add-hook 'before-save-hook 'delete-trailing-whitespace)

;; enable the global line highlight
(global-hl-line-mode 1)

(add-to-list 'auto-mode-alist '("\\.env$" . shell-script-mode))
;; (add-to-list 'auto-mode-alist '("Makefile$" . makefile-mode))
(add-to-list 'auto-mode-alist '("Procfile$" . shell-script-mode))

;;
;; theme
;;
;; if __CFBundleIdentifier!=com.yourcompany.cool-retro-term
;; (getenv "__CFBundleIdentifier")
(when (not (string= (getenv "__CFBundleIdentifier") "com.yourcompany.cool-retro-term"))
  (load-theme 'atom-one-dark t)
  )

;; (load-theme 'atom-one-dark t)

;; org mode
;; add timestamp when marking as done.
(setq org-log-done 'time)
(setq org-log-done nil)
;; (setq org-log-done t)

;; (setq org-todo-keywords
;;       '((sequence "TODO" "FEEDBACK" "VERIFY" "|" "DONE" "DELEGATED")))
(setq org-todo-keywords
      '((sequence "TODO" "INPROGRESS" "BLOCKED" "VERIFY" "DONE" )))

;; key bindings
(global-set-key (kbd "C-c r") 'revert-buffer)

;; this works, always saves
(defadvice save-buffer (before save-buffer-always activate)
  "always save buffer"
  (set-buffer-modified-p t))

;; (unless window-system
;;     ;; hide the menu bar
;;     (menu-bar-mode -1)
;;     )

;;
;; python
;;
;; (add-hook 'python-mode-hook 'before-save-hook)

;;
;; javascript
;;

;; (setenv "NODE_PATH" "/home/scott/.nvm/versions/node/v12.16.3/lib")

;; (require 'prettier)
;; (add-hook 'after-init-hook #'global-prettier-mode)

;; (defun my-javascript-mode-hook ()
;;   (setq tab-width 2)
;;   )

;; (add-hook 'javascript-mode-hook 'my-javascript-mode-hook)
;; set js-mode indent level
(add-hook 'js-mode-hook
  (lambda ()
    (setq js-indent-level 2)))

;;
;; yaml
;;
(defun my-yaml-mode-hook ()
  (setq tab-width 2)
  )

(add-hook 'yaml-mode-hook 'my-yaml-mode-hook)

;;
;; c and c++
;;
;; (defun my-c++-mode-hook ()
;;   (setq tab-width 4)
;;   )

;; (add-hook 'c++-mode-hook 'my-c++-mode-hook)

(setq c-set-style "k&r")
(setq c-basic-offset 4)

;;
;; go
;;

(add-hook 'go-mode-hook (lambda ()
                          (local-set-key (kbd "M-.") 'xref-find-definitions)))

(defun my-go-mode-hook ()
  (setq tab-width 4)
  )

(use-package lsp-mode
  :ensure t
  :commands (lsp lsp-deferred)
  :hook (go-mode . lsp-deferred))

;; Set up before-save hooks to format buffer and add/delete imports.
;; Make sure you don't have other gofmt/goimports hooks enabled.
;; (defun lsp-go-install-save-hooks ()
;;   (add-hook 'before-save-hook #'lsp-format-buffer t t)
;;   (add-hook 'before-save-hook #'lsp-organize-imports t t))
;; (add-hook 'go-mode-hook #'lsp-go-install-save-hooks)

;; (setq gofmt-command "gofumpt")
;; (setq gofmt-command "GO111MODULE=off goimports")
(setq gofmt-command "goimports")
;; (setq gofmt-command "gofumpt")

;; (setq gofmt-command "gofmt")
(add-hook 'before-save-hook 'gofmt-before-save)

;; Optional - provides fancier overlays.
(use-package lsp-ui
  :ensure t
  :commands lsp-ui-mode)

;; disable lsp-go placeholders that are totally shit
(setq lsp-gopls-use-placeholders nil)

;;
;; flutter/dart
;;
(require 'dart-mode)

;; Assuming usage with dart-mode
(use-package dart-mode
  ;; Optional
  :hook (dart-mode . flutter-test-mode))

;; flutter hot relead
(use-package flutter
  :after dart-mode
  :bind (:map dart-mode-map
              ("C-M-x" . #'flutter-run-or-hot-reload)))

;; format dart on save
(defun format-dart-on-save ()
  "Run dart format on save."
  (when (eq major-mode 'dart-mode)
    (shell-command-to-string (format "dart format %s" buffer-file-name))))

(add-hook 'after-save-hook #'format-dart-on-save)

(with-eval-after-load "dart-mode"
  (define-key dart-mode-map (kbd "C-c C-o") 'dart-format-buffer))

(add-hook 'dart-mode-hook 'lsp)


(with-eval-after-load "projectile"
  (add-to-list 'projectile-project-root-files-bottom-up "pubspec.yaml")
  (add-to-list 'projectile-project-root-files-bottom-up "BUILD"))

(setq lsp-auto-guess-root t)

;; Company mode is a standard completion package that works well with lsp-mode.
(use-package company
  :ensure t
  :config
  ;; Optionally enable completion-as-you-type behavior.
  (setq company-idle-delay 0)
  (setq company-minimum-prefix-length 1))

;; rust
(require 'rust-mode)

(add-hook 'rust-mode-hook
          (lambda () (setq indent-tabs-mode nil)))
(setq rust-format-on-save t)

(add-hook 'rust-mode-hook
          (lambda () (prettify-symbols-mode)))

(add-hook 'rust-mode-hook #'lsp)

;; tab-settings
;;
;; common tab settings for modes
;; (defun tab-settings-js ((ignore-whitespace nil))
;;   (setq tab-width 2)
;;   (setq indent-tabs-mode nil)
;;   (infer-indentation-style)
;;   (unless ignore-whitespace
;;     (add-to-list 'write-file-functions 'delete-trailing-whitespace)))

;; typescript
;; (add-hook 'typescript-mode-hook 'tab-settings-js)

;; (after! rustic
;;         (setq rustic-lsp-service 'rust-analyzer))

;;
;; Git Gutter
;;
(global-git-gutter+-mode)

(global-set-key (kbd "C-x g") 'git-gutter+-mode) ; Turn on/off in the current buffer
(global-set-key (kbd "C-x G") 'global-git-gutter+-mode) ; Turn on/off globally

(eval-after-load 'git-gutter+
  '(progn
    ;;; Jump between hunks
    (define-key git-gutter+-mode-map (kbd "C-x n") 'git-gutter+-next-hunk)
    (define-key git-gutter+-mode-map (kbd "C-x p") 'git-gutter+-previous-hunk)

    ;;; Act on hunks
    (define-key git-gutter+-mode-map (kbd "C-x v =") 'git-gutter+-show-hunk)
    (define-key git-gutter+-mode-map (kbd "C-x r") 'git-gutter+-revert-hunks)
    ;; Stage hunk at point.
    ;; If region is active, stage all hunk lines within the region.
    (define-key git-gutter+-mode-map (kbd "C-x t") 'git-gutter+-stage-hunks)
    (define-key git-gutter+-mode-map (kbd "C-x c") 'git-gutter+-commit)
    (define-key git-gutter+-mode-map (kbd "C-x C") 'git-gutter+-stage-and-commit)
    (define-key git-gutter+-mode-map (kbd "C-x C-y") 'git-gutter+-stage-and-commit-whole-buffer)
    (define-key git-gutter+-mode-map (kbd "C-x U") 'git-gutter+-unstage-whole-buffer)))

(defun move-line-up ()
  "Move up the current line."
  (interactive)
  (transpose-lines 1)
  (forward-line -2)
  (indent-according-to-mode))

(defun move-line-down ()
  "Move down the current line."
  (interactive)
  (forward-line 1)
  (transpose-lines 1)
  (forward-line -1)
  (indent-according-to-mode))

;; linux
(global-set-key [(control shift up)]  'move-line-up)
(global-set-key [(control shift down)]  'move-line-down)
;; better for osx
(global-set-key [(meta shift up)]  'move-line-up)
(global-set-key [(meta shift down)]  'move-line-down)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("171d1ae90e46978eb9c342be6658d937a83aaa45997b1d7af7657546cae5985b" "2642a1b7f53b9bb34c7f1e032d2098c852811ec2881eec2dc8cc07be004e45a0" "7f1d414afda803f3244c6fb4c2c64bea44dac040ed3731ec9d75275b9e831fe5" "2809bcb77ad21312897b541134981282dc455ccd7c14d74cc333b6e549b824f3" default))
 '(package-selected-packages
   '(cobol-mode gotest dart-server lsp-dart dart-mode flutter go-mode typescript-mode rust-mode solidity-mode omnisharp unfill prettier yasnippet yaml-mode web-mode use-package toml-mode terraform-mode spacemacs-theme spaceline solarized-theme scss-mode ruby-hash-syntax robe qsimpleq-theme python-mode protobuf-mode projectile-rails prettier-js material-theme lua-mode lsp-ui lsp-java js2-mode jinja2-mode handlebars-mode haml-mode gotests go-projectile go-complete git-gutter+ dockerfile-mode docker company-lsp company-go autopair atom-one-dark-theme atom-dark-theme)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
(put 'upcase-region 'disabled nil)
(put 'downcase-region 'disabled nil)
