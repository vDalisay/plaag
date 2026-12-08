## The HUD's woodcut stamps: bold ink shapes with a pale cut-out rim, rubric red
## as the second printed block. Each stamp is a small SVG, rasterised once per
## on-screen scale, so it stays crisp at any window size.
##
## A layer is [path data, colour, rim]. A rim above 0 first prints the same path
## in bone with a stroke of that width on each side. Stamp units are the mockup's
## 1080p pixels (docs/work/hud/round6); draw() takes a scale into Control units.
class_name Woodcut
extends RefCounted

const INK := "#191512"
const BONE := "#fff1cf"
const RED := "#98291f"
## Printed in the enemy's ink, whichever that is (bone where nothing has one).
const ENEMY := "enemy"
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const INK_COLOR := Color(INK)
const BONE_COLOR := Color(BONE)
const RED_COLOR := Color(RED)

## Padding round every stamp's box, so rims are never clipped (stamp units).
const PAD := 9.0

## name -> [size, layers]
const STAMPS := {
	"move_scurry": [Vector2(36, 19), [
		["M0 12 L10 9 17 4 24 4 28 0 30 5 37 9 31 12 27 11 34 15 31 18 22 12 16 12 9 17 5 16 9 12 2 14Z M-5 5 L9 4 -3 8Z M-7 17 L3 16 -5 20Z", INK, 2.2],
		["M13 9 L24 6 17 11Z M3 13 L9 11 6 13Z", BONE, 0.0], ["M29 6 L32 7 29 8Z", RED, 0.0]]],
	"move_burrow": [Vector2(32, 26), [
		["M-1 26 L3 17 1 13 8 11 9 4 15 7 20 1 23 8 30 8 28 15 33 19 32 26Z", INK, 2.2],
		["M8 24 Q7 13 16 13 Q25 13 24 24 L21.5 24 Q22 16 16 16 Q10.5 16 11 24Z M4 17 L8 14 7 20Z M24 11 L28 11 26 16Z", BONE, 0.0],
		["M11.5 20 L15.2 21.4 12.2 22.8Z M20.5 20 L16.8 21.4 19.8 22.8Z", RED, 0.0]]],
	"move_rooftop": [Vector2(36, 28), [
		["M-2 28 L3 22 16 9 20 9 34 22 38 28 31 29 18 17 5 29Z M4 10 L12 6 18 0 25 0 28 -4 30 1 36 4 31 6 26 6 29 9 24 10 19 7 13 9 7 13 9 9Z", INK, 2.2],
		["M3 24 L15 12 12 18Z M21 13 L32 23 26 19Z M16 4 L24 3 19 6Z", BONE, 0.0], ["M29 1 L32 3 29 4Z", RED, 0.0]]],
	"move_swing": [Vector2(30, 32), [
		["M-3 2 L31 -1 32 6 -2 9Z M10 -4 Q16 -9 20 -3 L20 10 Q18 18 13 20 L9 17 Q14 14 14.5 9 L14.5 -1 Q13 -3 12 1Z M2 20 L12 15 20 19 24 24 32 27 27 31 22 29 19 33 15 30 8 31 1 27Z", INK, 2.2],
		["M14.5 3 L20 1 20 3 14.5 5Z M14.5 8 L20 6 20 8 14.5 10Z M13.5 13 L19 12 18 14 12.5 15Z M1 5 L12 3 2 7Z M22 4 L30 2 24 6Z M7 22 L16 20 11 25Z", BONE, 0.0], ["M25 26 L28 27 25 28.4Z", RED, 0.0]]],
	"move_swap": [Vector2(32, 27), [
		["M-1 14 Q2 1 16 3 L17 -4 22 1 33 7 24 10 22 14 17 10 Q8 8 5 15Z M33 13 Q30 26 16 24 L15 31 10 26 -1 20 8 17 10 13 15 17 Q24 19 27 12Z", INK, 2.2],
		["M5 8 Q9 4 17 6 L10 7Z M27 19 Q23 23 15 21 L22 20Z", BONE, 0.0], ["M24 5 L28 7 24 7.4Z M8 22 L4 20 8 19.6Z", RED, 0.0]]],
	"move_leap": [Vector2(36, 28), [
		["M-1 22 L5 16 7 8 13 2 22 1 25 -4 28 1 35 3 31 7 26 8 33 12 30 15 21 10 15 12 14 17 19 20 15 23 8 19 4 27Z M14 29 L18 24 24 21 27 18 29 22 35 24 30 27 25 27 20 31Z", INK, 2.2],
		["M10 10 L15 5 22 4 16 8Z M20 27 L25 24 22 27Z", BONE, 0.0], ["M28 3 L31 4 28 5Z", RED, 0.0]]],
	# The movement skill slot (hud_skill_slot.gd): a cut block, black or red, and on it
	# each move as a rat in that motion, cut in bone.
	"skill_block": [Vector2(84, 70), [
		["M6 3 L22 0.6 L41 2.4 L60 0 L78 4 L84 18 L81.6 34 L84.4 52 L79 67 L62 69 L46 66.6 L30 70 L12 67.4 L2 60 L0 42 L2.6 24 L0.4 11Z", INK, 2.0],
		["M84 27 L76 30.4 L83.4 32.4Z M0 49 L7.4 47.2 L0.8 45.4Z M52 69 L55.6 63.6 L57.6 68.4Z", BONE, 0.0]]],
	"skill_block_red": [Vector2(84, 70), [
		["M6 3 L22 0.6 L41 2.4 L60 0 L78 4 L84 18 L81.6 34 L84.4 52 L79 67 L62 69 L46 66.6 L30 70 L12 67.4 L2 60 L0 42 L2.6 24 L0.4 11Z", RED, 2.0],
		["M84 27 L76 30.4 L83.4 32.4Z M0 49 L7.4 47.2 L0.8 45.4Z M52 69 L55.6 63.6 L57.6 68.4Z", BONE, 0.0]]],
	"skill_scurry": [Vector2(60, 46), [
		["M-9 22.4 L-4 23.7 L5 23.6 L-3.9 22.3Z M-8 27.6 L-4.8 28.6 L1 28.4 L-4.7 27.5Z", BONE, 0.0],
		["M10.8 17.1 L4.5 14.3 L-1.1 13.6 L-5.4 16 L-8.2 20.2 L-7.8 20.5 L-4.6 16.8 L-0.9 15.6 L3.5 16.9 L9.2 20.1Z", BONE, 0.0],
		["M13.5 21.4 L7.6 28.7 L1.5 33.3 L-3.1 34.6 L-2.9 35.8 L2.5 35.9 L10.4 32.5 L18.5 26.6Z", BONE, 0.0],
		["M22.2 23.5 L17.9 29.8 L12.7 35 L13.3 35.8 L20.1 32.2 L25.8 26.5Z", BONE, 0.0],
		["M39.9 23.4 L47.8 28.8 L56.5 32.4 L61 32.1 L61 31.1 L57.5 30 L50.2 25.2 L44.1 18.6Z", BONE, 0.0],
		["M36.1 24.1 L40.8 30.6 L46.7 34.2 L47.3 33.4 L43.2 28.6 L39.9 21.9Z", BONE, 0.0],
		["M8 22.3 L11.4 14.7 L19.5 10.1 L30.4 9.4 L40.8 10.2 L50.5 12.8 L60 19.6 L49.6 21.2 L41.2 24.2 L31.6 26.2 L22.4 27.5 L14.5 26.8Z", BONE, 0.0],
		["M46 13.4 Q41.8 4.2 42.4 6.4 Q39.8 10.9 40 12.4Z", BONE, 0.0],
		["M43 8.8 L42.8 10.5 L44.6 12.6 L44 10Z M39.6 21.2 L42.2 23.8 L48 26.4 L42.9 22.7Z M20 23.4 L16.2 25.2 L11 30.4 L17.1 26.3Z M14.6 15.4 L17.3 18.6 L19 25.6 L18.7 18Z M24 12.2 L28.8 12.8 L37 11.2 L28.6 11.3Z M26 17.2 L29.5 17.6 L35.6 16.2 L29.4 16.4Z", INK, 0.0],
		["M50.6 15.6 L51.7 16.8 L54.4 16.6 L52.1 15.5Z", RED, 0.0],
	]],
	"skill_burrow": [Vector2(60, 46), [
		["M10.9 3 L4.5 -0.5 L-1.9 -2.1 L-7 -0.8 L-7 -0.4 L-2.1 -0.7 L3.5 1.7 L9.1 5.8Z", BONE, 0.0],
		["M12.8 9.8 L6.6 13.4 L1.4 14.1 L-2.8 16.3 L-2.4 17.3 L1.8 16.7 L7.4 17.8 L15.2 16.2Z", BONE, 0.0],
		["M23.9 6.7 L24.4 0.3 L26.7 -3.7 L28.5 -4.8 L28.3 -5.6 L25.3 -5.5 L20.8 -1.5 L18.1 5.3Z", BONE, 0.0],
		["M10.3 3.9 L17.8 2.4 L25.7 5.8 L32.8 13.2 L39.1 21.2 L43.7 29.2 L44 39 L36 35.2 L29.3 30.4 L21.6 24.4 L14.6 17.9 L10.4 11.3Z", BONE, 0.0],
		["M40 31 Q40 31 40 31 Q40 29.5 40 31Z", BONE, 0.0],
		["M27 33.6 Q38 29.4 51 32.6 L49.6 36.2 Q38.6 33.6 28.6 37Z", INK, 0.0],
		["M-6 33.6 L9 31.4 L23 33.4 L30.4 32.4 L33 35.4 L26 38.2 L11 37 L-5 38.4Z M47.6 31.6 L54 30.4 L66 33 L65.6 37.6 L53 36.8 L46.4 35.6Z", BONE, 0.0],
		["M49 20.6 L53.6 18 L56.4 21.6 L51.8 24.4Z M57.4 26.6 L61.6 25.2 L62.4 29.2 L58.4 30.2Z M51 9.6 L54 8.4 L55.2 11.6 L52.2 12.4Z M9 27 L12.8 25.2 L14 28.8 L10 29.8Z", BONE, 0.0],
		["M2 35.6 L14 34.4 L3 36.4Z M52 34.4 L62 34.8 L53.4 35.6Z", INK, 0.0],
		["M11.4 9.6 L12.7 14 L19.6 15.6 L13.6 12.8Z M22 9 L24.9 12.8 L31.6 17.6 L25.8 11.7Z M28.4 21.6 L30.2 24.7 L35 28.6 L31.1 23.8Z M19.6 6.4 L21.6 4.7 L23.4 0.6 L20.6 4.1Z M14.6 12.2 L10.9 12.8 L5 15.6 L11.3 13.8Z", INK, 0.0],
		["M38 33 L38.2 33.1 L38.5 33.2 L38.2 33.1Z", RED, 0.0],
	]],
	"skill_rooftop": [Vector2(60, 46), [
		["M24 54 L44 38.4 L49 38.4 L68 52.6 L62 55 L46.6 42.6 L30 55.6Z", BONE, 0.0],
		["M33 49 L45 39.6 L39 46.6Z M50 41.4 L61 50 L54.6 47.4Z M46 38.6 L48.4 34 L49.4 38.6Z", INK, 0.0],
		["M8.8 32.7 L4.3 37.5 L0 39.2 L-4.3 38.5 L-7.8 35.4 L-8.2 35.8 L-4.9 39.5 L0 41.2 L5.7 39.7 L11.2 35.3Z", BONE, 0.0],
		["M14.5 30.5 L9.3 37.3 L4.2 43.5 L0.8 45.9 L1.2 46.9 L5.8 45.7 L12.7 40.7 L19.5 35.5Z", BONE, 0.0],
		["M20.9 29.9 L17.6 37.8 L15.6 43.8 L16.4 44.2 L20.4 39.4 L25.1 32.1Z", BONE, 0.0],
		["M39.1 22 L47.3 20.6 L55.2 18 L60 17.1 L60 16.1 L54.8 15.6 L46.7 16.6 L38.9 16Z", BONE, 0.0],
		["M35.2 23.1 L42.6 25 L48.9 25.3 L49.1 24.3 L43.4 22.2 L36.8 18.9Z", BONE, 0.0],
		["M10.3 34.1 L10.2 26.4 L14.9 19.1 L23.7 13.6 L33.7 9.2 L43.1 7.4 L54 7.4 L46.5 14.7 L40 20.9 L32.1 27.2 L24.8 32.4 L17.6 35.3Z", BONE, 0.0],
		["M41.4 8.6 Q35 1.8 36.6 3.4 Q35.1 8.1 35.6 9.6Z", BONE, 0.0],
		["M37.4 5.2 L37.7 6.8 L39.8 8.6 L38.6 6.2Z M35 19.4 L38.2 20.5 L44 20 L38.3 19.1Z M19.6 30 L16.1 32.5 L11.6 38.6 L17.1 33.4Z M14.4 24.6 L17.4 26.6 L21.6 31.4 L18.5 25.5Z M22 17.4 L26.8 16.2 L34 11.6 L26.1 14.8Z M27 22 L30.9 21 L37 17.2 L30.4 19.9Z", INK, 0.0],
		["M45.6 8.8 L47 9.6 L49.2 8.4 L46.8 8.2Z", RED, 0.0],
	]],
	"skill_swing": [Vector2(60, 46), [
		["M-2 2.4 L29 0.6 L30.4 6.6 L-1.4 8Z", BONE, 0.0],
		["M3 4.8 L26 3.6 L4 6Z", INK, 0.0],
		["M26.7 25.4 L19 22.4 L14.7 14.8 L15.2 7 L17.9 1.8 L21.6 2 L21.6 1.6 L17.3 1 L13.6 6.6 L12.5 15.2 L17 24.4 L25.3 28.6Z", BONE, 0.0],
		["M28.5 29.7 L24.6 35.7 L19.6 39.4 L16.4 39.9 L16.4 40.9 L20.4 41.8 L27.4 39.1 L33.5 34.3Z", BONE, 0.0],
		["M33.7 31.2 L32.6 37.3 L30.2 42.3 L31 42.9 L35.4 38.7 L38.3 32.8Z", BONE, 0.0],
		["M47.8 31 L53.7 35.9 L60.5 39.3 L64 38.9 L64 37.9 L61.5 37.1 L56.3 32.9 L52.2 27Z", BONE, 0.0],
		["M44 30.8 L47.2 36.7 L51.6 40.7 L52.4 40.1 L49.6 35.3 L48 29.2Z", BONE, 0.0],
		["M25 30.7 L26.4 23.7 L32.3 18.1 L41 16.3 L49.4 17 L55.3 20.6 L62 28 L52.9 27.8 L48.6 29.6 L42.9 30.9 L37.6 32.3 L31.4 33.2Z", BONE, 0.0],
		["M52.6 19.6 Q48.8 11.6 49.8 13.2 Q46.7 17.3 47 18.8Z", BONE, 0.0],
		["M49.6 15.6 L49.6 17.3 L51.4 19.4 L50.6 16.8Z M47.6 28.4 L50 30.9 L55.6 33.2 L50.7 29.7Z M31.4 30.6 L28.4 32 L24.6 36.4 L29.3 33.1Z M30 22.4 L32.8 25 L36 31 L34.1 24.2Z M36 19.4 L40.4 19.9 L48 18.4 L40.3 18.5Z M38 24.4 L41.3 24.8 L47 23.6 L41.2 23.7Z", INK, 0.0],
		["M55 21.4 L56.1 22.6 L58.6 22.2 L56.4 21.2Z", RED, 0.0],
		["M6 30 Q10 40 22 45.4 L20 46.4 Q8 41.4 4.6 30.6Z M12 24 Q14 31 20 35.6 L18.6 36.4 Q12.6 32 10.8 24.4Z", BONE, 0.0],
	]],
	"skill_swap": [Vector2(60, 46), [
		["M7.8 19.9 L5.6 26.4 L6.5 32.6 L9.4 36.5 L9.8 36.3 L7.9 32.2 L8 26.8 L11 21.3Z", BONE, 0.0],
		["M13.4 15.3 L15.1 20.7 L19.1 23 L19.7 22.2 L18.1 19.3 L18.6 14.7Z", BONE, 0.0],
		["M35.8 11.1 L36 16.9 L39.2 19.7 L40 19.1 L38.8 16.3 L40.2 11.7Z", BONE, 0.0],
		["M9.7 20.3 L8.4 14.5 L13.2 5.4 L22.9 -0.5 L34.3 -1.2 L43.9 3.8 L49.6 14.6 L39.6 11.2 L33 11.2 L27 12.3 L21.8 15.2 L15.4 20.1Z", BONE, 0.0],
		["M42.4 3.6 Q41.6 -1.6 41.6 -1.6 Q37.6 0.9 37.6 2.4Z", BONE, 0.0],
		["M19.6 5.4 L24 4.8 L31 1.6 L23.6 3.6Z M14.6 11 L15.2 14.2 L20 15.6 L16.1 13.2Z M35.2 9.4 L36.8 11.4 L40.6 13.6 L37.3 10.7Z", INK, 0.0],
		["M44.8 7 L45.3 8.4 L47.6 9.2 L46.1 7.4Z", RED, 0.0],
		["M52.2 26.1 L54.4 19.6 L53.5 13.4 L50.6 9.5 L50.2 9.7 L52.1 13.8 L52 19.2 L49 24.7Z", BONE, 0.0],
		["M46.6 30.7 L44.9 25.3 L40.9 23 L40.3 23.8 L41.9 26.7 L41.4 31.3Z", BONE, 0.0],
		["M24.2 34.9 L24 29.1 L20.8 26.3 L20 26.9 L21.2 29.7 L19.8 34.3Z", BONE, 0.0],
		["M50.3 25.7 L51.6 31.5 L46.8 40.6 L37.1 46.5 L25.7 47.2 L16.1 42.2 L10.4 31.4 L20.4 34.8 L27 34.8 L33 33.7 L38.2 30.8 L44.6 25.9Z", BONE, 0.0],
		["M17.6 42.4 Q18.4 47.6 18.4 47.6 Q22.4 42.1 22.4 43.6Z", BONE, 0.0],
		["M40.4 40.6 L36 41.2 L29 44.4 L36.4 42.4Z M45.4 35 L44.8 31.8 L40 30.4 L43.9 32.8Z M24.8 36.6 L23.2 34.6 L19.4 32.4 L22.7 35.3Z", INK, 0.0],
		["M15.2 39 L14.7 37.6 L12.4 36.8 L13.9 38.6Z", RED, 0.0],
	]],
	"skill_leap": [Vector2(60, 46), [
		["M-6 47.6 L6 46 L20 47.4 L19 49.4 L4 48.6 L-5 50Z", BONE, 0.0],
		["M24 44 L29 41.6 L27 45.4Z M27.6 48 L33 47 L28.4 49.4Z", BONE, 0.0],
		["M8.6 34.2 L3.4 38.4 L-0.9 39.4 L-4.6 38 L-7.8 34.4 L-8.2 34.8 L-5.4 38.8 L-1.1 41.4 L4.6 40.8 L10.6 37Z", BONE, 0.0],
		["M13.9 32.3 L7.7 38.8 L1.9 43.6 L-2.1 45.1 L-1.9 46.1 L2.9 46 L10.3 42.4 L18.1 37.7Z", BONE, 0.0],
		["M19.2 31.4 L13.8 38.5 L10 44.1 L10.8 44.7 L16.2 40.7 L22.8 34.6Z", BONE, 0.0],
		["M40.7 19.9 L48.5 17.1 L56.3 14.2 L62.1 12.7 L61.9 11.7 L55.7 11.8 L47.5 13.3 L39.3 14.1Z", BONE, 0.0],
		["M37.8 22.2 L46 22 L53 20.7 L53 19.7 L46 19.2 L38.2 17.8Z", BONE, 0.0],
		["M9.4 35.6 L9.7 28.5 L14.2 21.9 L22.7 16.3 L32.6 11.5 L42.2 9.6 L54 9.4 L45.4 16.7 L39 23 L31 29.2 L23.4 34.8 L16.1 37.2Z", BONE, 0.0],
		["M41.4 10.4 Q36.2 2.8 37.4 4.4 Q35.2 9.3 35.6 10.8Z", BONE, 0.0],
		["M38.2 6.6 L38.3 8.2 L40.2 10.2 L39.3 7.7Z M37.2 20.4 L40.3 20.7 L45.4 18.8 L40.1 19.3Z M19 33.4 L15.5 35.2 L11 40.4 L16.4 36.3Z M13.6 26.6 L16.5 28.5 L20.6 33 L17.6 27.3Z M21 19.4 L26.1 18.1 L34 13.2 L25.4 16.7Z M26.6 24.4 L30.5 23.3 L36.4 19.4 L29.9 22.2Z", INK, 0.0],
		["M45.8 10.8 L47.1 11.6 L49.4 10.6 L47.1 10.2Z", RED, 0.0],
	]],
	"offering": [Vector2(24, 32), [
		["M-1 32 L1 21 7 16 7 11 17 11 17 16 23 21 25 32Z M12 -6 Q21 3 16 12 L8 12 Q2 4 12 -6Z", INK, 2.2],
		["M12 -2 Q17 4 14 10 L10 10 Q6 5 12 -2Z", RED, 0.0],
		["M9 13 L15 13 14 26 13 20 12 28 10 24Z M12 4 Q14 8 12 11 Q10 8 12 4Z M4 22 L6 20 4 30Z M19 21 L21 23 21 30Z", BONE, 0.0]]],
	"executioner": [Vector2(40, 36), [
		["M26.5 36.1 L30.2 12.2 27.3 8.8 29 -0.4 39.5 1.7 39.1 15.5 33.6 13.4 31.9 36.1Z", INK, 1.9],
		["M36.5 0 L39.9 0.8 Q40.7 8.8 39.1 16 L37 14.7 Q38.6 8 36.5 0Z", ENEMY, 0.0],
		["M0.4 36.1 L0.8 23.9 4.2 14.7 11.8 10.1 24.4 10.1 31.9 14.7 35.3 23.1 36.1 36.1Z", INK, 1.9],
		["M2.5 25.6 L6.7 15.1 10.9 12.6 6.3 21.4Z M5.9 34.9 L10.1 23.9 10.1 32.3Z M27.7 13.4 L31.9 16.8 34 23.9 30.2 18.9Z M30.2 35.3 L29.4 26.5 33.2 33.2Z", BONE, 0.0],
		["M11.3 30.7 L12.6 19.7 14.7 10.5 18.5 0.8 23.5 8.4 26 17.2 28.1 29.8 24.8 27.7 22.7 31.9 20.2 28.6 17.6 32.3 15.1 28.6Z", INK, 1.9],
		["M18.1 3.4 L19.7 11.3 16.4 15.1 16.8 9.7Z M14.3 17.2 L19.3 19.7 15.5 20.6Z M22.7 19.7 L26 16.8 25.6 19.3Z M17.2 23.9 L21.8 23.1 23.5 24.4 19.3 24.8Z M25.2 21.4 L26.5 26 24.4 24.4Z", BONE, 0.0]]],
	"piper": [Vector2(40, 36), [
		["M11.8 36.1 L14.3 28.1 19.3 25.6 18.1 20.6 8.8 16.4 15.1 12.6 16.8 6.7 21.8 2.9 26.9 6.7 28.6 12.2 37.4 14.7 29.4 17.2 27.7 26.5 28.6 29 31.9 36.1Z", INK, 1.9],
		["M18.1 7.1 Q7.6 -0.4 2.5 8 Q-0.8 17.2 3.4 31.5 Q4.6 20.6 8.4 14.3 Q12.2 9.7 18.5 10.1Z M20.2 16.4 L27.7 16 29 18.5 34.9 22.3 29.8 23.1 30.2 25.2 27.3 27.3 27.7 31.5 22.7 27.3Z M15.1 29.8 L17.6 32.3 15.1 35.7 13 32.8Z M21.8 32.3 L23.9 34.4 21.8 36.1 20.2 34.4Z", BONE, 0.0],
		["M16.8 8.8 Q8.4 4.6 5 10.5 Q2.9 18.1 3.4 24.8 Q5 14.7 7.6 11.8 Q11.3 8 16.8 8.8Z M22.7 18.1 L27.7 17.6 25.2 20.2Z M23.5 22.7 L24.8 26.5 22.7 24.4Z", INK, 0.0],
		["M28.6 23.5 L37 26.9 39.9 25.6 39.9 36.5 36.5 32.3 27.7 26.9Z", INK, 1.0],
		["M29 24.4 L36.1 27.3 35.7 31.1 28.6 26.5Z", BONE, 0.0],
		["M30.7 25.6 L31.9 26 31.5 27.3 30.7 26.9Z M33.6 26.9 L34.9 27.3 34.4 28.6 33.6 28.1Z", INK, 0.0],
		["M36.5 27.3 L39.9 25.6 39.9 36.1 37 31.9Z M23.5 8 L25.6 5.9 27.3 8.4 25.2 10.5Z", ENEMY, 0.0]]],
	"rat": [Vector2(54, 26), [
		["M-1 19 L3 17 7 13 10 11 Q9 5 12 4 Q16 2 17 8 L18 9 Q23 3 29 5 Q35 5 36 13 Q42 18 46 12 Q49 9 47 5 Q53 13 46 17 Q41 20 35 17 L32 20 36 22 35 24 29 23 25 21 18 21 14 24 9 24 12 20 6 21 2 21 Z", INK, 2.2],
		["M15 17 L20 13 17 17Z M3 19 L9 17 6 19Z M6.5 14 L10.5 11.8 10.1 15 7.3 15.9Z M12 10 Q10.8 6.7 13 6 Q15 5 15 8.5 L13.5 10.5Z M20 12 Q23 6 29 7 L24 9Z M24 18 Q27 13 31 14 L29 16Z", BONE, 0.0]]],
	"catcher": [Vector2(40, 36), [
		["M0.4 19.3 Q2.5 14.7 9.7 13.4 L11.3 6.7 17.2 2.9 24.4 3.4 29.8 7.1 31.5 13 Q37.8 14.7 39.9 18.9 Q35.7 22.3 29.4 21.8 L29 25.2 31.9 28.1 37 30.7 38.6 36.1 1.7 36.1 4.2 30.2 10.1 27.3 12.6 24.8 11.8 21.8 Q5 22.7 0.4 19.3Z", INK, 1.9],
		["M14.3 7.1 Q-3.4 4.6 2.9 30.7 Q2.1 10.5 16.8 9.7Z M18.1 5.9 Q5.9 8.8 8.4 28.1 Q9.7 13 21 8.8Z M21 5 Q26 12.2 21.8 19.3 Q29.4 13.9 24.4 4.6Z M23.9 6.7 Q34.4 7.1 32.8 26.5 Q37.8 4.6 23.1 4.2Z M26 8 Q38.6 8.8 38.6 30.2 Q42.8 2.9 25.2 5Z", BONE, 0.0],
		["M2.1 17.2 L4.6 16.8 4.6 18.5 2.1 18.9Z M7.1 19.7 L9.7 20.2 9.2 21.4 6.7 21Z M32.8 16 L35.7 16 35.3 17.2 32.8 17.6Z M37.8 21.4 L40.3 21.4 39.9 22.7 37.8 22.7Z", INK, 0.0],
		["M14.3 22.7 L19.3 24.4 15.5 24.8Z M22.3 24.4 L26.9 22.3 26 24.4Z M19.7 23.1 L21.8 23.1 24.8 29.4 20.6 28.6Z M16 30.2 L17.6 30.2 16.8 32.8Z M18.9 30.7 L20.6 30.7 19.7 34Z M22.3 30.7 L23.9 30.2 23.1 33.2Z M5.5 33.2 L11.8 29 9.2 35.7Z M29.8 29.4 L35.7 33.2 31.9 33.6Z", BONE, 0.0],
		["M14.7 14.7 L16.8 11.8 19.3 15.1 16.8 17.6Z", ENEMY, 0.0]]],
	"doctor": [Vector2(40, 36), [
		["M16.8 11.3 L12.6 9.2 Q14.3 2.1 21.8 -0.5 Q28.6 -1.3 33.6 2.9 Q37.4 7.9 37.8 15.5 L40.3 21.4 L36.5 20.5 Q37.8 26.4 37.8 28.9 Q39.9 32.3 39.9 36.5 L2.5 36.5 Q3.4 32.3 7.6 30.2 Q11.8 28.5 16.8 28.1 L16.8 23.9 Q11.8 22.2 6.7 22.2 Q2.5 23.1 0.4 27.3 Q0 22.2 1.7 18.9 Q5.9 13 16.8 13Z", INK, 1.9],
		["M16.8 13 Q5.9 13 1.7 18.9 Q0 22.2 0.4 27.3 Q2.5 23.1 6.7 22.2 Q11.8 22.2 16.8 23.9Z", ENEMY, 0.0],
		["M16.8 23.9 Q11.8 22.2 6.7 22.2 Q2.5 23.1 0.4 27.3 Q2.5 21.4 6.7 20.1 Q11.8 19.7 16.8 21.4Z", INK, 0.0],
		["M16.4 14.2 Q7.6 14.2 3.4 18.4 Q1.3 21 0.8 24.3 Q2.9 19.7 6.7 17.6 Q10.9 15.9 16.4 15.5Z", BONE, 0.0],
		["M13 8.8 Q15.1 2.1 22.7 0 Q17.2 2.9 14.7 9.2Z M34.9 5.4 Q37.4 10.5 37.4 17.2 L36.1 14.7 Q35.7 9.6 34.9 5.4Z M12.6 9.6 L19.3 10.5 L13.4 10.9Z M14.3 11.7 L18.9 10.9 L15.5 12.6Z M4.2 35.7 Q5.9 31.9 10.9 29.8 Q7.6 32.7 6.3 36.1Z M27.7 4.6 Q30.7 13.8 29.8 24.7 L28.6 22.6 Q29 13.8 27.7 4.6Z M32.8 30.6 L36.1 36.1 34 36.1Z", BONE, 0.0],
		["M11.8 17.6 L7.1 18.4 L11.8 18.4Z M0.4 26.8 L0.8 24.3 L1.7 25.2 L1.7 23.1 L2.5 24.3 L1.7 26.8Z", INK, 0.0]]],
	"bubo": [Vector2(6, 6), [["M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z", RED, 1.5]]],
	"bell_0": [Vector2(30, 32), [
		["M0 22 3 18 Q4 8 11 7 L11 4 14 2 17 3 18 6 Q25 7 26 18 L30 21 30 23 1 25Z M11 26 L20 25 Q19 31 13 29Z", INK, 2.2],
		["M5 14 Q14 22.5 23 14 Q14 17.5 5 14Z M8 18.4 L6.6 20.8 9.6 19.4Z M13.2 20 L13.6 23 14.8 20Z M19 18.8 L21.4 20.6 20.2 18Z", BONE, 0.0]]],
	"bell_1": [Vector2(30, 32), [
		["M0 22 3 18 Q4 8 11 7 L11 4 14 2 17 3 18 6 Q25 7 26 18 L30 21 30 23 1 25Z M11 26 L20 25 Q19 31 13 29Z", INK, 2.2],
		["M6 16 Q15 9 22 14 Q15 21 6 16Z", BONE, 0.0],
		["M13 13 L17 12 17 15 15 17 13 16Z", INK, 0.0]]],
	"bell_2": [Vector2(30, 32), [
		["M0 22 3 18 Q4 8 11 7 L11 4 14 2 17 3 18 6 Q25 7 26 18 L30 21 30 23 1 25Z M11 26 L20 25 Q19 31 13 29Z", INK, 2.2],
		["M5 15.5 Q14 7 23 14.5 Q15 23.4 5 15.5Z", BONE, 0.0],
		["M12 12.4 L16.4 11.6 17.6 15 16 18 12.6 17.6Z", INK, 0.0]]],
	"bell_3": [Vector2(30, 32), [
		["M0 22 3 18 Q4 8 11 7 L11 4 14 2 17 3 18 6 Q25 7 26 18 L30 21 30 23 1 25Z M11 26 L20 25 Q19 31 13 29Z", INK, 2.2],
		["M4.6 15.4 Q14 5 23.4 14.6 Q15 24.4 4.6 15.4Z", BONE, 0.0],
		["M11.4 12.2 L16.4 10.6 18 15 16 19 12 18.2Z", RED, 0.0]]],
	"pestilence": [Vector2(20, 26), [
		["M11 -1 Q12 6 17 11 Q21 16 19 21 Q16 26 9 26 Q1 25 1 18 Q1 13 6 8 Q10 4 11 -1Z", RED, 2.2],
		["M6 14 Q4 19 8 22 L7 18Z", BONE, 0.0]]],
	"bones": [Vector2(26, 24), [
		["M2 5 Q0 1 4 0 Q8 0 8 4 L19 15 Q24 14 25 18 Q25 22 21 21 Q21 25 17 24 Q14 22 15 18 L5 8 Q2 8 2 5Z", INK, 2.2],
		["M6 5 L9 8 8 8.6Z M16 16 L20 19 17 18Z", BONE, 0.0]]],
	"wisp": [Vector2(18, 26), [
		["M3 22 Q-2 16 4 10 L10 3 9 -1 Q18 8 15 15 L9 21 8 26 3 26Z", INK, 2.2],
		["M5.4 18 Q5 14 10 10 L8.6 15Z", BONE, 0.0]]],
	"rib": [Vector2(9, 13), [
		["M0 0 q4.6 .8 4.9 4.5 q-.1 4.4 -4.8 8.1 l-1.6 .6 q3.1 -6 2.5 -8.8Z", INK, 1.5]]],
	"rib_left": [Vector2(9, 13), [
		["M5 0 q-4.6 .8 -4.9 4.5 q.1 4.4 4.8 8.1 l1.6 .6 q-3.1 -6 -2.5 -8.8Z", INK, 1.5]]],
	"rib_lost": [Vector2(7, 9), [
		["M0 1 q3.5 .4 4.3 3.5 l-1.1 3.4 -1.7 -.8 -1.6 1 .8 -3.1Z", RED, 1.6]]],
	"tally": [Vector2(5, 12), [["M0 11 l1 -10 3 -1 -1 10Z", INK, 1.75]]],
	"tally_left": [Vector2(5, 12), [["M0 11 l.6 -3 3 -1 -.6 3Z", INK, 1.75]]],
	"arrow": [Vector2(26, 22), [
		["M0 8 L12 7 11 0 Q19 6 26 11 Q18 15 11 22 L12 15 1 14 4 11Z", INK, 2.2],
		["M6 10 L15 10.4 14 6 20 11 6 11.6Z", BONE, 0.0]]],
	"reliquary": [Vector2(30, 34), [
		["M1 32L3 27 5 18 2 17 9 12 12 11 12 6 10 5 12 2 13 3.5 13.4 0 15 0 15.4 3 16 .6 17.6 .8 17.6 4 19.4 4 18.6 7.6 18 11 21 12 28 17 25 18 26 27 29 28 29 32Z", INK, 1.8],
		["M12.4 6.4 10.6 5 12 2.8 13 4.5 13.6 .6 14.8 .6 15.2 4 16 1.4 17.2 1.6 17 5 19 4.6 18 8 17.4 9.6 13 9.6Z M10.6 28L11 21Q15 15 19.2 20.6L19.4 28 16.6 26 15 28.4 13 26Z M9 13L5 17 8 16Z M21.4 13L26 17 22 16Z", BONE, 0.0],
		["M12.4 21.6L14.6 22.2 13.4 24.6Z M18 21L16 22.2 17.2 24.2Z", INK, 0.0],
		["M4 29L8 29 5.8 33.6Z M14 29.6L18 29.6 16 34Z M23 29L26.6 29 24.6 32.6Z", ENEMY, 0.0]]],
	"inquisitor": [Vector2(32, 34), [
		["M26 34L26 14 22 13.6 22 11 26 11 26.4 5 29 5 29 11 32 10.6 32 13.6 29 14 29 34Z", INK, 1.8],
		["M26.6 5.6L28.6 5.6 28.4 11.4 31.6 11 31.4 13 28.4 13.4 28.4 20 26.6 20 26.6 13.4 23.4 13.2 23.4 11.6 26.6 11.4Z", BONE, 0.0],
		["M28.6 5.6L28.4 20 27.6 13.4 28 11Z M31.6 11L31.4 13 28.4 13.4Z", ENEMY, 0.0],
		["M0 34L4 26 10 22 9 10Q11 0 18 1Q24 3 24 11L22.4 13 20 10Q19 6 17.4 8L18 22 24 26 27 34Z", INK, 1.8],
		["M10.8 20L10.8 10Q12.6 3 18 2Q14 6 12.4 12Z M11.8 17L16 19.6 12.4 19.6Z M18.6 17L17 19.6 19 19.2Z M5 33L11 25 9 32Z M22 33L19 26 20.6 32Z", BONE, 0.0]]],
	"bell_roch": [Vector2(34, 34), [
		["M2 5L3 1 31 3 31 7 20 7 20 9Q26 12 27 19Q28 24 32 28L31 31 20 32.6 19 34 16 34 15 32.6 3 30 2 27Q7 23 8 18Q9 11 14 9L14 6Z", INK, 2.0],
		["M5 26Q11 20 13.6 10Q12.8 21 8.4 27Z M18 13L20 13 19.4 25 18.4 25Z M15.4 17L23.4 17.6 22.8 19.2 16 18.6Z", BONE, 0.0],
		["M2.8 28L9 28.6 10 29.8 17 30.2 25 29.6 31.4 28.6 31 30.6 20 32 14 32 4 30Z", ENEMY, 0.0]]],
	"archangel": [Vector2(38, 34), [
		["M19 0Q27 0 29 7Q33 3 38 3.6L35.4 11 37.4 13 33 18 31 21.4 25.4 24 22.4 24 19 34 15.6 24 12.6 24 7 21.4 5 18 0.6 13 2.6 11 0 3.6Q5 3 9 7Q11 0 19 0Z", INK, 1.4],
		["M19 1.4Q26.4 1.8 27.2 9L25 9.8Q24.4 4 19 3.6Q13.6 4 13 9.8L10.8 9Q11.6 1.8 19 1.4Z M19 5.4Q23.4 6 23 12Q22 18 19 20.6Q16 18 15 12Q14.6 6 19 5.4Z M19 23.6L21 23.6 19 32Z M25.6 12Q30 7 36 5.4L33.4 11 28 13.6Z M25.4 15L35 13.4 31.4 17.6 26 18Z M24.4 19.4L29.8 19.4 25.6 22.2Z M12.4 12Q8 7 2 5.4L4.6 11 10 13.6Z M12.6 15L3 13.4 6.6 17.6 12 18Z M13.6 19.4L8.2 19.4 12.4 22.2Z", BONE, 0.0],
		["M15.6 11Q17 13.2 18.6 11.6L18.2 13.2 16 13.2Z M19.4 11.6Q21 13.2 22.4 11L22 13.2 19.8 13.2Z M19 9.6L19.8 15.6 18.6 15.4Z M17.2 17.2L20.8 17.2 19 18.2Z M27.6 11.4L30.4 8.6 33.6 8.4 31 11.6Z M10.4 11.4L7.6 8.6 4.4 8.4 7 11.6Z", INK, 0.0],
		["M19 6L20.2 8 19 10 17.8 8Z M29.2 10.6L30.8 9 32.4 9 31 10.8Z M8.8 10.6L7.2 9 5.6 9 7 10.8Z M19.2 23.6L21 23.6 19 32Z", ENEMY, 0.0]]],
	"cherub": [Vector2(36, 34), [
		["M14 17L9 9 4 0 3 6 1 8 3 11 0 14 4 15 2 19 7 18 10 22Z M22 17L27 9 32 0 33 6 35 8 33 11 36 14 32 15 34 19 29 18 26 22Z M12.4 14Q18 9 23.6 14L24.4 24 21 34 15 34 11.6 24Z M13 12Q12 6 18 4.6Q24 6 23 12L21 15 15 15Z", INK, 1.8],
		["M12.6 7.4Q10.4 2.4 14.6 0.6Q12.8 3.6 14 6.4Z M23.4 7.4Q25.6 2.4 21.4 0.6Q23.2 3.6 22 6.4Z M15.8 8.6Q18 6.2 20.2 8.6L19.8 12.4 18 14 16.2 12.4Z M22.4 9.2L25.6 9.8 24.8 11.8 23.2 11Z M9.6 8.6L7 3.6 6.4 6.6Z M26.4 8.6L29 3.6 29.6 6.6Z", BONE, 0.0],
		["M16.6 9.6L17.7 9.9 17.1 10.6Z M19.4 9.6L18.3 9.9 18.9 10.6Z M17.2 12.6L18 16.6 18.8 12.6Z M13.4 9.4L11.4 8.8 12.8 10.6 11 11.6 13.6 12Z", INK, 0.0],
		["M7.6 31.4L26.4 16.6 27.6 17.8 9 32.6Z M11.4 27.6L10.6 24.6 13 26.6Z M16 24L15.6 21 17.8 22.8Z M20.6 20.4L20.4 17.6 22.4 19.2Z M18 3.4L19 4.4 18 5.4 17 4.4Z", ENEMY, 0.0]]],
	"archers": [Vector2(30, 32), [
		["M7 0 Q27 5 27 16 Q27 28 7 32 L6 29 Q21 26 22 17 L9 17.6 4 22 0 22 3 17 0 11 4 11 9 14.6 22 15 Q20 6 6 3Z M24 12 L30 16 24 20Z", INK, 2.2],
		["M10 3.4 Q22 7 24 14 L22.6 12 Q20 7 10 3.4Z M10 16 L21 16 10 16.8Z", BONE, 0.0],
		["M1 12.4 L4 12.4 7.4 15.6 4.6 15.8Z M1.6 20.8 L4 20.8 7 17.6 4.6 17.2Z", ENEMY, 0.0]]],
	"enemy_arrow": [Vector2(26, 22), [
		["M0 8 L12 7 11 0 Q19 6 26 11 Q18 15 11 22 L12 15 1 14 4 11Z", INK, 2.2],
		["M3.4 9.8 L13.8 9 13.4 3.6 Q19 7.4 23 11 Q18.6 14 13.4 18.4 L13.8 13 4 12.4Z", ENEMY, 0.0]]],
	"trebuchet": [Vector2(40, 34), [
		["M0 33 L0 29 5 29 17 10 5 5 4 1 8 2 20 6 35 13 38 12 40 22 29 24 27 16 22 13.6 33 29 38 29 38 33Z M16 19 L12 29 26 29 19.6 16Z", INK, 2.2],
		["M8 4 L18 8.4 17 9.4Z M3 30.4 L35 30.4 35 31.2 3 31.2Z M8 27.6 L16 14.6 10.4 27.6Z", BONE, 0.0],
		["M29.4 17.4 L37.2 14.4 38.6 20.8 30.4 22.4Z", ENEMY, 0.0]]],
	"flame_0": [Vector2(15, 24), [["M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z", INK, 1.45], ["M5 17 Q5 14 9 10 L8 14Z", BONE, 0.0]]],
	"flame_1": [Vector2(15, 24), [["M3 20 Q-1 15 4 9 L8 4 11 -2 Q14 8 12 14 L7 20 6 24 3 24Z", INK, 1.45], ["M5 17 Q5 13 8.6 8 L8 14Z", BONE, 0.0]]],
	"flame_2": [Vector2(15, 24), [["M3 20 Q0 16 3 11 L6 6 6 1 Q14 8 12 15 L7 20 6 24 3 24Z", INK, 1.45], ["M5 17 Q5 14 8 11 L8 14Z", BONE, 0.0]]],
	"flame_3": [Vector2(15, 24), [["M3 20 Q-1 17 2 11 L5 7 4 0 Q13 7 12 14 L7 20 6 24 3 24Z", INK, 1.45], ["M5 17 Q4.6 14 7 10 L8 14Z", BONE, 0.0]]],
	"flame_4": [Vector2(15, 24), [["M3 20 Q-1 16 4 11 L10 6 13 2 Q15 9 12 14 L7 20 6 24 3 24Z", INK, 1.45], ["M5 17 Q5 14 10 11 L8 14Z", BONE, 0.0]]],
	"flame_low_0": [Vector2(15, 24), [["M3 21 Q0 17 4 13 L8 10 Q12 14 11 17 L7 21 6 24 3 24Z", RED, 1.45], ["M5 19 Q5 17 8 14 L8 17Z", BONE, 0.0]]],
	"flame_low_1": [Vector2(15, 24), [["M3 21 Q1 18 3 15 L5 11 Q12 13 10 18 L7 21 6 24 3 24Z", RED, 1.45], ["M5 19 Q5 17 7 15 L7 17Z", BONE, 0.0]]],
	"smoke_0": [Vector2(14, 34), [["M4 34 Q1 28 5 24 Q10 19 6 13 Q3 8 8 0 Q7 9 9 13 Q12 20 8 25 Q4 29 6 34Z", INK, 1.6]]],
	"smoke_1": [Vector2(14, 34), [["M4 34 Q3 28 7 23 Q11 17 8 12 Q5 6 4 0 Q8 6 10 12 Q13 18 9 24 Q5 30 6 34Z", INK, 1.6]]],
	"drop": [Vector2(6, 10), [["M3 0 Q7 6 5 9 Q2 11 0 8 Q0 5 3 0Z", INK, 1.8], ["M1.8 7 L2.6 4 3 7Z", BONE, 0.0]]],
}

