;;; -*- lexical-binding: t; -*-
;;; (Adapted) dankcolors-theme.el --- Enhanced theme using Matugen SCSS variables with dank16 colors

;; Copyright (C) 2025

;; Author: Generated (Enhanced)
;; Version: 1.4
;; Package-Requires: ((emacs "24.1"))
;; Keywords: faces

;;; Commentary:

;; A theme using Matugen SCSS variables, trimmed to the faces of the
;; packages actually in use.

;;; Code:

(deftheme matugen "Theme using Matugen variables, trimmed to the packages in use.")

<* if {{ is_dark_mode }} *>
(let* ((bg "{{colors.surface_container_low.dark.hex}}")
       (fg "{{colors.on_surface.dark.hex}}")
       (fg-inactive "{{colors.on_surface_variant.dark.hex}}")
       (cursor-bg "{{colors.primary.dark.hex}}")
       (cursor-fg "{{colors.background.dark.hex}}")
       (linenr "{{colors.on_surface_variant.dark.hex}}")
       (linenr-selected "{{colors.primary.dark.hex}}")
       (status-bg "{{colors.surface_container.dark.hex}}")
       (status-fg "{{colors.on_surface.dark.hex}}")
       (status-inactive-bg "{{colors.surface_container_low.dark.hex}}")
       (status-inactive-fg "{{colors.on_surface_variant.dark.hex}}")
       (selection-bg "{{colors.secondary_container.dark.hex}}")
       (selection-fg "{{colors.on_secondary_container.dark.hex}}")
       (primary "{{colors.primary.dark.hex}}")
       (primary-fixed "{{colors.primary_fixed.dark.hex}}")
       (secondary "{{colors.secondary.dark.hex}}")
       (secondary-fixed "{{colors.secondary_fixed.dark.hex}}")
       (tertiary "{{colors.tertiary.dark.hex}}")
       (tertiary-fixed "{{colors.tertiary_fixed.dark.hex}}")
       (tertiary-fixed-dim "{{colors.tertiary_fixed_dim.dark.hex}}")
       (error "{{colors.error.dark.hex}}")
       (outline-variant "{{colors.outline_variant.dark.hex}}")
       (surface-container-high "{{colors.surface_container_high.dark.hex}}")
       (surface-container-highest "{{colors.surface_container_highest.dark.hex}}")
       (surface-container-low "{{colors.surface_container_low.dark.hex}}"))
<* else *>
(let* ((bg "{{colors.surface_container_low.light.hex}}")
       (fg "{{colors.on_surface.light.hex}}")
       (fg-inactive "{{colors.on_surface_variant.light.hex}}")
       (cursor-bg "{{colors.primary.light.hex}}")
       (cursor-fg "{{colors.background.light.hex}}")
       (linenr "{{colors.on_surface_variant.light.hex}}")
       (linenr-selected "{{colors.primary.light.hex}}")
       (status-bg "{{colors.surface_container.light.hex}}")
       (status-fg "{{colors.on_surface.light.hex}}")
       (status-inactive-bg "{{colors.surface_container_low.light.hex}}")
       (status-inactive-fg "{{colors.on_surface_variant.light.hex}}")
       (selection-bg "{{colors.secondary_container.light.hex}}")
       (selection-fg "{{colors.on_secondary_container.light.hex}}")
       (primary "{{colors.primary.light.hex}}")
       (primary-fixed "{{colors.primary.light.hex}}")
       (secondary "{{colors.secondary.light.hex}}")
       (secondary-fixed "{{colors.on_surface_variant.light.hex}}")
       (tertiary "{{colors.tertiary.light.hex}}")
       (tertiary-fixed "{{colors.tertiary_fixed.light.hex}}")
       (tertiary-fixed-dim "{{colors.tertiary_fixed_dim.light.hex}}")
       (error "{{colors.error.light.hex}}")
       (outline-variant "{{colors.outline_variant.light.hex}}")
       (surface-container-high "{{colors.surface_container_high.light.hex}}")
       (surface-container-highest "{{colors.surface_container_highest.light.hex}}")
       (surface-container-low "{{colors.surface_container_low.light.hex}}"))
<* endif *>

  (custom-theme-set-faces
   'matugen
   ;; Basic faces
   `(default ((t (:background ,bg :foreground ,fg))))
   `(cursor ((t (:background ,cursor-bg :foreground ,cursor-fg))))
   `(highlight ((t (:background ,surface-container-highest))))
   `(region ((t (:background ,selection-bg :extend t))))
   `(secondary-selection ((t (:background ,surface-container-high :extend t))))
   `(isearch ((t (:background ,primary :foreground ,bg :weight bold))))
   `(lazy-highlight ((t (:background ,surface-container-highest :foreground ,primary))))
   `(vertical-border ((t (:foreground ,outline-variant))))
   `(border ((t (:background ,outline-variant :foreground ,outline-variant))))
   `(fringe ((t (:background ,bg :foreground ,linenr))))
   `(shadow ((t (:foreground ,fg-inactive))))
   `(link ((t (:foreground ,primary :underline t))))
   `(link-visited ((t (:foreground ,tertiary :underline t))))
   `(success ((t (:foreground ,tertiary))))
   `(warning ((t (:foreground ,tertiary-fixed-dim))))
   `(error ((t (:foreground ,error))))
   `(match ((t (:background ,surface-container-highest :foreground ,primary :weight bold))))
   `(minibuffer-prompt ((t (:foreground ,primary :weight bold))))
   `(tooltip ((t (:background ,surface-container-high :foreground ,fg))))

   ;; Font-lock
   `(font-lock-builtin-face ((t (:foreground ,primary))))
   `(font-lock-comment-face ((t (:foreground ,fg-inactive :slant italic))))
   `(font-lock-comment-delimiter-face ((t (:foreground ,fg-inactive :slant italic))))
   `(font-lock-constant-face ((t (:foreground ,tertiary))))
   `(font-lock-doc-face ((t (:foreground ,fg-inactive :slant italic))))
   `(font-lock-function-name-face ((t (:foreground ,primary))))
   `(font-lock-keyword-face ((t (:foreground ,secondary))))
   `(font-lock-string-face ((t (:foreground ,tertiary))))
   `(font-lock-type-face ((t (:foreground ,primary-fixed))))
   `(font-lock-variable-name-face ((t (:foreground ,fg))))
   `(font-lock-warning-face ((t (:foreground ,tertiary-fixed-dim :underline (:style wave :color ,tertiary-fixed-dim)))))
   `(font-lock-preprocessor-face ((t (:foreground ,secondary))))
   `(font-lock-negation-char-face ((t (:foreground ,secondary))))

   ;; Show paren
   `(show-paren-match ((t (:background ,surface-container-high :foreground ,primary :weight bold))))
   `(show-paren-mismatch ((t (:background ,error :foreground ,bg :weight bold))))

   ;; Mode line
   `(mode-line ((t (:background ,status-bg :foreground ,status-fg :box nil))))
   `(mode-line-inactive ((t (:background ,status-inactive-bg :foreground ,status-inactive-fg :box nil))))
   `(mode-line-buffer-id ((t (:foreground ,primary :weight bold))))
   `(mode-line-emphasis ((t (:foreground ,primary :weight bold))))
   `(mode-line-highlight ((t (:foreground ,primary :box nil))))

   ;; Tab bar
   `(tab-bar ((t (:background ,status-bg :foreground ,fg :box nil))))
   `(tab-bar-tab ((t (:background ,surface-container-high :foreground ,fg :weight bold :box nil))))
   `(tab-bar-tab-inactive ((t (:background ,status-bg :foreground ,fg-inactive :box nil))))

   ;; Line numbers
   `(line-number ((t (:foreground ,linenr :inherit fixed-pitch))))
   `(line-number-current-line ((t (:foreground ,linenr-selected :weight bold :inherit fixed-pitch))))

   ;; Org: source blocks
   `(org-block ((t (:background ,surface-container-low :extend t :inherit fixed-pitch))))
   `(org-block-begin-line ((t (:background ,surface-container-low :foreground ,fg-inactive :extend t :slant italic :inherit fixed-pitch))))
   `(org-block-end-line ((t (:background ,surface-container-low :foreground ,fg-inactive :extend t :slant italic :inherit fixed-pitch))))
   `(org-code ((t (:background ,surface-container-low :foreground ,primary :inherit fixed-pitch))))
   `(org-verbatim ((t (:background ,surface-container-low :foreground ,primary :inherit fixed-pitch))))
   `(org-meta-line ((t (:foreground ,fg-inactive :slant italic))))

   ;; Org: structure
   `(org-level-1 ((t (:foreground ,primary :weight bold :height 1.2))))
   `(org-level-2 ((t (:foreground ,secondary :weight bold :height 1.1))))
   `(org-level-3 ((t (:foreground ,tertiary :weight bold))))
   `(org-level-4 ((t (:foreground ,primary :weight bold))))
   `(org-level-5 ((t (:foreground ,secondary :weight bold))))
   `(org-level-6 ((t (:foreground ,tertiary :weight bold))))
   `(org-level-7 ((t (:foreground ,primary :weight bold))))
   `(org-level-8 ((t (:foreground ,secondary :weight bold))))
   `(org-document-title ((t (:foreground ,primary :weight bold :height 1.3))))
   `(org-document-info ((t (:foreground ,secondary))))
   `(org-todo ((t (:foreground ,error :weight bold))))
   `(org-done ((t (:foreground ,tertiary :weight bold))))
   `(org-headline-done ((t (:foreground ,fg-inactive))))
   `(org-hide ((t (:foreground ,bg))))
   `(org-ellipsis ((t (:foreground ,secondary :underline nil))))
   `(org-table ((t (:foreground ,secondary :inherit fixed-pitch))))
   `(org-formula ((t (:foreground ,primary :inherit fixed-pitch))))
   `(org-checkbox ((t (:foreground ,secondary :weight bold :inherit fixed-pitch))))
   `(org-date ((t (:foreground ,tertiary :underline t))))
   `(org-special-keyword ((t (:foreground ,fg-inactive :slant italic))))
   `(org-tag ((t (:foreground ,secondary :weight normal))))

   ;; Which-key
   `(which-key-key-face ((t (:foreground ,primary :weight bold))))
   `(which-key-separator-face ((t (:foreground ,outline-variant))))
   `(which-key-command-description-face ((t (:foreground ,fg))))
   `(which-key-group-description-face ((t (:foreground ,secondary))))
   `(which-key-special-key-face ((t (:foreground ,primary :weight bold))))

   ;; Vertico, orderless, completions, consult
   `(vertico-current ((t (:background ,selection-bg :foreground ,selection-fg :extend t))))
   `(vertico-group-title ((t (:foreground ,secondary :weight bold))))
   `(vertico-group-separator ((t (:foreground ,outline-variant :strike-through t))))
   `(vertico-multiline ((t (:foreground ,fg-inactive))))
   `(orderless-match-face-0 ((t (:foreground ,primary :weight bold))))
   `(orderless-match-face-1 ((t (:foreground ,secondary :weight bold))))
   `(orderless-match-face-2 ((t (:foreground ,tertiary :weight bold))))
   `(orderless-match-face-3 ((t (:foreground ,primary-fixed :weight bold))))
   `(completions-common-part ((t (:foreground ,primary :weight bold))))
   `(completions-first-difference ((t (:foreground ,secondary :weight bold))))
   `(completions-annotations ((t (:foreground ,fg-inactive :slant italic))))
   `(completions-highlight ((t (:background ,selection-bg :foreground ,selection-fg))))
   `(help-key-binding ((t (:background ,surface-container-high :foreground ,primary :weight bold))))
   `(consult-file ((t (:foreground ,fg))))
   `(consult-line-number ((t (:foreground ,fg-inactive))))
   `(consult-grep-context ((t (:foreground ,fg-inactive))))
   `(consult-preview-line ((t (:background ,surface-container-high :extend t))))
   `(consult-preview-match ((t (:background ,surface-container-highest :foreground ,primary :weight bold))))

   ;; Corfu
   `(corfu-default ((t (:background ,surface-container-high :foreground ,fg))))
   `(corfu-current ((t (:background ,selection-bg :foreground ,selection-fg))))
   `(corfu-bar ((t (:background ,primary))))
   `(corfu-border ((t (:background ,outline-variant))))
   `(corfu-annotations ((t (:foreground ,fg-inactive))))
   `(corfu-deprecated ((t (:foreground ,fg-inactive :strike-through t))))

   ;; Flymake, Eglot, Eldoc
   `(flymake-error ((t (:underline (:style wave :color ,error) :weight bold))))
   `(flymake-warning ((t (:underline (:style wave :color ,tertiary-fixed-dim) :weight bold))))
   `(flymake-note ((t (:underline (:style wave :color ,primary) :weight bold))))
   `(flymake-end-of-line-diagnostics-face ((t (:foreground ,fg-inactive :slant italic :box nil))))
   `(eglot-highlight-symbol-face ((t (:background ,surface-container-highest :weight bold))))
   `(eglot-mode-line ((t (:foreground ,primary :weight bold))))
   `(eldoc-highlight-function-argument ((t (:foreground ,primary :weight bold))))
   `(which-func ((t (:foreground ,primary))))

   ;; Meow
   `(meow-normal-indicator ((t (:background ,primary :foreground ,bg :weight bold :inverse-video nil))))
   `(meow-insert-indicator ((t (:background ,tertiary :foreground ,bg :weight bold :inverse-video nil))))
   `(meow-motion-indicator ((t (:background ,secondary :foreground ,bg :weight bold :inverse-video nil))))
   `(meow-keypad-indicator ((t (:background ,secondary-fixed :foreground ,bg :weight bold :inverse-video nil))))
   `(meow-beacon-indicator ((t (:background ,error :foreground ,bg :weight bold :inverse-video nil))))
   `(meow-normal-cursor ((t (:background ,primary))))
   `(meow-insert-cursor ((t (:background ,tertiary))))
   `(meow-motion-cursor ((t (:background ,secondary))))
   `(meow-keypad-cursor ((t (:background ,secondary-fixed))))
   `(meow-unknown-cursor ((t (:background ,error))))
   `(meow-search-highlight ((t (:background ,surface-container-highest :foreground ,primary))))

   ;; Whitespace (style: face tabs tab-mark)
   `(whitespace-tab ((t (:background unspecified :foreground ,outline-variant))))

   ;; Dired
   `(dired-directory ((t (:foreground ,primary :weight bold))))
   `(dired-ignored ((t (:foreground ,fg-inactive))))
   `(dired-flagged ((t (:foreground ,error))))
   `(dired-marked ((t (:foreground ,secondary :weight bold))))
   `(dired-symlink ((t (:foreground ,tertiary :slant italic))))
   `(dired-header ((t (:foreground ,primary :weight bold :height 1.1))))

   ;; Info
   `(info-title-1 ((t (:foreground ,primary :weight bold :height 1.3))))
   `(info-title-2 ((t (:foreground ,secondary :weight bold :height 1.2))))
   `(info-title-3 ((t (:foreground ,tertiary :weight bold :height 1.1))))
   `(info-title-4 ((t (:foreground ,primary :weight bold))))
   `(Info-quoted ((t (:foreground ,primary))))
   `(info-menu-header ((t (:foreground ,primary :weight bold))))
   `(info-menu-star ((t (:foreground ,primary))))
   `(info-node ((t (:foreground ,secondary :weight bold))))

   ;; Ghostel terminal colors
   `(ansi-color-black ((t (:foreground "{{dank16term.color0.default.hex}}" :background "{{dank16term.color0.default.hex}}"))))
   `(ansi-color-red ((t (:foreground "{{dank16term.color1.default.hex}}" :background "{{dank16term.color1.default.hex}}"))))
   `(ansi-color-green ((t (:foreground "{{dank16term.color2.default.hex}}" :background "{{dank16term.color2.default.hex}}"))))
   `(ansi-color-yellow ((t (:foreground "{{dank16term.color3.default.hex}}" :background "{{dank16term.color3.default.hex}}"))))
   `(ansi-color-blue ((t (:foreground "{{dank16term.color4.default.hex}}" :background "{{dank16term.color4.default.hex}}"))))
   `(ansi-color-magenta ((t (:foreground "{{dank16term.color5.default.hex}}" :background "{{dank16term.color5.default.hex}}"))))
   `(ansi-color-cyan ((t (:foreground "{{dank16term.color6.default.hex}}" :background "{{dank16term.color6.default.hex}}"))))
   `(ansi-color-white ((t (:foreground "{{dank16term.color7.default.hex}}" :background "{{dank16term.color7.default.hex}}"))))
   `(ansi-color-bright-black ((t (:foreground "{{dank16term.color8.default.hex}}" :background "{{dank16term.color8.default.hex}}"))))
   `(ansi-color-bright-red ((t (:foreground "{{dank16term.color9.default.hex}}" :background "{{dank16term.color9.default.hex}}"))))
   `(ansi-color-bright-green ((t (:foreground "{{dank16term.color10.default.hex}}" :background "{{dank16term.color10.default.hex}}"))))
   `(ansi-color-bright-yellow ((t (:foreground "{{dank16term.color11.default.hex}}" :background "{{dank16term.color11.default.hex}}"))))
   `(ansi-color-bright-blue ((t (:foreground "{{dank16term.color12.default.hex}}" :background "{{dank16term.color12.default.hex}}"))))
   `(ansi-color-bright-magenta ((t (:foreground "{{dank16term.color13.default.hex}}" :background "{{dank16term.color13.default.hex}}"))))
   `(ansi-color-bright-cyan ((t (:foreground "{{dank16term.color14.default.hex}}" :background "{{dank16term.color14.default.hex}}"))))
   `(ansi-color-bright-white ((t (:foreground "{{dank16term.color15.default.hex}}" :background "{{dank16term.color15.default.hex}}"))))

   ;; Fixed-pitch and variable-pitch
   `(fixed-pitch ((t (:family "monospace"))))
   `(fixed-pitch-serif ((t (:family "monospace serif"))))
   `(variable-pitch ((t (:family "sans serif"))))))

(provide-theme 'matugen)
;;; matugen-theme.el ends here
