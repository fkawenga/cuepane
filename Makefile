.PHONY: build app test
SWIFTC ?= swiftc
MODULE_CACHE ?= build/module-cache
build:
	mkdir -p build
	$(SWIFTC) -module-cache-path $(MODULE_CACHE) -O src/CuePane.swift -o build/CuePane
app: build
	mkdir -p build/CuePane.app/Contents/MacOS build/CuePane.app/Contents/Resources
	cp build/CuePane build/CuePane.app/Contents/MacOS/CuePane
	cp scripts/Info.plist build/CuePane.app/Contents/Info.plist
	cp examples/demo.txt build/CuePane.app/Contents/Resources/demo.txt
	@echo 'Open build/CuePane.app. Use the CuePane menu bar item to load your script.'
test:
	node --test tests/*.test.cjs
