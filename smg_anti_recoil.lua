-- SMG Anti-Recoil Script
-- Compatible with Logitech G Hub / G-Series Gaming Software
-- Compensates for vertical and horizontal recoil patterns

-- ─── Configuration ────────────────────────────────────────────────────────────

local config = {
    enabled        = true,   -- Toggle anti-recoil on/off
    fire_button    = 1,       -- 1 = left mouse button

    -- Recoil compensation (tune these to match your SMG)
    vertical_strength   = 4,  -- Pixels to pull down per step (positive = down)
    horizontal_strength = 0,  -- Pixels to correct horizontal drift (positive = right)

    -- Timing
    initial_delay_ms = 80,    -- Delay before compensation starts (ms)
    interval_ms      = 50,    -- How often to apply correction (ms)

    -- Ramp-up: gradually increase pull to feel more natural
    ramp_steps       = 5,     -- Number of steps to reach full strength
    ramp_factor      = 0.4,   -- Multiplier applied during ramp-up stages
}

-- ─── State ────────────────────────────────────────────────────────────────────

local firing        = false
local shot_count    = 0

-- ─── Helpers ──────────────────────────────────────────────────────────────────

local function clamp(val, lo, hi)
    if val < lo then return lo end
    if val > hi then return hi end
    return val
end

-- Returns the vertical pull for the current shot, ramping up from 0
local function get_vertical_pull()
    if shot_count <= config.ramp_steps then
        local t = shot_count / config.ramp_steps          -- 0..1
        return math.floor(config.vertical_strength * (config.ramp_factor + (1 - config.ramp_factor) * t))
    end
    return config.vertical_strength
end

-- ─── Main loop ────────────────────────────────────────────────────────────────

local function recoil_loop()
    Sleep(config.initial_delay_ms)

    while firing do
        shot_count = shot_count + 1

        local dy = get_vertical_pull()
        local dx = config.horizontal_strength

        if dy ~= 0 or dx ~= 0 then
            MoveMouseRelative(dx, dy)
        end

        Sleep(config.interval_ms)
    end
end

-- ─── Event handler ────────────────────────────────────────────────────────────

function OnEvent(event, arg)
    if not config.enabled then return end

    if event == "MOUSE_BUTTON_PRESSED" and arg == config.fire_button then
        if not firing then
            firing     = true
            shot_count = 0
            EnablePrimaryMouseButtonEvents(true)
            recoil_loop()
        end

    elseif event == "MOUSE_BUTTON_RELEASED" and arg == config.fire_button then
        firing     = false
        shot_count = 0

    -- Optional: press G9 (or any spare button) to toggle on/off at runtime
    elseif event == "MOUSE_BUTTON_PRESSED" and arg == 9 then
        config.enabled = not config.enabled
    end
end