## The cut alphabet in a 30-unit em: char -> [advance, path].
const GLYPHS := {
	"0": [21.0, "M0 17 Q0 6 6 2 L13 0 19 3 Q23 10 20 21 L15 28 8 30 2 27 Z M6 18 Q6 25 9 26 L12 25 Q17 19 15 9 L13 5 10 5 Q6 10 6 18 Z"],
	"1": [13.0, "M0 6 L8 1 11 0 10 24 11 26 14 27 13 29 0 30 0 28 5 25 5 7 1 9 Z"],
	"2": [19.0, "M0 6 Q4 -1 12 0 L17 2 19 7 Q19 12 15 16 L6 24 13 24 18 21 17 29 0 30 0 26 10 14 Q15 8 12 5 L8 4 2 10Z"],
	"3": [19.0, "M0 6 Q4 -1 13 0 L18 3 18 8 11 14 Q18 13 19 19 Q20 25 12 29 L5 30 0 28 0 24 3 22 7 26 Q13 26 13 20 Q12 16 6 17 L5 15 12 8 12 5 8 4 2 9 Z"],
	"4": [20.0, "M12 1 L18 0 16 17 20 16 19 21 16 21 16 26 19 27 18 29 6 30 6 28 10 26 11 22 0 23 0 19 Z M5 17 L11 17 13 7 Z"],
	"5": [20.0, "M4 1 L20 0 17 6 7 6 6 12 Q14 8 19 14 Q23 21 16 27 L8 30 2 29 0 23 3 21 6 25 Q10 28 14 22 Q17 15 11 15 L3 18 1 16 Z"],
	"6": [20.0, "M15 0 L18 3 Q8 8 6 15 Q11 10 16 13 Q21 17 18 25 Q14 31 7 30 Q0 28 0 19 Q1 7 15 0Z M6 20 Q6 26 10 26 Q14 25 14 20 Q12 16 8 17Z"],
	"7": [19.0, "M1 1 L19 0 19 4 Q12 13 10 29 L4 30 Q6 16 13 6 L5 7 2 11 0 10Z"],
	"8": [20.0, "M9 0 Q17 -1 18 6 Q18 11 14 14 Q20 17 20 23 Q18 30 10 30 Q1 30 0 23 Q0 18 5 15 Q1 12 2 6 Q4 0 9 0Z M9 4 Q6 5 7 9 L11 12 Q14 9 13 6 Q12 3 9 4Z M8 18 Q5 21 6 24 Q9 27 13 25 Q15 22 8 18Z"],
	"9": [20.0, "M5 30 L2 27 Q12 22 14 15 Q9 20 4 17 Q-1 13 2 5 Q6 -1 13 0 Q20 2 20 11 Q19 23 5 30Z M14 10 Q14 4 10 4 Q6 5 6 10 Q8 14 12 13Z"],
	"/": [13.0, "M9 -1 L13 -2 4 31 0 32 Z"],
	"+": [18.0, "M7 6 L11 5 11 13 18 12 17 16 11 17 10 24 6 25 7 17 0 18 0 14 7 13 Z"],
	":": [8.0, "M1 9 L6 8 7 13 2 14Z M0 22 L5 21 6 26 1 27Z"],
	"%": [25.0, "M18 -1 L22 -1 6 31 2 31Z M5 1 Q10 0 10.5 6.5 Q10 13 5 13 Q0 12.5 0 6.5 Q0.5 1 5 1Z M5.4 4 Q3.2 4 3.2 7 Q3.4 10 5.2 10 Q7.4 9.6 7.2 6.6 Q7 4 5.4 4Z M20 17 Q25 17 25 23.5 Q24.6 30 19.6 30 Q14.6 29.6 14.8 23.4 Q15.2 17 20 17Z M20 20 Q17.8 20 17.8 23.4 Q18 27 19.8 27 Q22 26.6 21.8 23.4 Q21.8 20 20 20Z"],
}
const TRACKING := 4.1

