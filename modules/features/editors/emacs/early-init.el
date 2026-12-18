;;; -*- lexical-binding: t; -*-

;; GC tuning for faster init.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(add-hook 'emacs-startup-hook (lambda ()
      (setq gc-cons-threshold (* 16 1024 1024)
            gc-cons-percentage 0.1)))

;; Disable UI elements.
(setq inhibit-startup-screen t
      inhibit-startup-message t
      ring-bell-function 'ignore)

(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; Fonts and themes tuning.
(setq frame-inhibit-implied-resize t)
(set-face-attribute 'default nil :height 140)

;; Stuff I don't want to categorize.
(setq native-comp-async-report-warnings-errors 'silent)
(setq make-backup-files nil) ; VCS exists for a good reason.
