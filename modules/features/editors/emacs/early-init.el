;;; -*- lexical-binding: t; -*-

;; GC tuning and file handlers for faster init.
(defvar my/file-name-handler-alist file-name-handler-alist)

(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6
      file-name-handler-alist nil)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024)
                  gc-cons-percentage 0.1
                  file-name-handler-alist my/file-name-handler-alist)))

;; Disable UI elements.
(setq inhibit-startup-screen t
      ring-bell-function 'ignore)

(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; Fonts and themes tuning.
(setq frame-inhibit-implied-resize t
      frame-resize-pixelwise t
      inhibit-compacting-font-caches t)
(set-face-attribute 'default nil :height 140)

;; Stuff I don't want to categorize.
(setq native-comp-async-report-warnings-errors 'silent)
(setq make-backup-files nil)  ; VCS exists for a good reason.
