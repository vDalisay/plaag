extends RefCounted
## Each block is cut around its joint. The three inside paths print the lining,
## pale knife cuts and the deepest shadows over a single rimmed silhouette.
const Ink := preload("res://scripts/style/enemy_ink.gd")
const BLOCKS := {
	"boot": [
		"M-7 -3 Q-1 -7 6 -2 L7 9 2 17 4 25 12 27 15 31 Q5 34 -5 31 L-8 29 -6 21 -10 12Z",
		"M-6 2 L4 1 4 8 -6 11Z", "M-6 11 L4 7 0 11 -5 14Z M-4 18 L0 16 -2 23Z M0 29 L10 29 4 31Z", ""],
	"hose": [
		"M-5 -3 Q1 -6 5 -2 L5 7 -1 16 -3 25 4 29 11 25 Q10 32 2 33 L-7 32 -9 29 -7 16 -4 9Z",
		"M-4 -1 L4 -2 2 7 -4 13Z", "M-6 16 L0 12 -3 19Z M-7 28 L-3 27 1 30 -5 30Z", ""],
	"dancer_sleeve": ["M-6 -4 Q2 -7 7 -2 L10 5 15 9 22 5 25 0 28 -1 26 5 31 1 32 2 28 8 24 11 15 16 9 15 4 11 -1 9 -4 10 -4 6 -8 6Z","M-6 -3 L1 -4 2 2 -4 4Z M2 2 L7 -1 10 5 4 7Z M-1 7 L4 5 7 9 3 11Z","M9 10 L14 8 15 11 12 13Z M21 7 L25 4 24 8Z",""],
	"catcher_body": [
		"M-17 -21 L-8 -25 4 -24 13 -20 16 -12 12 0 17 14 10 13 12 21 3 16 -1 23 -6 18 -13 20 -14 14 -21 19 -18 6 -23 2 -19 -9 -24 -15Z",
		"M-18 -18 L-8 -23 10 -21 14 -17 8 -9 -2 -5 -12 -9 -7 -12Z M-13 3 L12 -2 13 3 -14 9Z",
		"M-20 -15 L-5 -18 -11 -14Z M-11 -10 L6 -17 0 -11Z M0 -5 L8 -10 4 -3Z M-12 8 L-5 5 -11 16Z M-7 8 L-3 6 -7 15Z M0 2 L6 0 7 4 1 6Z M8 8 L13 13 9 12Z",
		"M1 2 L4 1 5 3 2 4Z"],
	"catcher_head": [
		"M-22 -8 Q-16 -12 -14 -19 L-12 -23 -8 -20 -6 -27 -1 -26 2 -21 5 -25 11 -23 14 -18 15 -13 24 -13 27 -10 17 -6 16 -1 21 4 16 6 15 12 8 15 4 18 -6 14 -11 8 -14 2 -15 12 Q-20 19 -24 14 Q-17 14 -19 6 L-20 -2 -23 -3 Q-22 8 -28 11 L-27 6 -28 -3 -34 -1 -33 -5Z",
		"M-16 -12 Q-2 -18 15 -16 L16 -12 Q-5 -12 -20 -6Z M-11 0 L-7 -3 -6 9 -10 10Z",
		"M-29 -5 L-14 -10 5 -11 -10 -7Z M-12 -19 Q-11 -24 -8 -16Z M-4 -21 L-2 -25 2 -18Z M5 -18 L8 -22 11 -18Z M7 -4 L16 -5 12 -2 9 -1Z M9 5 L17 4 13 7 8 7Z M-5 7 L3 10 -1 12Z M3 14 L11 9 8 13Z M-18 2 Q-15 11 -19 14Z", ""],
	"tails": ["M-18 -9 Q-24 -6 -21 3 Q-19 10 -24 13 Q-27 14 -29 10 Q-29 17 -24 17 Q-16 17 -16 7 Q-18 -1 -14 -3 Q-13 3 -12 7 Q-9 13 -9 16 Q-9 21 -15 21 Q-8 26 -5 19 Q-3 15 -7 7 Q-11 -1 -7 -5 Q-5 -3 -4 5 Q-3 11 2 12 Q6 13 8 8 Q4 11 1 7 Q-1 4 0 -3 L3 -9 -1 -12 -6 -9 -10 -12 -13 -9Z",
		"M-20 -6 Q-21 -10 -17 -11 L-15 -8 -18 -6Z M-13 -6 L-12 -10 -9 -11 -8 -8Z M-5 -8 L-4 -11 -1 -12 0 -9Z",
		"M-20 -2 L-17 -3 -18 0Z M-20 1 L-17 1 -18 3Z M-19 6 L-17 5 -17 7Z M-21 12 L-19 10 -20 13Z M-10 4 L-8 3 -8 6Z M-8 10 L-6 10 -6 12Z M-7 15 L-5 14 -6 17Z M-3 2 L-1 1 -1 4Z",""],
	"cage": [
		"M-5 -1 L1 -4 7 -2 12 5 19 9 25 7 28 11 26 17 21 17 20 21 28 24 31 44 20 49 1 45 -1 25 9 21 12 16 8 14 1 12 -5 7Z",
		"M-3 0 Q4 -5 10 5 L5 12 -1 10Z M0 25 L18 22 28 25 15 29Z M2 40 L17 44 30 39 30 43 18 48 2 44Z",
		"M10 9 L17 11 14 14Z M17 12 L25 9 23 12 19 13Z M3 29 L6 29 7 40 4 39Z M9 30 L11 30 12 42 10 41Z M16 31 L19 30 20 44 17 44Z M22 29 L24 28 25 40 23 41Z M26 27 L28 26 29 39 27 39Z M4 25 L14 24 9 26Z",""],
	"point": [
		"M-7 -2 Q-2 -7 5 -4 L12 1 17 6 26 2 29 -1 42 -3 45 -1 31 4 36 4 34 7 29 9 21 9 13 15 6 13 0 10 -7 6Z",
		"M-5 0 L3 -3 12 2 8 9 -2 9Z", "M9 10 L14 4 17 6 12 11Z M23 4 L29 1 31 2 26 6Z M29 6 L35 4 31 7Z", ""],
	"doctor_body": [
		"M-9 -28 Q1 -31 9 -24 L16 -13 15 0 20 17 24 29 12 28 8 33 -1 30 -9 34 -14 30 -26 31 -21 20 -17 11 -15 -3 -18 -14Z",
		"M2 -23 L9 -21 12 -7 10 1 16 19 18 26 9 28 3 5Z M-24 29 L-15 23 -12 28 -6 26 -9 31Z",
		"M-13 -16 Q-7 -23 -1 -23 L-7 -18Z M-12 -12 L-1 -20 -7 -12Z M0 -14 L4 -20 3 -13Z M-15 22 Q-9 12 -10 -3 Q-5 10 -15 22Z M-8 25 L-4 10 -4 20Z M3 27 L1 13 7 25Z M9 -3 L14 12 10 8Z", ""],
	"doctor_head": [
		"M-24 -9 L-14 -13 -14 -24 -12 -28 4 -30 11 -28 13 -17 11 -14 22 -12 23 -9 14 -6 14 -2 Q31 1 40 17 L44 27 Q34 17 18 13 L7 12 3 18 -7 16 -12 10 -14 0 -18 -4 -26 -5Z",
		"M-14 -17 L11 -19 12 -15 -14 -12Z M11 3 Q28 5 38 18 Q24 10 12 10Z",
		"M-19 -9 Q-3 -14 17 -11 L8 -9 -12 -7Z M-10 -25 L0 -27 -8 -23Z M-9 -23 L-6 -23 -8 -18Z M-5 3 Q-4 -5 3 -6 Q11 -7 11 0 Q9 7 2 7 Q-4 8 -5 3Z M-10 0 L-7 -3 -8 3Z M-6 11 L2 8 -2 13Z M14 1 Q29 4 34 12 L25 7 15 5Z M20 9 L29 12 24 11Z",
		"M-2 2 Q-1 -3 4 -4 Q9 -4 8 1 Q7 5 2 5Z M16 7 L18 8 16 9Z"],
	"cape": ["M-4 -1 Q-1 -5 4 -3 Q9 4 14 6 L25 9 32 8 Q27 17 28 24 L32 33 26 31 25 37 19 34 17 40 11 37 7 42 1 36 -4 39 Q-1 24 -5 17 L-8 9Z",
		"M3 0 Q11 9 26 11 L21 15 24 28 19 27 16 34 10 30 7 35 Q5 20 1 14Z",
		"M-3 5 Q6 7 14 13 L3 9Z M3 13 Q11 19 13 30 L7 18Z M10 15 L17 20 19 27Z M18 14 L23 17 24 24Z M1 26 L5 34 1 32Z M24 28 L28 32 25 31Z",""],
	"wing": [
		"M-4 -3 L5 -4 13 1 20 1 28 -7 34 -9 37 -8 33 -4 40 -6 39 -3 33 0 36 0 31 4 26 5 29 12 23 18 24 25 19 24 17 31 11 29 8 34 2 28 -2 30 -5 18 -9 9Z",
		"M1 0 L10 4 22 3 25 6 20 14 15 26 12 22 7 28 5 15Z",
		"M-3 2 L3 -1 8 2 4 5Z M7 11 L17 6 11 13Z M12 21 L20 11 16 20Z M24 1 L29 -6 33 -6 29 -2Z M29 1 L37 -3 33 1Z", ""],
	"hood_body": [
		"M-23 -21 L-15 -27 -7 -25 1 -28 14 -25 23 -19 25 -9 20 -4 14 -2 13 5 21 23 12 24 6 21 -2 25 -9 21 -16 24 -21 19 -17 7 -19 -3 -28 -7Z",
		"M-22 -18 L-13 -24 1 -24 -9 -17 -16 -12Z M7 -21 L16 -22 19 -17 0 -2 -7 -2Z M-15 2 L13 -2 15 3 -15 9Z M-11 9 L6 6 13 19 0 23 -12 18Z",
		"M-24 -12 L-20 -18 -15 -19 -18 -13Z M-15 -7 L-5 -15 -9 -9Z M2 -12 L11 -18 5 -12Z M-9 3 L-1 1 0 6 -8 8Z M-7 10 L1 9 -7 16Z M5 10 L11 19 7 17Z M-18 16 L-14 10 -16 19Z", "M-7 4 L-3 3 -3 5 -7 6Z"],
	"hood_head": [
		"M-17 12 L-15 4 -13 -8 -9 -15 -4 -21 -7 -29 2 -26 11 -18 15 -8 17 3 21 12 16 11 18 17 9 14 6 19 -2 15 -8 18 -8 13 -15 15Z",
		"M-14 7 Q-9 -9 -4 -15 L-1 -18 -4 -8 -10 11Z M1 14 L8 9 15 9 11 14 7 12Z",
		"M-6 -23 L1 -22 5 -18Z M-9 -3 L0 -11 -4 -4Z M1 -4 L7 -6 4 -2 1 -1Z M10 -6 L14 -5 13 -2 10 -3Z M-2 10 L3 5 1 10Z", ""],
	"axe": [
		"M-8 -4 L1 -6 10 -1 16 9 21 10 24 6 43 -17 40 -21 35 -20 31 -24 38 -32 43 -30 44 -34 50 -30 Q64 -29 74 -42 L78 -44 Q79 -21 70 -4 Q64 8 46 17 Q52 6 51 -1 L47 -6 29 14 25 19 18 19 2 36 -2 34 11 17 6 16 -2 11 -7 6Z",
		"M49 -26 Q61 -24 74 -36 Q73 -10 54 7 L56 -2 50 -9 45 -12Z M-4 -3 L2 -4 10 1 8 8 2 10 -4 6Z",
		"M76 -38 Q77 -6 49 14 Q69 -4 73 -23Z M52 -22 Q60 -20 69 -27 L62 -21 54 -19Z M56 -17 L65 -19 61 -15Z M35 -25 L39 -29 42 -27 37 -23Z M33 3 L46 -15 49 -16 39 -2Z M10 10 L15 7 19 11 16 14Z M20 13 L24 10 26 13 22 16Z M1 30 L10 21 7 26Z",""],
	"piper_body": [
		"M-9 -20 L-6 -26 1 -22 8 -25 9 -19 14 -17 12 -8 8 -4 8 4 15 15 12 19 8 15 6 23 1 16 -3 21 -5 15 -10 20 -9 12 -16 15 -13 7 -8 -4 -13 -12Z",
		"M-6 -21 L1 -18 0 -10 -6 -14Z M1 -18 L8 -21 10 -15 4 -12Z M-6 -14 L0 -10 -2 -3 -8 -7Z M4 -12 L10 -15 8 -7 1 -3Z M-2 -2 L3 2 -2 7 -7 3Z M3 3 L9 0 10 6 5 10Z M-5 9 L0 13 -6 17Z M6 12 L10 8 13 14 10 17Z",
		"M-10 -19 L-4 -17 0 -20 3 -17 10 -21 7 -15 3 -13 -1 -16 -5 -13Z M-9 5 L8 1 9 4 -10 9Z M-10 11 L-7 9 -10 14Z", ""],
	"piper_head": [
		"M-12 -4 Q-19 -9 -20 -15 L-25 -14 -24 -17 -31 -15 Q-26 -25 -19 -23 L-22 -26 Q-8 -28 -5 -17 L-6 -22 Q0 -20 1 -14 L9 -17 12 -13 17 -10 13 -7 10 -6 12 -2 18 1 13 4 14 6 10 9 4 9 2 14 -4 14 -7 9 -12 8 -13 1Z",
		"M-28 -18 Q-13 -32 -6 -10 Q-14 -23 -28 -18Z M-16 -19 Q-11 -19 -4 -8 L-10 -12Z M-11 -3 L12 -11 14 -9 9 -6 -10 1Z",
		"M-24 -20 Q-14 -24 -9 -17 L-17 -21Z M-9 -16 L-4 -12 -3 -9Z M4 -13 L10 -14 11 -12 3 -10Z M3 -2 L10 -5 8 -2 5 0Z M6 5 L13 3 10 6Z M-9 3 L-4 1 -6 6Z", ""],
	"pipe": [
		"M-5 -1 L1 -4 7 1 10 8 17 6 19 2 15 -2 12 -4 12 -6 22 0 25 0 27 2 30 3 30 5 49 15 52 15 54 18 52 22 48 22 46 18 29 10 24 11 19 10 12 16 7 16 1 11 -5 7Z",
		"M-4 0 L1 -2 7 3 5 7 0 7Z M15 -4 L48 15 48 18 29 8Z",
		"M7 10 L11 8 14 10 9 13Z M16 8 L20 3 22 5 20 9Z M23 2 L25 3 24 8 22 7Z M27 4 L30 5 28 10 26 8Z M32 9 L45 15 39 13Z M49 16 L52 17 51 20Z",""],
	"splinter": ["M-11 -4 L-7 -2 -5 -4 9 2 12 1 14 4 12 8 8 7 7 5 -10 -1Z","M-7 -2 L8 3 8 5Z","M10 3 L12 3 11 6Z",""],
	"fume": ["M-22 8 Q-9 11 -7 -1 Q-6 -15 4 -14 Q14 -15 14 -7 Q14 -2 9 -3 Q12 -6 8 -8 Q3 -10 1 -3 Q0 4 6 6 Q13 9 18 2 Q24 -5 32 -1 Q23 -1 21 5 Q17 14 7 13 Q-2 14 -4 9 Q-11 17 -23 11Z","M-21 10 Q-9 13 -5 2 Q-1 -13 7 -12 Q0 -11 -1 -2 Q-2 7 -9 10Z M7 9 Q15 11 20 3 Q18 12 10 12Z","M-2 -4 Q1 -12 5 -10 Q1 -8 -2 -1Z M17 8 L22 2 20 7Z",""],
	"broken_pipe": ["M-5 -1 L1 -4 7 1 12 9 20 6 18 2 21 0 25 4 27 2 30 5 35 6 32 8 35 10 29 10 22 12 12 17 6 15 0 9 -5 6Z","M-4 0 L1 -2 7 3 5 7 0 7Z","M7 10 L12 8 14 10 9 13Z M15 9 L20 5 23 8 20 10Z M24 3 L27 4 26 8 24 7Z",""],
	"block": ["M-19 -6 L-9 -13 12 -14 21 -8 19 6 10 10 -18 8 -21 4Z","M-17 -5 L-8 -11 12 -12 17 -8 8 -4Z","M-15 -1 L-9 0 -12 5Z M3 -6 L10 -10 5 -5Z M13 -3 L17 -5 15 3Z",""],
	"bottle": ["M-3 -9 L3 -9 2 -3 7 2 6 7 2 10 -5 8 -7 3 -2 -3Z","M-5 3 L5 2 4 6 0 8 -4 6Z","M-2 -7 L1 -7 0 -4Z M-4 0 L-1 -2 -3 3Z",""],
	"note": ["M-7 4 Q-2 -1 2 2 L3 -13 13 -9 12 -4 6 -8 4 7 Q-2 13 -7 9Z","M-5 5 L1 3 1 7 -4 9Z M5 -11 L11 -8 11 -6Z","",""],
	"trap": ["M-15 -3 L-12 -11 -9 -5 -5 -10 -4 -4 0 -8 2 -2 7 -9 8 -4 14 -8 16 0 8 7 -6 9 -15 5Z","M-11 1 L-2 5 13 -2 7 5 -5 7Z","M-6 -4 L-1 -5 3 -2 -2 1 -6 0Z",""]
}
static var prints := {}
static var offsets := {}

