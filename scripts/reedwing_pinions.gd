extends RefCounted

const TEXTURE=preload("res://assets/sprites/reedwing-pinions.png")
const COLUMNS=3
const ROWS=3
const PIXEL_SIZE=.022
const BACK_HEIGHT=.37

static func frame(facing: String,clock: float) -> int:
 var row=2 if facing=="north" else 1 if facing in ["east","west"] else 0
 return row*COLUMNS+[0,1,2,1][int(clock*6)%4]

static func region(index: int) -> Rect2:
 var cell=TEXTURE.get_size()/Vector2(COLUMNS,ROWS)
 return Rect2(cell*Vector2(index%COLUMNS,floori(float(index)/COLUMNS)),cell)
