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

## Decides, right at the start of the day: who shows up, whose ID card is correct, what is wrong
## with each forged ID, who should be let in and in which order they arrive.
## Who shows up: the regulars, everyone with a line for this day ("day_N" in "lines"), a blocked
## person on the day their rule starts, and RANDOM_VISITORS_MIN..MAX random people from the rest.
## Who should enter: a correct ID card AND no broken rule (RULES in game_data.gd). Threats never.
static func generate_day(rng: RandomNumberGenerator, people: Array, day: int) -> Array:
	var always_today: Array = people.filter(func(person: Dictionary) -> bool:
		return person.get("regular", false) or (person.get("can_visit", true) \
			and (not line_for_day(person, day).is_empty() or _is_blocked_from_today(person, day))))
	var pool: Array = people.filter(func(person: Dictionary) -> bool:
		return person.get("can_visit", true) and not always_today.has(person))
	shuffle(rng, pool)
	var random_count := rng.randi_range(GAME_DATA.RANDOM_VISITORS_MIN, GAME_DATA.RANDOM_VISITORS_MAX)
	var chosen: Array = always_today + pool.slice(0, mini(random_count, pool.size()))

	# Threats always carry an incorrect ID; for everyone else with an ID card it is a coin flip.
	var id_is_valid: Array = []
	for person in chosen:
		id_is_valid.append(has_identity(person) and not person.get("threat", false) and rng.randf() < GAME_DATA.ENTRY_CHANCE)
	_ensure_rules_are_tested(rng, chosen, id_is_valid, day)
	_ensure_both_outcomes(rng, chosen, id_is_valid, day)

	var queue: Array = []
	for i in chosen.size():
		queue.append(_create_visitor(rng, chosen[i], id_is_valid[i], day))
	shuffle(rng, queue)
	_apply_fixed_positions(queue)
	_apply_scripted_queue(rng, queue, people, day)
	return queue

# --- Dates -----------------------------------------------------------------------------
## The in-game date of a day ("DD/MM/YYYY"): day 1 is FIRST_DAY_DATE, each day after is the next one.
static func date_for_day(day: int) -> String:
	var first := parse_date(GAME_DATA.FIRST_DAY_DATE)
	var unix_time := Time.get_unix_time_from_datetime_dict({"year": first.z, "month": first.y, "day": first.x, "hour": 12})
	var date := Time.get_datetime_dict_from_unix_time(unix_time + (day - 1) * 86400)
	return "%02d/%02d/%04d" % [date["day"], date["month"], date["year"]]

## "DD/MM/YYYY" -> Vector3i(day, month, year).
static func parse_date(text: String) -> Vector3i:
	var parts := text.split("/")
	return Vector3i(int(parts[0]), int(parts[1]), int(parts[2]))

## Age in whole years on the given date.
static func age_on(birth_date: String, date: String) -> int:
	var birth := parse_date(birth_date)
	var today := parse_date(date)
	var age := today.z - birth.z
	if today.y < birth.y or (today.y == birth.y and today.x < birth.x):
		age -= 1
	return age

# --- Rules (from the e-mails) -------------------------------------------------------------
static func _is_rule_active(rule: Dictionary, day: int) -> bool:
	if rule.has("from_day"):
		return day >= int(rule["from_day"])
	return (rule.get("days", []) as Array).has(day)

## Does this person break the rule? (Only meaningful while the rule is active.)
static func _breaks_rule(person: Dictionary, rule: Dictionary, day: int) -> bool:
	match rule["type"]:
		"blocked_person":
			return person["name"] == rule["name"]
		"only_job_titles":
			return not (rule["job_titles"] as Array).has(person["job_title"])
		"max_age":
			return age_on(person["birth_date"], date_for_day(day)) > int(rule["max_age"])
	push_warning("Unknown rule type: %s" % rule["type"])
	return false

## The first active rule this person breaks on the given day ({} if none). People without an
## ID card are never checked.
static func broken_rule(person: Dictionary, day: int) -> Dictionary:
	if not has_identity(person):
		return {}
	for rule in GAME_DATA.RULES:
		if _is_rule_active(rule, day) and _breaks_rule(person, rule, day):
			return rule
	return {}

static func _is_blocked_from_today(person: Dictionary, day: int) -> bool:
	return GAME_DATA.RULES.any(func(rule: Dictionary) -> bool:
		return rule["type"] == "blocked_person" and rule["name"] == person["name"] and int(rule["from_day"]) == day)

static func _should_enter(person: Dictionary, id_is_valid: bool, day: int) -> bool:
	return has_identity(person) and id_is_valid and not person.get("threat", false) and broken_rule(person, day).is_empty()

