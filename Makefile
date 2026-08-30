.PHONY: setup build play build-labyrinth play-labyrinth

setup:
	./setup.sh $(VARIANT)

build: build-labyrinth

play: play-labyrinth

build-labyrinth:
	./build-labyrinth.sh

play-labyrinth:
	./play-labyrinth.sh
