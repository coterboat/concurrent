## Illustrated rules, one idea per page. Works as a screen or as an in-game overlay.
extends Control

const Style := preload("res://game/core/style.gd")
const LivingPicture := preload("res://game/ui/living_picture.gd")
const Rules := preload("res://game/core/rules.gd")

var main: Control
var overlay := false
var start_page := 0
var _note: Control ## the posting's note, when there is one (its height comes off the page's room)
var posting_note := "" ## v2.8.6 (round 6, L1): in a posting war, its task and medals as they stand, above the rules
var page := 0
var pages: Array = [] ## v2.7: the pages this build has (pages_here)
## (probe v27s: every page, whatever the build holds, to see that each one fits)
static var every_page := false
## the end of "Cards and winning": true only when the ways to win are in the build (pages_here)
const WEATHER := "res://engine/weather.gd" ## (v2.8: the weather page's words, the engine's own: worded)
const COMBAT := "res://engine/combat.gd" ## (and the Charge's standing orders, by their names on the order card)
const OTHER_WAYS := "\n\nThat is a war for domination, the usual one. A table can choose another way to win on the setup screen, under Rules: the next two pages."
var _art: TextureRect
var _title: Label
var _body: Label
var _count: Label
var _prev: Button
var _next: Button
var _head: Control
var _nav: Control
const BODY_SIZE := 23

## title · painting · words · (v2.7) what the page is about, when the build may not have it: "victory"
## (the ways to win: rules.gd's `victory` rule), "weather" (v2.8: rules.gd's `weather` rule), "tour" or "record"
## (the title's doors: main.gd). A
## page about something that isn't in the build is left out of the book
const AssetHooks := preload("res://game/core/asset_hooks.gd")

