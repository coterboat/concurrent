# v2.8.6 concepts: what the game could show next

Cloud run 1210, the assets lane. Five ideas the playtests point to, each with one concept picture (Ludo, 0.5 credits
each, made by `python3 tools/ludo/v28x_content.py --make --concepts`) and what it would take. **None of this is in the
game, and every one adds behaviour, so each is a question for the owner, not work.** The pictures are concept art for
the idea, not takes for review: a yes would mean prompting it again properly, with takes, through a batch.

## 1. The Road as a painted campaign map

![The Road as a painted map](concepts/road_map.webp)

**What the playtests say.** Round 6's Road player (`docs/playtests/1209-ledger.md`, L1) lost sight of the posting
once he was in the war (fixed in words by the round's plate). The chart itself is parchment with a dashed line and wax
seals (`game/ui/tour_road.gd`), and each station wears a borrowed order icon (audit row 7): little ties the war to
the place on the Road.
**The idea.** The chart becomes a painted map of one continent, the postings small painted places along a red road;
a won posting's place takes our colours.
**What it takes.** One painted map (16:9, 2 to 3 takes: 1.5 credits) with the ten stations' positions read off it,
and the far postings on a second sheet (the Globe's). `tour_road.gd` would draw the stations over the painting instead
of the parchment. Small code, one picture; the emblems of audit row 7 would sit on it.

## 2. A commander who ages with rank

![Three ages of one officer](concepts/aging_commander.webp)

**What the playtests say.** The rank is the ending's biggest news (J1: "the promotions were the war's biggest news and
he never saw them") but the face the player wears never changes, and the default face is a silhouette.
**The idea.** Each of the six faces in Setup gets three ages (Ensign to Captain, Major to Brigadier, General and
Marshal): the same face, older, the coat and epaulettes of the rank.
(The concept's three faces aren't quite one man: a text prompt can't hold a face across ages. Edits of one portrait
can, which is why the cost below is edits.)
**What it takes.** Image edits of each existing portrait (6 faces × 2 new ages × 2 takes × 0.5 = 12 credits) plus their
moods (triumphant, angry, defeated: 36 more edits, about 18 credits), and `leader_face.gd` choosing the age by
`Career.rank()`. The reaction loops (`*_win`, `*_lose`) would stay the young face's unless redone (about 12 credits a
loop).

## 3. The baton: a film when the Road is finished

![The baton presented](concepts/baton_ceremony.webp)

**What the playtests say.** The Road ends at posting X, "The Marshal's Baton", and the Marshal rank says "The baton.
There is nobody left to ask." Today the last posting won ends like any war.
**The idea.** A cutscene the first time the tenth posting is won: the baton presented, in the films' manner (no
speech; the advisor's line over it).
**What it takes.** One `createVideoFromReferences` shot with the war room and the advisor as references (5–8 s,
12.5–20 credits, a take or two), `cutscene.gd`'s kind `baton`, and the call in `game_over.gd` when
`Tour` says the Road is complete.

## 4. The record as a coat that fills with medals

![A coat of decorations](concepts/medal_coat.webp)

**What the playtests say.** Round 6's L4 put the Road and the trophies' reasons into "The record"; the decorations
themselves are 30 dark slots in a grid, "0 of 30" until the first is won (probe `v28l`'s record shot).
**The idea.** The decorations pinned on the player's coat, in rows, as they are won; the empty slots stay in the
ladder below. The rank's board (audit row 1) on its shoulder.
**What it takes.** One coat painting at the record's size (2 takes, 1 credit), the 30 medal pictures already made,
and `service_record.gd` laying out the won ones on the coat's breast in the order won. No new rule.

## 5. A painted vignette for each posting's dispatch

![A dispatch with its place painted](concepts/posting_vignette.webp)

**What the playtests say.** A posting's page shows its map as flat data colours (`tour_chart.gd`), the place's name
under it in italics. The briefing names a place the player has never seen painted.
**The idea.** Each posting's page opens on a small painting of its place (the Isthmus, the Ring, the pass at
Highford…), the data map kept below for the lands.
**What it takes.** 15 paintings (16:9, 2 takes each: 15 credits), and a picture slot on the page above the briefing
(`tour_screen.gd`, at 1440×900 the page is full: the picture would replace the map, or the map would fold away).

## For the owner

Which of these, if any? My order: **4 (the coat)**, then **1 (the painted Road)**, then 2, 5, 3. The coat and the
Road reuse what's made (30 medals, the emblems of audit row 7) and change one screen each; aging faces is the most
art (48+ edits) for a change a player sees only at a promotion; the baton film is a once-per-player moment.
