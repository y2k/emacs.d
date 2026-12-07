;; -*- lexical-binding: t; -*-

(defun sync-macos-theme ()
  "Match the theme to the macOS light or dark appearance."
  (let ((theme
         (with-temp-buffer
           (if (and (eq 0 (call-process "/usr/bin/defaults" nil '(t nil) nil
                                        "read" "-g" "AppleInterfaceStyle"))
                    (equal (string-trim (buffer-string)) "Dark"))
               'tango-dark
             'tango))))
    (unless (equal custom-enabled-themes (list theme))
      (mapc #'disable-theme custom-enabled-themes)
      (load-theme theme t))))

(defvar macos-theme-timer nil)
(when (timerp macos-theme-timer)
  (cancel-timer macos-theme-timer))
(if (eq system-type 'darwin)
    (progn
      (sync-macos-theme)
      (setq macos-theme-timer (run-at-time 5 5 #'sync-macos-theme)))
  (load-theme 'tango-dark t))
