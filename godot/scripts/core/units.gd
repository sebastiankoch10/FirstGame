class_name U
## Measures and angle helpers shared by game logic and view.
## The game logic counts in the world units of the GameMaker version on the ground plane (x east, y south) with 60
## steps per second, so numbers and timings carry over unchanged. Angles are GameMaker's: degrees, 0 east, 90 north.

const FPS := 60
const DT := 1.0 / 60.0
const UNITS_PER_M := 48.0
const WORLD_HALF := 2048.0          # the origin of the 3D frame: the middle of a floor plan of 4096 units
## Side of the square of the running level (world units): a floor plan 4096, a generated map 6912 (WorldMap sets it).
static var size := 4096.0
const CAM_FOV := 28.0
const CAM_PITCH := 52.0
const CAM_DIST := 1083.0
const VIEW_W := 960.0
const VIEW_H := 540.0
## A height drawn on a figure (art pixels above the feet) as a height in the 3D world that shows at the same place of
## the picture: the camera looks down at CAM_PITCH and shortens every upright by cos(pitch).
const K_UP := 1.6243

## The ground the picture shows around its target: the bounding box of the visible trapezoid (wider and deeper in the
## north), as the logical view of the GameMaker version in a 3D level (w3_camera_follow). Spawns, culling and
## targeting use it. Values follow from CAM_FOV, CAM_PITCH and CAM_DIST.
const VIEW_X := 596.17
const VIEW_TOP := 425.56
const VIEW_BOTTOM := 286.8

## How much wider the picture is than usual (the camera of the game stands back at a vista,
## CameraRig.pull): what the game keeps out of the picture stays out of the wider one too. 1 everywhere else.
static var view_k := 1.0

const TRAIL_RATE := 5.0             # the gold part of a life bar loses this share of itself a second, and at least
const TRAIL_LEAST := 0.15           # this share of the whole life

static func view_rect(x: float, y: float, inset: float = 0.0) -> Rect2:
	return Rect2(x - VIEW_X * view_k + inset, y - VIEW_TOP * view_k + inset, 2.0 * (VIEW_X * view_k - inset), (VIEW_TOP + VIEW_BOTTOM) * view_k - 2.0 * inset)

static func to3(x: float, y: float, h: float = 0.0) -> Vector3:
	return Vector3((x - WORLD_HALF) / UNITS_PER_M, h / UNITS_PER_M, (y - WORLD_HALF) / UNITS_PER_M)

## A point on a figure: art pixels above the feet at ground point (x, y).
static func fig3(x: float, y: float, h_px: float) -> Vector3:
	return to3(x, y, h_px * K_UP)

static func m_to_u(mx: float, my: float) -> Vector2:
	return Vector2(WORLD_HALF + mx * UNITS_PER_M, WORLD_HALF - my * UNITS_PER_M)

static func ldx(l: float, d: float) -> float:
	return l * cos(deg_to_rad(d))

static func ldy(l: float, d: float) -> float:
	return -l * sin(deg_to_rad(d))

static func pdir(x1: float, y1: float, x2: float, y2: float) -> float:
	return fposmod(rad_to_deg(atan2(-(y2 - y1), x2 - x1)), 360.0)

## GameMaker angle_difference(a, b): the shortest way from b to a, -180..180.
static func adiff(a: float, b: float) -> float:
	return fposmod(a - b + 180.0, 360.0) - 180.0

static func pdist(x1: float, y1: float, x2: float, y2: float) -> float:
	return sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1))

## GameMaker round(): half to even.
static func gm_round(v: float) -> int:
	var f := floorf(v)
	var d := v - f
	if d > 0.5:
		return int(f) + 1
	if d < 0.5:
		return int(f)
	return int(f) if int(f) % 2 == 0 else int(f) + 1

## The gold part of a life bar, what was just lost: it runs after the life all the time, the faster the further it is
## behind, so under steady damage it shows only the last moment and never fills the bar (user 26.12.2026).
static func trail(shown: float, hp: float, max_hp: float, dt: float) -> float:
	return maxf(hp, shown - maxf((shown - hp) * TRAIL_RATE, max_hp * TRAIL_LEAST) * dt)

## Index 0..7 of the eight facings for an angle: right, up_right, up, up_left, left, down_left, down, down_right.
static func dir8(angle: float) -> int:
	return int(roundf(fposmod(angle, 360.0) / 45.0)) % 8

const DIR_NAMES: Array[String] = ["right", "up_right", "up", "up_left", "left", "down_left", "down", "down_right"]
