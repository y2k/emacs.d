;; -*- lexical-binding: t; -*-

(require 'cua-base)

(defun macos-clipboard-copy ()
  "Copy the active region to the kill ring and the macOS clipboard."
  (interactive)
  (unless (use-region-p)
    (user-error "No active region"))
  (let ((last-command nil)
        (interprogram-cut-function
         (lambda (text)
           (with-temp-buffer
             (let ((default-directory "/")
                   (coding-system-for-write 'utf-8-unix))
               (insert text)
               (unless (eq 0 (call-process-region
                              (point-min) (point-max) "/usr/bin/pbcopy"))
                 (user-error "Could not write to the macOS clipboard")))))))
    (call-interactively #'cua-copy-region)))

(defun macos-clipboard-paste ()
  "Paste text from the macOS clipboard, replacing the active region."
  (interactive)
  (let ((text (with-temp-buffer
                (let ((default-directory "/")
                      (coding-system-for-read 'utf-8-unix))
                  (unless (eq 0 (call-process "/usr/bin/pbpaste" nil t nil
                                              "-Prefer" "txt"))
                    (user-error "Could not read from the macOS clipboard"))
                  (buffer-string)))))
    (unless (string= text "")
      (atomic-change-group
        (when (use-region-p)
          (delete-region (region-beginning) (region-end)))
        (insert text)))))

;; CUA's timeout binding leaves C-c available as a prefix.
(define-key cua--cua-keys-keymap [(control c) timeout]
  '(menu-item "" macos-clipboard-copy
              :filter (lambda (command)
                        (if (display-graphic-p) #'copy-region-as-kill command))))
(keymap-set cua--cua-keys-keymap "C-v"
  '(menu-item "" macos-clipboard-paste
              :filter (lambda (command)
                        (if (display-graphic-p) #'yank command))))