## Small banks of parallel gouges follow the sleeve, the tilt of a cheek,
## the apron and the grain of the haft. Leave large areas of the black intact.
## x, y, angle in degrees, longest cut, rows, spacing.
const BANKS := {
	"catcher_body":[[-19,-15,-24,14,5,1.35],[-13,11,-61,8,4,1.55],[4,10,57,9,3,1.7]],
	"catcher_head":[[-13,-18,-38,7,5,1.3],[-7,6,24,7,4,1.4],[2,11,-34,6,3,1.4]],
	"hood_body":[[-24,-15,-30,15,7,1.35],[10,-16,32,12,4,1.4],[-11,13,-57,10,5,1.5]],
	"hood_head":[[-12,8,-66,12,5,1.35],[1,-23,48,9,4,1.35]],
	"axe":[[-4,3,-23,10,5,1.4],[52,-20,-16,13,4,1.7],[54,-7,-37,11,3,1.7]],
	"doctor_body":[[-17,22,-67,17,5,1.55],[-7,-17,-22,11,4,1.4],[5,11,66,13,4,1.4]],
	"doctor_head":[[-12,-22,-55,8,4,1.4],[14,2,23,11,3,1.3]],
	"cape":[[7,12,49,15,5,1.5],[20,15,63,8,3,1.3]],"wing":[[-4,13,-39,12,5,1.3]],
	"piper_body":[[-8,-11,32,6,4,1.4],[-9,9,-38,6,3,1.4]],
	"piper_head":[[-24,-21,-19,8,4,1.1]],"cage":[[-3,4,-35,7,4,1.2]],
	"dancer_sleeve":[[1,6,-42,6,4,1.2]],"boot":[[-5,6,-27,8,4,1.5]]
}

