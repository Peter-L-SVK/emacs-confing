;; Initialize package system
(require 'package)
;; Official MELPA (not "melpa-stable")
(add-to-list 'package-archives '("melpa" . "https://melpa.org") t)  
;; GNU ELPA (official Emacs packages)
(add-to-list 'package-archives '("gnu" . "https://gnu.org") t)  
(package-initialize)

;; Ensure use-package is installed
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)  ; Automatically install packages if not installed

(use-package yasnippet
  :ensure t
  :hook (prog-mode . yas-minor-mode)
  :config
  (yas-reload-all))

;; --- CRISP MODE SETUP ---
(add-to-list 'load-path (expand-file-name "~/.emacs.d/lisp"))

;; Load crisp-mode — errors WILL surface if file is broken/missing
(require 'crisp-mode)

;; Force auto-mode-alist entries (belt and suspenders)
(add-to-list 'auto-mode-alist '("\\.csp\\'" . crisp-mode))
(add-to-list 'auto-mode-alist '("\\.crisp\\'" . crisp-mode))

(setq crisp-indent-offset 4)
(setq crisp-use-tree-sitter nil)

;; Consolidated hook: indentation, line numbers, and force indent-bars
(add-hook 'crisp-mode-hook
          (lambda ()
            (setq indent-tabs-mode nil)
            (display-line-numbers-mode +1)
            (when (fboundp 'indent-bars-mode)
              (indent-bars-mode +1))))

;; Verify at startup
(message "crisp-mode: %s | .csp assoc: %s"
         (featurep 'crisp-mode)
         (cdr (assoc "\\.csp\\'" auto-mode-alist)))

;; Basic UI
(global-display-line-numbers-mode)
(setq x-alt-keysym 'meta)

;; Disable CEDET/Semantic completely
(when (boundp 'semantic-mode) (semantic-mode -1))
(setq semantic-default-submodes nil)  ;; Clear all semantic submodes

;; Add rustic-mode configuration (minimal addition)
(use-package rustic
  :ensure t
  :after lsp-mode
  :config
  (setq rustic-lsp-client 'lsp-mode)  ; Use lsp-mode as backend
  (setq rustic-analyzer-command '("rust-analyzer")))

;; Core IDE Setup
(use-package rust-mode
  :hook (rust-mode . (lambda ()
                      (setq indent-tabs-mode nil)
                      (prettify-symbols-mode))))
                      
(use-package cargo
  :hook (rust-mode . cargo-minor-mode))

(use-package flycheck-rust
  :after flycheck
  :hook (flycheck-mode . flycheck-rust-setup))

;; --- PERFORMANCE OPTIMIZED LSP SETUP ---
(use-package lsp-mode
  :ensure t
  :init 
  (setq lsp-keymap-prefix "C-c l")
  :hook ((rust-mode python-mode js-mode c++-mode) . lsp)
  :config
  (setq lsp-enable-snippet t)

  ;; 1. KILL THE CPU-SPINNING LOOPS (Stops fans from spinning)
  ;; Completely disable background execution of build.rs and proc-macros
  (setq lsp-rust-analyzer-cargo-run-build-scripts nil) ; STOP running build scripts on background threads
  (setq lsp-rust-analyzer-proc-macro-enable nil)       ; STOP background macro expansions
  (setq lsp-rust-analyzer-diagnostics-enable nil)      ; Let flycheck handle errors instead of the server

  ;; 2. TURN OFF INLAY HINTS COMPLETELY
  (setq lsp-inlay-hint-enable nil)                     ; Global master switch for inlay hints
  (setq lsp-rust-analyzer-inlay-hints-enable nil)      ; Explicitly disable rust-analyzer variant
  (setq lsp-rust-analyzer-closure-return-type-hints "never")

  ;; 3. DEACTIVATE THE INTEGRATED FILE WATCHER 
  (setq lsp-enable-file-watch nil)                     ; Disables background filesystem scanning completely

  ;; 4. ISOLATE BUILD DIRECTORIES & TIMEOUTS
  (setq lsp-rust-analyzer-cargo-target-dir t)         ; Keeps analyzer builds separate from manual builds
  (setq lsp-rust-analyzer-cargo-watch-command "check") ; Restricts server from spamming builds
  
  ;; UI Config & Extracted Latency Pads
  (setq lsp-headerline-breadcrumb-enable t
        lsp-idle-delay 0.5                             ; Don't query the server instantly while typing
        lsp-response-timeout 60))

;; Custom completion sorting functions
(defun renz/sort-by-alpha-length (elems)
  "Sort ELEMS first alphabetically, then by length."
  (sort elems (lambda (c1 c2)
                (or (string-version-lessp c1 c2)
                    (< (length c1) (length c2))))))

(defun renz/sort-multi-category (elems)
  "Fallback category sort to ensure company/icomplete dependencies do not break."
  (renz/sort-by-alpha-length elems))

;; Company Configuration
(use-package company
  :hook (prog-mode . company-mode)
  :config
  ;; Slightly raised delay to prevent lag on every keypress
  (setq company-idle-delay 0.4
        company-minimum-prefix-length 2
        company-selection-wrap-around t
        company-transformers '(renz/sort-multi-category))
  
  (define-key company-active-map (kbd "TAB") 'company-complete-selection)
  (define-key company-active-map (kbd "<tab>") 'company-complete-selection)
  
  (setq company-frontends
        '(company-pseudo-tooltip-frontend
          company-echo-metadata-frontend)))

(use-package lsp-ui
  :after lsp-mode)

;; Permanent & Streamlined Indent Bars Mode
(use-package indent-bars
  :ensure t
  :commands indent-bars-mode
  :config
  (setq indent-bars-prefer-character t
        indent-bars-no-stipple-char ?│)

  (setq indent-bars-color "cyan"
        indent-bars-pattern "│"
        indent-bars-width-frac 0.25
        indent-bars-pad-frac 0.1
        indent-bars-color-by-depth '(:regexp "outline-\\([0-9]+\\)" :blend 0.8)
        indent-bars-highlight-current-depth '(:blend 0.5)
        indent-bars-display-on-blank-lines t
        indent-bars-no-descend-lists 'skip
        indent-bars-starting-column 1))

;; Explicit Global Hooks
(add-hook 'prog-mode-hook (lambda () (with-demoted-errors "Indent Bars Error: %S" (indent-bars-mode +1))))
(add-hook 'crisp-mode-hook (lambda () (with-demoted-errors "Indent Bars Error: %S" (indent-bars-mode +1))))
(add-hook 'yaml-mode-hook (lambda () (with-demoted-errors "Indent Bars Error: %S" (indent-bars-mode +1))))
(add-hook 'yaml-ts-mode-hook (lambda () (with-demoted-errors "Indent Bars Error: %S" (indent-bars-mode +1))))

;; Optional: Configure Icomplete/Selectrum if using those
(when (boundp 'icomplete-mode)
  (setq icomplete-sort-comparer #'renz/sort-multi-category))

(add-hook 'python-mode-hook
      (lambda ()
        (setq indent-tabs-mode t)
        (setq tab-width 4)
        (setq python-indent-offset 4)))

(set-frame-font "Hack Regular 11" nil t)

(use-package aidermacs
  :ensure t
  :demand t
  :bind ("C-c a" . aidermacs-transient-menu)
  :config
  (with-eval-after-load 'aidermacs
    (setq aidermacs-default-model "deepseek/deepseek-chat")
    (setq aidermacs-extra-args '("--no-show-model-warnings"))
    (setq aidermacs-aider-executable (executable-find "aider"))
    (message "✓ aidermacs configured with model: %s" aidermacs-default-model)))
