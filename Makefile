.PHONY: all cmake_confg clean run

all: cmake_confg
	cmake --build build

run: all
	./build/Blackhole

cmake_confg:
	@if ! [ -d build ]; then \
		echo 'Config...' && \
		cmake -DCMAKE_BUILD_TYPE=Release -S . -B build -G Ninja; \
	fi

clean:
	cmake --build build --target clean