const PAGES := [
	["The big idea", "howto_sealed",
	"Every commander writes their orders in secret, at the same time. Nobody moves first. When everyone has sealed their orders, they all happen at once.\n\nThat is the whole game: you are always guessing what everyone else is about to do."],
	["The round", "howto_sealed",
	"Every round has four phases, each announced as it begins:\n\n•  REINFORCEMENT PHASE — place your fresh recruits (and turn in cards).\n•  ORDERS PHASE — choose your attacks and surges, then seal them.\n•  THE BATTLES — everyone's orders happen at once: border clashes first, then the assaults, then every surge together, then the reckoning.\n•  REGROUP PHASE — march troops one land toward the front.\n\nIn hotseat games each commander places and orders in private, behind the cover screen."],
	["Recruits", "howto_cards",
	"Each round you get new armies: one for every three lands you hold (at least 3), a little extra for a big connected empire, and a bonus for every region you hold completely. With the levée (a Standard rule), a commander behind the leader in lands gets one more for every three lands behind, up to four.\n\nYou can place at most 1 + (the number of your own lands touching it) on any single land — so a lonely outpost can't become a fortress overnight. Anything you don't place is lost."],
	["Attack — and leave home", "howto_march",
	"To attack, pick one of your lands and send armies at a neighbouring land. Those armies LEAVE HOME the moment orders are sealed. They do not defend the land they left.\n\nEvery land keeps its garrison at home (the shield beside its number, see Digging in); everyone else may march. Attack one land from two of yours and they go as two fronts, not one army: the defenders hold both (see Battles).\n\nThe attack's card says what it costs before you seal: \"5 go · Wold keeps 1 at home\", in crimson when a rival could walk in, with how many he could bring."],
	["The walk-in", "howto_walkin",
	"While your armies are away, somebody else may attack the land you just emptied. If you left one army behind, one attacker might be all it takes.\n\nThis is the groan the game is built on. The faded ghost arrows on the map show where everyone marched last round.\n\nOPEN DOORS: while you write orders, a land your orders leave open shows a faint dashed arrow from the rival land that could bring the most against it, \"up to 7?\": what he could do, not what he will. The attack's card shows the column as two piles, GO and STAY. (Settings: On the map, Open doors.)\n\nTHE ADVISOR'S PLAN is drawn on the map before you take it: each attack numbered, the reason beside it, and any land it leaves open ringed. Use it or keep your own."],
	["Battles", "howto_clash",
	"Roll by roll (the usual way): each volley, both sides roll a die, multiply it by five and add the men in their firing line (at most five). The lower score loses one man; an even volley is fired again. Roll until one side is gone — or the attacker calls it off (next page). In your own battles you press ROLL.\n\nOne decisive roll (a setup option): armies plus one die, higher total wins, and the winner loses half the loser's size. It is quicker, and kinder to the bigger army.\n\nTwo lands attacking each other meet in the field first — a border clash. On the map their two arrows meet on the border, and when the dice land the winner's drives the loser's back and carries on to the land it marched on, with the men still standing.\n\nA melee: when two or more commanders storm the same land, they all fight at once. Every salvo each front fires its own volley, and the defenders' whole firing line answers every front, so a defender can lose a man on every front at once, or win them all. An even volley on a front is fired again, as in any assault. (Without the firing line, a setup option, the defenders split their strength across the fronts.)\n\nYour own columns from different lands are separate fronts too: storm a land from two sides and it's a melee, the defenders holding both. Your fronts never fight each other: whichever stand when the walls fall take the land together. A border clash is fought only by the column crossing that border."],
	["The dice", "howto_dice",
	"Every volley, each side throws a die. Its pips count five men apiece, and the men in its firing line are added on top: at most five fire at once (six behind a fortress's or a capital's walls). 4 pips and a full line make 20 + 5 = 25. The higher total wins the volley and the loser loses one man; an even volley is fired again. The sums are on a brass plate on the table's rail under every pair of dice, and the bar at the top shows your chance of winning from here.\n\nSo a big army doesn't win every volley: its extra men are its staying power, the men it can lose while the other side runs out. Ten against five still wins nineteen times in twenty, but two against one only four times in five, and seven against six is a slight favourite.\n\nYou can see it in the dice, too. A holdout throws whittled wood, a company throws old bone, a regiment ivory with its colours in the pips, a brigade lacquer with brass edges, and a grand army of thirty or more throws gold, with gem pips and the imperial star."],
	["Every man for himself", "howto_scramble",
	"When the defenders of a land fall and two or more invaders are still standing, or two armies march into the same empty land, the victors fight it out all at once: a scramble.\n\nEvery army duels every other each salvo, splitting its men among its foes in proportion to their size, so three armies throw three duels at a time. There is no retreat. The last army standing takes the land (and may surge on, if it was ordered to)."],
	["Press, reserves, or fall back", "howto_march",
	"An assault is fought in exchanges of three volleys. After each one, the attacker makes the call:\n\n•  PRESS ON — roll the next exchange.\n•  RESERVES — every soldier still at home who could march joins the fight (once per battle). Home keeps its last man, or just its dug-in defenders — but it is weaker if someone comes for it.\n•  FALL BACK — the survivors march home and the defender holds. If home has fallen, they fall back to your strongest land next to the battle; with nowhere to go, they're cut off and fight on.\n\nWatch your own battles and you make every call; storm a land from two sides and each column gets its own. Otherwise your officers follow the standing order on the attack: officer's judgment, to the last man, all in, or fall back if it turns. They judge your columns in a melee together, on the odds of all of them: they fall back together, or call up the reserves together. Border clashes and fights for the spoils have no calls — they're fought to the end."],
	["Surge", "howto_surge",
	"Order a surge like any march: drag from the land you're attacking to the next land beyond it (or press Surge onward on the attack's card). If you take the first land, the men who took it (from every direction) press on together into the second. Click the surge's arrow to choose how many: any number, up to all who survive but the one who stays.\n\nAll surges happen at once, after every other battle — THE SURGES stage of the battle report. Two surges running at each other's lands meet head-on in a border clash.\n\nA surge into a land you also attack directly is a second wave. It arrives after that assault: if the land has already fallen, its men march in to hold it; if it still stands, they storm what is left."],
	["The regroup phase", "howto_port",
	"After the battles, everyone marches troops between their own lands at the same time: drag from one of your lands onto a neighbour of yours. Each soldier moves one land and no further. Those who just arrived stay put, and dug-in defenders never leave.\n\nFeed the front, shore up a land that faces a big stack, or pull back from one that's lost. Then the next round begins."],
	["Digging in", "howto_dugin",
	"Every land keeps a garrison: the men on the shield beside its number. They never march. On a land with nobody dug in yet, the one man who must stay behind stands in the garrison, so the shield always shows who stays home and the big number shows exactly who can march. Where nobody can march, the shield stands on the token's face with the count in it.\n\nEvery round you keep a land, a fresh man joins its garrison, free, up to three (fewer on a land with few neighbours of yours; a fortress or a capital takes a fourth). Fresh conquests start with just the man who stays. The shield shows how deep they are: plain wood for the one man held back, then brass, steel and gold, and gold on crimson for a fortress's or a capital's four.\n\nBoth defend; the field army falls first and the garrison last."],
	["Capitals", "howto_capital",
	"Every commander keeps a capital, marked with a crown. When lands are claimed in turn, your first claim is your capital. After a random deal you choose yours at deployment: the advisor marks one with the crown, deep in your lands, and 'Make this our capital' on any other land of yours moves it. In a Capital war everyone chooses at deployment, however the lands came (its own page).\n\n•  It pays the treasury: 2 recruits every round you hold it.\n•  It is a fortress: its defenders fire a line of six, and one more man may dig in there.\n•  On maps with supply, the road home runs to your capital.\n\nIf it falls, the captor plunders it: half your cards (drawn by lot) and 3 fresh troops raised in the city on the spot. The court flees at once to the land deepest among your own, with its guard: one fresh troop, and the garrison there dug in to the full. In your next reinforcement phase you may move it anywhere you hold. (In a Capital war the court never flees: the crown stays where it fell.)"],
	["Fortune", "howto_fortune",
	"The dice keep no memory, but Fortune keeps a ledger. Every exchange of every fight you are in is weighed against the odds before it was thrown, and each time the dice have cost you about half a battle's worth, Fortune owes you a favour: ✦. A battle you fell back from counts too. Everyone starts the war with one and can hold three; the stars are beside every commander's name, and the next one fills with gold as the dice owe you.\n\nEvery fight counts toward the next favour: assaults, border clashes, melees, and the scramble for the spoils.\n\nSpend it in a battle you are watching. When an exchange goes badly for you (it ended the battle, or cost you two more men than it cost them), the call plate offers ✦ Fortune: throw it again (T), and says what it would win back: that exchange never happened, your fallen stand again, and the dice fly once more. When it would only win back a long shot, the plate says so; while the battle is still safely yours, it keeps your favour and doesn't ask. Once a battle for each commander, attacker or defender, and in a melee too, where the exchange is thrown again for everyone in it. Clashes and scrambles have no calls, so no rethrows there.\n\nWhen someone calls on Fortune against you, the exchange they threw away had gone your way: Fortune owes you for it, half what it was worth, toward your next favour.\n\nThe AI commanders earn and spend by the same rules. Your favours are only ever spent by you: skip the battle and they stay in your pocket."],
	["Cards and winning", "howto_cards",
	"On the bigger maps, capturing at least one land in a round earns a card (not while you hold five): infantry, cavalry or artillery, each naming a land. Open your hand with the Cards button (or C): three alike, or one of each, turn in for fresh troops: 4, then 6, 8, 10, then 5 more each time anyone turns a set in. Every card naming a land you hold also puts a free soldier there.\n\nTake a commander's last land and you seize their war chest: every card they held is yours. If their last lands fell to several of you in the same round, each victor throws a die and the cards are shared out in proportion to the throws.\n\nThe game ends after the last round: your score is your lands plus the bonus of each region you hold. Holding 80% of the map, or being the last one standing, wins at once.\n\nThat is a war for domination, the usual one. A table can choose another way to win on the setup screen, under Rules: the next two pages."],
	["Capital war", "howto_capital",
	"A war for the crowns, chosen on the setup screen under Rules.\n\n•  THE CROWNS ARE CHOSEN UNSEEN — your first claim is no capital here. At deployment every commander chooses one at once, sealed: the advisor marks yours with the crown, and 'Make this our capital' moves it. Every crown is shown when the deployment is sealed.\n•  THE CROWNS STAY PUT — a capital never flees. Take a rival's and it's yours: its walls, its two recruits a round, its crown. Its founder must come and take it back.\n•  THE CLAIM — hold more than half the crowns as a round ends (three at least, both in a duel) and you have made your claim. Everyone is told, and they have one round to take a crown back. Still holding them as the next round ends? The war is yours.\n•  THE LAST ROUND — if nobody's claim stands by then, the most crowns win it, and points break a tie.\n•  AT ONCE — whichever way to win you choose, taking four-fifths of the map, or being the last one standing, wins at once.\n\nSo every capital is a front. Strip yours bare to go after a rival's, and someone walks into it.", "victory"],
	["Secret orders", "howto_sealed",
	"A war of sealed instructions, chosen the same way. Before the first man is placed, every commander is dealt a sealed order, and sees only their own: hold so many lands; hold a named region and one more of your choosing; with three commanders or more, take a named rival's capital and hold it; on The Marches and The Ring, hold the strongholds; on The Thousand Isles, the harbours.\n\nComplete yours as a round ends and you have made your claim: your order is shown to the table, and they have one round to break it. Still complete as the next round ends? The war is yours. If two claims stand at once, the higher score takes it.\n\nThe last round leaves no round to wait: an order completed in it wins too, unless someone's claim has already stood its round. If nobody's order is done, points decide. And whichever way to win you choose, taking four-fifths of the map, or being the last one standing, wins at once.\n\nUntil you claim, nobody knows your order. Watch what the others reach for: a rival who pours men into a region he has no use for is showing you his.", "victory"],
	["Claiming the lands", "howto_draft",
	"A new war can deal the lands at random, or have the commanders claim them in turn (choose it on the setup screen, under Rules).\n\nClaimed in turn: every commander's die drops onto the map, and the highest throw chooses first (ties throw again). Then everyone claims one free land at a time, round the table, until each holds as many as the deal would give. Build a region, crowd a rival, or grab the choke points. Then everyone deploys as usual."],
	["Fortresses, passes and ports", "howto_fort",
	"Some maps give certain lands a standing character, marked with a small brass emblem on the land itself and spelled out on its card.\n\n•  FORTRESS — its defenders fire a line of six instead of five, and one more man than usual may dig in there. It only tells once the fort holds more than five: five men fire five wherever they stand. Garrison it properly and it is the hardest ground on the map.\n•  PASS — no more than six may storm it from any one land, however many you have there: a surge into it is six at most, and the reserves only top the column back up to six. A huge stack cannot simply roll through; come at it from two lands at once and you bring twelve.\n•  PORT — two of your own ports are joined by sea. Troops may march between them in the regroup phase, and supply runs along them. You cannot attack down a sea link: ships carry the baggage train, not the assault.\n\nOn the land in 3D (L) they stand as buildings: a star fort on a fortress, a blockhouse on a pass, a quay on a port's shore, and a palace flying its commander's colours where a capital stands."],
	["Supply", "howto_supply",
	"On some maps an army needs a road home.\n\nYour empire's main body — the lands joined to your capital (with no capital, the largest run of your own lands), by land borders or by your own ports — is IN SUPPLY. Any land of yours cut off from it is not: it pays no income and takes no recruits (a region you hold the whole of still pays its bonus). The map says CUT OFF across it.\n\nIt still fights. It still holds its ground, and its garrison still digs in. It simply feeds nobody until you join it up again.\n\nSo a conquest that reaches too far is worth nothing until the road behind it is yours, and cutting a neighbour's chain in the middle can strand half their empire without fighting for a single one of those lands."],
	## v2.8: the weather (the rules lane's engine/weather.gd and its help in rules.gd), in the book when the rule is
	["Weather", "howto_weather",
	"A table can turn the weather on. {how:weather}\n\nEach round one region has weather, and it is never a surprise: while you plan, you see this round's weather and the forecast for the next.\n\n•  {STORM} — over a region the sea lanes touch. {storm} It holds both ways: no attack, no surge and no regroup march goes over that water.\n•  {MUD} — in a region of lowland, forest, moor or coast. {mud} At most six men in a column from any one land, reserves and surges too.\n•  {SNOW} — on the mountains, in a war with surges. {snow} The first wave still attacks; it just can't push on.\n\nThe regroup phase comes after the round's battles, so it marches under the next round's sky: regroup by the forecast. Everywhere else the war goes on as it always does.",
	"weather"],
	## v2.8 (wave 2): the Charge (the rules lane's), in the book when the rule is
	["The Charge", "howto_charge",
	"A table can turn the Charge on. {how:charge}\n\nWith it on, an attacker can settle what is left of a battle in one throw with the bayonet. After each exchange of three volleys, the call plate offers the Charge beside Press on, Reserves and Fall back.\n\n•  WHO — the attacker only, in an assault by a single column (into a pass too). Never in a melee, a border clash, the spoils or a scramble, never into mud or snow, and not in a war of one-roll battles.\n•  THE THROW — each side adds its men to twice its die, every defender counting, the dug-in garrison too. Walls add a pip to the defenders. An even throw is thrown again.\n•  WHAT IT COSTS — the battle is over: the winner loses half as many men as the loser had, and keeps at least one. Fortune can't throw a charge again, but its luck still counts toward your next favour.\n•  THE STANDING ORDER “{stance:charge}” — {stance_help:charge} “{stance:bold}” charges too when it's the better chance, once its reserves are in; “{stance:judgment}” only when it's clearly better; “{stance:hold}” and “{stance:careful}” never do.",
	"charge"],
	["Reading the map", "howto_draft",
	"While you plan, the map says what it knows. Hover any land to read it in words.\n\n•  LAST ROUND'S COLUMNS stay on the map, faint. One that failed ends in a mark where it was stopped: a red ✕, thrown back; a pale chevron, fell back (it points the way they went); a broken banner, beaten in a scramble. One beaten in a border clash stops halfway, where the columns met.\n•  A SWORD PLATE on a land of yours: the most one enemy could bring against it next round, where that could clearly outnumber you: your capital, the two lands in most danger while you place recruits, the lands your orders march out of. Your capital rings crimson as soon as it could be outnumbered at all.\n•  ≤N on an enemy land that borders yours: the most it could hold once its commander places recruits. Hover any other enemy land to see its ceiling too.
•  AN AMBER RING (maps with supply): this land holds the road home for others. Lose it and they're cut off."],
	["Reading a token", "howto_dugin",
	"Every land wears a token in its commander's colours.\n\n•  ON A TOKEN: the big number is who can march; the small one on the shield is the garrison, dug in. Together they are everyone there. A gold +N square: recruits you are placing there this round. A dashed +N: men marching in during the regroup.\n•  +N BY A REGION'S NAME: what holding every land of it pays each round. THE PIPS beside it: one per land, in its holder's colour. A pulsing ring marks the last land someone needs.\n•  THE LAND IN 3D (L, or the 3D chip): hills, woods, rivers and a village in every land; in the report the columns march. Everything above reads the same; L puts the chart back.\n•  THE ROSTER: what each commander raises next round (+N)."],
	## v2.9g: the Gazette (game/core/gazette.gd, game/ui/gazette_page.gd); v2.10: the war's own (war_gazette.gd)
	["The Gazette", "howto_walkin",
	"After a round with a big moment, the round's report opens under a front page: The Gazette Extraordinary, its headline the round's biggest news, and two lines of what happened.\n\n•  ALWAYS NEWS — a claim to the war made or broken, and a commander put out of it.\n•  NEWS WHEN IT'S YOURS — a capital taken, a walk-in, a battle won or a land held against the odds, a region taken whole from a rival, a storm between two commanders. These print when a commander at the table is in them, and not in the round after another page.\n\nOne page a round at most; a quiet round prints none. It prints only what the report tells everyone, never anyone's orders. It stays two seconds; a click or any key puts it away sooner. Turn it off in Settings (The Gazette after a big round).\n\nWhen the war is over the paper prints it whole: Read the Gazette, on the ending."],
	["The Marshal's Road", "howto_pass",
	"Between wars there is the Road, on the title: ten postings, each a war with a task of its own, from a first command against Captain Oren to Varek, Ysolde and Imre at one table. Your advisor's dispatch says what each one asks.\n\n•  THREE MEDALS — bronze is for doing what a posting asks; silver and gold ask more on top. The best you have earned is kept, and you can go back for a better one.\n•  TWO STAND OPEN — win a posting and the next seal on the Road breaks. Two are always open, so a posting that beats you can wait.\n•  THE BATON — win all ten and the marshal's baton is yours.\n•  THE FAR POSTINGS — win five and a second leg of five opens, farther afield.\n\nA posting is saved and picked up like any other war, from Continue on the title.", "tour"],
	["The service record", "victory",
	"Every war you see through to its end is kept in your service record, on the title, won or lost.\n\n•  RANK — a war seen through earns merit; a win earns more for every rival beaten, and more for a harder one, and decorations and the Road's medals add to it. Merit buys rank, from Ensign to General. The last, Marshal, asks for 70 merit and the Marshal's Road walked to its end.\n•  DECORATIONS — for feats worth telling someone about: walk into three undefended lands in one war, win a battle at worse than one chance in four, take your capital back. The places still empty in the case say what they ask.\n•  THE COMMANDERS — your score against each of the six. Beat one and you take a trophy off them.\n\nA war two people play at one table is kept as the table's, and earns no one's honours.", "record"],
]


var _behind: TextureRect


func _ready() -> void:
	add_to_group("veil") ## v2.8.1 (F13): faces' words stay under it (leader_face.gd veiled)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.05, 0.97 if overlay else 1.0)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)
	_behind = TextureRect.new() ## v2.10: the page's own picture again, large and nearly dark, where the screen was flat black
	_behind.name = "Behind"
	_behind.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_behind.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_behind.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_behind.modulate = Color(0.17, 0.17, 0.2)
	_behind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_behind.visible = not overlay ## (opened over a war, the war's own table is behind it)
	add_child(_behind)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 48)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	m.add_child(v)
	var head := HBoxContainer.new()
	head.add_child(Style.label("How to Play", 44, Style.CREAM, "display"))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	if not overlay:
		head.add_child(Style.button("Play the Tutorial", func():
			main.new_war(func(): ## v2.5: asks first when a war is saved
				Settings.set_value("seen_tutorial", true) ## v1.14: as the title's button does (it kept offering it)
				main.start_tutorial(), true), 0))
	head.add_child(Style.button("Close" if overlay else "Back", func(): _close(), 140))
	v.add_child(head)
	if posting_note != "":
		var note := PanelContainer.new()
		note.name = "PostingNote"
		note.add_theme_stylebox_override("panel", Style.flat(Color(0.05, 0.07, 0.11, 0.95), Color(Style.GOLD, 0.5), 1, 8, 12))
		var nl := Style.label(posting_note, 15, Style.CREAM, "body")
		nl.name = "Words"
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(400, 0)
		note.add_child(nl)
		v.add_child(note)
		_note = note
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 30)
	v.add_child(row)
	_art = TextureRect.new()
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_art.size_flags_stretch_ratio = 1.1
	row.add_child(_art)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_theme_constant_override("separation", 14)
	row.add_child(tv)
	_title = Style.label("", 38, Style.GOLD, "display")
	tv.add_child(_title)
	_body = Style.label("", BODY_SIZE, Style.CREAM)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(460, 0)
	tv.add_child(_body)
	_head = head
	var nav := HBoxContainer.new()
	_nav = nav
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 20)
	v.add_child(nav)
	pages = PAGES if every_page else pages_here(main)
	_prev = Style.button("◀  Previous", func(): _go(-1), 200)
	nav.add_child(_prev)
	_count = Style.label("", 20, Style.MUTED)
	nav.add_child(_count)
	_next = Style.button("Next  ▶", func(): _go(1), 200)
	nav.add_child(_next)
	page = place_of(start_page)
	_show()
	resized.connect(_fit)


