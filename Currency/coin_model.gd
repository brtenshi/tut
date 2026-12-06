extends Node3D


func blink():
	$AnimationTree.set("parameters/OneShot/request", true)
