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
	"offering": [Vector2(24, 32), [
		["M-1 32 L1 21 7 16 7 11 17 11 17 16 23 21 25 32Z M12 -6 Q21 3 16 12 L8 12 Q2 4 12 -6Z", INK, 2.2],
		["M12 -2 Q17 4 14 10 L10 10 Q6 5 12 -2Z", RED, 0.0],
		["M9 13 L15 13 14 26 13 20 12 28 10 24Z M12 4 Q14 8 12 11 Q10 8 12 4Z M4 22 L6 20 4 30Z M19 21 L21 23 21 30Z", BONE, 0.0]]],
	"executioner": [Vector2(39,38), [
		["M0 37 L3 28 8 25 9 18 13 7 19 3 16 -2 23 0 29 7 31 16 32 24 37 29 39 36 31 34 29 38 23 34 17 38 12 35 6 38Z",INK,2.1],
		["M5 31 L10 26 15 11 22 5 17 15 13 27Z M18 29 L27 23 31 25 25 30 22 29Z",ENEMY,0.0],
		["M19 0 L24 3 27 7Z M12 22 L20 13 16 20Z M19 16 L24 13 23 16 19 18Z M27 13 L30 14 29 17 27 16Z M14 29 L20 24 17 29Z",BONE,0.0]]],
	"piper": [Vector2(43,37), [
		["M1 3 L8 7 5 -1 13 2 17 9 16 0 23 4 25 10 31 9 34 12 31 15 35 20 31 21 32 24 43 29 43 32 30 27 26 28 24 32 28 35 19 34 14 38 12 33 4 35 8 29 14 25 12 19 8 19 10 14 5 11Z",INK,1.9],
		["M2 4 L12 10 9 3 17 11 18 5 22 11 15 15Z M11 17 L30 11 32 13 13 19Z M18 28 L22 30 19 34 15 31Z",ENEMY,0.0],
		["M5 6 L11 9 14 12Z M20 6 L22 9 22 11Z M23 17 L30 15 28 18 25 19Z M26 23 L31 22 28 25Z M32 26 L42 30 39 30Z M11 29 L15 26 14 30Z",BONE,0.0]]],
	"rat": [Vector2(54, 26), [
		["M-1 19 L3 17 7 13 10 11 Q9 5 12 4 Q16 2 17 8 L18 9 Q23 3 29 5 Q35 5 36 13 Q42 18 46 12 Q49 9 47 5 Q53 13 46 17 Q41 20 35 17 L32 20 36 22 35 24 29 23 25 21 18 21 14 24 9 24 12 20 6 21 2 21 Z", INK, 2.2],
		["M15 17 L20 13 17 17Z M3 19 L9 17 6 19Z M6.5 14 L10.5 11.8 10.1 15 7.3 15.9Z M12 10 Q10.8 6.7 13 6 Q15 5 15 8.5 L13.5 10.5Z M20 12 Q23 6 29 7 L24 9Z M24 18 Q27 13 31 14 L29 16Z", BONE, 0.0]]],
	"catcher": [Vector2(31, 35), [
		["M0 12 4 9 6 8 7 4 Q10 0 16 -1 L21 0 25 3 26 8 29 10 28 12 25 13 25 18 21 24 24 27 31 31 29 34 6 33 10 28 14 25 13 22 9 23 7 21 8 18 4 17 7 13Z", INK, 1.9],
		["M2 11 Q14 5 25 8 L26 10 Q16 8 2 12Z M9 13 L19 11 15 13 12 13 10 15 8 16Z M9 18 L14 17 11 19 9 19Z M11 21 L19 16 17 20 14 22Z M13 30 L21 25 23 26 16 30Z", BONE, 0.0],
		["M8 7 Q10 2 14 2 L12 3 10 6Z M19 2 L22 4 23 7 21 6Z M24 28 L27 31 23 30Z M8.2 8.4 L24.4 6.2 24.8 8 8 10.4Z", ENEMY, 0.0]]],
	"doctor": [Vector2(34, 35), [
		["M1 10 4 8 8 8 9 2 Q12 -1 18 -1 L23 0 26 8 31 10 32 12 27 13 27 19 24 25 33 31 32 34 9 34 14 28 16 25 13 22 Q4 23 -5 31 Q-4 21 4 16 L9 13 3 12Z", INK, 1.9],
		["M4 10 Q16 6 29 10 L28 11.4 Q16 8.2 4 11.2Z M13 15 Q17 12.4 18.6 16 Q17 19.4 13.6 17.8Z M-2 26 Q3 19.4 11 19 L11.4 20 Q4 21.4 -2 26Z M2 20 L8 17 5 19.4Z", BONE, 0.0],
		["M14.8 15.6 L16.6 15.4 16.4 17 15 16.8Z", INK, 0.0],
		["M11 6 Q12 2 15 1 L13 3Z M22 2 L23.4 6 22 5Z M17 32 L23 26 25 27.6 19 32Z M9 6.6 L24.6 5.8 25 7.6 9 8.6Z", ENEMY, 0.0]]],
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
		["M1 29L4 27 4 13 6 6 8 12 13 7 15 0 17 7 23 12 25 6 27 13 26 27 30 28 30 31 1 32Z", INK, 1.8],
		["M8 16L15 9 23 16 15 12Z M10 26L11 19 15 16 19 19 20 26 17 25 17 21 15 19 13 21 13 26Z", BONE, 0.0]]],
	"inquisitor": [Vector2(29, 34), [
		["M1 32L8 22 6 20 12 2 15 0 19 20 17 22 23 30 23 13 19 13 19 9 23 9 23 4 26 4 26 9 30 8 30 12 26 13 26 34Z", INK, 1.8],
		["M8 19L13 7 11 18Z M11 20L14 19 15 21 12 22Z M7 30L12 24 11 29Z", BONE, 0.0]]],
	"archangel": [Vector2(37, 30), [
		["M1 2L8 7 5 0 15 9Q18 6 22 9L32 0 30 7 36 2 33 12 26 17 31 14 26 22 21 23 19 30 16 24 11 22 5 15 11 17 4 11Z", INK, 1.8],
		["M7 8L14 13 11 13Z M30 8L24 14 24 12Z M12 16Q18 8 25 15Q19 22 12 16Z", BONE, 0.0],
		["M17 15L19 13 21 15 19 18 17 17Z", INK, 0.0]]],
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
	"+": [18.0, "M7 6 L11 5 11 13 18 12 17 16 11 17 10 24 6 25 7 17 0 18 0 14 7 13 Z"],
}
const TRACKING := 4.1

