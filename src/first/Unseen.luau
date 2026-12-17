-- How see-through a picture is while it is only being kept ready. The engine throws away a picture nothing draws, so one
-- that must be there at once is drawn ahead of time; at 0.99 that showed as a ghost, in the dark or with several on top
-- of each other (Alan, 2026-12-17: "make sure it never happens again"; three times before it was hidden case by case).
-- Measured 2026-12-17: 60 pictures stacked on black at 0.99 reach brightness 55 of 255, at 0.9999 exactly 0, and they
-- load, stay loaded and show within a frame all the same. At 1 the engine never fetches them.
-- Every kept picture uses this number: tools/check_docs.py stops a commit with another one.
return 0.9999
