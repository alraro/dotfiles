;;; init.el --- Personal Emacs configuration  -*- lexical-binding: t; -*-

;;; Commentary:
;; Built up in small, documented layers.  Every section is meant to be
;; readable on its own.

;;; Code:

;;;; Packages -----------------------------------------------------------------

;; GNU ELPA and NonGNU ELPA are enabled by default; MELPA has the rest.
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;; `use-package' ships with Emacs.  `:ensure t' installs a package from the
;; archives the first time Emacs starts on a new machine.
(require 'use-package)
(setq use-package-always-ensure nil)    ; opt in per package

;; Customize writes here instead of appending junk to init.el (git-ignored).
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror)

;;;; Looks --------------------------------------------------------------------

(setq inhibit-startup-screen t
      initial-scratch-message nil
      ring-bell-function #'ignore)

(set-face-attribute 'default nil :family "JetBrainsMono Nerd Font" :height 120)

;; Built-in, high-contrast themes.  Try others live with M-x consult-theme.
(load-theme 'modus-vivendi t)

;; Line numbers in code, column number in the mode line, current line highlighted.
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(column-number-mode 1)
(global-hl-line-mode 1)

;; Smooth, pixel-precise scrolling with touchpad and mouse wheel.
(pixel-scroll-precision-mode 1)

;;;; Editing behaviour --------------------------------------------------------

;; Typing over a selection replaces it, like every other editor.
(delete-selection-mode 1)

;; Answer prompts with y/n instead of yes/no.
(setq use-short-answers t)

;;;; Files ----------------------------------------------------------------------

;; Save file-visiting buffers automatically after a short idle time.
(setq auto-save-visited-interval 2)
(auto-save-visited-mode 1)

;; Reload buffers when their file changes on disk — essential when an agent
;; (or git) edits files behind Emacs' back.
(setq global-auto-revert-non-file-buffers t)
(global-auto-revert-mode 1)

;; Keep backup files out of project directories, and skip lock files
;; (`.#foo') that confuse other tools.
(setq backup-directory-alist `(("." . ,(locate-user-emacs-file "backups")))
      create-lockfiles nil)

;;;; Memory between sessions ------------------------------------------------------

(savehist-mode 1)                       ; minibuffer history
(recentf-mode 1)                        ; recently opened files
(save-place-mode 1)                     ; cursor position per file

;;;; Discoverability ------------------------------------------------------------

;; After a prefix key such as C-x, show every key that can follow it.
(which-key-mode 1)

;;; init.el ends here
