extends StaticBody2D

var health = 200

func take_damage(damage):
	health -= damage
	print("Arbol: " + str(health))
