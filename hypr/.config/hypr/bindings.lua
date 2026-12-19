-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- Rebound defaults (unbind first, then bind new application):
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Gemini", { webapp = "https://gemini.google.com/" })

hl.unbind("SUPER + SHIFT + W")
o.bind("SUPER + SHIFT + W", "Typora", { launch = "typora --enable-wayland-ime" })

hl.unbind("SUPER + SHIFT + SLASH")

-- Additional custom application bindings:
-- o.bind("SUPER + D", "WebCord", { launch = "legcord" })
o.bind("SUPER + SHIFT + T", "Teams", { launch = "teams-for-linux" })
o.bind("SUPER + D", "Discord", { launch = "yapfast" })
o.bind("SUPER + SHIFT + Z", "Zotero", "zotero-toggle")
hl.unbind("SUPER + ESCAPE")
o.bind("SUPER + ESCAPE", "System menu", "omarchy-menu toggle system")
o.bind("SUPER + CTRL + ALT + S", "Spaces settings", "omarchy-shell tornikegomareli.spaces toggle")

-- Use Strata instead of the default file manager for Omarchy's file-manager shortcuts.
hl.unbind("SUPER + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", { launch = "strata" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", "uwsm-app -- strata \"$(omarchy-cmd-terminal-cwd)\"")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
	o.bind_hold(
		"F9",
		"Start dictation (push-to-talk)",
		"omarchy-dictation start",
		"Stop dictation (push-to-talk)",
		"omarchy-dictation stop"
	)
end