static func pages_here(host: Node = null) -> Array:
	## v2.7: the book as this build has it. The ways to win are in it when rules.gd offers them, and the
	## Road and the record when the title has their doors (in a war, How to Play has no main: it looks
	## for the screens' files where main.gd does)
	var out: Array = []
	var ways: bool = _here("victory", host)
	for pg in PAGES:
		if (pg as Array).size() >= 4 and not _here(str(pg[3]), host):
			continue
		if not ways and str(pg[2]).contains(OTHER_WAYS):
			out.append([pg[0], pg[1], str(pg[2]).replace(OTHER_WAYS, "")])
		else:
			out.append(pg)
	return out


static func worded(text: String) -> String:
	## v2.8: a page's words with the weather's names and effects in the engine's own words (engine/weather.gd
	## Weather.word, Weather.rule_text), so the page says what the table says: {STORM} is the name, {storm} the
	## effect in a line
	if not text.contains("{"):
		return text
	var w: Script = load(WEATHER) if ResourceLoader.exists(WEATHER) else null
	for k in ["storm", "mud", "snow"]:
		var nm: String = str(w.call("word", k)) if w != null else k.capitalize()
		var effect: String = str(w.call("rule_text", k)) if w != null else ""
		text = text.replace("{%s}" % k.to_upper(), nm.to_upper()).replace("{%s}" % k, effect)
	for id in ["weather", "charge"]:
		text = text.replace("{how:%s}" % id, how_words(id))
	## the standing orders by the engine's own names and words (engine/combat.gd: the order card's)
	var c: Script = load(COMBAT) if ResourceLoader.exists(COMBAT) and text.contains("stance") else null
	for st in ["charge", "bold", "judgment", "hold", "careful"]:
		var nm: String = str(c.call("stance_name", st)) if c != null else st.capitalize()
		text = text.replace("{STANCE:%s}" % st, nm.to_upper()).replace("{stance:%s}" % st, nm)
		text = text.replace("{stance_help:%s}" % st, str(c.call("stance_help", st)) if c != null else "")
	return text