static func gouges(key: String) -> String:
	var banks := ""
	for cut: Array in BANKS.get(key,[]):
		var strokes := ""
		for i in int(cut[4]):
			var y := float(i)*float(cut[5])
			var x := sin(float(i)*2.1)*0.7
			var length := float(cut[3])*(0.62+0.38*sin(PI*(i+0.5)/float(cut[4])))
			strokes += "M%.2f %.2f q%.2f -0.75 %.2f -0.55 l%.2f 1.15Z " % [x,y,length*0.42,length,-length*0.72]
		banks += '<path transform="translate(%s %s) rotate(%s)" d="%s" fill="#e1d6be"/>' % [cut[0],cut[1],cut[2],strokes]
	return banks

const FEATURES := {
	"catcher_head": '<path fill="#f3e4c6" d="M1 -4 Q8 -7 15 -7 L13 -5 8 -4 6 -1 9 -2 14 -3 15 0 19 3 14 4 11 3 10 5 5 5 2 3 -2 4 -4 0Z M1 8 Q7 9 14 6 L12 10 9 12 4 12 6 10Z"/><path fill="#1a1510" d="M5 -2 L13 -4 11 -1 7 0Z M11 3 L14 2 15 3Z M2 4 Q6 2 9 5 L15 4 Q11 9 7 7 L3 8 -1 6Z M5 10 L11 8 8 10Z"/>',
	"piper_head": '<path fill="#f3e4c6" d="M-1 -1 L8 -6 10 -5 8 -2 11 -1 16 1 11 3 8 2 7 4 3 6 8 5 12 4 11 7 6 9 3 8 1 5 -2 4Z"/><path fill="#171410" d="M0 0 L8 -4 6 -1 3 1Z M9 2 L12 1 13 2Z M5 6 L10 5 8 7Z"/>',
	"doctor_head": '<path fill="#efe9d7" d="M-1 0 Q1 -4 5 -4 L3 -2 1 1Z M4 3 L7 0 6 3Z"/><path fill="#201b19" d="M16 3 l2 1 -2 1Z M20 5 l2 1 -2 1Z M24 7 l2 1 -2 1Z M29 10 l2 1 -2 1Z"/>',
	"hood_head": '<path fill="#e8dcc5" d="M-3 -5 Q2 -10 8 -9 L5 -7 0 -7Z M9 -9 L14 -9 15 -8 12 -8Z M-1 0 L5 -3 2 0Z M10 -3 L14 -4 13 -2Z M-3 6 l3 1 -1 1Z M-2 9 l3 1 -1 1Z M0 12 l3 1 -1 1Z"/>'
}

