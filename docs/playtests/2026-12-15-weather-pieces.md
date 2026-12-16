# Meteor and snowball shattering

## What was checked

In local ThreeMaps FlightTest the test pilot equipped a Stubby Crayon and Pencil Launcher on the Cardboard Gunship. Switching maps retained both. The lab shortcut started an eruption without changing LabStart. Outside the lab it was hidden and its request did nothing.

Used controlled contacts on the live Play server. A Pencil test shot entered the combat loop beside an airborne meteor. Its original path stopped, six server pieces appeared and the client reported six clinker models. Both heavy classes qualified. A light pellet and an earlier obstacle did not break the meteor. A test snowball met two heavy shots on the same step. Only one shot was consumed. Its parent disappeared, exactly six chunks reached the client and none remained after expiry.

[The overlap checks](../../future/science-lab/HazardBurst.spec.luau) ran against a temporary copy of the plane in both rooms. Confirmed wall interception, same-team immunity, launch protection, self-damage, six hits against 274 HP, three against 120 HP, last-piece credit, assist preservation and intermission cleanup. No test contacts or scripts were saved in the place.

The full bot session had variable timing. A fixed 130 ms sample ran before the contact step, then the burst appeared. A solo recheck waited on the actual burst and passed. These tests used controlled positions. Human aim, mobile play, actual multiplayer and frame rates in a full lobby remain open.
