# Beyond Ludo: what is out there for our gaps (22 Dec 2026)

Round two of the research lane. It starts from what the four games could not do well in tonight's runs, then looks for
tools. Nothing was bought, signed up for or installed. This repo is public and two of the games are private, so theirs are
described in general terms.

## The short list

In order. One Google key covers items 1 and 5. Sign-up details are in [the checklist](#sign-up-checklist-for-alex) at the end.

| # | Adopt | Gap it closes | First experiment (about an hour) | What Alex sets up | Rough cost a month |
|---|---|---|---|---|---|
| 1 | **Gemini as a listener** | Nobody can hear any sound we make | **CONCURRENT.** Give it 20 clips without their names, 5 of them deliberately wrong for their moment. Alex marks the same 20. If it catches the wrong ones and mostly agrees with him, it becomes a gate in every audio pipeline | A Google AI key; allow `generativelanguage.googleapis.com` | Under $5 |
| 2 | **The ElevenLabs we already pay for** | The same, plus weak or repeated sound effects and loops | **CONCURRENT.** Remake the cannon and the gallop on the new sound model, and run every effect through the transcriber as a "what does this sound like?" check | Nothing | $0 more |
| 3 | **Bake3D** for 3D models: the tool Alex was trying to remember | Ludo's weaker models, and four poses that drift apart | **Ascendant.** One picture through Bake3D High and Ludo Hero, both slimmed to the game's size, shown at battle distance and close up | A Bake3D Pro plan for its API, or one $5 pack and Alex makes the model by hand | $29, in the months we make models |
| 4 | **A real graphics card by the minute** | Nobody sees motion at full speed; some checks fail only because the box is slow | **CONCURRENT.** Film 60 seconds of a war at 60 frames a second. Proof: the clip, and the renderer's name in the log is not `llvmpipe` | Free route first: attach your own PC to a session. Otherwise a Modal account and token | $0 to start: Modal includes $30 of use |
| 5 | **Nano Banana 3** (Google images) | One character drifting between poses; props and layers without alpha | **EO7.** One character sheet in, eight poses out on transparency, beside the same eight from Ludo | The key from item 1, with billing on | About $10 for 300 pictures |

**All five: roughly $15 a month, plus $29 in months when we make 3D models.** Next in line is **PATINA** for tiling textures (see
"Textures"), when Ascendant's interface work starts.

**Do now, whatever you decide:** `tools/elevenlabs/el.py` asks for sound effects without naming a model, so it gets the old
`eleven_text_to_sound_v2`. ElevenLabs says that model goes away on **1 March 2027**. Name `eleven_text_to_sound_v3`. I did not
change the code.

## Ludo against the best alternatives

### The tool Alex remembered: Bake3D

It is in Ascendant's repo: `tools/rig_lab/README.md`, commit `5ee3ce9` of 11 October (merged on 12 October) [read].

- **What happened.** On 8 October the unit models were remade from Alex's Grok pictures **using Ludo** (`78a0cd6`, 185 credits). On
  11 October Alex put one unit, the Living Iron knight, through Bake3D.
- **The verdict, in its own words:** *"Bake3D's model quality beat Ludo's by a wide margin, but its built-in animations
  didn't, so we wrote our own."* Our own gallop, strike, idle and fall were written as code on its 51-bone rig.
- **Why it stopped.** About 65 models would cost about $300. The note says to wait until the game is proven fun, and that until
  then "Ludo carries the pipeline".
- **The "61.0 cr"** is a different job: Ludo credits for models made from Codex's pictures on 22 October (`8fe3785`).

![](2026-12-22-beyond/bake3d_october.webp)
*The Bake3D knight in our own October test: horse and rider on one rig.*

**The comparison was not like for like.** Bake3D's knight was its High quality, with 150,000 triangles. The game's Ludo models are
the cheapest kind, asked for at 5,000 to 8,000 faces with small textures. Bake3D's would be slimmed to about 5,000 too, and
some of the lead may go with it. That is what the experiment is for.

### 3D models: Ludo loses on quality and on creatures, and wins on price

| | Ludo | **Bake3D** | Tripo | Meshy |
|---|---|---|---|---|
| Rigged character | $0.18 (Prop), $0.56 (Hero) | About $2.50 Standard, $3.10 High | About $0.50 | About $0.70 |
| Quality | Weaker, in Alex's eyes | **Better, in Alex's eyes** | Untried by us; near Meshy in reviews | Untried by us |
| Horses, creatures, odd bodies | General rig only; untested by us | **Plans a rig for any body; proven on our knight** | Several creature rigs | Four-legged, in the web app |
| Animation | 640 ready moves for people | From a description. Alex did not like it in October | Ready moves | 600 ready moves |
| Our own use so far | Every model in the games | One model | None | None |

- **Since October:** Bake3D's launch was announced on 6 October, just before Alex's test. I found no later release notes and **no independent
  review** [excerpt, third party]. Its API and assistant connection come with the Pro plan [excerpt].
- **My advice:** Bake3D for rulers, commanders, cavalry and creatures; Ludo for infantry, buildings and props. Buy the rig, skip
  its animations, and keep our own.
- A private game's study in October also listed Meshy, Tripo and Hunyuan3D as second sources. None was run.

### 2D animation from a drawing: no proven better tool

Where Ludo loses, from our own tests today: the cheap model flips weapons, fast moves smear, and turning an animation to
a new side failed. It costs 10 credits to hold a weapon properly.

| Rival | Why it is a candidate | Why I would not switch yet |
|---|---|---|
| **AutoSprite** | Built for one job: your character in, sprite sheets out. Has an API; $12 or $29 a month | Nothing seen on painted characters like ours; licence terms not found |
| **God Mode AI** | Animates uploaded art, with Spine files out | Prices conflict ($29 or $38 a month); no API that I could confirm |
| **PixelLab** | Posing by joints, 8 directions, an API | Made for pixel art, which none of our games uses |
| **Scenario** | Trains on your own style | $15 a month and up; no API on its free plan, and no character animation found |

**The better alternative is a different method:** rig once, then move the parts with our own code. That is Ludo's layer split for 2D
figures and a rigged model for 3D. It cannot flip a musket, and Ascendant's lab already proved it on the knight.

## How to read the claims

- **[tested]** I ran it today.
- **[read]** From a page or API I opened today.
- **[excerpt]** From a web search today that quoted the vendor's own page. I could not open the page itself.
- **[third party]** From a search result about the vendor by someone else.
- **[memory]** What I already knew; it may be out of date. The host names in the short list are from memory.

This session's network refuses nearly every vendor's site, so **most prices and all licence terms here are excerpts**. Check
the licence page before shipping anything made with a new tool.

## Our gaps, ranked by what they cost us

| # | Gap | What it cost tonight | Best answer |
|---|---|---|---|
| 1 | **Nobody can hear** | Three games put new sound on their branches, and their logs say no one has listened. Takes were picked by loudness, length and pitch. It all lands on Alex | Gemini, and the transcriber we have |
| 2 | **No graphics card** | About one frame a second in a CONCURRENT war. Motion, pacing and feel went unjudged; several checks failed only from slowness; test players met puzzles at 9-10 frames a second | A GPU by the minute, or Alex's PC |
| 3 | **Characters that hold together** | Faces that did not match the character in the scene, a paler sheet for one animation, missing run and fear animations, borrowed armour, invented weapons | Nano Banana 3 for stills; 3D models for many facings (Ludo) |
| 4 | **Fine errors in pictures** | A fist with two thumbs, invented lettering, the wrong century's cap. Each needs a careful second look | Already handled by looking at every take. A second model's opinion could help (item 1's key) |
| 5 | **Tileable textures and frames** | Floor lines that do not meet the hexes; Ascendant is about to need textures for three factions | PATINA. It will not fix lines spaced to the wrong grid: that is ours to set |
| 6 | **Queueing** | All games share one Ludo account: 2 jobs at a time. One of my own small tests took 14 minutes | Moving some stills and models elsewhere frees Ludo for animation |
| 7 | **Music and loops** | Repeats, and loops that need repair in post | ElevenLabs' loop mode, already in our plan |
| 8 | **Lip-sync** | Not blocked any more: Ludo does it from our own voice files | Ludo. Needs a listen (item 1) |
| 9 | **3D models and rigging** | A coat and a blade need new models; Ascendant's four poses a unit are four separate models that drift | Bake3D for the figures that matter, Ludo for the rest |
| 10 | **Automated players** | Working: strangers finish the games and find real faults. Slowness is what limits them | Item 4 |
| 11 | **Localization, trailers, store art** | Not started in the logs I read | Nothing to buy yet; see below |

## What we already pay for and under-use

**ElevenLabs** (Creator, $22 a month). 76,339 of 303,801 credits used, and the counter resets on 30 December [read]. Our
scripts call speech, dialogue, voice design, cloning, sound effects and transcription. Not used:

| Feature | What it gives us | Status |
|---|---|---|
| **Transcriber with sound tags** (`speech-to-text`, `tag_audio_events`) | Says what a sound effect sounds like. See the test below | [tested]; our script uses it for words only |
| **Sound model v3**, up to 30 s, with a loop switch | Newer effects and ambience | [read] in the API |
| **Music v2.5**: loop mode, a section-by-section plan, repainting one section, scoring a video | Loops without repair; music cut to a cutscene or trailer | [read] in the API |
| **Music finetunes** | New tracks in the style of our own | [read]; $1.50 each [excerpt] |
| **Forced alignment**, speech with timestamps | Exact word times for subtitles and mouth shapes | [read] |
| **Voice changer** | Alex acts a line; it comes out in the character's voice | [read] |
| **Dubbing v2.5** | Voiced lines in other languages, later | [read] |
| **Lipsync v1**, new on 21 Dec | Re-lips an existing video, $3.30 a minute | [read], price [excerpt]. Ludo is cheaper and starts from a still |

Two warnings:
- **Voice slots are over the limit: 31 used of 30** [read]. Free one before trying to add a voice.
- **Music has its own licence.** On Creator it may be used commercially except in film, TV, radio and "Studio Games". An indie
  game is allowed while that game has earned under $500,000 in its life and the developer under $1,000,000 a year; past that,
  there are 60 days to change plan [excerpt]. One ElevenLabs page also mentions a separate licence for advertising, so check
  before putting their music in a **trailer**.

**A test: can the transcriber hear our effects?** Eight of CONCURRENT's sounds. Their file names went along with the upload,
and it plainly did not use them:

| Sound | It heard | |
|---|---|---|
| Drum roll | drum roll | Right |
| Army cheering | cheering | Right |
| Horse neighing | horse neighing | Right |
| Musket volley | gunshots | Right |
| Surf on the shore | water splashing | Close |
| Far bugle | outro jingle | Heard music, not a bugle |
| **Big cannon** | **heavy footsteps** | Wrong |
| **Horse gallop** | **sound of car engine** | Wrong |

**Update, later the same day:** asked five times, it hears the gallop as a car engine every time, but the cannon as an explosion twice.
So only the gallop is a clear miss. Every effect has now been checked, with new takes to play against the old:
[the sounds page](2026-12-22-sounds/README.md).

Either it misheard, or those last two do not sound like what they should. **Alex can settle that in ten seconds**, by playing
`assets/audio/sfx/cannon_big.mp3` and `horse_gallop.wav`. It gives a name, never an opinion, so it can flag a wrong sound but
not a dull one. The usage counter did not move for the eight calls, though it may lag.

**Ludo:** see [the first report](2026-12-22-whats-new.md). Under-used: layer splitting, free normal maps, hex-angle views.

**Other keys here:** I found no other creative service connected.

## What is out there, gap by gap

**Listening.** Gemini's API takes WAV, MP3, OGG and FLAC, up to 9.5 hours in one request, at 32 tokens a second, and its docs
say it understands non-speech sounds such as birdsong and sirens [excerpt].
- Gemini 3.8 Flash is $0.75 per million input tokens, doubling to $1.50 on 1 January 2027 [excerpt and third party]. At that
  price an hour of audio is about $0.17 to send.
- On the paid tier Google says it does not use what we send to improve its products; on the free tier it does [excerpt]. **Use
  the paid tier**, above all for the private games.
- Published scores put Gemini and Qwen's audio models ahead of OpenAI's [third party]. None of them tests taste in game
  sound, which is why the first experiment compares it with Alex.

**A real graphics card.** Modal rents by the second: a T4 is about $0.59 an hour and the free Starter plan includes $30 of use a
month [excerpt].
- One developer reports that Vulkan reaches the card on Modal and draws off-screen, but showing a window on a virtual display
  fails [third party]. Godot normally wants a window, so **this may not work**. The hour's experiment is there to find out.
- Alex's own PC has the card, the speakers and Godot, and costs nothing. A session can ask to use a folder on it.

**Characters, alpha and layers.** Nano Banana 3 came out on 8 December. Google lists transparent backgrounds, better character
consistency, and splitting a picture into a filled-in background plus full-size transparent layers, up to about six [excerpt].
- $0.034 a picture at 1K, $0.05 at 2K; each layer is billed as a picture [excerpt]. Google's image page allows up to 14
  reference images, but I could not confirm that figure for this model.
- Ludo charges 0.5 credits a picture, about $0.018 at our top-up price, so this is for quality and queueing, not price.
- OpenAI's GPT Image 2.6 (4 November) takes 16 references and also does transparency [third party]. A fair second
  choice; I would not add both.

**Textures.** PATINA makes seamless materials with colour, normal, roughness, metal and height maps, up to 8K. A 1K material
with all five maps is $0.08 [excerpt]. It does not offer stretchable panel borders, and neither did any tool I found.
Generate the material, and build the border in Godot.

**Video and trailers.** Seedance 2.5 and Veo 3.1 are the usual top picks, at roughly $0.40 to $0.68 a second at 1080p [third
party]. Ludo's Griffin is about $0.07 a second. Worth it once, for a trailer's few best shots. Capture the game itself for the
rest, which needs item 4.

**Localization.** Claude can translate our text now, with a glossary and protected placeholders. A free checker for Godot's
translation files exists (`godot-localization-qa-guard`) [third party]. Wait until the words stop changing. A native reader
should still check it, above all for a children's game.

**Selling on Steam.** AI-made art, sound, voices and text that players see or hear must be disclosed on the store page; tools
used behind the scenes need not be, since January 2026 [third party]. All four games would need to disclose.

## Looked good, not worth it

- **Meshy, Tripo (3D):** good, and cheaper than Bake3D, but Bake3D has already won with Alex on our own art. Tripo is the one to
  try if Bake3D's price hurts.
- **ElevenLabs Lipsync:** needs a video to start from, and does not say it handles drawn faces. Ludo's version works from a still.
- **ElevenLabs' image and video API** (Veo, Seedance, GPT Image in one place): needs their Pro plan.
- **Suno, Udio:** no official public API that I could find, and their licences are still being fought over.
- **GitHub's GPU machines:** $0.052 a minute, but only for organisations on a Team or Enterprise plan.
- **Spine:** $69 to $379 once. Ludo's split already gives parts and pivots, which Godot's own skeleton can use.
- **Audiobox Aesthetics** (free audio scoring): rates polish, not whether a sound fits, and its model file is on a host we block.
- **Godot test servers** (several free ones exist now): our own probes and players already do this, and Ascendant carries one.

## Sign-up checklist for Alex

Most valuable first. **Only Alex should do these**: no session should hold his Google login. The addresses and host names are from
memory unless marked, so check the page is the real one before signing in. "Not found" means I looked and could not confirm it.

| | Go to | Free part | Google sign-in | Free part works from a cloud session? | Then give the director |
|---|---|---|---|---|---|
| 1 | **Gemini**: `aistudio.google.com/apikey` | Text and audio free within limits. **Not images**: those need billing on [excerpt]. Google may use free-tier material, so free is for the two public games only; turn billing on for the private ones | Yes, it is a Google account | **Yes** | A key for `generativelanguage.googleapis.com`, sent as `x-goog-api-key` |
| 2 | **Bake3D**: `bake3d.ai` | A demo and a check of your picture; **no free models**. $5 buys 80 credits, one High model with its rig, commercial use included. First month of Pro may show as half price [excerpt] | Not found | **No.** The API needs Pro, $29 a month. With a $5 pack, Alex makes the model in the browser and uploads the file | For Pro: a key from Account, API. I could not confirm the API's host name |
| 3 | **Modal**: `modal.com` | $30 of use every month [excerpt]. A graphics card needs a payment method on file, so set a budget | Not found | **Yes**, if its connection gets through our network, which is untested | A token (an id and a secret), and allow `api.modal.com` |
| 4 | **fal** (for PATINA): `fal.ai` | Some new accounts get credit; the amount is unconfirmed. A material costs $0.08 | **Yes** [excerpt] | **Yes**, once there is credit | A key for `fal.run` and `queue.fal.run`, sent as `Authorization: Key ...` |
| 5 | **AutoSprite**: `autosprite.io` | 15 credits, about three sheets [excerpt] | Not found | **No.** The API needs a paid plan: $12 or $29, pages disagree. Alex would try it in the browser | Nothing yet |
| 6 | **Tripo**: `tripo3d.ai` | 200 credits a month in the browser; commercial use restricted. Older pages promise free API credits, unconfirmed | Not found | Unconfirmed | A key, if the API credits are real |

**If you only have five minutes, do number 1.** It is free, the API works on the free tier, and it answers our biggest gap.

## What I could not reach

- **Refused by the network:** the sites of ElevenLabs, Google AI, OpenAI, fal, Modal, RunPod, Meshy, Tripo, Scenario, Black
  Forest Labs, Hugging Face, Steam and GitHub Docs. Bake3D's and the sprite tools' sites were not tried directly. Search excerpts stood in.
- **Reached:** ElevenLabs' API and our account, Ludo, GitHub, and the package indexes.
- **Not established:** PATINA's commercial terms; who owns Gemini's output, in Google's words; whether Godot runs on Modal; how
  good any new tool is on our art today. None was tried now, because each needs a key; Bake3D's October model is the exception.
- **Also not established:** whether Bake3D has improved since October, and AutoSprite's and God Mode's licences.

## Sources

Read or searched on 22 Dec 2026.

- Runs: CONCURRENT's [art](https://github.com/coterboat/concurrent/blob/claude/concurrent-finish-1222/docs/v210/cloud-run-1222-art.md)
  and [motion](https://github.com/coterboat/concurrent/blob/claude/concurrent-finish-1222/docs/v210/cloud-run-1222-motion.md) logs;
  Ascendant's model notes and 12-21 log; the art and play logs of the two private games.
- ElevenLabs: [API spec](https://api.elevenlabs.io/openapi.json), [music terms](https://elevenlabs.io/eleven-music-model-specific-terms),
  [API prices](https://elevenlabs.io/pricing/api), [changelog, 21 Dec](https://elevenlabs.io/docs/changelog/2026/12/21),
  [lipsync](https://elevenlabs.io/docs/overview/capabilities/lipsync).
- Google: [audio](https://ai.google.dev/gemini-api/docs/audio), [prices](https://ai.google.dev/gemini-api/docs/pricing),
  [terms](https://ai.google.dev/gemini-api/terms), [images](https://ai.google.dev/gemini-api/docs/image-generation),
  [Nano Banana 3](https://blog.google/innovation-and-ai/models-and-research/gemini-models/nano-banana-3/).
- GPU: [Modal prices](https://modal.com/pricing), [one developer's Modal notes](https://github.com/larvuz2/GPU-stream/pull/7),
  [GitHub runner prices](https://docs.github.com/en/billing/reference/actions-runner-pricing).
- Bake3D: [the October note](https://github.com/coterboat/ascendant/blob/main/tools/rig_lab/README.md), [its site](https://bake3d.ai/),
  [its text-to-3D page](https://bake3d.ai/text-to-3d), [launch notice](https://www.globenewswire.com/news-release/2026/10/06/3376125/0/en/bake3d-inc-introduces-ai-powered-3d-character-and-motion-engine-for-games-film-and-digital-content.html).
- Meshy and Tripo: [Meshy's free plan](https://help.meshy.ai/en/articles/15696428-what-is-included-on-the-free-plan),
  [Tripo's prices](https://www.tripo3d.ai/product-doc/studio/getting-started/pricing-credits).
- 2D animation: [AutoSprite](https://www.autosprite.io/docs/faq), [God Mode](https://www.godmodeai.co/plans),
  [PixelLab](https://pixellab.ai/pixellab-api), [Scenario](https://scenario.com/pricing).
- fal sign-in: [accounts](https://fal.ai/docs/documentation/setting-up/accounts-and-identity).
- Textures: [PATINA](https://fal.ai/models/fal-ai/patina/material). 3D: [Ludo's comparison](https://ludo.ai/compare/best-ai-3d-model-generators).
- Video: [OpenRouter](https://openrouter.ai/blog/insights/image-to-video-models-compared/),
  [Runway](https://dev.runway.com/learn/best-image-to-video-apis), [fal](https://fal.ai/learn/tools/best-image-to-video-apis-2026).
- Others: [GPT Image](https://docs.apiyi.com/en/api-capabilities/gpt-image-2/overview),
  [audio scores](https://benchlm.ai/voice-benchmarks/mmau-pro), [Gemini 3.8 Flash](https://www.eesel.ai/blog/gemini-3-8-flash),
  [Suno and others](https://apiframe.ai/blog/ai-music-api-pricing-2026), [Spine](https://esotericsoftware.com/spine-purchase),
  [Audiobox](https://pypi.org/project/audiobox-aesthetics/),
  [translation checker](https://pypi.org/project/godot-localization-qa-guard/),
  [Steam's AI form](https://www.pcgamer.com/software/ai/steam-updates-ai-disclosure-form-to-specify-that-its-focused-on-ai-generated-content-that-is-consumed-by-players-not-efficiency-tools-used-behind-the-scenes/).
