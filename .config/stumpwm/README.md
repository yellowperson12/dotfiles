# StumpWM — Installation and Dependencies

A guide to reproducing the StumpWM configuration on Linux/X11 using Roswell, SBCL, and Quicklisp. Keep this file alongside your `.stumpwmrc` (or `init.lisp`).

## 1. Roswell, SBCL, and StumpWM

If the environment is already installed, simply verify the commands and proceed to the next section.

```bash
ros --version
ros list installed
command -v stumpwm
```

For a fresh installation, after installing Roswell:

```bash
ros setup
ros install sbcl
ros use sbcl
ros install stumpwm/stumpwm
```

If necessary, add the following to your shell startup file:

```bash
export PATH="$HOME/.roswell/bin:$PATH"
```

Verify the Lisp environment:

```bash
ros run
```

In the REPL:

```lisp
(lisp-implementation-type)
(lisp-implementation-version)
(find-package :ql)
(ql:quickload :stumpwm)
(quit)
```

## 2. stumpwm-contrib Modules

The `ttf-fonts` and `stumptray` modules are provided by the StumpWM extensions repository.

```bash
mkdir -p ~/.config/stumpwm

git clone https://github.com/stumpwm/stumpwm-contrib.git ~/.config/stumpwm/contrib
```

If the repository already exists, there is no need to clone it again. To update it whenever needed:

```bash
git -C ~/.config/stumpwm/contrib pull --ff-only
```

Verify the directories used by the configuration:

```bash
ls ~/.config/stumpwm/contrib/util/ttf-fonts
ls ~/.config/stumpwm/contrib/modeline/stumptray
```

## 3. Common Lisp Dependencies

### clx-truetype (TrueType fonts)

Install the library as a local Roswell project if it is not already installed:

```bash
mkdir -p ~/.roswell/local-projects

git clone https://github.com/lihebi/clx-truetype.git ~/.roswell/local-projects/clx-truetype
```

Do not clone the repository again if the directory already exists.

### xembed (system tray)

Open the Roswell REPL:

```bash
ros run
```

Load the dependencies:

```lisp
(asdf:clear-source-registry)
(ql:quickload '(:clx-truetype :xembed :alexandria))
(find-package :xft)
(find-package :xembed)
(quit)
```

Quicklisp should automatically resolve transitive dependencies. If they need to be loaded explicitly, the original tutorial lists the following:

```lisp
(ql:quickload '(:clx :zpb-ttf :cl-vectors :cl-paths-ttf
                :cl-aa :cl-fad :cl-store :trivial-features))
```

### Testing the Modules

```bash
ros run
```

```lisp
(ql:quickload '(:stumpwm :clx-truetype :xembed :alexandria))
(stumpwm:add-to-load-path "~/.config/stumpwm/contrib/util/ttf-fonts")
(stumpwm:add-to-load-path "~/.config/stumpwm/contrib/modeline/stumptray")
(stumpwm:load-module "ttf-fonts")
(stumpwm:load-module "stumptray")
(asdf:find-system :ttf-fonts)
(asdf:find-system :stumptray)
(quit)
```

If a module requires an active X11 session, verify that it works within StumpWM itself after reloading the configuration.

## 4. Font

| Property           | Value                                                      |
|-----------------------|------------------------------------------------------------|
| Family               | Inconsolata Nerd Font Mono                                 |
| Style                | Regular                                                    |
| Size               | 10                                                         |
| File on this machine | `/usr/share/fonts/TTF/InconsolataNerdFontMono-Regular.ttf` |

Verify the installation:

```bash
fc-list : family style file | grep -i 'Inconsolata Nerd Font Mono'
fc-match 'Inconsolata Nerd Font Mono:style=Regular'
```

If you install new fonts, update the font cache:

```bash
fc-cache -fv
```

Verify that `clx-truetype` can find the font:

```bash
ros run
```

```lisp
(ql:quickload :clx-truetype)
(pushnew "/usr/share/fonts/TTF/" xft:*font-dirs* :test #'equal)
(xft:cache-fonts)
(xft:get-font-subfamilies "Inconsolata Nerd Font Mono")
(quit)
```

The expected result includes `Regular`. If the font directory differs on another machine, also adjust `xft:*font-dirs*` in the StumpWM configuration.

## 5. Cursor Theme

Theme: `capitaine-cursors-light`.

Check the available theme directories:

```bash
ls ~/.icons/ ~/.local/share/icons/ /usr/share/icons/
```

Edit `~/.Xresources` and add:

```text
Xcursor.theme: capitaine-cursors-light
```

Optionally, set `Xcursor.size: 24` (or the size used in GTK).

Apply the resources to the X11 session:

```bash
xrdb -merge ~/.Xresources
XCURSOR_THEME=capitaine-cursors-light xsetroot -cursor_name left_ptr
xrdb -query | grep -i xcursor
```

Some already running applications may need to be restarted. Internal WM cursors may not follow the theme.

## 6. External Programs

These programs are not Lisp libraries. Install any missing programs using your distribution's package manager or each program's official installation method.

Check the executables required by the configuration:

```bash
for cmd in wmname dunst feh xsct pactl picom \
    xscreensaver xrdb xsetroot alacritty htop \
    zen-browser Telegram nvim qalc freetube pcmanfm \
    pgrep git fc-list fc-match fc-cache; do
    command -v "$cmd" >/dev/null || echo "Missing: $cmd"
done
```

Check the wallpaper script:

```bash
ls -l ~/.fehbg
```

If it exists but is not executable:

```bash
chmod +x ~/.fehbg
```

## 7. Applying the Configuration

After saving the configuration file, use the StumpWM command prompt:

**Ctrl + Ç → `;` → `loadrc` → Enter**

| Shortcut | Action |
| --- | --- |
| Super + M | Toggle the mode-line and system tray |
| Super + Shift + R | Reload the configuration (`loadrc`) |

If the mode-line is already visible when loading `stumptray`, toggle it off and back on. There is usually no need to exit the X11 session.

## 8. Troubleshooting

| Problem                           | Check / Solution                                                                                                                           |
|------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|
| `Component CLX-TRUETYPE not found` | Check the local project, clear the ASDF source registry, and rerun `(ql:quickload :clx-truetype)`.                                                         |
| `Component XEMBED not found`       | Run `(ql:quickload :xembed)` in the Roswell REPL.                                                                                            |
| `Package QL does not exist`        | Verify that StumpWM was launched in the Roswell Lisp environment with Quicklisp available.                                                        |
| `Package XFT does not exist`       | Verify that `clx-truetype` was loaded before evaluating expressions that use `xft:`.                                                                   |
| Font not found               | Check `fc-match`, `xft:*font-dirs*`, and `(xft:cache-fonts)`.                                                                                    |
| Module not found              | Check the paths to `ttf-fonts` and `stumptray` in the contrib repository.                                                                        |
| Missing tray icons         | Toggle the mode-line; check whether another tray is active and whether the application supports XEmbed. Some applications may need to be restarted. |
| Unexpected cursor                   | Check the theme, X11 resources, and root window cursor.                                                                                      |

## References

- [StumpWM](https://github.com/stumpwm/stumpwm)
- [StumpWM Contrib](https://github.com/stumpwm/stumpwm-contrib)
- [Roswell](https://github.com/roswell/roswell)
- [CLX TrueType](https://github.com/lihebi/clx-truetype)
- [Quicklisp](https://www.quicklisp.org/)

> This guide was extracted and reorganized from the previous instructions. The commands were not executed on your machine, and library versions were not pinned. Icon support in `stumptray` depends on application compatibility with XEmbed.
