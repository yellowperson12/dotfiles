(in-package :stumpwm)

;;; ===== DEBUGGING =====

; (setf *debug-level* 3)
;
; (redirect-all-output
;  (merge-pathnames ".config/stumpwm/stumpwm.log"
;                   (user-homedir-pathname)))

;;; ===== X11 =====

(run-shell-command "xrdb -merge ~/.Xresources" t)
(run-shell-command "printf 'Xcursor.theme: capitaine-cursors-light\\n' | xrdb -merge" t)
(run-shell-command "XCURSOR_THEME=capitaine-cursors-light xsetroot -cursor_name left_ptr" t)
(run-shell-command "wmname LG3D")

;;; ===== AUTOSTART =====

(when *initializing*
  (run-shell-command "pgrep -u $(id -u) -x dunst || dunst")
  (run-shell-command "~/.fehbg")
  (run-shell-command "xsct 4500 0.8")
  (run-shell-command "pactl set-sink-volume @DEFAULT_SINK@ 100%")
  (run-shell-command "pgrep -u $(id -u) -x picom || picom")
  (run-shell-command "pgrep -u $(id -u) -x xscreensaver || xscreensaver --no-splash"))

;;; ===== MODULES =====

(ql:quickload :clx-truetype :silent t)
(add-to-load-path "~/.config/stumpwm/contrib/util/ttf-fonts")
(load-module "ttf-fonts")

(ql:quickload :xembed :silent t)
(add-to-load-path "~/.config/stumpwm/contrib/modeline/stumptray")
(load-module "stumptray")

;;; ===== APPEARANCE =====

(pushnew "/usr/share/fonts/TTF/" xft:*font-dirs* :test #'equal)
(xft:cache-fonts)

(set-font (make-instance 'xft:font
                         :family "Inconsolata Nerd Font Mono"
                         :subfamily "Regular"
                         :size 10
                         :antialias t))

(setf *window-border-style*    :thin
      *normal-border-width*    2
      *maxsize-border-width*   2
      *transient-border-width* 2)

(set-border-color "#2e3440")
(set-focus-color "#88c0d0")
(set-unfocus-color "#4c566a")
(set-bg-color "#2e3440")
(set-fg-color "#eceff4")

;;; ===== BEHAVIOR =====

(setf *mouse-focus-policy*     :click
      *float-window-modifier*  :super
      *new-frame-action*       :last-window
      *startup-message*        nil
      *ignore-wm-inc-hints*    t
      *message-window-gravity* :center
      *input-window-gravity*   :center)

;;; ===== MODE-LINE =====

(setf *mode-line-position*         :bottom
      *mode-line-background-color* "#2e3440"
      *mode-line-foreground-color* "#eceff4"
      *mode-line-border-color*     "#4c566a"
      *mode-line-border-width*     0
      *mode-line-pad-x*            8
      *mode-line-pad-y*            4
      *mode-line-timeout*          1
      *time-modeline-string*       "%d/%m/%Y %H:%M"
      *screen-mode-line-format*
      (list " [%n] %W " "^> %d  %T"))

;;; ===== SYSTEM TRAY =====

(setf stumptray:*tray-icon-spacing*     6
      stumptray:*tray-viwin-background* "#2e3440"
      stumptray:*tray-hiwin-background* "#2e3440")

(stumptray:remove-mode-line-hooks)
(stumptray:add-mode-line-hooks)

;;; ===== WINDOW RULES =====

(define-frame-preference nil
  (:float t nil :title "Picture-in-Picture")
  (:float t nil :title "Picture-in-picture"))

;;; ===== PREFIX =====

(set-prefix-key (kbd "C-ccedilla"))

;;; ===== KEYBINDINGS =====

(dolist (binding
         '(("s-ESC"   . "exec alacritty -e htop")
           ("s-F"     . "exec zen-browser")
           ("s-RET"   . "exec alacritty")
           ("s-T"     . "exec Telegram")
           ("s-V"     . "exec alacritty -e nvim")
           ("s-a"     . "exec alacritty -e qalc")
           ("s-f"     . "exec freetube")
           ("s-t"     . "exec pcmanfm")
           ("s-p"     . "toggle-always-on-top")
           ("s-b"     . "mode-line")
           ("s-R"     . "loadrc")))
  (define-key *top-map* (kbd (car binding)) (cdr binding)))

;;; ===== FINISH =====

(echo "Configuration loaded")

;;; ===== DOCUMENTATION =====
;;; See README.md for installation and dependency instructions.
