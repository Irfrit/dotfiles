-- Extra autostart processes.
o.launch_on_start("protonvpn-app --start-minimized")
o.launch_on_start("zotero")

-- hyprsunset (night light) is NOT started here: the systemd user unit
-- hyprsunset.service is enabled and runs it at login (single instance).