static var _cache := {}


## Draws a stamp with its box's top left at `at`; `s` is Control units per stamp unit.
static func draw(ci: CanvasItem, name: String, at: Vector2, s := 1.0, modulate := Color.WHITE) -> void:
	var spec: Array = STAMPS[name]
	_blit(ci, name, spec[0], spec[1], at, s, modulate)


## Draws only what of a stamp lies below `from_y` (stamp units down its box), as
## draw() would put it: a print rising up the block as something fills.
static func draw_below(ci: CanvasItem, name: String, at: Vector2, from_y: float, s := 1.0, modulate := Color.WHITE) -> void:
	var spec: Array = STAMPS[name]
	var box: Vector2 = spec[0]
	var tex := _fetch(ci, name, box, spec[1], s)
	if tex == null:
		return
	var whole := box + Vector2.ONE * PAD * 2.0
	var cut := clampf((from_y + PAD) / whole.y, 0.0, 1.0)
	if cut >= 1.0:
		return
	var src := Rect2(Vector2(0.0, tex.get_height() * cut), Vector2(tex.get_width(), tex.get_height() * (1.0 - cut)))
	var dest := Rect2(at - Vector2.ONE * PAD * s + Vector2(0.0, whole.y * cut * s), Vector2(whole.x, whole.y * (1.0 - cut)) * s)
	ci.draw_texture_rect_region(tex, dest, src, modulate)


