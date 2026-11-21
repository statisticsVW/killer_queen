extends GdUnitTestSuite
## A keyboard's button as a Seat's: holding it as a Queen or Warrior Flaps
## over and over, as tapping a cabinet button would; as a Worker it stays held.

const PX := 1000


func test_holding_the_button_as_a_winged_character_flaps_at_once_then_every_few_ticks() -> void:
	var keyboard := KeyboardLayout.wasd()
	var pressed: Array[int] = []
	for tick in 3 * KeyboardLayout.FLAP_TICKS + 1:
		if keyboard.for_seat(SeatInput.of(SeatInput.NEUTRAL, false, true), true).button:
			pressed.append(tick)

	var every := KeyboardLayout.FLAP_TICKS
	assert_array(pressed).is_equal([0, every, 2 * every, 3 * every])


func test_letting_go_and_holding_again_flaps_at_once() -> void:
	var keyboard := KeyboardLayout.wasd()
	keyboard.for_seat(SeatInput.of(SeatInput.NEUTRAL, false, true), true)
	keyboard.for_seat(SeatInput.of(SeatInput.NEUTRAL, false, true), true)

	assert_bool(keyboard.for_seat(SeatInput.of(SeatInput.NEUTRAL), true).button).is_false()
	assert_bool(keyboard.for_seat(SeatInput.of(SeatInput.NEUTRAL, false, true), true).button).is_true()


func test_a_worker_holding_the_button_keeps_it_held_and_the_stick_passes_through() -> void:
	var keyboard := KeyboardLayout.wasd()
	for tick in 2 * KeyboardLayout.FLAP_TICKS:
		var input := keyboard.for_seat(SeatInput.of(SeatInput.LEFT, true, true), false)
		assert_bool(input.button).is_true()
		assert_int(input.horizontal).is_equal(SeatInput.LEFT)
		assert_bool(input.down).is_true()


func test_a_queen_climbs_while_her_keyboard_button_is_held() -> void:
	var cfg := TestMaps.config(TestMaps.floor_tiles(), [Vector2i(960, 960)])
	var config := MatchConfig.new()
	config.map = MapData.from_config(cfg)
	config.seat_teams = [CharacterState.BLUE]
	config.queen_seats = [0]
	config.tuning = Tuning.load_default()
	var state := Sim.create_match(config)
	var keyboard := KeyboardLayout.wasd()
	var start_y := state.characters[0].y

	for tick in 50:
		var input := keyboard.for_seat(SeatInput.of(SeatInput.NEUTRAL, false, true),
			state.characters[0].is_winged())
		state = Sim.step(state, TickInput.of(state.tick, [input]))

	assert_int(state.characters[0].y).is_less(start_y - 100 * PX)
