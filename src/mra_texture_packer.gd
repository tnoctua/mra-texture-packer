# This file is 

@tool
class_name MraTexturePackerPlugin
extends EditorPlugin
## MRA Texture Packer editor plugin
##
## This editor tool combines three equally-sized, non-color images into a singe RGB8 output.
## It is designed to merge metallic, roughness, and ambient-occlusion maps together, but can
## work just fine with other textures given the above condtions are met.


## MRA editor dock scene
const MRA_DOCK_SCENE: String = &"./mra_texture_packer_dock.tscn"
## MRA editor dock node
var mra_dock: Control


func _enter_tree() -> void:
	mra_dock = preload(MRA_DOCK_SCENE).instantiate()
	add_control_to_dock(DOCK_SLOT_LEFT_BR, mra_dock)


func _exit_tree() -> void:
	remove_control_from_docks(mra_dock)
	mra_dock.free()


## Loads the textures from provided paths and bakes an MRA map, returning it as an image.
static func bake_mra(metallic: String, roughness: String, ambient_occlusion: String) -> Image:
	# Re-usable stop flag
	var error_flag = false
	
	# Check paths for valid resources
	if (!ResourceLoader.exists(metallic)):
		error_flag = true
		printerr("Resource does not exist: ", metallic)
	if (!ResourceLoader.exists(roughness)):
		error_flag = true
		printerr("Resource does not exist: ", roughness)
	if (!ResourceLoader.exists(ambient_occlusion)):
		error_flag = true
		printerr("Resource does not exist: ", ambient_occlusion)
	if (error_flag):
		printerr("Unable to bake MRA map; Invalid texture location(s)!")
		return null
	
	# Load images from file
	# NOTE: This will cause errors from (core/io/image.cpp) because of the "res://" path.
	#       There is no way to suppress this type of warning as of 4.6 when this was written.
	#       This code is for an editor tool, the warning is benign in this use case.
	var met: Image = Image.load_from_file(metallic)
	var rou: Image = Image.load_from_file(roughness)
	var amb: Image = Image.load_from_file(ambient_occlusion)
	
	# Check image sizes
	var width: int = met.get_width()
	var height: int = met.get_height()
	if ((width != rou.get_width()) || (width != amb.get_width())):
		error_flag = true
		printerr("Different texture widths; Ensure all textures have the same dimensions!")
	if ((height != rou.get_height()) || (height != amb.get_height())):
		error_flag = true
		printerr("Different texture heights; Ensure all textures have the same dimensions!")
	if (error_flag):
		printerr("Unable to bake MRA map; Invalid dimensions!")
		return null
	
	# Get image data
	var met_data: PackedByteArray = met.get_data()
	var rou_data: PackedByteArray = rou.get_data()
	var amb_data: PackedByteArray = amb.get_data()
	
	# Check image data length
	if ((met_data.size() != rou_data.size()) || (met_data.size() != amb_data.size())):
		error_flag = true
		printerr("Unequal data sizes; [met:%s, rou:%s, amb:%s]" % [met_data.size(), rou_data.size(), amb_data.size()])
	if (error_flag):
		printerr("Unable to bake MRA map; Unequal data sizes!")
		return null
	
	# Build MRA image data
	var mra_data: PackedByteArray = []
	var i: int = 0
	while (i < width*height):
		mra_data.append(met_data[i])
		mra_data.append(rou_data[i])
		mra_data.append(amb_data[i])
		i += 1
	
	return Image.create_from_data(width, height, false, Image.FORMAT_RGB8, mra_data)


## Returns a formatted string with the current date and time.
static func get_timestamp() -> String:
	# TODO: Fix - stamps come out without leading zeros for single digits
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	return "%s-%s-%s_%s-%s-%s" % [dt["year"], dt["month"], dt["day"], dt["hour"], dt["minute"], dt["second"]]


## Bakes an MRA map and saves it to a chosen destination using three provided texture paths.
static func save_mra(metallic: String, roughness: String, ambient_occlusion: String, destination: String = "res://") -> void:
	var output: String = "%s/mra_%s.png" % [destination, get_timestamp()]
	print("[MRA Texture Packer] Baking MRA map to \"%s\"" % output)
	var mra = bake_mra(metallic, roughness, ambient_occlusion)
	if (mra != null && mra.save_png(output) == OK):
		print("[MRA Texture Packer] Success!")
