class_name DeckManager
extends RefCounted

# Pile management architecture adapted from db0/godot-card-game-framework's
# separation of Draw, Hand, Discard, and Exhaust containers.

signal piles_changed
signal deck_reshuffled(count: int)

const MAX_HAND_SIZE := 10

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []
var exhaust_pile: Array[CardData] = []


func init_from_master_deck(master_cards: Array[CardData]) -> void:
	draw_pile.clear()
	hand.clear()
	discard_pile.clear()
	exhaust_pile.clear()
	for c in master_cards:
		draw_pile.append(c.duplicate_card())
	draw_pile.shuffle()
	piles_changed.emit()


func draw_cards(count: int) -> Array[CardData]:
	var drawn: Array[CardData] = []
	for i in count:
		if hand.size() >= MAX_HAND_SIZE:
			break
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			_reshuffle_discard_into_draw()
		if draw_pile.is_empty():
			break
		var card: CardData = draw_pile.pop_back()
		hand.append(card)
		drawn.append(card)
	piles_changed.emit()
	return drawn


func _reshuffle_discard_into_draw() -> void:
	var count := discard_pile.size()
	while not discard_pile.is_empty():
		draw_pile.append(discard_pile.pop_back())
	draw_pile.shuffle()
	deck_reshuffled.emit(count)


func play_card_from_hand(card: CardData) -> bool:
	var idx := hand.find(card)
	if idx < 0:
		return false
	hand.remove_at(idx)
	if card.exhaust or card.card_type == CardData.TYPE_POWER:
		exhaust_pile.append(card)
	else:
		discard_pile.append(card)
	piles_changed.emit()
	return true


func discard_hand() -> int:
	var n := hand.size()
	while not hand.is_empty():
		discard_pile.append(hand.pop_back())
	piles_changed.emit()
	return n


func get_draw_pile_sorted() -> Array[CardData]:
	var copy: Array[CardData] = draw_pile.duplicate()
	copy.sort_custom(func(a: CardData, b: CardData): return a.title < b.title)
	return copy
