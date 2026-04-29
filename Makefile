.PHONY: build configure run

configure:
	cmake --preset "Clang+Ninja"

build:
	cmake --build --preset "Clang+Ninja"

run: build
	build/RelWithDebInfo/youpi.exe
