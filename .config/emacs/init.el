;;; init.el -*- lexical-binding: t; -*-

;; Load the generated Lisp directly unless the Org source has changed.
(let ((org-file (locate-user-emacs-file "config.org"))
      (el-file (locate-user-emacs-file "config.el")))
  (unless (file-readable-p org-file)
    (error "Missing or unreadable configuration source: %s" org-file))
  (if (and (file-readable-p el-file)
           (not (file-newer-than-file-p org-file el-file)))
      ;; Load this exact source file, not a potentially stale .elc file.
      (load el-file nil 'nomessage t)
    (require 'org)
    (org-babel-load-file org-file)))

(put 'narrow-to-region 'disabled nil)
