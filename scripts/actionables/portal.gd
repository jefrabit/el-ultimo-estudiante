extends Actionable
class_name Portal

@export var portal_data: PortalResource
var map_controller: MapController
var portal_destination: String = ''

## Called when the node enters the scene tree => void:
## Initializes the MapController reference and computes the destination string.
func _ready() -> void:
	super()
	map_controller = get_node("/root/World/MapController")
	assert(map_controller != null, "Portal: MapController not found at '/root/World/MapController'")
	portal_destination = get_destination_str()

## Called when the player interacts with this portal => void:
## Triggers the teleport sequence.
func action() -> void:
	teleport()

## Calls the MapController to render the destination map and teleport the player => void:
func teleport() -> void:
	assert(map_controller != null, "Portal: MapController not set")
	if !portal_data:
		push_error("Portal: portal_data is null")
		return
	var dest_map   : String = portal_data.destination_map
	var dest_portal: String = portal_data.destination_portal_name
	print("Portal: teleporting to '%s' on map '%s'" % [dest_portal, dest_map])
	map_controller.teleport_to(dest_map, dest_portal)

## Builds the destination string from the PortalResource => String:
func get_destination_str() -> String:
	if !portal_data:
		return ""
	return "%s %s" % [portal_data.destination_map, portal_data.destination_portal_name]
