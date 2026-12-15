# Weather changes and the schoolyard turn

Alan reported a pause followed by a sudden color change. The classroom also needed its own [freeze and thaw](../decisions/2026-12-15-weather-shift.md). Checked in the [existing three-map trial](../../future/science-lab/README.md#three-map-rehearsal) through the Studio project connection with one player and eleven bots.

## What changed in the picture

- The real ceiling vent fills the shot. Snow and mist obscure the classroom. The snow-covered city appears as the gust passes. The reverse shot moves past the bell tower as roof caps and street snow recede. Compared the vent, whiteout, snowy roofs, wet roofs and cleared streets at full Studio viewport size.
- The normal classroom and lab used the same indoor exposure, brightness and color grade. Compared the exact same turn from each room. The lab lawn came through the playground, the classroom's north wing stood behind the lab and the sky could revert to the indoor image during the flight. Matched the visible lawn, facades, sky, glass and lighting. Checked in both directions.
- Used Maps to change rooms with the normal match running. Checked pilots, desks, weather ownership, temporary camera cleanup and restoration of sky and sunlight on arrival. No additional place made.

## Timing

The original camera waited at the turn and skipped ahead after a frame of about 1.4 seconds. The local test now loads both rooms up front, spreads the move across the outdoor shot and limits the distance advanced on a slow frame. The bank can still hitch. The trial does not establish network or mobile performance. Check multiple clients, memory and the shipping streaming settings before integration.

The last six consecutive trips passed server and client checks, including readiness of both static map groups. The longest frame was 0.08 seconds freezing and 0.09 seconds thawing. The four lab runs had worst frames of 0.28, 0.30, 0.34 and 0.49 seconds. No stationary camera sample on those four runs. The two most expensive frames still come close together at the physical map switch. The transition needs more performance work before release. The matched frames are in FlightTest/SnowStudy/WeatherShift.html outside the checkout.