static func how_words(id: String) -> String:
	## how a table turns a rule on, from rules.gd itself: the Custom card's row and its choice, and any preset that
	## has it on ("…or choose Foul Weather. Every other preset leaves it at Fair skies.")
	var r: Dictionary = Rules.rule(id)
	if r.is_empty() or (r["choices"] as Array).size() < 2:
		return ""
	var on_value: Variant = r["choices"][1][0]
	var carry: Array = []
	for pk in Rules.PRESET_ORDER:
		if (Rules.PRESETS[pk] as Dictionary).get(id) == on_value:
			carry.append(str(Rules.PRESET_NAMES.get(pk, pk)).get_slice("—", 0).strip_edges())
	var said := "On the setup screen, under Rules, choose Customize… and set %s to %s" % [r["name"], r["choices"][1][1]]
	if carry.is_empty():
		return said + ". Every preset leaves it at %s." % r["choices"][0][1]
	return said + ", or choose %s. Every other preset leaves it at %s." % [" or ".join(carry), r["choices"][0][1]]


static func _here(what: String, host: Node) -> bool:
	match what:
		"victory":
			return not Rules.rule("victory").is_empty()
		"weather":
			return not Rules.rule("weather").is_empty()
		"charge":
			return not Rules.rule("charge").is_empty()
		"tour":
			return host.has_tour() if host != null and host.has_method("has_tour") else ResourceLoader.exists("res://game/ui/tour_screen.gd")
		"record":
			return host.has_record() if host != null and host.has_method("has_record") else ResourceLoader.exists("res://game/ui/service_record.gd")
	return true


