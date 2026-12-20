# Steam: how voice works is agreed, an Audio page comes with it, and a Friends page is needed

2026-12-20. I wrote out how voice would work in seven points. Alan: "for the most part, yeah, the voice, that's how I want it built."

## What Alan decided
- **Who hears whom, as proposed:** your squad always (in Free for All everyone hears everyone); your team in a team match; the whole room between rounds; you and the other pilot for 5 seconds
  after a fold; whoever folds you also hears the last seconds before it. The game asks once whether enemies may hear you; with a no, the two fold moments never happen to you.
- **Not "hold a key to talk" by itself.** "It should ask you how you want to do it": push to talk or open microphone. That replaces my point 6.
- **An Audio page in Settings**, "in every other kind of online game": which microphone, which headset, push to talk or not, a button that tests the microphone, how loud the microphone is,
  its sensitivity.
- **A Friends page:** "a whole friends tab where you can add people, you find in matches, you can talk to them via mic". How it works goes to him in words first, then a picture.
- **The online test belongs in the dev menu.** The second button on the desktop went unseen: it is Dev > Match > Online test with Max now.

## What I found out for it
- The microphone can be chosen inside the game. **The headset can't, with what Unity brings:** it always plays where Windows plays. It needs a small part of our own that speaks to Windows; at the
  least the voices can then go to the headset you pick.
- Steam's own friend window can be opened from a game, and Steam tells a game who is a friend and who was met lately. For the microphone Steam's page names no choice, level or
  sensitivity, so those are ours to make. Steam itself says: offer both, push to talk and always open.

## Affects
- [Steam online plan, Voice](../plan/STEAM-ONLINE-PLAN.md#voice)

All decisions: [decisions](README.md)
