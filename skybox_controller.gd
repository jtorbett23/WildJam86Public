extends WorldEnvironment # We're modifying the sky material that is on a WorldEnvironment, so extend from there.

func _ready():
	var moon_dir = $"../Moon".get_global_transform().basis.z; # This is our forward direction pointing towards the moon
	environment.sky.sky_material.set_shader_parameter('moon_dir', moon_dir); # Update sky material with moon direction
