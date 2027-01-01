// GTA V Legacy - minimal free-roam entry for PlayStation 2
//
// This is a deliberately small replacement for the full custom MAIN.SCM.
// It only uses standard GTA San Andreas script commands (no CLEO or
// project-specific custom opcodes) so it runs on the stock PS2 script VM
// and cannot hit the custom-opcode/thread crash of the full legacy script.
//
// It creates the player at the project's Los Santos beach spawn, streams
// the surrounding area, fades in, enables the HUD and leaves the player in
// control forever. No San Andreas story mission is ever started.
//
// Compile with the bundled workflow / gta3sc, target "gtasa":
//   gta3sc compile freeroam.sc --config=gtasa --guesser -o MAIN_FREEROAM.SCM

SCRIPT_NAME gtavfr

VAR_INT iPlayer hPlayerPed player_group

// Black screen while the world streams in.
DO_FADE (0, FADE_OUT)
DISPLAY_RADAR FALSE
DISPLAY_HUD FALSE
DISPLAY_ZONE_NAMES FALSE
DISPLAY_CAR_NAMES FALSE
CLEAR_HELP

// Create the player at the same Los Santos beach spot the full mod uses.
CREATE_PLAYER (0, 223.3513, -1753.368, 4.6704) (iPlayer)
GET_PLAYER_CHAR (iPlayer) (hPlayerPed)
GET_PLAYER_GROUP (iPlayer) (player_group)
SET_GROUP_LEADER (player_group, hPlayerPed)

REQUEST_COLLISION (223.3513, -1753.368)
LOAD_SCENE (223.3513, -1753.368, 4.6704)

SET_TIME_OF_DAY (10, 0)

// Give collision and the streamed area a moment to become ready.
WAIT 3000

SET_CAMERA_BEHIND_PLAYER ()
SET_CHAR_HEADING (hPlayerPed, 180.0)

DO_FADE (1500, FADE_IN)
DISPLAY_RADAR TRUE
DISPLAY_HUD TRUE
DISPLAY_ZONE_NAMES TRUE
DISPLAY_CAR_NAMES TRUE
CLEAR_HELP
SET_PLAYER_CONTROL (iPlayer, ON)

// Idle forever in free roam; no mission thread is launched.
free_roam_loop:
WAIT 250
GOTO free_roam_loop
