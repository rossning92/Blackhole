# Makefile for Blackhole project initialization

# 初始化命令
.PHONY: init
init:
	@echo "Creating virtual environment..."
	uv venv
	@echo "Installing Conan 2.10.0..."
	uv pip install conan==2.10.0
	@echo "Installing project dependencies with Conan..."
	uv conan install . --build=missing -of build/conan
	@echo "Initialization complete."
	cmake --preset conan-default
	@echo "Project ready to be built."


build:
	cmake --build --preset conan-release


run: build
	.\build\conan\Release\Blackhole.exe