## Fine burin cuts inside the mass. Deep cuts do the work at the far camera,
## these shorter parallel strokes survive on the apron, beak and brass close up.
const HATCH := {
	"catcher_head":"M-10 -17 l3 -4 -1 4Z M-5 -18 l2 -5 0 4Z M1 -18 l2 -3 0 3Z M-14 -7 l9 -2 -5 2Z M-10 2 l2 -3 -1 5Z M1 5 l5 -2 -3 3Z M2 9 l5 -3 -3 4Z M5 10 l5 -3 -3 4Z M8 10 l5 -3 -3 4Z",
	"catcher_body":"M-17 -7 l6 2 -3 1Z M-17 -4 l6 2 -4 1Z M-16 0 l6 1 -4 2Z M-3 -11 l8 -5 -5 5Z M-5 12 l3 -4 -2 8Z M2 10 l2 -3 0 7Z",
	"doctor_head":"M-12 -21 l5 -5 -4 8Z M-7 -22 l4 -4 -3 6Z M4 -26 l3 2 1 4Z M-8 9 l4 -3 -2 4Z M-7 12 l7 -4 -4 4Z M17 4 l3 1 -1 1Z M21 6 l3 1 -1 1Z M26 9 l3 1 -1 1Z",
	"doctor_body":"M-15 17 q4 -6 5 -12 l-1 9Z M-17 19 l4 -6 -2 6Z M-3 19 l2 -13 0 9Z M8 24 l-3 -13 4 10Z M12 24 l-4 -10 5 7Z M-12 -9 l9 -7 -5 6Z M-13 -6 l7 -5 -4 5Z",
	"wing":"M-3 8 l7 -4 -5 5Z M-4 12 l8 -6 -5 6Z M-3 15 l7 -6 -4 6Z M14 16 l8 -9 -5 9Z M17 16 l5 -6 -2 6Z",
	"hood_head":"M-10 6 l6 -11 -3 9Z M-13 9 l4 -8 -2 7Z M0 -20 l6 6 -4 -2Z M3 -20 l6 7 -4 -3Z M2 6 l5 -3 -3 4Z M6 7 l6 -4 -3 4Z",
	"hood_body":"M-22 -13 l7 -6 -4 6Z M-22 -10 l7 -5 -4 5Z M-17 -8 l5 -5 -2 5Z M7 -8 l7 -6 -4 6Z M9 -5 l7 -6 -4 6Z M-13 13 l4 -4 -2 7Z M-8 17 l3 -6 -1 8Z M-3 17 l3 -7 -1 9Z M3 17 l1 -5 2 7Z",
	"axe":"M47 -20 l4 -2 -2 4Z M58 -17 l7 1 -5 1Z M59 -14 l7 1 -5 1Z M61 -11 l7 1 -5 1Z M61 -8 l6 0 -5 2Z M23 10 l3 1 -4 3Z M5 7 l4 -3 -2 4Z",
	"boot":"M-5 5 l5 -2 -3 3Z M-5 8 l5 -2 -3 3Z M-4 24 l4 -2 -2 3Z M6 29 l4 -1 -2 2Z",
	"piper_head":"M-20 -22 l5 -1 -3 2Z M-13 -21 l5 2 -2 1Z M-9 -17 l4 3 -3 -1Z M-5 7 l4 -3 -2 4Z",
}

