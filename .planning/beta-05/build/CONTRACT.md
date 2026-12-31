# How a 0.5 mode's rules file is written (every helper reads this first)

A mode's rules are ONE pure Luau module in `src/shared/`, like `src/shared/DuelRules.luau` (read it: same style, same terseness). Pure: no services, no Instances, no
`os.clock`, no `math.random`; the clock (`now`, seconds) and a `Random` come in from outside. The server file that flies it is written later by the main session.
Rules and numbers: `docs/plan/COME-BACK-TOMORROW-PLAN.md`, the section your task names. **The plan's numbers are settled: use them exactly.** Something the plan leaves
open: take the simplest version, put `-- ponytail: ...` beside it, and list it in your report. Never invent an extra mechanic.

## Shape
```lua
local Rules = {}; Rules.__index = Rules
Rules.NUMBERS = table.freeze({ ... })        -- every tuning number, on top, each with a short comment
function Rules.new(options) end              -- { now = seconds, random = Random, ids = {id...}, teams = {[id] = "red" | "blue"} or nil }
function Rules:enter(id, team, now) end      -- joins late (or a bot takes a seat)
function Rules:leave(id, now) end            -- gone for good
function Rules:down(victim, killer, now, position, ram) end -- killer nil = crashed alone; position Vector3; ram true if by ramming
function Rules:tick(now, planes) end         -- ten times a second; planes[id] = { position = Vector3, last = Vector3, flying = bool, health = 0..1 }, last = the place at the tick before
function Rules:take() end                    -- the events since the last take(), in order, as { kind = "...", id = ..., ... }; clears them
function Rules:points() end                  -- { [id] = whole number }: each player's own points
function Rules:standing() end                -- ids, best first; ties broken the way the plan says, else by who got there first
function Rules:result() end                  -- nil while it runs; then { reason = "...", winner = id or nil, team = "red" | "blue" | nil }
function Rules:snapshot(now) end             -- small plain table (numbers, strings, booleans, arrays) with what the screens need; it goes over the network
```
Leave out a function that means nothing in your mode. Extra functions are fine; name them in the report. An `id` is a string. A player is never told apart from a bot unless
your task says so. Nothing may error when an id is unknown or has left.

## Style
- Tabs. `local Config` style as in DuelRules. A header comment: what it is, the plan link, that it is pure. Short comments, only where the why isn't obvious. Plain English.
- Smallest thing that works. No options nobody asked for, no class hierarchies, no logging.

## Tests
One file `tests/unit/<Module>.spec.luau`, same form as `tests/unit/DuelRules.spec.luau`. Test names are sentences saying the rule. Cover: every number that decides points or the
winner, a tie, somebody leaving at a bad moment, joining late, and the plan's own worked examples where it has some. No sleeping; pass `now` in.
**Do not run the test runner** (it is shared, the main session runs all specs together). Do run `python tools/check_code.py` from `D:/FlyFightPaper`: 0 NEW for your files.

## Don't
Touch any file your task doesn't name. No commits, no Studio, no config changes, no docs. Don't start other agents.

## Report back (short)
Files, the public functions and events with their fields, anything the plan left open and what you chose. No code in the report.
