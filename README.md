# Emacs configuration — init.el

A practical, performance-minded Emacs configuration focused on a clean programming experience (Rust, Python, general prog-mode). It aims to be small, opinionated, and easy to reuse — drop `init.el` into your Emacs configuration and let `use-package` pull the rest.

## Highlights
- use-package-driven setup so missing packages are installed automatically
- Rust-first workflow: rust-mode, rustic + lsp-mode tuned for low CPU usage
- Company completion with a custom sorter and sane defaults
- Indent bars and line numbers enabled for clear code structure
- Small helpers and sensible defaults for programming modes

## Requirements
- Emacs 27+ (recommended 28+)
- Git (for cloning this repo)
- Optional external tools for full feature set:
  - rust-analyzer (for Rust LSP)
  - Rust toolchain / cargo (for building/running)
  - An `aider` executable if you want the aidermacs integration
  - A monospaced font named "Hack" if you want the configured frame font

## Install (quick)
1. Backup your current Emacs configuration:
   ```bash
   mv ~/.emacs.d ~/.emacs.d.backup-$(date +%s) || true
   ```
2. Clone this repo and install:
   ```bash
   git clone https://github.com/Peter-L-SVK/emacs-confing.git ~/emacs-confing
   mkdir -p ~/.emacs.d
   ln -s ~/emacs-confing/init.el ~/.emacs.d/init.el
   ```
3. Start Emacs. Packages referenced by `use-package` will be installed automatically the first time Emacs runs.

Tip: to test without affecting your main profile, run Emacs with a separate config dir:
```bash
emacs -q --load ~/emacs-confing/init.el
```

## What this config configures (not exhaustive)
- Package management: MELPA + GNU ELPA; `use-package` with auto-install
- Snippets: yasnippet enabled in prog-mode
- Rust: `rust-mode`, `rustic`, `cargo`, `flycheck-rust`, tuned `lsp-mode` settings
  to avoid background build scripts, proc-macro expansion, inlay hints, and
  file watchers to reduce CPU and disk churn
- LSP: `lsp-mode` + `lsp-ui` with increased response time and disabled noisy features
- Completion: `company` with custom sort (alphabet + length) and relaxed idle delay
- UI: global line numbers, indent-bars for persistent visual guides, frame font
- A small custom `crisp-mode` hook (the repository expects `crisp-mode` to be available
  on your load-path)

## Customization
- To change the font: edit the `set-frame-font` line near the end of `init.el`.
- Rust LSP behavior: tweak `lsp-rust-analyzer-*` variables inside the `lsp-mode` block.
- Snippets and hooks: modify `yasnippet`/`*-mode-hook` blocks in `init.el`.
- If you keep a `~/.emacs.d/lisp` directory, put local packages like `crisp-mode` there.

## Troubleshooting
- "Cannot find crisp-mode" at startup: either put `crisp-mode.el` into `~/.emacs.d/lisp` or remove the `require 'crisp-mode` line.
- Indent bars errors: the config wraps `indent-bars-mode` activation in `with-demoted-errors` to avoid crashes; check *Messages* for the demoted error for details.
- LSP is using too much CPU: the config already disables build script/proc-macro background work. If you still see high CPU, ensure `rust-analyzer` on your PATH is up to date or further increase `lsp-idle-delay`.
- aidermacs message "aider not found": install the `aider` binary or remove the aidermacs config if you don’t use it.

## Contributing
If you have improvements, ideas, or fixes:
- Open an issue describing the change.
- Submit a pull request with a focused commit and a short description.

## License
See the included GPLv3+ LICENSE file for licensing details.
