-- Clipper script for mpv in lua
-- Usage:
--     'c' = Start clip
--     'v' = End clip
--     'b' = Render clip

local mp = require "mp"

Clip_start = nil
Clip_end = nil

mp.add_key_binding("c", "set-start", function()
    Clip_start = mp.get_property_number("time-pos");
    mp.osd_message("Clip start: "..Clip_start)
end)

mp.add_key_binding("v", "set-end", function()
    Clip_end = mp.get_property_number("time-pos");
    mp.osd_message("Clip end: "..Clip_end)
end)

mp.add_key_binding("b", "make-clip", function()
    local filename = mp.get_property("filename")
    local extension = filename:match("%.([^%.]+)$")

    mp.osd_message("Saving clip...")

    if Clip_start > Clip_end then
        mp.osd_message("Error: Clip start should be before Clip end")
        return
    end

    local result = mp.command_native({
        name = "subprocess",
        args = {
            "ffmpeg",
            "-i", filename,
            "-ss", tostring(Clip_start),
            "-t", tostring(Clip_end - Clip_start),
            "-c", "copy",
            "clip_" .. os.date("%Y-%m-%d_%H-%M-%S") .. "." .. extension
        },
        capture_stdout = true,
        capture_stderr = true,
    })

    mp.osd_message("Clip saved!")

    if result.status ~= 0 then
        mp.osd_message("FFmpeg failed: " .. tostring(result.status))
    end
end)