static func size(name: String) -> Vector2:
	return STAMPS[name][0]


## Draws `text` (digits and +) with its cap top at `at`; returns the width drawn.
static func number(ci: CanvasItem, text: String, at: Vector2, s := 1.0, modulate := Color.WHITE, fill := INK, rim := BONE) -> float:
	var x := 0.0
	var tag := "" if rim == BONE else ":" + rim
	for ch in text:
		if not GLYPHS.has(ch):
			x += 10.0 * s
			continue
		var g: Array = GLYPHS[ch]
		_blit(ci, "#%s%s%s" % [ch, fill, tag], Vector2(g[0], 30), [[g[1], fill, 2.3, rim]], at + Vector2(x, 0), s, modulate)
		x += (g[0] + TRACKING) * s
	return maxf(0.0, x - TRACKING * s)


## Digits (and : % / +) with no rim of their own, for figures on the black page: their
## cap top at `at`, filled `fill`; returns the width drawn.
static func plain(ci: CanvasItem, text: String, at: Vector2, s := 1.0, fill := BONE, modulate := Color.WHITE) -> float:
	var x := 0.0
	for ch in text:
		if not GLYPHS.has(ch):
			x += 10.0 * s
			continue
		var g: Array = GLYPHS[ch]
		_blit(ci, "#%s%s plain" % [ch, fill], Vector2(g[0], 30), [[g[1], fill, 0.0]], at + Vector2(x, 0), s, modulate)
		x += (g[0] + TRACKING) * s
	return maxf(0.0, x - TRACKING * s)


