# planet_fighters V1
a game with procedural planets in godot 4.8 :)

![gameplay](res://Screenshot 2026-12-24 at 3.21.14 pm.png)

WHAT IS IT - 1. A cool thingy where u can make different procedural planets
			 2.~~A survival game where u make bases and fight aliens~~ - work in progress
			
## TECH STACK
	GODOT 4.8 Gdscript and Gdshader 
	Shader inspired from cel shander and [sky shader](https://godotshaders.com/shader/space-background/) on Gdshader website
	
## Why I made it
I Love procedural stuff and good looking shaders in godot

## How I made it
### The gen code -
	`planet_gen.gd`
	the planet starts out with a smooth sphere
	@tool helps the planet update real time in the editor
	
	after the sphere is made very very basically what happens is each vertex is extended or moved
	acc. to its terrain height (`generate()`) which is all decided by that random noise texture u chose in 
	the resource. Its also stored as vertex color
	
### NAVIGATION (proto)
	`build_nav_graph` A* navigation i learned from udemy godot course that im proud of
	very complex check out on [this website](https://medium.com/@mscansian/a-with-navigation-meshes-246fd9e72424). Though there is still some problems with this
	

## AI DECLARATION
	Somee bugs were solved with ai like-
	`_get_or_add_midpoint()` Stops neighbouring triangles from creating duplicate points
	and managing and updating the shader acc . to the vertex height
	
