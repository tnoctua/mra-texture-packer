@tool
class_name MraTexturePackerDock
extends VBoxContainer
## MRA Texture Packer editor dock driver
##
## This script provides functionality to the MRA Texture Packer dock scene.

## Reference to the button for selecting a metallic texture.
@onready var metallic_preview: TextureButton = $TextureSelectionContainer/TextureSelectionHBox/MetallicVBox/TextureButton
## Reference to the metallic texture file dialog.
@onready var metallic_dialog: FileDialog = $TextureSelectionContainer/TextureSelectionHBox/MetallicVBox/FileDialog
## Reference to the button for selecting a roughness texture.
@onready var roughness_preview: TextureButton = $TextureSelectionContainer/TextureSelectionHBox/RoughnessVBox/TextureButton
## Reference to the roughness texture file dialog.
@onready var roughness_dialog: FileDialog = $TextureSelectionContainer/TextureSelectionHBox/RoughnessVBox/FileDialog
## Reference to the button for selecting a ambient-occlusion texture.
@onready var ambient_oclussion_preview: TextureButton = $TextureSelectionContainer/TextureSelectionHBox/AmbientOcclusionVBox/TextureButton
## Reference to the ambient-occlusion texture file dialog.
@onready var ambient_occlusion_dialog: FileDialog = $TextureSelectionContainer/TextureSelectionHBox/AmbientOcclusionVBox/FileDialog
## Reference to the button for selecting the output directory.
@onready var destination_button: Button = $OutputSelectionContainer/Button
## Reference to the output destination file dialog.
@onready var destination_dialog: FileDialog = $OutputSelectionContainer/FileDialog

## Path to the selected metallic texture.
var metallic_path: String = "res://addons/mra_texture_packer/sample/0.png"
## Path to the selected rougness texture.
var roughness_path: String = "res://addons/mra_texture_packer/sample/1.png"
## Path to the selected ambient-occlusion texture.
var ambient_occlusion_path: String = "res://addons/mra_texture_packer/sample/2.png"
## Path to the desired output directory.
var destination_path: String = "res://"


## Validates if the provided path is a texture resource and returns the result.
func check_input(path: String) -> bool:
	var resource = load(path)
	if (resource == null || !resource.has_method(&"get_image")):
		printerr("File selected is not a Texture: \"%s\"" % path)
		return false
	return true


func _on_bake_button_pressed() -> void:
	MraTexturePackerPlugin.save_mra(metallic_path, roughness_path, ambient_occlusion_path, destination_path)


func _on_metallic_file_selected(path: String) -> void:
	if (check_input(path)):
		metallic_path = path
		metallic_preview.texture_normal = load(metallic_path)


func _on_roughness_file_selected(path: String) -> void:
	if (check_input(path)):
		roughness_path = path
		roughness_preview.texture_normal = load(roughness_path)


func _on_ambient_file_selected(path: String) -> void:
	if (check_input(path)):
		ambient_occlusion_path = path
		ambient_oclussion_preview.texture_normal = load(ambient_occlusion_path)


func _on_destination_path_selected(path: String) -> void:
	destination_path = path
	destination_button.text = destination_path


func _on_metallic_button_pressed() -> void:
	metallic_dialog.popup_file_dialog()


func _on_roughness_button_pressed() -> void:
	roughness_dialog.popup_file_dialog()


func _on_ambient_occlusion_button_pressed() -> void:
	ambient_occlusion_dialog.popup_file_dialog()


func _on_destination_button_pressed() -> void:
	destination_dialog.popup_file_dialog()
