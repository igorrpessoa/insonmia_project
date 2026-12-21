extends RefCounted
## Generates IDs, the employee database and each day's visitor queue.
## Everything comes from a RandomNumberGenerator (which has a seed), so a game can be reproduced.
## Used by GameState through preload.

const GAME_DATA := preload("res://scripts/data/game_data.gd")
## Letters without I, O and Q, so they are not confused with 1, 0 and O.
const ID_LETTERS := "ABCDEFGHJKLMNPRSTUVWXYZ"
const ID_DIGITS := "0123456789"
## A color must be at least this far from the original to count as a visibly different hair color.
const MIN_HAIR_COLOR_DISTANCE := 0.35

# --- IDs: 1 letter + 3 digits + 2 letters (e.g. K482QX) ----------------------------
static func random_letter(rng: RandomNumberGenerator) -> String:
	return ID_LETTERS[rng.randi_range(0, ID_LETTERS.length() - 1)]

static func random_digit(rng: RandomNumberGenerator) -> String:
	return ID_DIGITS[rng.randi_range(0, 9)]

static func generate_id(rng: RandomNumberGenerator) -> String:
	return random_letter(rng) + random_digit(rng) + random_digit(rng) + random_digit(rng) \
		+ random_letter(rng) + random_letter(rng)

static func is_valid_id_format(id: String) -> bool:
	if id.length() != 6:
		return false
	for position in 6:
		var character := id[position]
		var is_digit := ID_DIGITS.contains(character)
		var is_letter := character >= "A" and character <= "Z"
		var is_digit_position := position >= 1 and position <= 3
		if is_digit_position and not is_digit:
			return false
		if not is_digit_position and not is_letter:
			return false
	return true

## A person only has an ID card (and a database record) if all three identity fields exist.
## Everyone else just talks to the player.
static func has_identity(person: Dictionary) -> bool:
	return person.has("job_title") and person.has("birth_date") and person.has("photo")

## Copies the base people and gives each one with an identity a unique random ID.
static func generate_people(rng: RandomNumberGenerator) -> Array:
	var people: Array = []
	var used_ids: Array = []
	for base_person in GAME_DATA.PEOPLE:
		var person: Dictionary = (base_person as Dictionary).duplicate(true)
		if has_identity(person):
			var id := generate_id(rng)
			while used_ids.has(id):
				id = generate_id(rng)
			used_ids.append(id)
			person["id"] = id
		person["roster_index"] = people.size()  # order in game_data.gd; breaks ties between fixed positions
		people.append(person)
	return people

# --- Dates -------------------------------------------------------------------------
static func is_leap_year(year: int) -> bool:
	return (year % 4 == 0 and year % 100 != 0) or year % 400 == 0

