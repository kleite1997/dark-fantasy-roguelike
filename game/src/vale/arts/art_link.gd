class_name ArtLink
extends Resource
## A way out of one art into another: when it is open, what it asks for, and where in the next one he comes in. This is what
## combos and further grades are made of; the arts themselves know nothing of each other.

enum By { SAME, OTHER, ITSELF }                   # the same button again, the button of the other art, or nobody: it happens
enum When { ALWAYS, HIT, BROKEN, NEAR, ENDED, STOPPED }   # it hit someone; `many` of them broken in reach; someone near; out of ground; stone

@export var to: StringName
@export var by: By = By.SAME
@export var when: When = When.ALWAYS
@export var many: int = 2
@export var near: float = 2.2                     ## metres, for NEAR
@export var first: int = 0                        ## open from this tick
@export var last: int = 999                       ## to this one
@export var grade: int = 1                        ## of the art it leaves
@export var enters: int = 0                       ## first tick of the next art: his body is already part of the way there
