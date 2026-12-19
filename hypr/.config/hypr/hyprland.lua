-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("hypr.games")

-- Load settings written by OmaControl (omacontrol:managed) if present.
-- It belongs above the toggles below: those turn the laptop
-- display off with a monitor rule, and a rule of ours read
-- afterwards would replace it and put the display back on.
pcall(require, "hypr.omacontrol")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- Ensure user binaries in ~/.local/bin take precedence over system omarchy binaries
hl.env("PATH", os.getenv("HOME") .. "/.local/bin:" .. (os.getenv("PATH") or ""))
-- Use grayscale distance-field text/icon antialiasing in Qt6 Quick (fixes red/blue subpixel fringing in HDR)
hl.env("QSG_DISTANCEFIELD_ANTIALIASING", "gray")


-- resolve-full-opacity (added by omarchy-resolve): Omarchy's default window
-- translucency is wrong for colour-critical work; keep DaVinci Resolve fully
-- opaque. Loaded after Omarchy defaults, so this rule wins.
o.window(".*[Rr]esolve.*", { opacity = "1 1" })

-- Keep Zotero running silently in a scratchpad workspace like a background
-- daemon so Zotero Connector and Attanger are always available.
o.window({ class = "^Zotero$" }, {
  workspace = "special:zotero silent",
})

-- Zotero's progress window (used by LGFetcher) keeps requesting focus after it
-- has been clicked once. Ignore its activation requests; it can still be
-- focused by clicking it directly. "maximize" is kept because a matching
-- suppress_event rule replaces the global one instead of merging with it.
o.window({ class = "^Zotero$", title = "^Progress$" }, {
  suppress_event = "maximize activate activatefocus",
})

-- Added by hyprmoncfg: its generated monitor rules load last, so nothing before this can override the applied layout.
do local path = os.getenv("HOME") .. "/.config/hypr/hyprmoncfg-monitors.lua"; local file = io.open(path, "r"); if file then file:close(); dofile(path) end end