static func texture(key: String) -> Texture2D:
	if not prints.has(key):
		upload(key,block_image(key))
	return prints[key]

## Keep the authored joint even when the transparent margins are trimmed.
## Otherwise every cuff and boot shades a quad as wide as the whole hunter.
static func upload(key: String, image: Image) -> void:
	var size := image.get_size()
	var rect := image.get_used_rect().grow(2).intersection(Rect2i(Vector2i.ZERO,size))
	var centre := Vector2(rect.position) + Vector2(rect.size-size)*0.5
	offsets[key] = Vector2(centre.x,-centre.y) # Sprite3D offsets rise in local Y.
	var trimmed := image.get_region(rect)
	trimmed.fix_alpha_edges()
	trimmed.generate_mipmaps()
	prints[key] = ImageTexture.create_from_image(trimmed)

## Pure raster work. The edge plates warm the costume blocks on their worker.
static func block_image(key: String) -> Image:
	var cuts: Array = BLOCKS[key]
	var rim := 1.1 if key in ["wing","point","cage","cape","axe","pipe","dancer_sleeve"] else 1.75
	var paths := '<path d="%s" fill="#12100e" stroke="#f8efda" stroke-width="%s" stroke-linejoin="round"/>' % [cuts[0],rim]
	var colours := [Ink.KEY.to_html(false), "f7ecd5", "151210"]
	for i in 3:
		if cuts[i + 1] != "":
			paths += '<path d="%s" fill="#%s"/>' % [cuts[i + 1], colours[i]]
	if HATCH.has(key):
		paths += '<path d="%s" fill="#ded7c0"/>' % HATCH[key]
	paths += gouges(key)
	paths += FEATURES.get(key,"")
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="160" height="128" viewBox="-80 -64 160 128">%s</svg>' % paths, 2.0)
	return img
