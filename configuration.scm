(use-modules
  (gnu)
  (gnu packages)
  (gnu packages wm)
  (gnu packages suckless)
  (gnu packages vim)
  (gnu packages linux)
  (gnu packages mc)
  (gnu packages shells)
  (gnu packages xdisorg)
  (gnu packages web-browsers)
  (srfi srfi-1)
  (nongnu services vpn)
  (nongnu packages linux))

(use-service-modules
  desktop
  networking
  sddm
  xorg
  dns
  pm)
(use-package-modules certs gnome)

(define %substitute-urls
  '("https://bordeaux.guix.gnu.org"
    "https://substitutes.nonguix.org"))

(define %powertop-service
  (simple-service 'powertop activation-service-type
                  #~(zero? (system* #$(file-append powertop "/sbin/powertop")
                                    "--auto-tune"))))
(operating-system
  (kernel linux)
  (kernel-arguments (append
                      (list "quiet"
                            "loglevel=0"
                            "modprobe.blacklist=btusb")
                      %default-kernel-arguments))
  (host-name "attarax")
  (timezone "Europe/Moscow")
  (locale "en_US.UTF-8")

  (keyboard-layout (keyboard-layout "us,ru" #:model "pc105" #:options '("ctrl:nocaps" "grp:alt_shift_toggle")))

  (bootloader (bootloader-configuration
                (bootloader grub-efi-bootloader)
                (targets (list "/boot/efi"))))

  (firmware (cons* iwlwifi-firmware
                   %base-firmware))

  (file-systems (cons* (file-system
                         (device "/dev/sda2")
                         (mount-point "/")
                         (type "ext4")
                         (flags '(no-atime)))
                       (file-system
                         (device "/dev/sda1")
                         (mount-point "/boot/efi")
                         (type "vfat"))
                       (file-system
                         (mount-point "/tmp")
                         (device "none")
                         (type "tmpfs")
                         (check? #f))
                       %base-file-systems))

  (users (cons (user-account
                 (name "piroflip")
                 (comment "Alexander")
                 (group "users")
                 (shell (file-append fish "/bin/fish"))
                 (supplementary-groups '("wheel" "netdev" "kvm"
                                         "audio" "video")))
               %base-user-accounts))

  ;; Add a bunch of window managers; we can choose one at
  ;; the log-in screen with F1.
  (packages (append (list
                      fish
                      ;; window managers
                      sway rofi
                      neovim mc
                      ;; terminal emulator
                      rxvt-unicode
                      ;; Browser
                      ;; qutebrowser
                      ;; for HTTPS access
                      nss-certs)
                    %base-packages))

  (services (cons* 
              (zerotier-one-service)
              (service tlp-service-type
                       (tlp-configuration
                         (tlp-default-mode "BAT")
                         (disk-idle-secs-on-ac 0)
                         (disk-idle-secs-on-bat 2)
                         (max-lost-work-secs-on-ac 15)
                         (max-lost-work-secs-on-bat 60)
                         (cpu-scaling-governor-on-ac '("performance"))
                         (cpu-scaling-governor-on-bat '("powersave"))
                         (sched-powersave-on-ac? #f)
                         (sched-powersave-on-bat? #t)
                         (energy-perf-policy-on-ac "performance")
                         (energy-perf-policy-on-bat "powersave")
                         (pcie-aspm-on-ac "performance")
                         (pcie-aspm-on-bat "powersupersave")
                         (usb-autosuspend? #t)
                         (sata-linkpwr-on-ac "max_performance")
                         (sata-linkpwr-on-bat "min_power")))
              (service sddm-service-type
                       (sddm-configuration
                         (display-server "wayland"))) 
              (service dnsmasq-service-type
                       (dnsmasq-configuration
                         (no-resolv? #t)
                         (query-servers-in-order? #t)
                         (servers '("192.168.0.1" "1.1.1.1"))))
              ;; %powertop-service
              (modify-services 
                (remove (lambda (service)
                          (member (service-kind service)
                                  (list modem-manager-service-type
                                        gdm-service-type)))
                        %desktop-services)
                (network-manager-service-type config =>
                                              (network-manager-configuration
                                                (inherit config)
                                                (dns "dnsmasq")))
                (guix-service-type
                  config => (guix-configuration
                              (inherit config)
                              (substitute-urls %substitute-urls)
                              (authorized-keys
                                (append (list (local-file "./signing-key.pub"))
                                        %default-authorized-guix-keys))))))))
