;;; early-init.el --- loaded before init.el and before any native compilation -*- lexical-binding: t; -*-

;; Native compilation on macOS 26+: libgccjit derives -mmacosx-version-min from the
;; Darwin kernel version (e.g. "18.0" on macOS 27), which Apple's clang rejects, so
;; every native compile fails with "error invoking gcc driver". Pass the real
;; macOS major version instead.
(when (and (eq system-type 'darwin)
           (fboundp 'native-comp-available-p)
           (native-comp-available-p))
  (let ((major (car (split-string
                     (string-trim (shell-command-to-string "/usr/bin/sw_vers -productVersion"))
                     "\\."))))
    (when (and major (string-match-p "\\`[0-9]+\\'" major))
      (setq native-comp-driver-options
            (list (format "-mmacosx-version-min=%s.0" major))))))

;;; early-init.el ends here
