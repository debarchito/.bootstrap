;;; -*- lexical-binding: t; -*-

;; UI and UI-adjacent.
(setq use-short-answers t
      tab-bar-show 1
      display-line-numbers-type 'relative
      whitespace-style '(face tabs tab-mark))

(column-number-mode 1)
(tab-bar-mode 1)
(which-key-mode 1)
(which-function-mode 1)
(electric-pair-mode 1)

(dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
  (add-hook hook #'display-line-numbers-mode)
  (add-hook hook #'whitespace-mode))

(add-to-list 'custom-theme-load-path "~/.config/emacs/themes/")
(load-theme 'matugen t)

(use-package indent-bars
  :hook ((prog-mode text-mode conf-mode) . indent-bars-mode)
  :custom
  (indent-bars-prefer-character t)
  (indent-bars-no-stipple-char ?╎)
  (indent-bars-color '(vertical-border :face-bg nil :blend 1.0))
  (indent-bars-color-by-depth nil)
  (indent-bars-highlight-current-depth nil)
  (indent-bars-treesit-support t))

(setq-default indent-tabs-mode nil
              tab-width 2
              standard-indent 2
              fill-column 80)

(dolist (var '(c-basic-offset
               c-ts-mode-indent-offset
               java-ts-mode-indent-offset
               js-indent-level
               typescript-ts-mode-indent-offset
               css-indent-offset
               rust-ts-mode-indent-offset
               go-ts-mode-indent-offset
               yaml-indent-offset
               nix-ts-mode-indent-offset
               lua-ts-mode-indent-offset
               cmake-ts-mode-indent-offset
               dockerfile-ts-mode-indent-offset
               typst-ts-mode-indent-offset
               sh-basic-offset
               scala-indent:step
               haskell-indentation-layout-offset
               haskell-indentation-starter-offset
               haskell-indentation-left-offset))
  (set-default var 2))

;; Tree-sitter and major modes.
(setq treesit-font-lock-level 4)
(add-to-list 'treesit-extra-load-path (locate-user-emacs-file "tree-sitter"))
(add-to-list 'warning-suppress-types '(treesit-font-lock-rules-mismatch))

(setq major-mode-remap-alist
      '((c-mode          . c-ts-mode)
        (c++-mode        . c++-ts-mode)
        (c-or-c++-mode   . c-or-c++-ts-mode)
        (conf-toml-mode  . toml-ts-mode)
        (css-mode        . css-ts-mode)
        (html-mode       . html-ts-mode)
        (java-mode       . java-ts-mode)
        (javascript-mode . js-ts-mode)
        (js-json-mode    . json-ts-mode)
        (js-mode         . js-ts-mode)
        (lua-mode        . lua-ts-mode)
        (mhtml-mode      . mhtml-ts-mode)
        (python-mode     . python-ts-mode)
        (sh-mode         . bash-ts-mode)))

(dolist (entry '(("\\.cljc\\'"                        . clojure-ts-clojurec-mode)
                 ("\\.clj\\'"                         . clojure-ts-mode)
                 ("\\.cljs\\'"                        . clojure-ts-clojurescript-mode)
                 ("\\.fish\\'"                        . fish-mode)
                 ("\\.\\(?:hs\\|hs-boot\\|hsig\\)\\'" . haskell-mode)
                 ("\\.kdl\\'"                         . kdl-mode)
                 ("\\.lhs\\'"                         . haskell-literate-mode)
                 ("\\.nix\\'"                         . nix-ts-mode)
                 ("\\.nu\\'"                          . nu-ts-mode)
                 ("\\.\\(?:scala\\|sbt\\)\\'"         . scala-ts-mode)
                 ("\\.typ\\'"                         . typst-ts-mode)
                 ("\\.[tj]sx\\'"                      . tsx-ts-mode)
                 ("\\.ts\\'"                          . typescript-ts-mode)
                 ("\\.v\\'"                           . coq-mode)
                 ("\\.elm\\'"                         . elm-mode)))
  (add-to-list 'auto-mode-alist entry))

;; Completion and navigation.
(use-package vertico
  :init (vertico-mode 1)
  :custom (vertico-cycle t))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package consult
  :custom
  (consult-async-min-input 1)
  (consult-async-input-throttle 0.1))

(use-package embark
  :bind (("C-."   . embark-act)
         ("C-;"   . embark-dwim)
         ("C-h B" . embark-bindings)))

(use-package embark-consult
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(use-package corfu
  :init (global-corfu-mode 1)
  :bind (:map corfu-map
              ("RET"       . corfu-insert)
              ("<tab>"     . corfu-next)
              ("<backtab>" . corfu-previous))
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.1)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-preselect 'prompt))

(use-package cape
  :init
  (add-to-list 'completion-at-point-functions #'cape-file))

(use-package flash
  :custom (flash-multi-window t)
  :config
  (require 'flash-isearch)
  (flash-isearch-mode 1))

(use-package surround
  :demand t)

(use-package vc-jj)

(defun my/diff-hl-highlight (ovl type _shape)
  (let ((bar (concat (propertize "▍" 'face (pcase type
                                             ('insert 'success)
                                             ('change 'warning)
                                             (_ 'error)))
                     " ")))
    (save-excursion
      (goto-char (overlay-start ovl))
      (move-overlay ovl (point) (min (point-max) (1+ (line-end-position)))))
    (overlay-put ovl 'line-prefix bar)
    (overlay-put ovl 'wrap-prefix bar)))

(defun my/diff-hl-gutter ()
  (setq-local line-prefix (and diff-hl-mode "  ")
              wrap-prefix (and diff-hl-mode "  ")))

(use-package diff-hl
  :init (global-diff-hl-mode 1)
  :hook (diff-hl-mode . my/diff-hl-gutter)
  :custom (diff-hl-highlight-function #'my/diff-hl-highlight)
  :config
  (diff-hl-flydiff-mode 1))

(use-package ediff
  :custom
  (ediff-window-setup-function #'ediff-setup-windows-plain)
  (ediff-split-window-function #'split-window-horizontally))

(use-package consult-jj
  :commands (consult-jj-log consult-jj-modified-files consult-jj-modified-hunks
             consult-jj-op-log consult-jj-bookmark consult-jj-commit-describe
             consult-jj-new-dwim consult-jj-edit consult-jj-rebase
             consult-jj-commit-squash consult-jj-undo consult-jj-git-fetch
             consult-jj-git-push consult-jj-ediff-file)
  :config
  (require 'consult-jj-embark)
  (consult-jj-embark-mode 1)
  (require 'consult-jj-diff-hl)
  (consult-jj-diff-hl-mode 1)
  (require 'consult-jj-marginalia)
  (consult-jj-marginalia-mode 1))

(setq enable-recursive-minibuffers t)
(global-auto-revert-mode 1)

(define-prefix-command 'my/jj-map)
(define-key my/jj-map (kbd "l") #'consult-jj-log)
(define-key my/jj-map (kbd "f") #'consult-jj-modified-files)
(define-key my/jj-map (kbd "h") #'consult-jj-modified-hunks)
(define-key my/jj-map (kbd "o") #'consult-jj-op-log)
(define-key my/jj-map (kbd "b") #'consult-jj-bookmark)
(define-key my/jj-map (kbd "d") #'consult-jj-commit-describe)
(define-key my/jj-map (kbd "n") #'consult-jj-new-dwim)
(define-key my/jj-map (kbd "e") #'consult-jj-edit)
(define-key my/jj-map (kbd "r") #'consult-jj-rebase)
(define-key my/jj-map (kbd "s") #'consult-jj-commit-squash)
(define-key my/jj-map (kbd "u") #'consult-jj-undo)
(define-key my/jj-map (kbd "F") #'consult-jj-git-fetch)
(define-key my/jj-map (kbd "P") #'consult-jj-git-push)
(define-key my/jj-map (kbd "=") #'consult-jj-ediff-file)
(define-key my/jj-map (kbd "]") #'diff-hl-next-hunk)
(define-key my/jj-map (kbd "[") #'diff-hl-previous-hunk)
(define-key my/jj-map (kbd "v") #'diff-hl-show-hunk)
(define-key my/jj-map (kbd "x") #'diff-hl-revert-hunk)

;; Markdown stuff.
(defun my/markdown-setup ()
  (indent-bars-mode -1)
  (display-line-numbers-mode -1)
  (if (derived-mode-p 'markdown-ts-view-mode)
      (whitespace-mode -1)
    (visual-line-mode 1)
    (olivetti-mode 1)
    (markdown-ts-appear-mode 1))
  (dolist (face '(markdown-ts-in-code-block
                  markdown-ts-code-block
                  markdown-ts-code-block-markup-hidden))
    (face-remap-set-base face :extend nil)))

(use-package markdown-ts-mode
  :demand t
  :mode "\\.\\(?:md\\|markdown\\)\\'"
  :hook (markdown-ts-mode . my/markdown-setup)
  :custom
  (markdown-ts-hide-markup t))

(use-package markdown-ts-appear
  :commands markdown-ts-appear-mode
  :custom
  (markdown-ts-appear-heading-bullets '("▼" "▽" "▿" "▾"))
  (markdown-ts-appear-code-fence-style 'raw))

;; Eglot and LSP.
(defun my/eglot-format-buffer-on-save ()
  (with-timeout (1.5 nil)
    (ignore-errors (eglot-format-buffer))))

(defun my/eglot-setup-managed-hooks ()
  (when (eglot-server-capable :documentFormattingProvider)
    (add-hook 'before-save-hook #'my/eglot-format-buffer-on-save nil t)))

(defun my/with-codebook (&rest command)
  (lambda (&rest _)
    (if (and command (executable-find (car command)))
        (append '("rass" "--") command '("--" "codebook-lsp" "serve"))
      (list "codebook-lsp" "serve"))))

(defconst my/language-servers
  '((((c-ts-mode :language-id "c")) "clangd")
    (((c++-ts-mode :language-id "cpp")) "clangd")
    (((rust-ts-mode :language-id "rust")) "rust-analyzer")
    (((go-ts-mode :language-id "go")) "gopls")
    (((java-ts-mode :language-id "java")) "jdtls")
    (((scala-ts-mode :language-id "scala")) "metals")
    (((clojure-ts-mode :language-id "clojure")) "clojure-lsp")
    (((haskell-mode :language-id "haskell")) "haskell-language-server-wrapper" "--lsp")
    (((neocaml-mode :language-id "ocaml")
      (neocaml-interface-mode :language-id "ocaml.interface")) "ocamllsp")
    (((coq-mode :language-id "coq")) "coq-lsp")
    (((elixir-ts-mode :language-id "elixir")
      (heex-ts-mode :language-id "phoenix-heex")) "expert")
    (((python-ts-mode :language-id "python")) "basedpyright-langserver" "--stdio")
    (((lua-ts-mode :language-id "lua")) "lua-language-server")
    (((nix-ts-mode :language-id "nix")) "nixd")
    (((nu-ts-mode :language-id "nushell")) "nu" "--lsp")
    (((fish-mode :language-id "fish")) "fish-lsp" "start" "--stdio")
    (((bash-ts-mode :language-id "shellscript")) "bash-language-server" "start")
    (((js-ts-mode :language-id "javascript")
      (typescript-ts-mode :language-id "typescript")
      (tsx-ts-mode :language-id "typescriptreact")) "typescript-language-server" "--stdio")
    (((html-ts-mode :language-id "html")
      (mhtml-ts-mode :language-id "html")) "vscode-html-language-server" "--stdio")
    (((css-ts-mode :language-id "css")) "vscode-css-language-server" "--stdio")
    (((json-ts-mode :language-id "json")) "vscode-json-language-server" "--stdio")
    (((toml-ts-mode :language-id "toml")) "taplo" "lsp" "stdio")
    (((yaml-ts-mode :language-id "yaml")) "yaml-language-server" "--stdio")
    (((cmake-ts-mode :language-id "cmake")) "cmake-language-server")
    (((dockerfile-ts-mode :language-id "dockerfile")) "docker-langserver" "--stdio")
    (((typst-ts-mode :language-id "typst")) "tinymist")
    (((elm-mode :language-id "elm")) "elm-language-server")))

(use-package eglot
  :hook (((prog-mode text-mode conf-mode) . eglot-ensure)
         (eglot-managed-mode . my/eglot-setup-managed-hooks))
  :custom
  (eglot-sync-connect nil)
  (eglot-ignored-server-capabilities '(:inlayHintProvider))
  (eglot-documentation-renderer 'markdown-ts-view-mode)
  :config
  (add-to-list 'eglot-server-programs
               (cons '(prog-mode text-mode conf-mode) (my/with-codebook))
               t)
  (pcase-dolist (`(,modes . ,command) my/language-servers)
    (add-to-list 'eglot-server-programs
                 (cons modes (apply #'my/with-codebook command)))))

(setq project-vc-extra-root-markers
      '("Makefile" "CMakeLists.txt" "meson.build" "xmake.lua" "compile_commands.json" ".clangd"
        "Cargo.toml"
        "go.mod" "go.work"
        "pom.xml" "build.gradle" "build.gradle.kts" "settings.gradle" "settings.gradle.kts"
        "build.sbt" "mvnw" "gradlew"
        "deps.edn" "project.clj" "shadow-cljs.edn" "bb.edn"
        "cabal.project" "stack.yaml" "hie.yaml"
        "dune-project" "dune-workspace" "_CoqProject"
        "mix.exs"
        "pyproject.toml" "requirements.txt" "setup.py" "setup.cfg" "pyrightconfig.json"
        ".luarc.json" ".luarc.jsonc" "stylua.toml"
        "flake.nix" "default.nix" "shell.nix"
        "package.json" "tsconfig.json" "jsconfig.json"
        "elm.json"
        "Dockerfile" "compose.yaml" "docker-compose.yml"))

(setq flymake-inline-diagnostics nil)

(use-package neocaml
  :custom
  (neocaml-indent-offset 2))

(use-package ocaml-eglot
  :hook (neocaml-base-mode . ocaml-eglot))

(use-package typst-preview
  :init
  (setq typst-preview-autostart t
        typst-preview-open-browser-automatically t)
  :custom
  (typst-preview-browser "default")
  (typst-preview-invert-colors "auto")
  (typst-preview-executable "tinymist")
  (typst-preview-partial-rendering t)
  :config
  (define-key typst-preview-mode-map (kbd "C-c C-j") #'typst-preview-send-position))

;; Org.
(defun my/org-mode-setup ()
  (visual-line-mode 1)
  (indent-bars-mode -1)
  (display-line-numbers-mode -1))

(use-package org
  :hook (org-mode . my/org-mode-setup)
  :custom
  (org-directory "~/Documents/Org")
  (org-default-notes-file (expand-file-name "inbox.org" org-directory))
  (org-agenda-files (list org-directory))
  (org-pretty-entities t)
  (org-hide-emphasis-markers t)
  (org-hide-leading-stars t)
  (org-ellipsis " ▾")
  (org-return-follows-link t)
  (org-log-done 'time)
  (org-src-fontify-natively t)
  (org-src-tab-acts-natively t)
  (org-edit-src-content-indentation 0)
  (org-image-actual-width nil)
  (org-startup-with-inline-images t)
  :config
  (require 'org-tempo)

  (org-babel-do-load-languages
   'org-babel-load-languages
   '((shell  . t)
     (python . t)
     (dot    . t)))

  (add-hook 'org-babel-after-execute-hook #'org-redisplay-inline-images)

  ;; Typst source blocks render to an image.
  (add-to-list 'org-src-lang-modes '("typst" . typst-ts))

  (defvar org-babel-default-header-args:typst
    '((:results . "file graphics") (:exports . "both")))

  (defun org-babel-execute:typst (body params)
    (let ((out (expand-file-name
                (or (alist-get :file params)
                    (user-error "typst blocks need a :file header, e.g. :file eq.png"))))
          (in (org-babel-temp-file "typst-" ".typ")))
      (with-temp-file in
        (insert "#set page(width: auto, height: auto, margin: 8pt)\n"
                (org-babel-expand-body:generic body params)))
      (org-babel-eval
       (format "typst compile --ppi 220 %s %s"
               (shell-quote-argument in) (shell-quote-argument out))
       "")
      nil)))

(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :custom (org-modern-block-fringe nil))

(use-package org-appear
  :hook (org-mode . org-appear-mode))

(use-package olivetti
  :hook (org-mode . olivetti-mode)
  :custom (olivetti-body-width 85))

(use-package org-roam
  :custom
  (org-roam-directory (expand-file-name "Roam" org-directory))
  (org-roam-completion-everywhere t)
  :config
  (org-roam-db-autosync-mode 1))

(define-prefix-command 'my/roam-map)
(define-key my/roam-map (kbd "f") #'org-roam-node-find)
(define-key my/roam-map (kbd "i") #'org-roam-node-insert)
(define-key my/roam-map (kbd "l") #'org-roam-buffer-toggle)
(define-key my/roam-map (kbd "c") #'org-roam-capture)
(define-key my/roam-map (kbd "t") #'org-roam-tag-add)
(define-key my/roam-map (kbd "a") #'org-roam-alias-add)

;; Presentations.
(use-package dslide
  :commands (dslide-deck-start dslide-deck-stop))

;; Some useful tools.
(use-package ghostel
  :init
  (setq explicit-shell-file-name (or (executable-find "fish") "fish")))

(use-package ghostel-eshell
  :hook (eshell-load . ghostel-eshell-visual-command-mode))

(use-package ghostel-compile
  :demand t
  :config (ghostel-compile-global-mode 1))

(use-package ghostel-shell-command
  :demand t
  :config (ghostel-shell-command-global-mode 1))

(use-package ghostel-comint
  :demand t
  :config (ghostel-comint-global-mode 1))

(with-eval-after-load 'project
  (require 'ghostel-project)
  (define-key project-prefix-map "m" #'ghostel-project)
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t)
  (add-to-list 'project-kill-buffer-conditions '(derived-mode . ghostel-mode)))

(use-package meow-ghostel
  :after (ghostel meow)
  :custom (meow-ghostel-escape 'terminal)
  :hook (ghostel-mode . meow-ghostel-mode))

(use-package consult-ghostel
  :after (ghostel consult)
  :config (consult-ghostel-mode 1))

(add-hook 'ghostel-mode-hook
          (lambda () (setq left-margin-width 1)))

(use-package envrc
  :hook (after-init . envrc-global-mode))

;; Meow :3
(define-prefix-command 'my/window-map)
(define-key my/window-map (kbd "v") #'split-window-right)
(define-key my/window-map (kbd "s") #'split-window-below)
(define-key my/window-map (kbd "d") #'delete-window)
(define-key my/window-map (kbd "o") #'delete-other-windows)
(define-key my/window-map (kbd "w") #'other-window)
(define-key my/window-map (kbd "t") #'tab-new)
(define-key my/window-map (kbd "n") #'tab-next)
(define-key my/window-map (kbd "p") #'tab-previous)
(define-key my/window-map (kbd "q") #'tab-close)

(defun meow-setup ()
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)

  (dotimes (i 10)
    (let ((key (number-to-string i)))
      (meow-leader-define-key (cons key #'meow-digit-argument))
      (meow-normal-define-key (cons key (intern (format "meow-expand-%d" i))))))

  (meow-motion-define-key
   '("j" . meow-next)
   '("k" . meow-prev)
   '("<escape>" . ignore))

  (meow-leader-define-key
   '("/" . flash-jump)
   '("s" . consult-line)
   '("i" . consult-imenu)
   '("f" . consult-fd)
   '("r" . consult-ripgrep)
   '("b" . consult-buffer)
   '("p" . project-switch-project)
   '("d" . xref-find-definitions)
   '("R" . xref-find-references)
   '("B" . xref-go-back)
   (cons "S" surround-keymap)
   '("a" . eglot-code-actions)
   '("e" . eglot-rename)
   '("k" . eldoc-doc-buffer)
   '("=" . eglot-format)
   '("]" . flymake-goto-next-error)
   '("[" . flymake-goto-prev-error)
   '("l" . flymake-show-buffer-diagnostics)
   '("n" . my/roam-map)
   '("j" . my/jj-map)
   '("o" . org-capture)
   '("w" . my/window-map)
   '("t" . ghostel)
   '("T" . ghostel-new)
   '("G" . consult-ghostel)
   '("H" . consult-ghostel-history)
   '("v" . typst-preview-mode)
   '("P" . dslide-deck-start)
   '("q" . kill-current-buffer)
   '("?" . meow-cheatsheet)
   '("." . embark-act)
   '(";" . embark-dwim))

  (meow-normal-define-key
   '("-" . negative-argument)
   '(";" . meow-reverse)
   '("," . meow-inner-of-thing)
   '("." . meow-bounds-of-thing)
   '("[" . meow-beginning-of-thing)
   '("]" . meow-end-of-thing)
   '("{" . previous-buffer)
   '("}" . next-buffer)
   '("a" . meow-append)
   '("A" . meow-open-below)
   '("b" . meow-back-word)
   '("B" . meow-back-symbol)
   '("c" . meow-change)
   '("d" . meow-delete)
   '("D" . meow-backward-delete)
   '("e" . meow-next-word)
   '("E" . meow-next-symbol)
   '("f" . meow-find)
   '("g" . meow-cancel-selection)
   '("G" . meow-grab)
   '("h" . meow-left)
   '("H" . meow-left-expand)
   '("i" . meow-insert)
   '("I" . meow-open-above)
   '("j" . meow-next)
   '("J" . meow-next-expand)
   '("k" . meow-prev)
   '("K" . meow-prev-expand)
   '("l" . meow-right)
   '("L" . meow-right-expand)
   '("m" . meow-join)
   '("n" . meow-search)
   '("o" . meow-block)
   '("O" . meow-to-block)
   '("p" . meow-yank)
   '("q" . meow-quit)
   '("r" . meow-replace)
   '("R" . meow-swap-grab)
   '("s" . meow-kill)
   '("t" . meow-till)
   '("u" . meow-undo)
   '("U" . meow-undo-in-selection)
   '("/" . meow-visit)
   '("w" . meow-mark-word)
   '("W" . meow-mark-symbol)
   '("x" . meow-line)
   '("X" . meow-goto-line)
   '("y" . meow-save)
   '("Y" . meow-sync-grab)
   '("z" . meow-pop-selection)
   '("'" . repeat)
   '("<escape>" . ignore)))

(use-package meow
  :custom
  (meow-cursor-type-normal 'box)
  (meow-cursor-type-insert '(bar . 2))
  (meow-cursor-type-motion 'box)
  (meow-cursor-type-keypad 'box)
  :config
  (meow-setup)
  (add-to-list 'meow-mode-state-list '(grep-edit-mode . normal))
  (add-to-list 'meow-mode-state-list '(occur-edit-mode . normal))
  (add-to-list 'meow-mode-state-list '(consult-jj-diff-mode . motion))
  (defvar-local my/meow-return-state nil)
  (defun my/meow-normal ()
    (interactive)
    (cond
     ((meow-beacon-mode-p)
      (meow--cancel-second-selection)
      (meow--beacon-remove-overlays)
      (meow--switch-state 'normal))
     ((meow-motion-mode-p)
      (setq my/meow-return-state 'motion)
      (meow--switch-state 'normal))
     ((meow-insert-mode-p)
      (unless (eq meow--beacon-defining-kbd-macro 'quick)
        (setq my/meow-return-state 'insert))
      (meow-insert-exit))
     ((and (meow-normal-mode-p) my/meow-return-state)
      (if (eq my/meow-return-state 'insert)
          (call-interactively
           (or (command-remapping #'meow-insert) #'meow-insert))
        (meow--switch-state 'motion))
      (setq my/meow-return-state nil))
     (t (meow-insert-exit))))
  (keymap-global-set "C-<escape>" #'my/meow-normal)
  (dolist (map (list meow-insert-state-keymap
                     meow-normal-state-keymap
                     meow-motion-state-keymap))
    (keymap-set map "C-<escape>" #'my/meow-normal))

  (meow-global-mode 1))

(defun my/meow-beacon-faces (&rest _)
  (set-face-attribute 'meow-beacon-fake-selection nil
                      :background (face-attribute 'region :background nil t)
                      :foreground (face-attribute 'default :foreground nil t))
  (set-face-attribute 'meow-beacon-fake-cursor nil
                      :background (face-attribute 'cursor :background nil t)
                      :foreground (face-attribute 'default :background nil t)))

(add-hook 'enable-theme-functions #'my/meow-beacon-faces)
(add-hook 'server-after-make-frame-hook #'my/meow-beacon-faces)
(my/meow-beacon-faces)

;; Clean up the mode-line.
(defun my/ml (construct)
  (string-trim (format-mode-line construct)))

(defun my/ml-flags ()
  (let* ((cs (or buffer-file-coding-system 'undecided))
         (mnemonic (if (eq (coding-system-base cs) 'undecided)
                       ?U
                     (or (coding-system-get cs :mnemonic) ?-)))
         (eol (coding-system-eol-type cs)))
    (concat (string mnemonic)
            (cond ((eq eol 1) eol-mnemonic-dos)
                  ((eq eol 2) eol-mnemonic-mac)
                  (t eol-mnemonic-unix))
            (if (frame-parameter nil 'client) "@" "-")
            (cond (buffer-read-only "%")
                  ((buffer-modified-p) "**")
                  (t "--"))
            (if (file-remote-p default-directory) "@" "-"))))

(defun my/mode-line ()
  (let ((segs (list (my/ml-flags)
                    (and (fboundp 'meow-indicator) (meow-indicator))
                    (my/ml 'mode-line-buffer-identification)
                    (my/ml 'mode-line-position)
                    (my/ml 'vc-mode)
                    (my/ml '("(" mode-name mode-line-process
                             (flymake-mode (" " flymake-mode-line-counters))
                             ")"))
                    (my/ml 'mode-line-misc-info))))
    (string-replace
     "%" "%%"
     (concat "  " (string-join (delete "" (delq nil segs)) "  ")))))

(setq-default mode-line-format '((:eval (my/mode-line))))