## Checks a "DD/MM/YYYY" string against the real calendar.
static func is_valid_date(text: String) -> bool:
	var parts := text.split("/")
	if parts.size() != 3 or not (parts[0].is_valid_int() and parts[1].is_valid_int() and parts[2].is_valid_int()):
		return false
	var day := int(parts[0])
	var month := int(parts[1])
	var year := int(parts[2])
	if year < 1 or month < 1 or month > 12 or day < 1:
		return false
	var days_in_month := [31, 29 if is_leap_year(year) else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	return day <= int(days_in_month[month - 1])

## A date that does not exist (31/04, 30/02, 29/02 in a common year, month 13...).
static func generate_impossible_date(rng: RandomNumberGenerator, birth_date: String) -> String:
	var day := int(birth_date.get_slice("/", 0))
	var month := int(birth_date.get_slice("/", 1))
	var year := int(birth_date.get_slice("/", 2))
	var candidates: Array = []
	for short_month in [4, 6, 9, 11]:
		candidates.append("31/%02d/%04d" % [short_month, year])
	candidates.append("30/02/%04d" % year)
	candidates.append("31/02/%04d" % year)
	candidates.append("29/02/%04d" % year)  # only survives the filter below in a common year
	candidates.append("%02d/13/%04d" % [day, year])
	candidates.append("32/%02d/%04d" % [month, year])
	candidates = candidates.filter(func(candidate: String) -> bool: return not is_valid_date(candidate))
	return candidates[rng.randi_range(0, candidates.size() - 1)]

# --- Flaws (what makes an ID incorrect) --------------------------------------------
## 70%: swaps a single character (format stays valid). 30%: breaks the format.
static func mutate_id(rng: RandomNumberGenerator, id: String) -> String:
	var break_format := rng.randf() < 0.3
	var mutated := id
	while mutated == id:
		var position := rng.randi_range(0, 5)
		var is_digit_position := position >= 1 and position <= 3
		var replacement: String
		if break_format:
			replacement = random_letter(rng) if is_digit_position else random_digit(rng)
		else:
			replacement = random_digit(rng) if is_digit_position else random_letter(rng)
		mutated = id.substr(0, position) + replacement + id.substr(position + 1)
	return mutated

static func mutate_job_title(rng: RandomNumberGenerator, job_title: String) -> String:
	var candidates: Array = (GAME_DATA.JOB_TITLES as Array).filter(func(title: String) -> bool: return title != job_title)
	return candidates[rng.randi_range(0, candidates.size() - 1)]

static func color_distance(hex_a: String, hex_b: String) -> float:
	var color_a := Color(hex_a)
	var color_b := Color(hex_b)
	return Vector3(color_a.r - color_b.r, color_a.g - color_b.g, color_a.b - color_b.b).length()

## Swaps the hair color for a very different one. A bald person always gets hair (or the change
## would not show). Hair style also changes half of the time.
static func mutate_photo(rng: RandomNumberGenerator, photo: Dictionary) -> Dictionary:
	var mutated := photo.duplicate(true)
	var original_hair: String = photo["hair"]
	var colors: Array = (GAME_DATA.HAIR_COLORS as Array).filter(
		func(color: String) -> bool: return color_distance(color, original_hair) > MIN_HAIR_COLOR_DISTANCE)
	mutated["hair"] = colors[rng.randi_range(0, colors.size() - 1)]
	var original_style: int = photo["style"]
	if original_style == 2 or rng.randf() < 0.5:
		var styles: Array = [0, 1, 2].filter(func(style: int) -> bool: return style != original_style)
		mutated["style"] = styles[rng.randi_range(0, styles.size() - 1)]
	return mutated

# --- Daily queue ---------------------------------------------------------------------
static func shuffle(rng: RandomNumberGenerator, items: Array) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap = items[i]
		items[i] = items[j]
		items[j] = swap

static func pick_random(rng: RandomNumberGenerator, items: Array) -> String:
	return items[rng.randi_range(0, items.size() - 1)]

## Decides, right at the start of the day: who shows up, who should be let in, what is wrong
## with each forged ID and in which order they arrive.
## Who shows up: the regulars, everyone with a line for this day ("day_N" in "lines"), and
## RANDOM_VISITORS_MIN..MAX random people from the rest of the roster.
static func generate_day(rng: RandomNumberGenerator, people: Array, day: int) -> Array:
	var always_today: Array = people.filter(func(person: Dictionary) -> bool:
		return person.get("regular", false) or (person.get("can_visit", true) and not line_for_day(person, day).is_empty()))
	var pool: Array = people.filter(func(person: Dictionary) -> bool:
		return person.get("can_visit", true) and not always_today.has(person))
	shuffle(rng, pool)
	var random_count := rng.randi_range(GAME_DATA.RANDOM_VISITORS_MIN, GAME_DATA.RANDOM_VISITORS_MAX)
	var chosen: Array = always_today + pool.slice(0, mini(random_count, pool.size()))

	# Threats must always be denied; everyone else with an ID card is a coin flip.
	var should_enter: Array = []
	var flippable_indices: Array = []
	for i in chosen.size():
		var person: Dictionary = chosen[i]
		if not has_identity(person) or person.get("threat", false):
			should_enter.append(false)
		else:
			should_enter.append(rng.randf() < GAME_DATA.ENTRY_CHANCE)
			flippable_indices.append(i)
	_ensure_both_outcomes(rng, chosen, should_enter, flippable_indices)

	var queue: Array = []
	for i in chosen.size():
		queue.append(_create_visitor(rng, chosen[i], should_enter[i], day))
	shuffle(rng, queue)
	_apply_fixed_positions(queue)
	return queue

## Where this person must stand in the queue on the given day (1 = first, 3 = third...),
## or 0 if they have no fixed position that day. In game_data.gd it is a map {day: position}.
static func fixed_position_for_day(person: Dictionary, day: int) -> int:
	var positions: Dictionary = person.get("queue_position", {})
	var position := int(positions.get(day, 0))
	if position < 0:
		push_warning("%s: queue_position for day %d must be 1 or more (got %d); ignoring it" % [person["name"], day, position])
		return 0
	return position

## Puts the people with a fixed position for the day in their spots; everyone else keeps the
## (shuffled) order and fills the remaining spots.
## - A position past the end of the queue means "last".
## - If two people want the same spot, the one listed first in game_data.gd keeps it and the
##   other takes the nearest free spot after it (or before it, if there is none after).
static func _apply_fixed_positions(queue: Array) -> void:
	var count := queue.size()
	var pinned: Array = queue.filter(func(visitor: Dictionary) -> bool: return visitor["queue_position"] > 0)
	var free: Array = queue.filter(func(visitor: Dictionary) -> bool: return visitor["queue_position"] <= 0)
	pinned.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["queue_position"] != b["queue_position"]:
			return a["queue_position"] < b["queue_position"]
		return a["roster_index"] < b["roster_index"])
	var slots: Array = []
	slots.resize(count)
	slots.fill(null)
	for visitor in pinned:
		var wanted_slot := clampi(visitor["queue_position"] - 1, 0, count - 1)
		slots[_nearest_free_slot(slots, wanted_slot)] = visitor
	var next_free_visitor := 0
	for slot in count:
		if slots[slot] == null:
			slots[slot] = free[next_free_visitor]
			next_free_visitor += 1
	queue.clear()
	queue.append_array(slots)