static var _cache := {}


## Draws a stamp with its box's top left at `at`; `s` is Control units per stamp unit.
static func draw(ci: CanvasItem, name: String, at: Vector2, s := 1.0, modulate := Color.WHITE) -> void:
	var spec: Array = STAMPS[name]
	_blit(ci, name, spec[0], spec[1], at, s, modulate)


static func size(name: String) -> Vector2:
	return STAMPS[name][0]


## Draws `text` (digits and +) with its cap top at `at`; returns the width drawn.
static func number(ci: CanvasItem, text: String, at: Vector2, s := 1.0, modulate := Color.WHITE, fill := INK) -> float:
	var x := 0.0
	for ch in text:
		if not GLYPHS.has(ch):
			x += 10.0 * s
			continue
		var g: Array = GLYPHS[ch]
		_blit(ci, "#%s%s" % [ch, fill], Vector2(g[0], 30), [[g[1], fill, 2.3]], at + Vector2(x, 0), s, modulate)
		x += (g[0] + TRACKING) * s
	return maxf(0.0, x - TRACKING * s)


static func number_width(text: String, s := 1.0) -> float:
	var x := 0.0
	for ch in text:
		x += (float(GLYPHS[ch][0]) if GLYPHS.has(ch) else 6.0) + TRACKING
	return maxf(0.0, x - TRACKING) * s


## A one-off stamp (not cached): the caller keeps the texture.
static func raster(box: Vector2, layers: Array, px: float) -> ImageTexture:
	var svg := PackedStringArray()
	svg.append('<svg xmlns="http://www.w3.org/2000/svg" width="%.3f" height="%.3f" viewBox="%.3f %.3f %.3f %.3f">' % [
		box.x + PAD * 2, box.y + PAD * 2, -PAD, -PAD, box.x + PAD * 2, box.y + PAD * 2])
	for l: Array in layers:
		if float(l[2]) > 0.0:
			svg.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.3f" stroke-linejoin="round" fill-rule="evenodd"/>' % [l[0], BONE, BONE, float(l[2]) * 2.0])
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


static func _blit(ci: CanvasItem, key: String, box: Vector2, layers: Array, at: Vector2, s: float, modulate: Color) -> void:
	# Quantised, so a scale tween reuses a few rasters instead of one per frame.
	# Rounded up, so a stamp is never stretched.
	var px := ceilf(maxf(0.25, pixel_scale(ci) * s) * 4.0 - 0.02) / 4.0
	var id := "%s@%.2f%s" % [key, px, EnemyInk.current if EnemyInk.on else ""]
	var tex: Texture2D = _cache.get(id)
	if tex == null:
		if _cache.size() > 400:
			_cache.clear()
		tex = raster(box, layers, px)
		_cache[id] = tex
	if tex != null:
		ci.draw_texture_rect(tex, Rect2(at - Vector2.ONE * PAD * s, (box + Vector2.ONE * PAD * 2) * s), false, modulate)
