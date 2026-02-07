# MRA Texture Packer

<img src="sample/example.png" alt="MRA Texture Packer Example"/>

## About
This Godot editor plugin provides an easy way to combine three equally-sized, non-color textures into a single RGB output.

MRA stands for metallic, roughness, ambient-occlusion.  This plugin was designed to help optimize PBR assets.

## Known Issues
- ### WARNING: Loaded resource as image file ...
  There is no way to suppress this editor warning as of Godot 4.6 and since this is an editor tool, the warning is benign albiet spammy.
- ### Distorted Output
  This is most likely some input image(s) have an alpha channel, remove it in an image editor and try again.
- ### Unequal Data Sizes
  This happens when the color depth is inconsistent between the images or if an image has an extra channel (alpha).
- ### Invalid Dimensions / Different Texture Width/Height
  The resolution of all three input images must be the same.