static func number_width(text: String, s := 1.0) -> float:
	var x := 0.0
	for ch in text:
		x += (float(GLYPHS[ch][0]) if GLYPHS.has(ch) else 6.0) + TRACKING
	return maxf(0.0, x - TRACKING) * s


## Abbreviates a Colony count, always rounding down so it never shows more than
## there are: <1000 exact; 1000..9999 one decimal dropping ".0" ("1K", "1.1K",
## "9.9K"); 10000..999999 whole ("10K", "312K"); 1M+ the same way ("1M", "1.2M").
@warning_ignore("integer_division")
static func abbreviate_count(n: int) -> String:
	if n < 1000:
		return str(maxi(0, n))
	if n < 10000:
		var tenths := n / 100
		var whole := tenths / 10
		var frac := tenths % 10
		return "%dK" % whole if frac == 0 else "%d.%dK" % [whole, frac]
	if n < 1000000:
		return "%dK" % (n / 1000)
	if n < 10000000:
		var tenths := n / 100000
		var whole := tenths / 10
		var frac := tenths % 10
		return "%dM" % whole if frac == 0 else "%d.%dM" % [whole, frac]
	return "%dM" % (n / 1000000)


## A one-off stamp (not cached): the caller keeps the texture.
static func raster(box: Vector2, layers: Array, px: float) -> ImageTexture:
	var svg := PackedStringArray()
	svg.append('<svg xmlns="http://www.w3.org/2000/svg" width="%.3f" height="%.3f" viewBox="%.3f %.3f %.3f %.3f">' % [
		box.x + PAD * 2, box.y + PAD * 2, -PAD, -PAD, box.x + PAD * 2, box.y + PAD * 2])
	for l: Array in layers:
		var rim: String = hex(l[3]) if l.size() > 3 else BONE
		if float(l[2]) > 0.0:
			svg.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.3f" stroke-linejoin="round" fill-rule="evenodd"/>' % [l[0], rim, rim, float(l[2]) * 2.0])
		svg.append('<path d="%s" fill="%s" fill-rule="evenodd"/>' % [l[0], hex(l[1])])
	svg.append("</svg>")
	var img := Image.new()
	if img.load_svg_from_string("".join(svg), px) != OK:
		return null
	img.fix_alpha_edges()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func hex(fill: String) -> String:
	return ("#" + EnemyInk.bright().to_html(false) if EnemyInk.on else BONE) if fill == ENEMY else fill


