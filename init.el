;;; init.el -*- lexical-binding: t; no-byte-compile: t; -*-
(load (expand-file-name "config.el" user-emacs-directory))

;; Make startup faster
(setq package-enable-at-startup nil
      file-name-hander-alist nil
      message-log-max 16384
      gc-cons-threshold 402653184
      gc-cons-percentage 0.6
      auto-window-vscroll nil
      package--init-file-ensured t)

(add-hook 'after-init-hook
	  '(lambda()
	     (setq gc-cons-threshold 800000
		   gc-cons-percentage 0.1)
	     (garbage-collect)) t)

(setq ring-bell-function 'ignore
      use-dialog-box nil
      echo-keystroke 0.5)

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)

(defalias 'yes-or-no-p 'y-or-n-p)
(setq confirm-kill-processes nil)
(desktop-save-mode t)
(save-place-mode t)

;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("4594d6b9753691142f02e67b8eb0fda7d12f6cc9f1299a49b819312d6addad1d"
     "9af2b1c0728d278281d87dc91ead7f5d9f2287b1ed66ec8941e97ab7a6ab73c0"
     "01f347a923dd21661412d4c5a7c7655bf17fb311b57ddbdbd6fce87bd7e58de6"
     "062e022e2471d403913ce5adf402455875f3812df45e7fb327d1e89c382b69c9"
     default))
 '(package-selected-packages
   '(better-jumper cape consult-eglot corfu dape dashboard deadgrep
		   diff-hl diredfl doom-modeline doom-themes
		   embark-consult glsl-mode hel-leader helm hlsl-mode
		   json-mode magit marginalia mini-frame orderless
		   slang-mode spacemacs-theme vertico wgrep
		   which-key-posframe yaml-mode))
 '(package-vc-selected-packages
   '((slang-mode :url "https://github.com/k1ngst0m/slang-mode")
     (hlsl-mode :url "https://github.com/xeechou/hlsl-mode.el")
     (hel-leader :url "https://github.com/anuvyklack/hel-leader.git"))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(centaur-tabs-active-bar-face ((t (:background "#ffffff"))))
 '(centaur-tabs-default ((t (:background "#b22222" :foreground "#ffffff"))))
 '(centaur-tabs-selected ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))
 '(centaur-tabs-selected-modified ((t (:background "#b22222" :foreground "#ffff00" :weight bold))))
 '(centaur-tabs-unselected ((t (:background "#4a0f0f" :foreground "#cccccc"))))
 '(centaur-tabs-unselected-modified ((t (:background "#4a0f0f" :foreground "#ffff00"))))
 '(dashboard-text-banner ((t :foreground "#1e90ff")))
 '(diredfl-exec-priv ((t :foreground "#00ff00")))
 '(diredfl-number ((t :foreground "#ba55d3")))
 '(diredfl-read-priv ((t :foreground "#1e90ff")))
 '(diredfl-write-priv ((t :foreground "#a020f0")))
 '(eglot-highlight-symbol-face ((t :foreground "#ba55d3")))
 '(eglot-semantic-defaultLibrary ((t :foreground "#ff99e0")))
 '(eglot-semantic-function ((t :foreground "#ff99e0")))
 '(eldoc-highlight-function-argument ((t :foreground "#ff0000" :weight bold)))
 '(font-lock-constant-face ((t :foreground "#adff2f")))
 '(font-lock-doc-markup-face ((t :foreground "#ff0000")))
 '(font-lock-function-call-face ((t :foreground "#ff99e0")))
 '(font-lock-type-face ((t :foreground "#1e90ff")))
 '(font-lock-variable-name-face ((t :foreground "#c0caf5")))
 '(magit-branch-current ((t :foreground "#9370db")))
 '(magit-branch-local ((t :foreground "#ff0000")))
 '(magit-branch-remote ((t :foreground "#9370db")))
 '(marginalia-file-priv-exec ((t :foreground "#00ff00")))
 '(marginalia-file-priv-read ((t :foreground "#1e90ff")))
 '(marginalia-file-priv-write ((t :foreground "#a020f0")))
 '(marginalia-number ((t :foreground "#ba55d3")))
 '(marginalia-size ((t :foreground "#ba55d3")))
 '(mode-line ((t (:background "#1f4fbf" :foreground "#ffffff" :weight bold))))
 '(mode-line-active ((t (:background "#1f4fbf" :foreground "#ffffff" :weight bold)))))

(setq doc-view-pdf->png-converter-function
      #'doc-view-pdf->png-converter-mupdf
      doc-view-pdfdraw-program "mutool")

(setq max-image-size nil)   ; remove the size limit
