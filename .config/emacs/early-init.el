;;; early-init.el -*- lexical-binding: t; -*-

;; Prepare the initial frame without unnecessary resizing.
(setq frame-inhibit-implied-resize t)

;; Set frame parameters before GUI initialization.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars . nil) default-frame-alist)

;; Allow more allocation during startup, then restore the previous GC settings.
(let ((original-threshold gc-cons-threshold)
      (original-percentage gc-cons-percentage))
  (setq gc-cons-threshold (max original-threshold (* 64 1024 1024))
        gc-cons-percentage (max original-percentage 0.6))
  (add-hook 'after-init-hook
            (lambda ()
              (setq gc-cons-threshold original-threshold
                    gc-cons-percentage original-percentage))))

;; Keep automatic package activation and enable its precomputed cache.
(setq package-quickstart t)

;; Use the native compiler when this Emacs build supports it.
;; Package installation and JIT compilation may use extra CPU temporarily.
(defvar my/native-comp-available
  (and (fboundp 'native-comp-available-p)
       (native-comp-available-p))
  "Whether this Emacs build can compile Lisp to native code.")
(when my/native-comp-available
  (setq native-comp-jit-compilation t
        package-native-compile t))

(defun my/display-startup-time ()
  "Report initialization time, GC count and native compiler availability."
  (message "Emacs initialized in %s; GC: %d; native compilation: %s"
           (emacs-init-time) gcs-done
           (if my/native-comp-available "available" "unavailable")))

(add-hook 'emacs-startup-hook #'my/display-startup-time)
