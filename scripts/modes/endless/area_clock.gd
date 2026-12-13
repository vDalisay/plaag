extends RefCounted
## Playtest appointments, in seconds since entering this Area.
const GAP := 60.0
const OPEN := 0.0
const PATROL := 30.0
const PATROL_INTERVAL := 30.0
const WATCH := 200.0
const PIKES := 260.0
const FIRE := 440.0
const MAIL := 680.0
const END := 900.0
const ELITES := [80.0, 140.0, PIKES, 380.0, 500.0, 620.0, 740.0]
const HUNTS := [WATCH, FIRE, MAIL]
const CHURCH := [320.0, 560.0, 800.0, END]
const ABBEY := [WATCH, CHURCH[0], FIRE, CHURCH[1], MAIL, CHURCH[2], END]
const COMPANIES := [210.0, 330.0, 450.0, 570.0, 690.0]
const BANDS := {
	"ratters": OPEN, "mob": OPEN, "guards": WATCH, "pikemen": PIKES, "firewatch": FIRE, "men_at_arms": MAIL,
	"sailors": OPEN, "harbour_watch": WATCH, "press_gang": PIKES, "harbour_pikemen": FIRE, "harbour_wardens": MAIL,
	"gravediggers": OPEN, "pit_watch": WATCH, "mattock_men": PIKES, "pyre_keepers": FIRE, "pit_wardens": MAIL,
	"pitchfork_levy": OPEN, "reapers": WATCH, "flail_men": PIKES, "harvest_reapers": FIRE, "shire_muster": MAIL,
	"monks": OPEN, "lay_brothers": WATCH, "abbey_guard": PIKES,
}