func place_of(i: int) -> int:
	## `start_page` counts the whole book (PAGES), as it always has; a page this build leaves out opens on
	## the next one it has
	i = clampi(i, 0, PAGES.size() - 1)
	for j in range(i, PAGES.size()):
		for k in pages.size():
			if str(pages[k][0]) == str(PAGES[j][0]):
				return k
	return pages.size() - 1


static func page_of(title: String, host: Node = null) -> int:
	## a page's place in the book as this build has it (-1 when it isn't there)
	var book: Array = pages_here(host)
	for i in book.size():
		if str(book[i][0]) == title:
			return i
	return -1


## v2.10: the pages that wore another page's picture, and the name of their own (assets/art/howto_<name>.webp,
## batch v210_howto); one that isn't in the build wears the picture named in PAGES, as it did
const OWN_ART := {"The round": "round", "Recruits": "muster", "Press, reserves, or fall back": "press", "The regroup phase": "regroup",
	"Capital war": "capital_war", "Secret orders": "secret_orders", "Reading the map": "reading", "The Marshal's Road": "road", "The service record": "record"}


static func picture(title: String, today: String) -> String:
	return AssetHooks.howto(str(OWN_ART[title]), today) if OWN_ART.has(title) else today


func _go(d: int) -> void:
	if page + d >= pages.size():
		_close()
		return
	page = clampi(page + d, 0, pages.size() - 1)
	Audio.sfx("pass", -6.0)
	_show()


