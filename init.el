;; -*- lexical-binding: t; -*-

(defvar startup-directory default-directory
  "Directory from which Emacs was started.")

(load (locate-user-emacs-file "sanemacs/sanemacs.el") nil t)

(load (locate-user-emacs-file "macos-theme.el") nil t)

(set-face-attribute 'default nil :height 160)

(cua-mode 1)
(when (eq system-type 'darwin)
  (load (locate-user-emacs-file "macos-clipboard.el") nil t))
(fido-vertical-mode 1)
(xterm-mouse-mode 1)
(mouse-wheel-mode 1)

(with-eval-after-load 'undo-tree
  (keymap-set undo-tree-map "C-z" #'undo-tree-undo)
  (keymap-set undo-tree-map "C-S-z" #'undo-tree-redo))

;; Установить недостающие из package-selected-packages при первом запуске
(require 'seq)
(unless (seq-every-p #'package-installed-p package-selected-packages)
  (package-refresh-contents)
  (package-install-selected-packages))

(add-hook 'clojure-mode-hook #'paredit-mode)
(defun indent-whole-buffer ()
  "Indent the whole buffer without moving point."
  (interactive)
  (save-excursion
    (save-restriction
      (widen)
      (indent-region (point-min) (point-max)))))
(with-eval-after-load 'clojure-mode
  (keymap-set clojure-mode-map "C-l" #'indent-whole-buffer))
(with-eval-after-load 'paredit
  (keymap-set paredit-mode-map "M-<up>" #'er/expand-region)
  (keymap-set paredit-mode-map "M-<down>" #'er/contract-region)
  (keymap-set paredit-mode-map "C-," #'paredit-forward-barf-sexp)
  (keymap-set paredit-mode-map "C-." #'paredit-forward-slurp-sexp))

(setq lsp-enable-snippet nil)
(add-hook 'tuareg-mode-hook #'lsp-deferred)

(add-to-list 'auto-mode-alist '("\\.cjs\\'" . js-mode))

(add-hook 'js-json-mode-hook
          (lambda ()
            (setq-local indent-tabs-mode nil
                        js-indent-level 2)))

(with-eval-after-load 'lsp-mode
  (keymap-set lsp-mode-map "C-l"
              (lambda ()
                (interactive)
                (if (derived-mode-p 'clojure-mode)
                    (indent-whole-buffer)
                  (lsp-format-buffer)))))

(keymap-global-set "M-/" #'complete-symbol)
(setq expand-region-fast-keys-enabled nil)
(defun selection-deactivate-on-motion (&rest _)
  "Make structural selection end on the next unshifted cursor motion."
  (unless (eq (car-safe transient-mark-mode) 'only)
    (setq-local transient-mark-mode (cons 'only transient-mark-mode))))
(with-eval-after-load 'expand-region
  (advice-add 'er/expand-region :after #'selection-deactivate-on-motion)
  (advice-add 'er/contract-region :after #'selection-deactivate-on-motion))
(keymap-global-set "M-<up>" #'er/expand-region)
(keymap-global-set "M-<down>" #'er/contract-region)
(keymap-global-set "C-o" #'project-find-file)
(keymap-global-set "C-x w" #'kill-current-buffer)
(with-eval-after-load 'treemacs
  (when treemacs-project-follow-mode
    (treemacs-project-follow-mode -1)))
(defun treemacs-startup-directory ()
  "Toggle Treemacs rooted at the directory where Emacs was started."
  (interactive)
  (require 'treemacs)
  (if (eq (treemacs-current-visibility) 'none)
      (let ((path (directory-file-name (file-truename startup-directory))))
        (treemacs--show-single-project path (abbreviate-file-name path)))
    (treemacs)))
(keymap-global-set "M-1" #'treemacs-startup-directory)
