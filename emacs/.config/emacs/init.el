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
(setq use-package-enable-imenu-support t) ; list use-package blocks in M-g i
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

;;;; Completion: vertico + orderless + marginalia ---------------------------------

;; Vertical, interactive list for every minibuffer prompt.
(use-package vertico
  :ensure t
  :init (vertico-mode 1))

;; Match space-separated words in any order: "init el" finds "early-init.el".
(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion)))))

;; Annotations next to each candidate: docstrings, file sizes, key bindings...
(use-package marginalia
  :ensure t
  :bind (:map minibuffer-local-map ("M-A" . marginalia-cycle))
  :init (marginalia-mode 1))

;;;; Search and navigation: consult -----------------------------------------------

;; Key bindings follow the example configuration in consult's README.
(use-package consult
  :ensure t
  :bind (;; C-x: buffers
         ("C-x b"   . consult-buffer)            ; buffers, recent files, bookmarks
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-x p b" . consult-project-buffer)
         ("C-x r b" . consult-bookmark)
         ;; M-y: browse everything you've killed
         ("M-y"     . consult-yank-pop)
         ;; M-g: go to
         ("M-g g"   . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-g i"   . consult-imenu)             ; symbols in this buffer
         ("M-g I"   . consult-imenu-multi)       ; symbols in all buffers of the project
         ("M-g o"   . consult-outline)
         ("M-g m"   . consult-mark)
         ("M-g e"   . consult-compile-error)
         ("M-g f"   . consult-flymake)
         ;; M-s: search
         ("M-s l"   . consult-line)              ; lines in this buffer
         ("M-s L"   . consult-line-multi)        ; lines in all open buffers
         ("M-s r"   . consult-ripgrep)           ; text in the whole project
         ("M-s d"   . consult-fd)                ; file names in the project
         ("M-s G"   . consult-git-grep)
         ("M-s k"   . consult-keep-lines)
         ("M-s u"   . consult-focus-lines)
         ("M-s e"   . consult-isearch-history)
         :map isearch-mode-map
         ("M-s l"   . consult-line)              ; turn a C-s search into consult-line
         ("M-e"     . consult-isearch-history)
         :map minibuffer-local-map
         ("M-s"     . consult-history)
         ("M-r"     . consult-history))
  :init
  ;; Show M-. (definitions) and M-? (references) results with live preview.
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)
  :config
  ;; Preview as you move through the list; slower sources wait a moment first.
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-bookmark consult-recent-file consult-xref
   :preview-key '(:debounce 0.4 any))
  ;; Type "<" then a letter to narrow consult-buffer (b buffers, f files...).
  (setq consult-narrow-key "<"))

;;;; Actions on anything: embark --------------------------------------------------

;; C-. on a candidate (or on the thing at point) opens a menu of actions:
;; open in other window, rename, delete, copy path, grep for it...
(use-package embark
  :ensure t
  :bind (("C-."   . embark-act)
         ("C-;"   . embark-dwim)
         ("C-h B" . embark-bindings)))

;; Embark + consult: export search results to an editable buffer (C-. E).
(use-package embark-consult
  :ensure t
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;;; init.el ends here