## Screen pixels per unit of `ci`'s own drawing space.
static func pixel_scale(ci: CanvasItem) -> float:
	# get_screen_transform() leaves the window's stretch out, which is 2 at 1440p.
	return maxf(0.01, (ci.get_viewport_transform() * ci.get_global_transform()).get_scale().x)


## Pre-rasterises a stamp into `_cache` for `ci`'s current pixel scale.
static func warm(ci: CanvasItem, name: String, s := 1.0) -> void:
	var spec: Array = STAMPS[name]
	_fetch(ci, name, spec[0], spec[1], s)


## Pre-rasterises the digits/glyphs in `text` into `_cache` for `ci`'s current pixel scale.
static func warm_number(ci: CanvasItem, text: String, s := 1.0, fill := INK, rim := BONE) -> void:
	var tag := "" if rim == BONE else ":" + rim
	for ch in text:
		if not GLYPHS.has(ch):
			continue
		var g: Array = GLYPHS[ch]
		_fetch(ci, "#%s%s%s" % [ch, fill, tag], Vector2(g[0], 30), [[g[1], fill, 2.3, rim]], s)


static func _fetch(ci: CanvasItem, key: String, box: Vector2, layers: Array, s: float) -> Texture2D:
	# Quantised, so a scale tween reuses a few rasters instead of one per frame.
	# Rounded up, so a stamp is never stretched.
	var px := ceilf(maxf(0.25, pixel_scale(ci) * s) * 4.0 - 0.02) / 4.0
	var enemy_tag := ""
	if EnemyInk.on:
		for l: Array in layers:
			if String(l[1]) == ENEMY:
				enemy_tag = EnemyInk.current
				break
	var id := "%s@%.2f%s" % [key, px, enemy_tag]
	var tex: Texture2D = _cache.get(id)
	if tex == null:
		if _cache.size() > 400:
			_cache.clear()
		tex = raster(box, layers, px)
		_cache[id] = tex
	return tex


static func _blit(ci: CanvasItem, key: String, box: Vector2, layers: Array, at: Vector2, s: float, modulate: Color) -> void:
	var tex := _fetch(ci, key, box, layers, s)
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(at - Vector2.ONE * PAD * s, (box + Vector2.ONE * PAD * 2) * s), false, modulate)


static func slash(canvas: CanvasItem, from: Vector2, to: Vector2, wide: float, ink: Color) -> void:
	if wide <= 0.3 or from.distance_squared_to(to) < 4.0:
		return
	var side := (to - from).normalized().orthogonal() * wide
	var mid := from.lerp(to, 0.45)
	canvas.draw_colored_polygon(PackedVector2Array([from, mid + side, to, mid - side * 0.75]), ink)
