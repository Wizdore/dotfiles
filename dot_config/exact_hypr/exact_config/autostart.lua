-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("noctalia")
    -- Handle the closed lid ourselves: suspend after 2 minutes without an external display
    hl.exec_cmd("systemd-inhibit --what=handle-lid-switch --mode=block --who=lid-suspend --why='Suspends after 2 minutes without a display' ~/.config/hypr/scripts/lid-suspend.sh")
end)
