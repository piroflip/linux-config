;; This "home-environment" file can be passed to 'guix home reconfigure'
;; to reproduce the content of your profile.  This is "symbolic": it only
;; specifies package names.  To reproduce the exact same profile, you also
;; need to capture the channels being used, as returned by "guix describe".
;; See the "Replicating Guix" section in the manual.

(use-modules
  (gnu home)
  (gnu packages)
  (gnu services)
  (guix gexp)
  (gnu home services)
  (gnu home services shells))

(home-environment
  (packages
    (map (compose list specification->package+output)
         (list "tigervnc-client"
               "libreoffice"
               "sshfs"
               "xxd"
               "neofetch"
               "ranger"
               "nnn"
               "ungoogled-chromium"
               "gcc"
               "neovim"
               "zerotier"
               "mplayer"
               "gdb"
               "curl"
               "pcsc-lite"
               "patchelf"
               "binutils"
               "elfutils"
               "libtree"
               "font-terminus:otb"
               "pulseaudio"
               "wine64"
               "font-awesome"
               "acpi"
               "autoconf"
               "python"
               "waybar"
               "brightnessctl"
               "bpytop"
               "sway"
               "openssh"
               "tree-sitter"
               "setxkbmap"
               "htop"
               "font-terminus"
               "git"
               "alsa-utils"
               "feh"
               "make"
               "foot"
               "tlpui"
               "rofi"
               "dmenu"
               "xfontsel"
               "xrdb"
               "sxhkd"
               "powertop"
               "fish"
               "links"
               "tmux")))
  (services
    (list (simple-service 'home-fish-service-extension
                   home-fish-service-type
                   (home-fish-extension
                    (config
                     (list
                      (plain-file
                       "random-name"
                       "set fish_greeting")))))
          (simple-service 'useful-env-vars-service
                          home-environment-variables-service-type
                          `(("LESSHISTFILE" . "$XDG_CACHE_HOME/.lesshst")
                            ("MPLAYER_HOME" . "$XDG_CONFIG_HOME/mplayer")
                            ("XAUTHORITY" . "$XDG_RUNTIME_DIR/Xauthority")
                            ("TERM" . "xterm-256color")
                            ("EDITOR" . "nvim")))
          (simple-service 'sway-config
                          home-xdg-configuration-files-service-type  
                          (list `("sway/config"
                                  ,(local-file "config/sway/config"))))
          (simple-service 'sway-config
                          home-xdg-configuration-files-service-type  
                          (list `("waybar/config"
                                  ,(local-file "config/waybar/config"))))
          (simple-service 'sway-config
                          home-xdg-configuration-files-service-type  
                          (list `("waybar/style.css"
                                  ,(local-file "config/waybar/style.css"))))
          (simple-service 'polybar-config
                          home-xdg-configuration-files-service-type  
                          (list `("polybar/config"
                                  ,(local-file "config/polybar/config"))))
          (simple-service 'mc-config
                          home-xdg-configuration-files-service-type  
                          (list `("mc/ini"
                                  ,(local-file "config/mc/ini"))))
          (simple-service 'sxhkd-config
                          home-xdg-configuration-files-service-type  
                          (list `("sxhkd/sxhkdrc"
                                  ,(local-file "config/sxhkd/sxhkdrc"))))
          (simple-service 'tmux-config
                          home-xdg-configuration-files-service-type 
                          (list `("tmux/tmux.conf"
                                  ,(local-file "config/tmux/tmux.conf"))))
          (simple-service 'foot-config
                          home-xdg-configuration-files-service-type 
                          (list `("foot/foot.ini"
                                  ,(local-file "config/foot/foot.ini"))))
          (simple-service 'bspwm-config
                          home-xdg-configuration-files-service-type  
                          (list `("bspwm/bspwmrc"
                                  ,(local-file "config/bspwm/bspwmrc"
                                  #:recursive? #t))))
          )))
