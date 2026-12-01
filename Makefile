.PHONY: build
build:
	mkdir -p build
	swiftc -O src/CuePane.swift -o build/CuePane
