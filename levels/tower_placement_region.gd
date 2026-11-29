class_name TowerPlacementRegion
extends Polygon2D


func allows_placement(world_position: Vector2) -> bool:
	var local_position := to_local(world_position)

	return Geometry2D.is_point_in_polygon(
		local_position,
		polygon
	)
