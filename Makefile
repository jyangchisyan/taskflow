.PHONY: build boot test doctor appium

build:
	./scripts/build.sh

boot:
	./scripts/boot-simulator.sh

test:
	./scripts/test.sh

doctor:
	./scripts/env.sh >/dev/null; \
	export DEVELOPER_DIR="$${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"; \
	cd appium-tests && npx appium driver doctor xcuitest

appium:
	cd appium-tests && npx appium
