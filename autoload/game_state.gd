extends Node

signal crystal_count_changed(collected: int, total: int)

const TOTAL_CRYSTALS: int = 5

var crystals_collected: int = 0

func collect_crystal() -> void:
	crystals_collected += 1
	
	crystal_count_changed.emit(crystals_collected, TOTAL_CRYSTALS)
	
	print("Crystals: ", crystals_collected, "/", TOTAL_CRYSTALS)

func reset_run() -> void:
	crystals_collected = 0
	crystal_count_changed.emit(crystals_collected, TOTAL_CRYSTALS)
