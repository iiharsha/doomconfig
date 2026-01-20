;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
(setq user-full-name "Harshavardhan Vadluri"
      user-mail-address "harshavadluri.dev@gmail.com")

(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 16)
      doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font" :size 18)
      doom-big-font (font-spec :family "JetBrainsMono Nerd Font" :size 22))

(add-to-list 'custom-theme-load-path "~/.config/doom/themes/")
(load-theme 'catppuccin t)

;; Maintain terminal transparency in Doom Emacs
(after! doom-themes
  (unless (display-graphic-p)
    (set-face-background 'default "undefined")))

;; Transparency
(add-to-list 'default-frame-alist '(alpha-background . 90))
(setq fancy-splash-image "~/Pictures/wallhaven/redeyes400.png")

;; remove top frame bar in emacs
(add-to-list 'default-frame-alist '(undecorated . t))

(setq confirm-kill-emacs nil) ;; don't confirm on exit

;; Line Numbers and Line Wrapping
(setq display-line-numbers-type 'relative)
(global-visual-line-mode t)

;; modeline setup
(setq doom-modeline-icon t)
(setq doom-modeline-major-mode-icon t)
(setq doom-modeline-lsp-icon t)
(setq doom-modeline-major-mode-color-icon t)
(setq doom-modeline-height 22)
(setq evil-insert-state-cursor 'box)
(setq evil-normal-state-cursor 'box)
(setq evil-visual-state-cursor 'box)

;; zoom in/out like we do everywhere else.
(global-set-key (kbd "C-=") 'text-scale-increase)
(global-set-key (kbd "C--") 'text-scale-decrease)

(setq-default fill-column 100)
(add-hook 'prog-mode-hook #'display-fill-column-indicator-mode)

(use-package! drag-stuff
  :hook ((prog-mode text-mode) . drag-stuff-mode)
  :config
  (drag-stuff-define-keys))

;; Use spaces always, not tabs
(setq-default indent-tabs-mode nil)
;; Set the default width for a tab character and indentation
(setq-default tab-width 2)

;; use wayland copy (I found this online, hopefully it works :D)
(when (string-equal (getenv "XDG_SESSION_TYPE") "wayland")
  (executable-find "wl-copy")
  (executable-find "wl-paste")
  (defun my-wl-copy (text)
    "Copy with wl-copy if in terminal, otherwise use the original value of `interprogram-cut-function'."
    (if (display-graphic-p)
        (gui-select-text text)
      (let ((wl-copy-process
             (make-process :name "wl-copy"
                           :buffer nil
                           :command '("wl-copy")
                           :connection-type 'pipe)))
        (process-send-string wl-copy-process text)
        (process-send-eof wl-copy-process))))
  (defun my-wl-paste ()
    "Paste with wl-paste if in terminal. otherwise use the original value of `interprogram-paste-function'"
    (if (display-graphic-p)
        (gui-selection-value)
      (shell-command-to-string "wl-paste --no-newline")))
  (setq interprogram-cut-function #'my-wl-copy)
  (setq interprogram-paste-function #'my-wl-paste))

;; Performance optimizations
(setq gc-cons-threshold (* 256 1024 1024))
(setq read-process-output-max (* 4 1024 1024))
(setq comp-deferred-compilation t)
(setq comp-async-jobs-number 8)

;; Garbage collector optimization
(setq gcmh-idle-delay 5)
(setq gcmh-high-cons-threshold (* 1024 1024 1024))

;; Version control optimization
(setq vc-handled-backends '(Git))

;; Fix x11 issues
(setq x-no-window-manager t)
(setq frame-inhibit-implied-resize t)
(setq focus-follows-mouse nil)

;; Maximum GC threshold during startup - prevent collections entirely
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 1.0)

;; Restore GC after startup with idle-timer for smoother operation
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 256 1024 1024)  ; 256MB
                  gc-cons-percentage 0.1)
            ;; GC when truly idle (5 seconds of no input)
            (run-with-idle-timer 5 t
              (lambda ()
                (when (not (active-minibuffer-window))
                  (garbage-collect))))))

;; Reduce startup noise
(setq inhibit-compacting-font-caches t
      inhibit-startup-screen t
      initial-scratch-message nil
      frame-inhibit-implied-resize t)  ; Critical for X11

;; Make EVERY package defer by default
(setq use-package-always-defer t
      use-package-expand-minimally t)  ; Faster macro expansion

(setq doom-incremental-idle-timer 10.0)  ; Increase from default 1.0
(setq doom-incremental-first-idle-timer 5.0)  ; Increase from default 0.5

(setq evil-move-cursor-back nil)
(setq evil-escape-delay 0.1)
(setq evil-want-fine-undo t)
;; Enable paste from system clipboard with Ctrl+Shift+V in insert mode
(evil-define-key 'insert global-map (kbd "C-S-v") #'clipboard-yank)
;; Make `;` act like `:` in normal mode
(evil-define-key 'normal global-map (kbd ";") #'evil-ex)
;; Use drag-stuff for moving lines/regions
(use-package! drag-stuff
  :after evil
  :config
  ;; enable globally (per-buffer enable also possible with (drag-stuff-mode 1))
  (drag-stuff-mode 1)

  ;; Bind visual-mode J/K to drag-stuff functions, and add normal-mode alternatives
  (map!
   :v "J" #'drag-stuff-down
   :v "K" #'drag-stuff-up
   ;; handy normal-mode bindings to move current line
   :n "M-j" #'drag-stuff-down
   :n "M-k" #'drag-stuff-up))

(setq read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t
      completion-ignore-case t)

(after! vertico
  (setq vertico-count 20
        vertico-cycle t
        vertico-resize t)

  ;; configure orderless for better filtering
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles basic partial-completion orderless))))
  (setq orderless-component-separator #'orderless-escapable-split-on-space
        orderless-matching-styles '(orderless-literal
                                    orderless-prefixes
                                    orderless-initialism
                                    orderless-flex
                                    orderless-regexp)))
;; Quick command repetition
(use-package! vertico-repeat
  :after vertico
  :config
  (add-hook 'minibuffer-setup-hook #'vertico-repeat-save)
  (map! :leader
        (:prefix "r"
         :desc "Repeat completion" "v" #'vertico-repeat)))

;; Enhanched marginalia annotations
(after! marginalia
  (setq marginalia-annotators '(marginalia-annotators-heavy marginalia-annotators-light nil))
  ;; show more details in marginalia
  (setq marginalia-max-relative-age 0
        marginalia-align 'right))

;; Configure consult for better previews
(after! consult
  (setq consult-preview-key "M-."
        consult-ripgrep-args "rg --null --line-buffered --color=never --max-columns=1000 --path-separator /   --smart-case --no-heading --with-filename --line-number --search-zip"
        consult-narrow-key "<"
        consult-line-numbers-widen t
        consult-async-min-input 2
        consult-async-refresh-delay 0.15
        consult-async-input-throttle 0.2
        consult-async-input-debounce 0.1)

  ;; More useful previews for different commands
  (consult-customize
   consult-theme consult-ripgrep consult-git-grep consult-grep
   consult-bookmark consult-recent-file consult-xref
   :preview-key '(:debounce 0.4 any)))

;; corfu completion
(after! corfu
  (setq +corfu-want-ret-to-confirm nil))

(setq corfu-auto-delay 0.5)

(use-package! treesit
  :config
  ;; Define all language sources
  (setq treesit-language-source-alist
        '((go "https://github.com/tree-sitter/tree-sitter-go" "master" "src")
          (c "https://github.com/tree-sitter/tree-sitter-c")
          (cpp "https://github.com/tree-sitter/tree-sitter-cpp")
          (rust "https://github.com/tree-sitter/tree-sitter-rust")
          (gomod "https://github.com/camdencheek/tree-sitter-go-mod" "main" "src")
          (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
          (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
          (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
          (html "https://github.com/tree-sitter/tree-sitter-html" "master" "src")
          (css "https://github.com/tree-sitter/tree-sitter-css" "master" "src"))))

;; Manual grammar installation command (invoke when needed)
(defun jb/install-treesit-grammars ()
  "Install missing tree-sitter grammars."
  (interactive)
  (dolist (lang '(go gomod javascript typescript tsx html css templ))
    (unless (treesit-language-available-p lang)
      (message "Installing grammar for %s..." lang)
      (treesit-install-language-grammar lang)))
  (message "Tree-sitter grammar installation complete!"))

  ;; Mode associations - prefer -ts-mode variants
  (setq major-mode-remap-alist
        '((javascript-mode . js-ts-mode)
          (typescript-mode . typescript-ts-mode)
          (css-mode . css-ts-mode)
          (html-mode . html-ts-mode)))


;; Org-babel integration with treesit
(after! org
  (setq org-src-lang-modes
        (append org-src-lang-modes
                '(("go" . go-ts)
                  ("javascript" . js-ts)
                  ("typescript" . typescript-ts)
                  ("html" . html-ts)
                  ("css" . css-ts)))))

;; Enhanced templ configuration with full HTML tooling
(use-package! templ-ts-mode
  :mode "\\.templ\\'"
  :after treesit
  :config
  ;; ALL lsp-mode modifications must be inside with-eval-after-load
  (with-eval-after-load 'lsp-mode
    ;; Configure the language ID INSIDE the eval-after-load block
    (add-to-list 'lsp-language-id-configuration '(templ-ts-mode . "templ"))

    ;; Primary templ LSP
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection
                       (lambda ()
                         (if (executable-find "templ")
                             '("templ" "lsp")
                           (error "templ not found in PATH"))))
      :activation-fn (lsp-activate-on "templ")
      :server-id 'templ
      :major-modes '(templ-ts-mode)
      :priority 10))

    ;; HTML LSP for rich HTML completion
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection "vscode-html-language-server" "--stdio")
      :activation-fn (lambda (file-name _mode)
                       (and (derived-mode-p 'templ-ts-mode)
                            (string-suffix-p ".templ" file-name)))
      :server-id 'html-templ
      :major-modes '(templ-ts-mode)
      :priority 5)))

  ;; Enable LSP
  (add-hook 'templ-ts-mode-hook #'lsp-deferred)

  ;; Enable Emmet for HTML expansions (div.hey -> <div class="hey"></div>)
  (add-hook 'templ-ts-mode-hook #'emmet-mode)

  ;; Enhanced company completion with HTML backends
  (after! company
    (set-company-backend! 'templ-ts-mode
      '(:separate
        company-capf              ; LSP completions (templ + HTML)
        company-web-html          ; HTML tag/attribute completion
        company-css               ; CSS class completion
        company-yasnippet         ; HTML snippets
        company-dabbrev)))        ; Buffer text

  ;; Enable web-mode style HTML completion features
  (add-hook 'templ-ts-mode-hook
            (lambda ()
              (setq-local company-minimum-prefix-length 1)
              (setq-local company-idle-delay 0.1)
              (when (featurep 'company-web-html)
                (add-to-list 'company-backends 'company-web-html))))

  ;; Configure Emmet for templ files
  (after! emmet-mode
    (add-to-list 'emmet-jsx-major-modes 'templ-ts-mode)
    (setq emmet-expand-jsx-className? t)))

;; File template
(set-file-template! "\\.templ$" :trigger "__templ" :mode 'templ-ts-mode)

;; Optional: Add HTML yasnippets to templ mode
(after! yasnippet
  (add-hook 'templ-ts-mode-hook
            (lambda ()
              (yas-activate-extra-mode 'html-mode))))

;; LSP Performance optimizations and settings
(after! lsp-mode
  (setq lsp-idle-delay 0.5
        lsp-log-io nil
        lsp-completion-provider :capf
        lsp-completion-enable t              ; ADDED: explicitly enable completions
        lsp-enable-file-watchers nil
        lsp-auto-guess-root t
        lsp-enable-folding nil
        lsp-enable-text-document-color nil
        lsp-enable-snippet t                 ; CHANGED: was nil, must be t for completions
        lsp-enable-symbol-highlighting nil
        lsp-enable-links nil
        ;; lsp-auto-configure nil            ; REMOVED: this breaks completion registration
        lsp-restart 'auto-restart
        lsp-keep-workspace-alive nil         ; ADDED: cleanup dead workspaces
        ;; go-specific settings
        lsp-go-hover-kind "FullDocumentation"
        lsp-go-analyses '((nilness . t)
                          (unusedwrite . t)
                          (unusedparams . t))
        ;; gopls settings
        lsp-gopls-completeUnimported t
        lsp-gopls-staticcheck t
        lsp-gopls-use-placeholders t         ; ADDED: needed for snippet support
        lsp-gopls-analyses '((unusedparams . t)
                             (unusedwrite . t)
                             (nilness . t))
        ))

;; LSP UI settings
(after! lsp-ui
  (setq lsp-ui-doc-enable t
        lsp-ui-doc-position 'at-point
        lsp-ui-doc-max-height 8
        lsp-ui-doc-max-width 72
        lsp-ui-doc-show-with-cursor t
        lsp-ui-doc-delay 0.5
        lsp-ui-sideline-enable nil
        lsp-ui-peek-enable t))

;; Hook lsp to tree-sitter modes
(add-hook 'go-ts-mode-hook #'lsp-deferred)
(add-hook 'go-mod-ts-mode-hook #'lsp-deferred)

;; Ensure company-mode is enabled
(add-hook 'go-ts-mode-hook #'company-mode)

;; Optimize company backends for Go
(after! company
  (setq company-minimum-prefix-length 1
        company-idle-delay 0.2
        company-tooltip-align-annotations t)

  ;; Prioritize LSP completions over snippets in Go
  (add-hook 'go-ts-mode-hook
            (lambda ()
              (setq-local company-backends
                          '((company-capf :with company-yasnippet)
                            company-files)))))

(after! project
  ;; Master project detection function - extensible for all project types
  (add-hook 'project-find-functions
            (lambda (dir)
              (cond
               ;; Go projects
               ((locate-dominating-file dir "go.mod")
                (cons 'transient (locate-dominating-file dir "go.mod")))

               ;; Rust projects
               ((locate-dominating-file dir "Cargo.toml")
                (cons 'transient (locate-dominating-file dir "Cargo.toml")))

               ;; Node.js projects
               ((locate-dominating-file dir "package.json")
                (cons 'transient (locate-dominating-file dir "package.json")))

               ;; Python projects (multiple markers)
               ((or (locate-dominating-file dir "pyproject.toml")
                    (locate-dominating-file dir "setup.py")
                    (locate-dominating-file dir "requirements.txt"))
                (cons 'transient (or (locate-dominating-file dir "pyproject.toml")
                                     (locate-dominating-file dir "setup.py")
                                     (locate-dominating-file dir "requirements.txt"))))

               ;; Generic git projects (fallback)
               ((locate-dominating-file dir ".git")
                (cons 'transient (locate-dominating-file dir ".git")))))))

;; projectile settings
(after! projectile
  (setq projectile-enable-caching t)
  (setq projectile-indexing-method 'hybrid))

(setq org-directory "~/notes/org")
;; Org-auto-tangle
(use-package org-auto-tangle
  :defer t
  :hook (org-mode . org-auto-tangle-mode)
  :config
  (setq org-auto-tangle-default t))

(setq org-agenda-remove-tags t)
(setq org-agenda-block-separator 32)
(setq org-agenda-custom-commands
      '(("d" "Dashboard"
         ((tags "PRIORITY=\"A\""
                ((org-agenda-skip-function '(org-agenda-skip-entry-if 'todo 'done))
                 (org-agenda-overriding-header "\n HIGHEST PRIORITY")
                 (org-agenda-prefix-format "   %i %?-2 t%s")))

          (agenda ""
                  ((org-agenda-start-day "+0d")
                   (org-agenda-span 3)  ; Show 3 days for better habit tracking
                   (org-agenda-time)
                   (org-agenda-remove-tags t)
                   (org-agenda-todo-keyword-format "")
                   (org-agenda-scheduled-leaders '("" ""))
                   (org-agenda-current-time-string "ᐊ┈┈┈┈┈┈┈┈┈ NOW")
                   (org-agenda-overriding-header "\n TODAY'S SCHEDULE & HABITS")
                   (org-agenda-prefix-format "   %i %?-2 t%s")))

          (tags-todo "-STYLE=\"habit\""  ; This still excludes habits from TODO list
                     ((org-agenda-overriding-header "\n ALL TODO")
                      (org-agenda-sorting-strategy '(priority-down))
                      (org-agenda-remove-tags t)
                      (org-agenda-prefix-format "   %i %?-2 t%s")))))))

(defun my/org-agenda-dashboard ()
  "Open the custom org-agenda dashboard."
  (interactive)
  (org-agenda nil "d"))

(use-package! org-roam
  :defer t
  :commands (org-roam-node-find
             org-roam-node-insert
             org-roam-dailies-goto-today
             org-roam-buffer-toggle
             org-roam-db-sync
             org-roam-capture)  ; Add this
  :init
  (setq org-roam-directory "~/notes/org-roam"
        org-roam-database-connector 'sqlite-builtin
        org-roam-db-location (expand-file-name "org-roam.db" org-roam-directory)
        org-roam-v2-ack t)

  :config
  ;; Don't sync on startup, only when explicitly needed
  (setq org-roam-db-update-on-save nil)

  ;; Create directory if needed
  (unless (file-exists-p org-roam-directory)
    (make-directory org-roam-directory t))

  ;; Only enable autosync AFTER first use
  (add-hook 'org-roam-find-file-hook
            (lambda ()
              (unless org-roam-db-autosync-mode
                (org-roam-db-autosync-mode 1))))

  ;; CAPTURE TEMPLATES - Human readable filenames
  (setq org-roam-capture-templates
        '(("d" "default" plain "%?"
           :target (file+head "${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: \n\n")
           :unnarrowed t)

          ("c" "concept" plain "%?"
           :target (file+head "concepts/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: :concept:\n\n")
           :unnarrowed t)

          ("C" "Contact" plain
          "* Contact Info
:PROPERTIES:
:EMAIL: %^{Email}
:PHONE: %^{Phone}
:BIRTHDAY: %^{Birthday (YYYY-MM-DD +1y)}t
:LOCATION: %^{Location}
:LAST_CONTACTED: %U
:END:

 ** Communications

 ** Notes
 %?"
 :target (file+head "contacts/${slug}.org"
 "#+title: ${title}
 #+filetags: %^{Tags}
 #+created: %U
 ")
 :unnarrowed t)


          ("b" "book" plain "%?"
           :target (file+head "books/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+author: \n#+filetags: :book:\n\n* Summary\n\n* Key Ideas\n\n* Quotes\n\n* Related\n\n")
           :unnarrowed t)

          ("p" "person" plain "%?"
           :target (file+head "people/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: :person:\n\n* Background\n\n* Key Ideas\n\n* Works\n\n")
           :unnarrowed t)

          ("t" "tech" plain "%?"
           :target (file+head "tech/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: :tech:\n\n")
           :unnarrowed t)

          ("T" "theology" plain "%?"
           :target (file+head "faith/theology/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: :theology:faith:\n\n* Doctrine\n\n* Scripture\n\n* Tradition\n\n* Application\n\n")
           :unnarrowed t)

          ("w" "writing" plain "%?"
           :target (file+head "writing/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: :writing:draft:\n\n")
           :unnarrowed t)

          ("P" "project" plain "%?"
           :target (file+head "projects/${slug}.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: ${title}\n#+filetags: :project:private:\n\n* Overview\n\n* Goals\n\n* Status\n\n* Notes\n\n")
           :unnarrowed t)))

  ;; DAILIES - Clean date format
  (setq org-roam-dailies-directory "daily/"
        org-roam-dailies-capture-templates
        '(("d" "default" entry "* %<%H:%M>: %?"
           :target (file+head "%<%Y-%m-%d>.org"
                              ":PROPERTIES:\n:ID:       %(org-id-new)\n:END:\n#+title: %<%Y-%m-%d %A>\n#+filetags: :daily:\n\n"))))

  ;; Enable completion everywhere (for linking)
  (setq org-roam-completion-everywhere t))

;; org-roam-ui
(use-package! org-roam-ui
  :commands (org-roam-ui-mode org-roam-ui-open)
  :after org-roam
  :config
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t
        org-roam-ui-open-on-start nil))

(use-package pdf-tools
  :defer t
  :commands (pdf-loader-install)
  :mode "\\.pdf\\'"
  :bind (:map pdf-view-mode-map
              ("j" . pdf-view-next-line-or-next-page)
              ("k" . pdf-view-previous-line-or-next-page)
              ("C-=" . pdf-view-enlarge)
              ("C--" . pdf-view-shrink))
  :init (pdf-loader-install)
  :config (add-to-list 'revert-without-query ".pdf"))

;; Vterm adjustemts
(setq vterm-environment '("TERM=xterm-256color"))
(set-language-environment "UTF-8")
(set-default-coding-systems 'utf-8)

;; open vterm in dired location
(after! vterm
  (setq vterm-buffer-name-string "vterm %s")

  ;; Modify the default vterm opening behavior
  (defadvice! +vterm-use-current-directory-a (fn &rest args)
    "Make vterm open in the directory of the current buffer."
    :around #'vterm
    (let ((default-directory (or (and (buffer-file-name)
                                      (file-name-directory (buffer-file-name)))
                                 (and (eq major-mode 'dired-mode)
                                      (dired-current-directory))
                                 default-directory)))
      (apply fn args)))

  ;; Also modify Doom's specific vterm functions
  (defadvice! +vterm-use-current-directory-b (fn &rest args)
    "Make Doom's vterm commands open in the directory of the current buffer."
    :around #'+vterm/here
    (let ((default-directory (or (and (buffer-file-name)
                                      (file-name-directory (buffer-file-name)))
                                 (and (eq major-mode 'dired-mode)
                                      (dired-current-directory))
                                 default-directory)))
      (apply fn args))))

(defun open-vterm-in-current-context ()
  "Open vterm in the context of the current buffer/window."
  (interactive)
  (when-let ((buf (current-buffer)))
    (with-current-buffer buf
      (call-interactively #'+vterm/here))))

(defun my-open-vterm-at-point ()
  "Open vterm in the directory of the currently selected window's buffer.
This function is designed to be called via `emacsclient -e`."
  (interactive)
  (let* ((selected-window (selected-window))
         ;; Ensure selected-window is not nil before trying to get its buffer
         (buffer-in-window (and selected-window (window-buffer selected-window)))
         dir)

    (when buffer-in-window
      (setq dir
            ;; Temporarily switch to the target buffer to evaluate its context
            (with-current-buffer buffer-in-window
              (cond ((buffer-file-name buffer-in-window)
                     (file-name-directory (buffer-file-name buffer-in-window)))
                    ((and (eq major-mode 'dired-mode)
                          (dired-current-directory))
                     (dired-current-directory))
                    (t default-directory)))))

    ;; Fallback to the server's default-directory if no specific directory was found
    (unless dir (setq dir default-directory))

    (message "Opening vterm in directory: %s" dir) ; For debugging, check *Messages* buffer

    ;; Now, crucially, set 'default-directory' for the vterm call itself
    (let ((default-directory dir))
      ;; Call the plain 'vterm' function, which should respect 'default-directory'.
      ;; We are *not* passing 'dir' as an argument to 'vterm' here,
      ;; as it's often designed to pick up the current 'default-directory'.
      (vterm))))
