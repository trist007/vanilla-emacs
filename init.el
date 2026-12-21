;;; init.el -*- lexical-binding: t; no-byte-compile: t; -*-
(load (expand-file-name "config.el" user-emacs-directory))
;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(cape consult corfu dape dashboard deadgrep diff-hl diredfl
	  doom-modeline doom-themes embark embark-consult glsl-mode
	  hel hel-leader helm hlsl-mode json-mode magit nerd-icons
	  orderless s slang-mode vertico vterm which-key-posframe
	  yaml-mode))
 '(package-vc-selected-packages
   '((hel-leader :url "https://github.com/anuvyklack/hel-leader.git"))))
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
 '(eldoc-highlight-function-argument ((t :foreground "#ff0000" :weight bold)))
 '(font-lock-constant-face ((t :foreground "#adff2f")))
 '(font-lock-doc-markup-face ((t :foreground "#ff0000")))
 '(font-lock-function-call-face ((t :foreground "#1e90ff")))
 '(font-lock-type-face ((t :foreground "#1e90ff")))
 '(magit-branch-current ((t :foreground "#9370db")))
 '(magit-branch-local ((t :foreground "#ff0000")))
 '(magit-branch-remote ((t :foreground "#9370db")))
 '(marginalia-file-priv-exec ((t :foreground "#00ff00")))
 '(marginalia-file-priv-read ((t :foreground "#1e90ff")))
 '(marginalia-file-priv-write ((t :foreground "#a020f0")))
 '(marginalia-number ((t :foreground "#ba55d3")))
 '(marginalia-size ((t :foreground "#ba55d3")))
 '(mode-line ((t (:background "#b22222" :foreground "#ffffff" :weight bold)))))
