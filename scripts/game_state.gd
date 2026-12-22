extends Node
## Autoload "GameState": day, visitor queue, current visitor, read e-mails and score.

signal visitor_arrived(visitor: Dictionary)
signal decision_recorded(allowed: bool, was_correct: bool)
signal queue_emptied

const GAME_DATA := preload("res://scripts/data/game_data.gd")
const GENERATOR := preload("res://scripts/generator.gd")

var day := 1
var queue: Array = []
var current_visitor: Dictionary = {}
var visitor_number := 0
var awaiting_decision := false
var total_correct := 0
var total_mistakes := 0
var day_correct := 0
var day_mistakes := 0
## Everyone in the game (including people without an ID card).
var people: Array = []
## Only people with an ID card: the database shown on the computer.
var employees: Array = []
## The full queue chosen at the start of the current day.
var todays_visitors: Array = []
var seed_value := 0
var rng := RandomNumberGenerator.new()
var _read_email_indices: Array = []
## Names of the password-protected documents the player already opened.
var _unlocked_documents: Array = []

func _ready() -> void:
	new_game()

## Resets everything for a new game (called by the main menu) and generates the employee IDs.
## Pass a seed to reproduce a game; without one a new seed is picked.
func new_game(new_seed := 0) -> void:
	day = 1
	queue = []
	current_visitor = {}
	todays_visitors = []
	visitor_number = 0
	awaiting_decision = false
	total_correct = 0
	total_mistakes = 0
	day_correct = 0
	day_mistakes = 0
	_read_email_indices.clear()
	_unlocked_documents.clear()
	if new_seed == 0:
		rng.randomize()
	else:
		rng.seed = new_seed
	seed_value = rng.seed
	people = GENERATOR.generate_people(rng)
	employees = people.filter(func(person: Dictionary) -> bool: return GENERATOR.has_identity(person))

## Decides the whole queue of the day (who comes, who should enter, the flaws) and calls the first visitor.
func start_day() -> void:
	todays_visitors = GENERATOR.generate_day(rng, people, day)
	queue = todays_visitors.duplicate(true)
	day_correct = 0
	day_mistakes = 0
	current_visitor = {}
	if OS.is_debug_build():
		_print_queue()
	call_next_visitor()

func _print_queue() -> void:
	print("--- Day %d, %s (seed %d) ---" % [day, current_date(), seed_value])
	for position in todays_visitors.size():
		var visitor: Dictionary = todays_visitors[position]
		var verdict := "TALK ONLY"
		if visitor["requires_decision"]:
			verdict = "ALLOW" if visitor["should_enter"] else "DENY"
		print("  #%d %s | %s | flaws: %s%s%s%s" % [position + 1, visitor["name"], verdict, visitor["flaws"],
			" | RULE: %s" % visitor["broken_rule"] if not str(visitor.get("broken_rule", "")).is_empty() else "",
			" | THREAT" if visitor["is_threat"] else "",
			" | fixed at %d" % visitor["queue_position"] if visitor["queue_position"] > 0 else ""])

## Today's in-game date, "DD/MM/YYYY" (FIRST_DAY_DATE on day 1).
func current_date() -> String:
	return GENERATOR.date_for_day(day)

func has_next_day() -> bool:
	return day < GAME_DATA.TOTAL_DAYS

func advance_day() -> void:
	day += 1

func call_next_visitor() -> void:
	if queue.is_empty():
		current_visitor = {}
		awaiting_decision = false
		queue_emptied.emit()
		return
	current_visitor = queue.pop_front()
	visitor_number += 1
	awaiting_decision = current_visitor["requires_decision"]
	visitor_arrived.emit(current_visitor)

func decide(allow: bool) -> void:
	if not awaiting_decision or current_visitor.is_empty():
		return
	awaiting_decision = false
	var was_correct: bool = allow == current_visitor["should_enter"]
	if was_correct:
		total_correct += 1
		day_correct += 1
	else:
		total_mistakes += 1
		day_mistakes += 1
	decision_recorded.emit(allow, was_correct)

## Indices (into GAME_DATA.EMAILS) of the e-mails received so far, newest first.
func visible_email_indices() -> Array:
	var indices: Array = []
	for i in range(GAME_DATA.EMAILS.size() - 1, -1, -1):
		if GAME_DATA.EMAILS[i]["day"] <= day:
			indices.append(i)
	return indices

func is_email_read(index: int) -> bool:
	return _read_email_indices.has(index)

func mark_email_read(index: int) -> void:
	if not _read_email_indices.has(index):
		_read_email_indices.append(index)

func unread_email_count() -> int:
	var count := 0
	for index in visible_email_indices():
		if not is_email_read(index):
			count += 1
	return count

func is_document_unlocked(document_name: String) -> bool:
	return _unlocked_documents.has(document_name)

func unlock_document(document_name: String) -> void:
	if not _unlocked_documents.has(document_name):
		_unlocked_documents.append(document_name)
