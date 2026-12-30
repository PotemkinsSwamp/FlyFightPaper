# Beginner rooms are open to other beginners, and they fight each other (2026-12-29; built 2026-12-30, not published)

**Decided by:** Alan.

> "I think a problem of it is they're also alone. So I think we should also allow people who are in beginner matches to face other beginners. The beginner matches should be open to other people in beginners."

**What changes**
- A beginner who comes alone joins a beginner room where another beginner is already flying; bots fill the empty seats, and are all there is when nobody else is there. This replaces "only friends share a beginner's room" ([2026-12-20](2026-12-20-matchmaking-mix.md)).
- **They face each other.** This changes the earlier plan of one team of beginners against the bots ([beginner wins plan](../plan/BEGINNER-WINS-PLAN.md), 5). Its reason still needs an answer: nobody may farm a newer player. Claude's proposal: up to 4 real people, beginners only, still out after 3 to 5 matches.

**How many, and who moves (Alan, later the same night):** at most 6 people in a beginner's room, all counted; whoever joins comes into the first one's room. When the first one is done with beginner matches, they go to a normal room and the others stay. This replaces Claude's proposal of 4.

**How it was built (2026-12-30):**
- The rooms keep a shared list of who is inside and who is on the way. A new beginner gets a seat in a room with fewer than 6, booked before the move so two arrivals can't both take the last one. Somebody who never arrives loses the seat after 40 seconds.
- **Which room (Claude's choice):** first one from their own country, since Roblox tells us no distance and a far room is a slow one; then the fullest. If the move into it fails, the second try opens a room of their own.
- Whoever is done with beginner matches leaves as the next match starts; the others stay, as before.
- **Checked:** by tests, and on Roblox's own shared list: eight people one after another filled a room to six and opened a second; eight in the same instant never overfilled one (four of them got rooms of their own).
- **Not checked: two real people in one beginner room.** Studio can't move players between servers and there is only one account, so the first real test is in the published game: look at the match records the same evening.

**What the numbers say** ([how they were counted](../playtests/2026-12-29-fun-but-nothing-to-come-back-for.md#the-second-look-people-not-prizes))
- 92% of new players had no other real person in their first match.
- Could they meet? On the evening of the new ad 95% started while another beginner's match was running; before the ad 47%.
- A real person in the room does nothing by itself. Having fought one seems to: so the room has to bring them together, not only seat them.

On the [roadmap](../plan/BETA-ROADMAP.md) as row 15. Back to [decisions](README.md)