## For every rule active today: if someone breaks it, at least one of them gets a correct ID card,
## so the only reason to deny them is the rule.
static func _ensure_rules_are_tested(rng: RandomNumberGenerator, chosen: Array, id_is_valid: Array, day: int) -> void:
	for rule in GAME_DATA.RULES:
		if not _is_rule_active(rule, day):
			continue
		var breakers: Array = []
		for i in chosen.size():
			var person: Dictionary = chosen[i]
			if has_identity(person) and not person.get("threat", false) and _breaks_rule(person, rule, day):
				breakers.append(i)
		if not breakers.is_empty() and not breakers.any(func(i: int) -> bool: return id_is_valid[i]):
			id_is_valid[breakers[rng.randi_range(0, breakers.size() - 1)]] = true

## Fixed slots of the day (SCRIPTED_QUEUE in game_data.gd): picks a fitting visitor for each one,
## gives them a correct ID card or one with exactly one flaw, and moves them to that position.
static func _apply_scripted_queue(rng: RandomNumberGenerator, queue: Array, people: Array, day: int) -> void:
	var slots: Array = (GAME_DATA.SCRIPTED_QUEUE.get(day, []) as Array).duplicate()
	slots.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["position"] < b["position"])
	var placed: Array = []  # names already put in a scripted slot
	for slot in slots:
		var candidates: Array = queue.filter(func(visitor: Dictionary) -> bool:
			var person: Dictionary = people[visitor["roster_index"]]
			return visitor["requires_decision"] and not visitor["is_threat"] and visitor["queue_position"] <= 0 \
				and not placed.has(visitor["name"]) and broken_rule(person, day).is_empty())
		if candidates.is_empty():
			push_warning("Day %d: nobody fits the scripted slot at position %d" % [day, slot["position"]])
			continue
		var chosen_visitor: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
		var person: Dictionary = people[chosen_visitor["roster_index"]]
		var flaw_types: Array = slot.get("flaws", [])
		var visitor := _create_visitor(rng, person, slot["valid"], day, flaw_types)
		visitor["dialogue"] = chosen_visitor["dialogue"]
		queue.erase(chosen_visitor)
		queue.insert(clampi(int(slot["position"]) - 1, 0, queue.size()), visitor)
		placed.append(visitor["name"])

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
## (only counting people who actually need a decision). Only ID cards are flipped: someone who
## breaks a rule can never be made to "should enter".
static func _ensure_both_outcomes(rng: RandomNumberGenerator, chosen: Array, id_is_valid: Array, day: int) -> void:
	var deciding: Array = []
	for i in chosen.size():
		if has_identity(chosen[i]):
			deciding.append(i)
	var enters := func(i: int) -> bool: return _should_enter(chosen[i], id_is_valid[i], day)
	var flipped_index := -1
	if not deciding.any(enters):
		var can_enter: Array = deciding.filter(func(i: int) -> bool: return _should_enter(chosen[i], true, day))
		if not can_enter.is_empty():
			flipped_index = can_enter[rng.randi_range(0, can_enter.size() - 1)]
			id_is_valid[flipped_index] = true
	if deciding.all(enters):
		var others: Array = deciding.filter(func(i: int) -> bool: return i != flipped_index)
		if not others.is_empty():
			id_is_valid[others[rng.randi_range(0, others.size() - 1)]] = false

## forced_flaw_types: when given (and the ID is incorrect), the card gets exactly one flaw from it.
static func _create_visitor(rng: RandomNumberGenerator, person: Dictionary, id_is_valid: bool, day: int, forced_flaw_types: Array = []) -> Dictionary:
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
		"broken_rule": "",
	}
	if not has_identity(person):
		return visitor

	var identity := {
		"name": name, "id": person["id"], "job_title": person["job_title"],
		"photo": (person["photo"] as Dictionary).duplicate(true),
	}
	if person.get("threat", false):
		id_is_valid = false
	var flaws: Array = []
	if not id_is_valid:
		if not forced_flaw_types.is_empty():
			flaws = [forced_flaw_types[rng.randi_range(0, forced_flaw_types.size() - 1)]]
		else:
			var flaw_types: Array = (GAME_DATA.FLAW_TYPES as Array).duplicate()
			shuffle(rng, flaw_types)
			var flaw_count := 2 if rng.randf() < GAME_DATA.TWO_FLAWS_CHANCE else 1
			flaws = flaw_types.slice(0, mini(flaw_count, flaw_types.size()))
		for flaw in flaws:
			match flaw:
				"id": identity["id"] = mutate_id(rng, person["id"])
				"job_title": identity["job_title"] = mutate_job_title(rng, person["job_title"])
				"photo": identity["photo"] = mutate_photo(rng, person["photo"])

	visitor["identity"] = identity
	visitor["should_enter"] = _should_enter(person, id_is_valid, day)
	visitor["flaws"] = flaws
	visitor["broken_rule"] = str(broken_rule(person, day).get("type", ""))
	visitor["uncanny"] = (not id_is_valid) and rng.randf() < 0.3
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
