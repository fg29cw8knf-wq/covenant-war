class_name BakedShaders
extends Resource
## One of every kind of material the game makes in its code, kept in a file
## so the Mac's and the iPhone's builds can bake their shaders into the app
## (ShaderCensus, 16 December). Godot's shader baker only reaches materials
## that are in the project's files; nearly all of this game's are made in
## code as they're wanted (234 places make a StandardMaterial3D, 49 write a
## shader as text, 39 make a particle material), so the bake of 16 December
## reached almost none of what the game draws and the first launch was no
## quicker. The game never loads this file: it's here to be read by the
## export.
@export var materials: Array[Material] = []