static func _nearest_free_slot(slots: Array, wanted_slot: int) -> int:
	for slot in range(wanted_slot, slots.size()):
		if slots[slot] == null:
			return slot
	for slot in range(wanted_slot - 1, -1, -1):
		if slots[slot] == null:
			return slot
	return -1

## Every day has at least one person who should enter and one who should not
## (only counting people who actually need a decision).
static func _ensure_both_outcomes(rng: RandomNumberGenerator, chosen: Array, should_enter: Array, flippable_indices: Array) -> void:
	var deciding_indices: Array = []
	for i in chosen.size():
		if has_identity(chosen[i]):
			deciding_indices.append(i)
	if deciding_indices.is_empty() or flippable_indices.is_empty():
		return
	var flipped_index := -1
	if not deciding_indices.any(func(i: int) -> bool: return should_enter[i]):
		flipped_index = flippable_indices[rng.randi_range(0, flippable_indices.size() - 1)]
		should_enter[flipped_index] = true
	if not deciding_indices.any(func(i: int) -> bool: return not should_enter[i]):
		var others: Array = flippable_indices.filter(func(i: int) -> bool: return i != flipped_index)
		if not others.is_empty():
			should_enter[others[rng.randi_range(0, others.size() - 1)]] = false

static func _create_visitor(rng: RandomNumberGenerator, person: Dictionary, should_enter: bool, day: int) -> Dictionary:
	var name: String = person["name"]
	var visitor := {
		"name": name,
		"dialogue": _pick_dialogue(rng, person, day),
		"requires_decision": has_identity(person),
		"should_enter": false,
		"flaws": [],
		"is_threat": person.get("threat", false),
		"queue_position": fixed_position_for_day(person, day),
		"roster_index": person.get("roster_index", 0),
		"sprite": person.get("sprite", ""),
		"uncanny": false,
		"outcome_if_allowed": "",
		"outcome_if_denied": "",
	}
	if not has_identity(person):
		return visitor

	var identity := {
		"name": name, "id": person["id"], "job_title": person["job_title"], "birth_date": person["birth_date"],
		"photo": (person["photo"] as Dictionary).duplicate(true),
	}
	var flaws: Array = []
	if not should_enter:
		var flaw_types: Array = (GAME_DATA.FLAW_TYPES as Array).duplicate()
		shuffle(rng, flaw_types)
		var flaw_count := 2 if rng.randf() < GAME_DATA.TWO_FLAWS_CHANCE else 1
		flaws = flaw_types.slice(0, mini(flaw_count, flaw_types.size()))
		for flaw in flaws:
			match flaw:
				"id": identity["id"] = mutate_id(rng, person["id"])
				"birth_date": identity["birth_date"] = generate_impossible_date(rng, person["birth_date"])
				"job_title": identity["job_title"] = mutate_job_title(rng, person["job_title"])
				"photo": identity["photo"] = mutate_photo(rng, person["photo"])

	var allowed_outcomes: Array = GAME_DATA.OUTCOMES_ALLOWED_CORRECTLY if should_enter else GAME_DATA.OUTCOMES_ALLOWED_WRONGLY
	var denied_outcomes: Array = GAME_DATA.OUTCOMES_DENIED_WRONGLY if should_enter else GAME_DATA.OUTCOMES_DENIED_CORRECTLY
	visitor["identity"] = identity
	visitor["should_enter"] = should_enter
	visitor["flaws"] = flaws
	visitor["uncanny"] = (not should_enter) and rng.randf() < 0.3
	visitor["outcome_if_allowed"] = pick_random(rng, allowed_outcomes).replace("{name}", name)
	visitor["outcome_if_denied"] = pick_random(rng, denied_outcomes).replace("{name}", name)
	return visitor

## The person's line for the given day ("day_N" in their "lines"), or "" if they have none that day.
static func line_for_day(person: Dictionary, day: int) -> String:
	var lines = person.get("lines", {})
	if not (lines is Dictionary):
		push_warning("%s: \"lines\" must be a map like {\"day_1\": \"...\"}; ignoring it" % person["name"])
		return ""
	return str(lines.get("day_%d" % day, ""))

## A person with a line for today says it; otherwise they get a random generic line.
static func _pick_dialogue(rng: RandomNumberGenerator, person: Dictionary, day: int) -> String:
	var line := line_for_day(person, day)
	if not line.is_empty():
		return line
	return pick_random(rng, GAME_DATA.GENERIC_LINES).replace("{name}", person["name"])
