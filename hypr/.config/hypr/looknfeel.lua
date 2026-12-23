-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 0,
--     gaps_out = 0,
--     border_size = 0,
--
--     -- Change to niri-like side-scrolling layout.
--     layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })

hl.config({
  cursor = {
    no_hardware_cursors = 1,
  },
  render = {
    -- Prevent blown-out / overexposed screenshots in HDR mode (cm = hdredid).
    keep_unmodified_copy = 0,
  },
})

-- Disable window transparency everywhere by default.
-- Omarchy applies `opacity = "0.985 0.96"` to every window in
-- default/hypr/windows.lua; this later rule overrides it, so windows are
-- fully opaque without having to toggle SUPER + BACKSPACE.
o.window(".*", { opacity = "1 1" })

-- >>> omaland managed block >>>
-- Written by Omaland. Safe to hand-edit: Omaland re-reads this block
-- every time it opens, and only ever rewrites what's between the fences.
hl.config({
  decoration = {
    rounding = 0,
    rounding_power = 2,
  },

  dwindle = {
    smart_split = false,
  },

  general = {
    float_gaps = 0,
    gaps_in = 0,
    gaps_out = 0,
    gaps_workspaces = 0,
    border_size = 0,
    layout = "dwindle",
  },
})
-- <<< omaland managed block <<<

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
