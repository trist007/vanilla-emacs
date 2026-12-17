;;; config.el -*- lexical-binding: t; no-byte-compile: t; -*-
(require 'package)



(setq package-archives '(("melpa"  . "https://melpa.org/packages/")
                         ("gnu"    . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")))
(package-initialize)

;; packages
(use-package hel :ensure t :config (hel-mode))
(use-package helm :ensure t)
(use-package magit :ensure t :bind ("C-x g" . magit-status))
(use-package dash :ensure t)
(use-package vertico :ensure t :init (vertico-mode 1))
(use-package doom-themes :ensure t :custom (doom-themes-enable-italic nil) :config (load-theme 'doom-tokyo-night t))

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

;; bookmarks file
(setq bookmark-default-file (expand-file-name "bookmarks.eld" user-emacs-directory))

;; show the time
(display-time-mode 1)

;; set font size
(set-face-attribute 'default nil :height 190)

;; keybinds
;; (keymap-global-set "C-," #'other-frame)
(keymap-global-set "C-," #'other-window)
(keymap-global-set "C-c o f" #'make-frame)
(keymap-global-set "C-x k" #'kill-current-buffer)

;; startup in bookmark code
(defun my/jump-to-code ()
  (bookmark-load bookmark-default-file t t)
  (bookmark-jump "code"))

(add-hook 'server-after-make-frame-hook #'my/jump-to-code)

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
(defun my/wing-root ()
  "Find the wing project's code/ dir by walking up from the current buffer."
  (or (locate-dominating-file default-directory "build.sh")
      "C:/dev/wing/wing/code/")) ;; fallback

(defun my/wing-bin ()
  "Find the wing project's code/ dir by walking up from the current buffer."
  (or (locate-dominating-file default-directory "wing")
      "C:/dev/wing/wing/bin/")) ;; fallback

(defun my/wing-compile (cmd)
  (let ((default-directory (my/wing-root)))
    (compile cmd)))

(defconst my/wing-build-keys
  '(("M-m"      . "./build.sh game")
    ("M-n"      . "./debug.sh vulkan")
    ("<f4>"     . "./build.sh engine")
    ("<f3>"     . "./build.sh main")
    ("<f1>"     . "./clean.sh")
    ("<f2>"     . "./run.sh vulkan")
    ("<f5>"     . "./build.sh platano")))

(with-eval-after-load 'cc-mode
  (dolist (map (list c-mode-map c++-mode-map))
    (pcase-dolist (`(,key . ,cmd) my/wing-build-keys)
      (keymap-set map key
                  (lambda () (interactive) (my/wing-compile cmd))))))

;; disable smooth scrolling for faster scrolling
(with-eval-after-load 'hel
  (setq hel-smooth-scroll nil))

;; show line numbers
(setq display-line-numbers-type t)

;; org mode
(with-eval-after-load 'org
  (setq org-directory
        (if (eq system-type 'windows-nt) "C:/dev/org/" "~/dev/org/"))
  (setq org-src-fontify-natively t
        org-src-tab-acts-natively t)

  (let* ((dir (expand-file-name "gamedev/" org-directory))
         (default "* %?\n%U\n%a\n")
         (notes
          '(("e" "DoomEmacs note" "doomemacs")
            ("H" "Helheim note" "helheim")
            ("b" "Blender note" "blender")
            ("p" "SubstancePainter note" "substancepainter")
            ("x" "Graphics note" "graphics")
            ("P" "Performance note" "performance")
            ("c" "Collision note" "collision")
            ("f" "Phantom note" "phantom")
            ("r" "Reverse Engineering note" "reverseengineering")
            ("F" "Formulas note" "formulas")
            ("i" "MicroUI note" "microui")
            ("s" "Shader note" "shaders")
            ("t" "Troubleshooting note" "troubleshooting")
            ("G" "OpenGL note" "opengl")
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

(with-eval-after-load 'hl-todo
  (setq hl-todo-keyword-faces
        (cons '("NOTE" . "Red")
              (assoc-delete-all "NOTE"
                                (assoc-delete-all "TODO" hl-todo-keyword-faces)))))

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
   ;; tab bar
   ;;'(tab-line-mode ((t (:background "#b22222" :foreground "#ffffff" :weight bold))))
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

;; custom-set-faces
(my/apply-faces)

;; show ANSI colors for clang output
(require 'ansi-color)

(defun my/colorize-compilation ()
  (let ((inhibit-read-only t))
    (ansi-color-apply-on-region compilation-filter-start (point))))

(add-hook 'compilation-filter-hook #'my/colorize-compilation)
