# Peripherals

The `peripherals` role is for the devices on this desk.

## The G502 X Plus

Solaar holds the mouse's colours, and the lights go dark when it exits, so it
starts with the session: from `autostart.lua` in Hyprland, from an XDG
autostart entry in Plasma. `~/.config/solaar/config.yaml` is seeded once from
`data/solaar-config.yaml`, then it's Solaar's.

The `g502` hook paints the strip from the palette's primary on the left to its
tertiary on the right, so a scheme switch recolours the mouse too. It edits
Solaar's config and restarts Solaar, because Solaar's CLI can't reach the mouse
over the cable. It changes nothing when the colours are already right.

- **Zones:** along the strip, left to right, they are 3 4 8 6 7 5. On the
  right, 2 sits above and 1 below.
- **Gamma 1.8 and 75% brightness:** an LED's channels are linear light, so a
  screen's hex values come out washed white without the gamma.

The button remaps live on the mouse, in an onboard profile. To load them once:

```sh
solaar profiles G502 data/g502-profile.yaml
```

Then pick Profile 1 under Onboard Profiles in Solaar.

On Plasma, OpenRGB fights Solaar for the mouse and leaves it dark. If OpenRGB
is installed, untick the Logitech devices in its settings, and don't run its
server at boot.

## The Fifine AM8T

Headphones plugged into the mic play through its own sound card. It reports
its headphone volume as 0 to +16 dB, but its 0 is silence, so PipeWire parks
the hardware there and the headphones go quiet. `51-fifine-am8t.conf` makes
WirePlumber use its 32 raw steps as a plain volume scale
(`api.alsa.ignore-dB`). It takes effect when WirePlumber restarts or the mic
is plugged in.

Its lighting can't be set from the computer: neither OpenRGB nor Fifine's own
app supports it. It's the RGB button on the mic.
