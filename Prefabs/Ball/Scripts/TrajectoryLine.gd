extends Node2D

@export var max_length: float = 160.0
@export var line_color: Color = Color(0.4, 0.8, 1.0, 0.8)
@export var line_width: float = 10.0
@export var is_visible: bool = false

@export var gravity_match_multiplier: float = 2.15
@export var planet_bounce_restitution: float = 0.5 # Упругость отскока (от 0 до 1)
@export var max_bounces: int = 2                 # Строго 2 отскока

@onready var ball: RigidBody2D = get_parent()
var predicted_points: PackedVector2Array = []

func _draw():
	if is_visible and predicted_points.size() > 1:
		draw_polyline(predicted_points, line_color, line_width, true)

func update_trajectory(start_pos: Vector2, impulse_vector: Vector2, max_limit: float, power_mult: float):
	var clamped_impulse = impulse_vector.limit_length(max_limit)
	var ball_mass = ball.mass if ball else 1.0
	
	var sim_vel = (clamped_impulse * power_mult) / ball_mass
	var sim_pos = start_pos
	
	predicted_points.clear()
	
	var rendered_points = 30 
	var substeps = 2
	var frame_dt = get_physics_process_delta_time()
	var dt = frame_dt / float(substeps)
	
	var ball_damp = ball.linear_damp if ball else 0.0
	var planets = get_tree().get_nodes_in_group("planets")
	
	var bounce_count = 0
	var stop_sim = false # Флаг для прекращения отрисовки после лимита отскоков
	
	for i in range(rendered_points):
		if stop_sim:
			break
			
		for s in range(substeps):
			if stop_sim:
				break
				
			var total_accel = Vector2.ZERO
			
			for planet in planets:
				var planet_pos = planet.global_position
				var dist = sim_pos.distance_to(planet_pos)
				
				# 1. Проверка твердого тела планеты (для отскока)
				var solid_shape_node = planet.get_node_or_null("CollisionShape2D")
				if solid_shape_node and solid_shape_node.shape is CircleShape2D:
					var solid_radius = solid_shape_node.shape.radius * max(solid_shape_node.global_scale.x, solid_shape_node.global_scale.y)
					
					if dist <= solid_radius and bounce_count < max_bounces:
						var normal = (sim_pos - planet_pos).normalized()
						sim_vel = sim_vel.bounce(normal) * planet_bounce_restitution
						sim_pos = planet_pos + normal * (solid_radius + 2.0)
						bounce_count += 1
						
						# Как только сделали 2-й отскок — останавливаем симуляцию линии
						if bounce_count >= max_bounces:
							stop_sim = true
							break
				
				# 2. Расчет гравитации зоны
				var area = planet.get_node_or_null("GravityArea")
				if area and area.has_node("CollisionShape2D"):
					var col_shape = area.get_node("CollisionShape2D")
					var shape = col_shape.shape
					
					if shape is CircleShape2D:
						var effective_radius = shape.radius * max(col_shape.global_scale.x, col_shape.global_scale.y)
						
						if dist <= effective_radius:
							var planet_gravity = area.gravity
							if "gravity_strength" in planet:
								planet_gravity = planet.gravity_strength
							elif "planet_gravity" in planet:
								planet_gravity = planet.planet_gravity
							
							var direction = (planet_pos - sim_pos).normalized()
							total_accel += direction * (planet_gravity * gravity_match_multiplier)
			
			sim_vel += total_accel * dt
			
			if ball_damp > 0:
				sim_vel *= max(0.0, 1.0 - ball_damp * dt)
				
			sim_pos += sim_vel * dt
		
		if not stop_sim:
			predicted_points.append(to_local(sim_pos))

	is_visible = true
	queue_redraw()

func hide_line():
	is_visible = false
	queue_redraw()
