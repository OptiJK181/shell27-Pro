-- >>> MacInPro27 (módulo diario) >>>
-- Reemplaza al módulo shell27-custom sin tocar hyprland.lua.
-- MacInPro27-daily on copia este archivo sobre shell27-custom.lua;
-- off devuelve el original desde shell27-custom.lua.macinpro27-backup.
local home = os.getenv("HOME") or ""
local qs = "qs -c MacInPro27 ipc call "

hl.on("hyprland.start", function()
    -- Lock de siempre, compartido; no se reescribe. Sin awww: el fondo elegido no se mueve.
    hl.exec_cmd("sh " .. home .. "/.config/quickshell/shell27-lock/enable-sleep-lock.sh")
    hl.exec_cmd(home .. "/.local/bin/macinpro27-ctl on")
end)

-- Atajos principales
hl.bind("SUPER + E",          hl.dsp.exec_cmd("thunar"))
hl.bind("SUPER + SHIFT + E",  hl.dsp.exec_cmd("echo 'macinpro27 vivo' >/tmp/macinpro27-echo.txt"))
hl.bind("SUPER + G",          hl.dsp.exec_cmd(qs .. "gaming toggle"))
hl.bind("SUPER + B",          hl.dsp.exec_cmd("helium-browser"))
hl.bind("SUPER + ALT + B",    hl.dsp.exec_cmd(qs .. "bar toggle"))
hl.bind("SUPER + ALT + G",    hl.dsp.exec_cmd(home .. "/.local/bin/goldberg toggle"))

hl.bind("SUPER + Z",          hl.dsp.exec_cmd(qs .. "settings toggle"))
hl.bind("SUPER + SHIFT + B",  hl.dsp.exec_cmd(qs .. "dock toggle"))
hl.bind("SUPER + V",          hl.dsp.exec_cmd(qs .. "spotlight clipboard"))
hl.bind("SUPER + period",     hl.dsp.exec_cmd(qs .. "spotlight emoji"))
hl.bind("SUPER + Space",      hl.dsp.exec_cmd(qs .. "spotlight toggle"))
hl.bind("ALT + TAB",          hl.dsp.exec_cmd(qs .. "switcher next"))
hl.bind("SUPER + W",          hl.dsp.exec_cmd(qs .. "wallpapers toggle"))
hl.bind("CTRL + ALT + W",     hl.dsp.exec_cmd(qs .. "wallpapers toggle"))
hl.bind("PRINT",              hl.dsp.exec_cmd(qs .. "screenshot region"))

-- Siri: Type-to-Siri, sin wake word ni mic continuo
hl.bind("SUPER + F5",         hl.dsp.exec_cmd(qs .. "siri toggle_type"))
hl.bind("SUPER + SHIFT + F5", hl.dsp.exec_cmd(qs .. "screenshot visual"))

-- Teclas de hardware: el shell muestra el OSD; si falla, los comandos de siempre.
local function hw(action, fallback)
    return "sh -c '" .. qs .. "hardware " .. action .. " >/dev/null 2>&1 || " .. fallback .. "'"
end
local hwkeys = {
    { "XF86AudioRaiseVolume",  hw("volumeUp",       "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),   true  },
    { "XF86AudioLowerVolume",  hw("volumeDown",     "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        true  },
    { "XF86AudioMute",         hw("mute",           "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       false },
    { "XF86AudioMicMute",      hw("micMute",        "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     false },
    { "XF86MonBrightnessUp",   hw("brightnessUp",   "brightnessctl -q -c backlight set 5%+ 2>/dev/null || ddcutil setvcp 10 + 5"),                      true  },
    { "XF86MonBrightnessDown", hw("brightnessDown", "brightnessctl -q -n1 -c backlight set 5%- 2>/dev/null || ddcutil setvcp 10 - 5"),                  true  },
    { "XF86KbdBrightnessUp",   "brightnessctl -q -d '*kbd_backlight*' set 10%+",                         true  },
    { "XF86KbdBrightnessDown", "brightnessctl -q -d '*kbd_backlight*' set 10%-",                         true  },
    { "XF86AudioPlay",         "playerctl play-pause",                                                   false },
    { "XF86AudioPause",        "playerctl pause",                                                        false },
    { "XF86AudioNext",         "playerctl next",                                                         false },
    { "XF86AudioPrev",         "playerctl previous",                                                     false },
}
for _, k in ipairs(hwkeys) do
    pcall(hl.unbind, k[1])
    hl.bind(k[1], hl.dsp.exec_cmd(k[2]), { locked = true, repeating = k[3] })
end

hl.bind("SUPER + L", hl.dsp.exec_cmd("sh " .. home .. "/.config/quickshell/shell27-lock/lock-via-ipc.sh"))
-- <<< MacInPro27 <<<
