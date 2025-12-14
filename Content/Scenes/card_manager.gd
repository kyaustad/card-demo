extends Node2D

var card_being_dragged
var screen_size
var is_hovering_on_card

func _ready() -> void:
	screen_size = get_viewport_rect().size
	
func _process(delta: float) -> void:
	if not card_being_dragged:
		return
		
	var mouse_pos := get_global_mouse_position()
	var cam := get_viewport().get_camera_2d()
	
	if not cam:
		return
		
	var viewport_size := get_viewport_rect().size
	var zoom := cam.zoom
	
	var half_view := viewport_size * 0.5 * zoom
	var cam_center := cam.global_position
	
	var min_bound := cam_center - half_view
	var max_bound := cam_center + half_view
	
	card_being_dragged.global_position = Vector2(
		clamp(mouse_pos.x, min_bound.x, max_bound.x),
		clamp(mouse_pos.y, min_bound.y, max_bound.y)
	)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			var card = raycast_check_for_card()
			if card:
				card_being_dragged = card
		else:
			card_being_dragged = null
			

func connect_card_signals(card: Card) -> void:
	card.hovered.connect(on_hovered_over_card)
	card.hovered_off.connect(on_hovered_off_card)

func on_hovered_over_card(card: Card) -> void:
	if !is_hovering_on_card:
		is_hovering_on_card = true
		highlight_card(card, true)

func on_hovered_off_card(card: Card) -> void:
	highlight_card(card, false)
	var new_card_hovered = raycast_check_for_card()
	if new_card_hovered:
		highlight_card(new_card_hovered, true)
	else:
		is_hovering_on_card = false

func highlight_card(card: Card, hovered: bool) -> void:
	if hovered:
		card.scale = Vector2(1.15, 1.15)
		card.z_index = 2
	else:
		card.scale = Vector2(1, 1)
		card.z_index = 1



func raycast_check_for_card() -> Card:
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = 1
	var results = space_state.intersect_point(parameters)
	if results.is_empty():
		return null
	#if not results[0].collider.get_parent() is Card:
		#return null
	var highest_z_card = process_results(results)
	if not highest_z_card is Card:
		return null
	return highest_z_card
	
func process_results(results) -> Card:
	var highest = results[0].collider.get_parent()
	var highest_index = highest.z_index
	
	for i in range(1, results.size()):
		var current_card = results[1].collider.get_parent()
		if current_card.z_index > highest_index:
			highest = current_card
			highest_index = current_card.z_index

	return highest