func _show() -> void:
	var p: Array = pages[page]
	_title.text = p[0]
	_art.texture = Style.tex("res://assets/art/%s.webp" % picture(str(p[0]), str(p[1])))
	_behind.texture = _art.texture
	if _art.texture != null:
		LivingPicture.over(_art, _art.texture.resource_path) ## v2.11: the pages with smoke and candles stir
	_body.text = worded(str(p[2]))
	_count.text = "%d / %d" % [page + 1, pages.size()]
	_prev.disabled = page == 0
	_next.text = "Done" if page == pages.size() - 1 else "Next  ▶"
	_fit()


func _fit() -> void:
	## v2.3: a page too long for the screen shrinks its words (23 down to 16) rather than run off the
	## foot of it. "Reading the map" lost its last lines under the edge at 1440×900 (Windows' fonts set
	## a little taller than the Mac's). Measured once the column has its width, so hidden until then.
	if _body == null or not is_inside_tree():
		return
	_body.modulate.a = 0.0
	_body.add_theme_font_size_override("font_size", BODY_SIZE)
	await get_tree().process_frame
	if not is_instance_valid(_body):
		return
	var room: float = get_viewport_rect().size.y - 96.0 - _head.get_combined_minimum_size().y - _nav.get_combined_minimum_size().y \
		- 32.0 - _title.get_combined_minimum_size().y - 14.0 - (_note.get_combined_minimum_size().y + 16.0 if _note != null else 0.0)
	var fs: int = BODY_SIZE
	while fs > 16 and body_height() > room:
		fs -= 1
		_body.add_theme_font_size_override("font_size", fs)
	_body.modulate.a = 1.0


func body_height() -> float:
	## the page's words as wrapped in the column now
	var n: int = _body.get_line_count()
	return n * _body.get_line_height() + maxi(0, n - 1) * _body.get_theme_constant("line_spacing")


func _close() -> void:
	if overlay:
		queue_free()
	else:
		main.show_title()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_RIGHT:
			_go(1)
		elif event.keycode == KEY_LEFT:
			_go(-1)
		elif event.keycode == KEY_ESCAPE:
			_close()
		else:
			return
		get_viewport().set_input_as_handled()
