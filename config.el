;;; config.el -*- lexical-binding: t; no-byte-compile: t; -*-
(require 'package)

(setq package-check-signature nil)

(when (eq system-type 'windows-nt)
  (let ((gpg "C:/msys64/usr/bin/gpg.exe"))  ; check with `where gpg`
    (when (file-exists-p gpg)
      (setq epg-gpg-program gpg
            epg-gpgconf-program
            (expand-file-name "gpgconf.exe" (file-name-directory gpg))))))

(setq package-archives '(("melpa"  . "https://melpa.org/packages/")
                         ("gnu"    . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

;; OS detection
(defconst my/is-mac (eq system-type 'darwin))
(defconst my/is-linux (eq system-type 'gnu/linux))
(defconst my/is-windows (eq system-type 'windows-nt))

;; wing project paths
(defconst my/wing-repo
  (cond (my/is-windows "C:/dev/wing/")
        (my/is-mac     "/Users/trist007/dev/wing/")
        (t             "/home/trist007/dev/wing/")))

(defconst my/wing-base (expand-file-name "wing/" my/wing-repo)
  "Dir containing code/ and bin/.")

(defun my/wing-root ()
  "Find the wing code/ dir by walking up from the current buffer."
  (or (locate-dominating-file default-directory
                              (if my/is-windows "build.bat" "build.sh"))
      (expand-file-name "code/" my/wing-base)))

(defun my/wing-bin ()
  (expand-file-name "bin/" my/wing-base))

;; packages
(use-package hel :ensure t :config (hel-mode))
(use-package s :ensure t)
(use-package hel-leader :vc (:url "https://github.com/anuvyklack/hel-leader.git" :rev "main") :after hel)
(use-package which-key :ensure nil :config (setq which-key-idle-delay 0.0) (which-key-mode 1))
(use-package which-key-posframe :ensure t :after which-key
  :config
  (setq which-key-posframe-poshandler #'posframe-poshandler-window-bottom-right-corner)
  (which-key-posframe-mode 1))

(setq which-key-posframe-border-width 1
      which-key-max-display-columns 1
      which-key-separator " → "
      which-key-sort-order #'which-key-key-order-alpha
      which-key-max-description-length 40)
(set-face-attribute 'which-key-posframe-border nil :background "#888888")
(use-package consult :ensure t)
(use-package deadgrep :ensure t)
(use-package wgrep :ensure t)
(use-package consult-eglot :ensure t :after (consult eglot)
  :bind ("C-c s s" . consult-eglot-symbols))
(use-package ibuffer :ensure nil :bind ("C-x C-b" . ibuffer) :custom (ibuffer-expert t) (ibuffer-show-empty-filter-groups nil) :config (add-hook 'ibuffer-mode-hook #'ibuffer-auto-mode))
(use-package magit :ensure t :bind ("C-x g" . magit-status))
(use-package diff-hl :ensure t
  :hook
  ((after-init . global-diff-hl-mode)
   (dired-mode . diff-hl-dired-mode)
   (magit-pre-refresh . diff-hl-magit-pre-refresh)
   (magit-post-refresh . diff-hl-magit-post-refresh))
  :bind (("C-c h n" . diff-hl-next-hunk)
         ("C-c h p" . diff-hl-previous-hunk)
         ("C-c h r" . diff-hl-revert-hunk)
         ("C-c h s" . diff-hl-show-hunk)
         ("C-c h S" . diff-hl-stage-current-hunk))
  :config (diff-hl-flydiff-mode 1) (unless (display-graphic-p) (diff-hl-margin-mode 1)))
(use-package embark :ensure t
  :bind (("M-o" . embark-act) ("M-." . embark-dwim) ("C-h B" . embark-bindings))
  :init (setq prefix-help-command #'embark-prefix-help-command))
(use-package embark-consult :ensure t :after (embark consult) :hook (embark-collect-mode . consult-preview-at-point-mode))
(use-package nerd-icons :ensure t)
(use-package doom-modeline :ensure t :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-height 25)
  (doom-modeline-buffer-file-name-style 'truncate-upto-project)
  (doom-modeline-icon t)
  (doom-modeline-minor-modes nil)
  (doom-modeline-buffer-encoding nil)  ; hide UTF-8 / line-ending noise
  (doom-modeline-vcs-max-length 20)
  (doom-modeline-lsp t)                ; shows eglot status
  :config (column-number-mode 1) (size-indication-mode 1))

(use-package dash :ensure t)
(use-package corfu :ensure t
  :custom (corfu-auto t)
  :init (global-corfu-mode))
(with-eval-after-load 'corfu (corfu-popupinfo-mode 1))
(use-package cape :ensure t
  :init
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev))
(use-package vertico :ensure t :init (vertico-mode 1))
(use-package hideshow :ensure nil :hook (c-mode . hs-minor-mode)
  :bind (:map hs-minor-mode-map
              ("C-c f" . hs-toggle-hiding)
              ("C-c F" . hs-hide-all)
              ("C-c S" . hs-show-all)))

;; fold region
(defun my/hs-hide-region (beg end)
  "Fold the active region with hideshow, leaving its first line visible."
  (interactive "r")
  (hs-life-goes-on
   (save-excursion
     (goto-char beg)
     (let ((start (line-end-position)))
       (hs-discard-overlays start end)
       (hs-make-overlay start end 'code))))
  (deactivate-mark))

(defun my/hs-show-region ()
  "Unfold the hideshow fold(s) on the current line."
  (interactive)
  (let (found)
    (dolist (ov (overlays-in (line-beginning-position)
                             (1+ (line-end-position))))
      (when (overlay-get ov 'hs)
        (delete-overlay ov)
        (setq found t)))
    (unless found
      (message "No fold on this line"))))

(with-eval-after-load 'hideshow
  (keymap-set hs-minor-mode-map "C-c z f" #'my/hs-hide-region))

(with-eval-after-load 'hideshow
  (keymap-set hs-minor-mode-map "C-c z d" #'my/hs-show-region))

(use-package orderless :ensure t :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion)))))

(use-package diredfl :ensure t :hook (dired-mode . diredfl-mode))
(use-package marginalia :ensure t :init (marginalia-mode 1))

(use-package eglot :ensure nil :hook (c-mode . eglot-ensure))
(add-hook 'eglot-managed-mode-hook
          (lambda () (eglot-inlay-hints-mode -1)))

;; vterm
(unless my/is-windows
  (use-package vterm :ensure t :config (setq vterm-max-scrollback 10000))
  (setq vterm-shell "/bin/bash")
  (add-hook 'vterm-mode-hook
	    (lambda () (hel-local-mode -1))))

;; get rid of top tool bar
(tool-bar-mode -1)

;; debugger
(defun my/hide-cr ()
  "Don't display ^M in this buffer."
  (let ((table (or buffer-display-table (make-display-table))))
    (aset table ?\r [])
    (setq buffer-display-table table)))

(use-package dape
  :ensure t
  :config
  (setq dape-buffer-window-arrangement 'right)
  (add-hook 'dape-repl-mode-hook #'my/hide-cr)
  (add-to-list 'dape-configs
               `(wing
                 modes (c-mode c-ts-mode)
                 command ,(if my/is-mac
                              "/Library/Developer/CommandLineTools/usr/bin/lldb-dap"
                            "lldb-dap")
                 command-cwd ,(my/wing-bin)
                 :type "lldb-dap"
                 :request "launch"
                 :cwd ,(my/wing-bin)
                 :program ,(expand-file-name (if my/is-windows "wing.exe" "wing")
                                             (my/wing-bin))
                 :args ["vulkan"]
                 :stopOnEntry nil))
  
  (keymap-global-set "<f8>" #'dape)
  (keymap-global-set "<f9>" #'dape-breakpoint-toggle)
  (keymap-global-set "<f10>" #'dape-next)
  (keymap-global-set "<f11>" #'dape-step-in)
  (keymap-global-set "<f12>" #'dape-step-out)
  (keymap-global-set "S-<f10>" #'dape-continue)
  (keymap-global-set "S-<f8>" #'dape-quit))

(use-package doom-themes :ensure t
  :custom (doom-themes-enable-italic nil) :config (load-theme 'doom-tokyo-night t))

;; HLSL
(use-package hlsl-mode
  :vc (:url "https://github.com/xeechou/hlsl-mode.el")
  :mode (("\\.hlsl\\'" . hlsl-mode)
         ("\\.fx\\'"   . hlsl-mode)
         ("\\.fxh\\'"  . hlsl-mode)
         ("\\.vs\\'"   . hlsl-mode)
         ("\\.ps\\'"   . hlsl-mode)
         ("\\.hs\\'"   . hlsl-mode)
         ("\\.ds\\'"   . hlsl-mode)
         ("\\.cs\\'"   . hlsl-mode)
         ("\\.ms\\'"   . hlsl-mode)
         ("\\.as\\'"   . hlsl-mode)))

;; Slang
(use-package slang-mode
  :vc (:url "https://github.com/k1ngst0m/slang-mode")
  :mode (("\\.slang\\'"  . slang-mode)
         ("\\.sl\\'"     . slang-mode)
         ("\\.slangh\\'" . slang-mode)))

;; GLSL (you had this one too)
(use-package glsl-mode
  :vc (:url "https://github.com/jimhourihan/glsl-mode")
  :mode (("\\.glsl\\'" . glsl-mode)
         ("\\.vert\\'" . glsl-mode)
         ("\\.frag\\'" . glsl-mode)
         ("\\.geom\\'" . glsl-mode)
         ("\\.comp\\'" . glsl-mode)
         ("\\.tesc\\'" . glsl-mode)
         ("\\.tese\\'" . glsl-mode)))

(use-package yaml-mode
  :ensure t
  :mode ("\\.clangd\\'" "\\.clang-format\\'" "\\.clang-tidy\\'"))

(use-package json-mode
  :ensure t
  :mode "\\.json\\'")

;; bookmarks file
(setq bookmark-default-file (expand-file-name "bookmarks.eld" user-emacs-directory)
      bookmark-save-flag 1)

;; show the time
(display-time-mode 1)

;; set font size
(set-face-attribute 'default nil :height 180)

;; keybinds
;; (keymap-global-set "C-," #'other-frame)
(keymap-global-set "C-," #'other-window)
(keymap-global-set "C-." #'other-frame)
(keymap-global-set "C-c o f" #'make-frame)
(keymap-global-set "C-x k" #'kill-current-buffer)
(keymap-global-set "C-c s /" #'consult-ripgrep)
(keymap-global-set "C-c s f" #'consult-fd)
(keymap-global-set "C-c s d" #'deadgrep)
;; (keymap-global-set "C-S-f" #'forward-sexp)
;; (keymap-global-set "M-F" #'backward-sexp)

;; hel keybinds
(hel-keymap-set hel-normal-state-map "*" #'isearch-forward-symbol-at-point)
(hel-keymap-set hel-normal-state-map "C-e" #'end-of-line)

(with-eval-after-load 'hel
  (define-key hel-normal-state-map (kbd "C-o") #'xref-go-back)
  (define-key hel-normal-state-map (kbd "C-i") #'xref-go-forward))

;; dired keybinds
(with-eval-after-load 'dired
  (keymap-set dired-mode-map "j" #'dired-next-line)
  (keymap-set dired-mode-map "k" #'dired-previous-line)
  (keymap-set dired-mode-map "C-j" #'dired-goto-file)
  (keymap-set dired-mode-map "C-k" #'dired-do-kill-lines))

;; magit keybinds
(with-eval-after-load 'magit
  (keymap-set magit-status-mode-map "C-j" #'magit-status-jump)
  (keymap-set magit-status-mode-map "C-k" #'magit-discard)
  (keymap-set magit-status-mode-map "j" #'magit-next-line)
  (keymap-set magit-status-mode-map "k" #'magit-previous-line)
  (keymap-set magit-log-mode-map "j" #'magit-next-line)
  (keymap-set magit-log-mode-map "k" #'magit-previous-line)
  (keymap-set magit-log-mode-map "C-j" #'magit-log-move-to-revision)
  (keymap-set magit-log-mode-map "C-k" #'magit-delete-thing)
  (keymap-set magit-revision-mode-map "j" #'magit-next-line)
  (keymap-set magit-revision-mode-map "k" #'magit-previous-line)
  (keymap-set magit-revision-mode-map "C-j" #'magit-revision-jump)
  (keymap-set magit-revision-mode-map "C-k" #'magit-delete-thing))
  
;; startup in bookmark code
(defun my/jump-to-code ()
  (bookmark-load bookmark-default-file t t)
  (bookmark-jump "code"))

;; (add-hook 'server-after-make-frame-hook #'my/jump-to-code)

;; C-k kills-line in minibuffer
(with-eval-after-load 'vertico
  (keymap-set vertico-map "C-k" #'kill-line))

;; indent settings for C
(defun my/c-indent-settings ()
  (setq-local c-basic-offset 2
              tab-width 2
              indent-tabs-mode nil)
  (c-set-offset 'inclass 2)
  (c-set-offset 'substatement-open 0)
  (c-set-offset 'inline-open 0)
  (c-set-offset 'block-open 0)
  (c-set-offset 'brace-list-open 0)
  (setq c-hanging-braces-alist
        '((substatement-open before after)
          (brace-list-open before after)
          (block-open before after)
          (defun-open before after)
          (class-open before after)
          (inline-open before after))))

(add-hook 'c-mode-hook #'my/c-indent-settings)

;; Wing build targets
(defun my/wing-compile (cmd)
  (let ((default-directory (my/wing-root)))
    (compile cmd)))

(defconst my/wing-build-keys-windows
  '(("M-m"      . "build game")
    ("M-M"      . "build game2")
    ("M-n"      . "debug d3d11")
    ("M-N"      . "debug vulkan")
    ("<f4>"     . "build engine")
    ("S-<f4>"   . "build engine2")
    ("<f3>"     . "build main")
    ("<f1>"     . "clean")
    ("<f2>"     . "run d3d11")
    ("S-<f2>"   . "run vulkan")
    ("<f5>"     . "build platano")))

(defconst my/wing-build-keys-unix
  '(("M-m"      . "./build.sh game")
    ("M-n"      . "./debug.sh vulkan")
    ("<f4>"     . "./build.sh engine")
    ("<f3>"     . "./build.sh main")
    ("<f1>"     . "./clean.sh")
    ("<f2>"     . "./run.sh vulkan")
    ("<f5>"     . "./build.sh platano")))

(with-eval-after-load 'cc-mode
  (let ((keys (if my/is-windows
                  my/wing-build-keys-windows
                my/wing-build-keys-unix)))
    (dolist (map (list c-mode-map c++-mode-map))
      (pcase-dolist (`(,key . ,cmd) keys)
        (keymap-set map key
                    (lambda () (interactive) (my/wing-compile cmd)))))))

;; disable smooth scrolling for faster scrolling
(with-eval-after-load 'hel
  (setq hel-smooth-scroll nil))

;; Also disable Emacs 29+ built-in pixel-scroll animation if active
(pixel-scroll-precision-mode -1)

;; show line numbers
(global-display-line-numbers-mode 1)

;; org mode
(with-eval-after-load 'org
  (setq org-directory
        (if my/is-windows "C:/dev/org/" "~/dev/org/"))
  (setq org-src-fontify-natively t
        org-src-tab-acts-natively t)
  
  (let* ((dir (expand-file-name "gamedev/" org-directory))
         (default "* %?\n%U\n%a\n")
         (notes
          '(("e" "Emacs note" "emacs")
            ("b" "Blender note" "blender")
            ("p" "SubstancePainter note" "substancepainter")
            ("x" "Graphics note" "graphics")
            ("P" "Performance note" "performance")
	    ("c" "Clangd note" "clangd")
            ("O" "Collision note" "collision")
            ("f" "Phantom note" "phantom")
            ("r" "Reverse Engineering note" "reverseengineering")
            ("F" "Formulas note" "formulas")
            ("i" "MicroUI note" "microui")
            ("s" "Shader note" "shaders")
            ("t" "Troubleshooting note" "troubleshooting")
            ("v" "Vulkan note" "vulkan")
            ("d" "D3D11 note" "d3d11")
            ("n" ".NET note" "dotnet")
            ("m" "Math note" "math")
            ("D" "DOS note" "dosdev")
            ("o" "Org note" "orgmode")
            ("w" "Wing note" "wing"
             "* %?\n%U\n%a\n**Tasks:** [/]\n  - [ ] ")
            ("C" "C note" "c")
            ("A" "Advanced C note" "advanced-c")
            ("+" "C++ note" "cpp")
            ("#" "C# note" "c-sharp")
            ("a" "Assembly note" "assembly")
            ("h" "Git note" "git")
            ("g" "Gotcha" "gotchas"))))
    (setq org-capture-templates
          (cons '("g" "Gamedev note...")
                (mapcar
                 (pcase-lambda (`(,key ,title ,file ,tmpl))
                   `(,(concat "g" key) ,title entry
                     (file+headline ,(concat dir file ".org") "Inbox")
                     ,(or tmpl default)))
                 notes)))))

;; S-Tab to collapse
(defun my/tab-dwim ()
  "Cycle Org visibility in Org buffers, otherwise go forward in xref history."
  (interactive)
  (if (derived-mode-p 'org-mode)
      (call-interactively #'org-cycle)
    (call-interactively #'xref-go-forward)))

(with-eval-after-load 'hel
  (define-key hel-normal-state-map (kbd "C-i") #'my/tab-dwim))

;; Snippets
(defvar my/fixme-modes '(c++-mode c-mode asm-mode emacs-lisp-mode))

(defface font-lock-fixme-face     '((t :foreground "Yellow" :weight bold :underline t)) "TODO face.")
(defface font-lock-study-face     '((t :foreground "Yellow" :weight bold :underline t)) "STUDY face.")
(defface font-lock-important-face '((t :foreground "Yellow" :weight bold :underline t)) "IMPORTANT face.")
(defface font-lock-note-face      '((t :foreground "Red"    :weight bold :underline t)) "NOTE face.")

(dolist (mode my/fixme-modes)
  (font-lock-add-keywords
   mode
   '(("\\<\\(TODO\\)"      1 'font-lock-fixme-face t)
     ("\\<\\(STUDY\\)"     1 'font-lock-study-face t)
     ("\\<\\(IMPORTANT\\)" 1 'font-lock-important-face t)
     ("\\<\\(NOTE\\)"      1 'font-lock-note-face t))))

(defun my/insert-note-comment ()
  (interactive)
  (insert "// NOTE(trist007): "))

(defun my/insert-todo-comment ()
  "Insert a TODO tag."
  (interactive)
  (insert "// TODO(trist007): "))

(keymap-global-set "M-y" #'my/insert-note-comment)
(keymap-global-set "M-t" #'my/insert-todo-comment)

;; custom face syntax highlighting
;; Custom faces syntax highlighting
(dolist (mode '(c-mode c++-mode))
  (font-lock-add-keywords
   mode
   '(("\\<\\([A-Za-z_][A-Za-z0-9_]*\\)\\s-*(" 1 'font-lock-function-call-face))
   t))

(defun my/apply-faces (&rest _)
  (interactive)
  (set-face-attribute 'font-lock-function-call-face nil :slant 'normal)
  (custom-set-faces

   ;; yaml
   '(font-lock-variable-name-face ((t :foreground "red")))
   
   ;; dashboard
   '(dashboard-text-banner ((t :foreground "#1e90ff")))

   ;; eldoc
   '(eldoc-highlight-function-argument ((t :foreground "#ff0000" :weight bold)))
   
   ;; tab bar
   '(mode-line ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))

   ;; tab bar (centaur-tabs)
   '(centaur-tabs-default             ((t (:background "#b22222" :foreground "#ffffff"))))
   '(centaur-tabs-selected            ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))
   '(centaur-tabs-unselected          ((t (:background "#4a0f0f" :foreground "#cccccc"))))
   '(centaur-tabs-selected-modified   ((t (:background "#b22222" :foreground "#ffff00" :weight bold))))
   '(centaur-tabs-unselected-modified ((t (:background "#4a0f0f" :foreground "#ffff00"))))
   '(centaur-tabs-active-bar-face     ((t (:background "#ffffff"))))
   
   ;; eglot
   '(eglot-highlight-symbol-face ((t :foreground "#ba55d3")))
   '(font-lock-constant-face       ((t :foreground "#adff2f")))
   '(font-lock-function-call-face  ((t :foreground "#1e90ff")))
   '(font-lock-type-face           ((t :foreground "#1e90ff")))
   
   ;; dired
   '(diredfl-number     ((t :foreground "#ba55d3")))
   '(diredfl-read-priv  ((t :foreground "#1e90ff")))
   '(diredfl-write-priv ((t :foreground "#a020f0")))
   '(diredfl-exec-priv  ((t :foreground "#00ff00")))

   ;; marginalia
   '(marginalia-file-priv-read  ((t :foreground "#1e90ff")))
   '(marginalia-file-priv-write ((t :foreground "#a020f0")))
   '(marginalia-file-priv-exec  ((t :foreground "#00ff00")))
   '(marginalia-number          ((t :foreground "#ba55d3")))
   '(marginalia-size            ((t :foreground "#ba55d3")))

   ;; doxygen keywords
   '(font-lock-doc-markup-face ((t :foreground "#ff0000")))

   ;; magit
   '(magit-branch-remote  ((t :foreground "#9370db")))
   '(magit-branch-current ((t :foreground "#9370db")))
   '(magit-branch-local   ((t :foreground "#ff0000")))))

;; Mode-line color follows Hel state
(defconst my/mode-line-colors
  '((normal . "#1e35ff")   ; blue
    (insert . "#782bff")   ; purple
    (select . "#2a703e"))) ; green

(defun my/update-mode-line-color (&rest _)
  "Set the `mode-line' background according to the current Hel state."
  (when (bound-and-true-p hel-mode)
    (let* ((kind (cond ((eq hel-state 'insert) 'insert)
                       ((bound-and-true-p hel--extend-selection) 'select)
                       (t 'normal)))
           (color (alist-get kind my/mode-line-colors)))
      (unless (equal (face-attribute 'mode-line :background nil t) color)
        (set-face-attribute 'mode-line nil :background color)
        (set-face-attribute 'pulse-highlight-start-face nil :background "#ff69b4")
        ))))

(add-hook 'post-command-hook #'my/update-mode-line-color)
(add-hook 'window-selection-change-functions #'my/update-mode-line-color)

;; custom-set-faces
(my/apply-faces)

;; show ANSI colors for clang output
(require 'ansi-color)

(defun my/colorize-compilation ()
  (let ((inhibit-read-only t))
    (ansi-color-apply-on-region compilation-filter-start (point))))

(add-hook 'compilation-filter-hook #'my/colorize-compilation)

;; startup page
(use-package dashboard
  :ensure t
  :config
  (dashboard-setup-startup-hook)
  (setq initial-buffer-choice (lambda () (get-buffer-create dashboard-buffer-name))
	dashboard-startup-banner (expand-file-name "banner.txt" user-emacs-directory)
        dashboard-center-content t
        dashboard-banner-logo-title "Welcome to Emacs"
        dashboard-items '((recents   . 5)
                          (projects  . 5)
                          (bookmarks . 5))))

;; TODOs
(defvar my/todo-ignore
  '(".git"
    "node_modules"
    "build"
    "out"
    "*.o"
    "*.dylib"
    "*.so"
    "*.dll"
    "*.exe"
    "cgltf.h"
    "dr_flac.h"
    "dr_wav.h"
    "dr_mp3.h"
    "stb_truetype.h"
    "stb_image.h"
    "stb_rect_pack.h"
    "compile_commands.json")
  "Dirs/files to skip when scanning for TODOs.")

(defun my/dashboard-project-todos ()
  "Return TODO hits under the wing tree as \"file:line:text\" strings.
Requires ripgrep (rg) on PATH. Runs rg directly, with no shell, so it
behaves the same on Windows, macOS, and Linux."
  (when (executable-find "rg")
    (let* ((default-directory my/wing-repo)
           (args (append '("-n" "--no-heading" "-e" "TODO|FIXME|XXX")
                         (mapcan (lambda (p) (list "-g" (concat "!" p)))
                                 my/todo-ignore)
                         '(".")))
           ;; rg exits 1 when there are no matches; process-lines signals on that
           (lines (ignore-errors (apply #'process-lines "rg" args))))
      (mapcar
       (lambda (line)
         (if (string-match "^\\([^:]+\\):\\([0-9]+\\):\\(.*\\)$" line)
             (format "%s:%s:%s"
                     (expand-file-name (match-string 1 line) default-directory)
                     (match-string 2 line)
                     (match-string 3 line))
           line))
       lines))))

(defun dashboard-insert-todos (list-size)
  "Insert project TODOs on the dashboard."
  (dashboard-insert-section
   "TODOs:"
   (my/dashboard-project-todos)
   list-size
   'todos
   (dashboard-get-shortcut 'todos)
   `(lambda (&rest _)
      (let ((line ,el))
        (when (string-match "^\\([^:]+\\):\\([0-9]+\\):" line)
          (find-file (match-string 1 line))
          (goto-char (point-min))
          (forward-line (1- (string-to-number (match-string 2 line)))))))
   (format "%s" el)))

(add-to-list 'dashboard-item-generators '(todos . dashboard-insert-todos))
(add-to-list 'dashboard-item-shortcuts '(todos . "t"))

;; Append so it appears at the bottom
(add-to-list 'dashboard-items '(todos . 15) t)
