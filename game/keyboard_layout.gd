class_name KeyboardLayout
extends RefCounted
## One player's keys, read as a Seat's joystick and button. There is no Up key:
## the cabinet's sticks don't give Workers one.

## A held key Flaps a Queen or Warrior this often, in ticks: 10 a second, a
## steady climb. A keyboard key is no arcade button to mash, so holding stands
## in for tapping; tapping faster still climbs faster.
const FLAP_TICKS := 5

## Shown over this player's character at the start of a Match.
var label: String
var left: Key
var right: Key
var down: Key
var button: Key
## How many Match ticks in a row the button has been held, as for_seat saw it.
var _held_ticks := 0


static func wasd() -> KeyboardLayout:
	return _of("WASD", KEY_A, KEY_D, KEY_S, KEY_SPACE)


static func arrows() -> KeyboardLayout:
	return _of("ARROWS", KEY_LEFT, KEY_RIGHT, KEY_DOWN, KEY_ENTER)


static func _of(p_label: String, p_left: Key, p_right: Key, p_down: Key, p_button: Key) -> KeyboardLayout:
	var layout := KeyboardLayout.new()
	layout.label = p_label
	layout.left = p_left
	layout.right = p_right
	layout.down = p_down
	layout.button = p_button
	return layout


## A keyboard is always there to play.
func connected() -> bool:
	return true


func read() -> SeatInput:
	var horizontal := SeatInput.NEUTRAL
	if Input.is_physical_key_pressed(left) and not Input.is_physical_key_pressed(right):
		horizontal = SeatInput.LEFT
	elif Input.is_physical_key_pressed(right) and not Input.is_physical_key_pressed(left):
		horizontal = SeatInput.RIGHT
	return SeatInput.of(horizontal, Input.is_physical_key_pressed(down), Input.is_physical_key_pressed(button))


## `input` (this keyboard's, read for a Match tick) as its Seat's input, given
## whether the Seat's character is a Queen or Warrior. Holding the button then
## presses it on the first tick and every FLAP_TICKS ticks after, letting go in
## between, so each press is a Flap; a Worker's held button stays held, for its
## full jump. Call it once for every tick the Match steps.
func for_seat(input: SeatInput, winged: bool) -> SeatInput:
	_held_ticks = _held_ticks + 1 if input.button else 0
	if not winged or not input.button:
		return input
	return SeatInput.of(input.horizontal, input.down, (_held_ticks - 1) % FLAP_TICKS == 0)
