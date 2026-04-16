SHELL := /bin/sh

RTL_DIR := rtl
TB_DIR := tb
SIM_DIR := sim
BUILD_DIR := build

TOP_TB := tb_top_async_pipeline
SIM_OUT := $(BUILD_DIR)/$(TOP_TB).out

RTL_SRCS := \
	$(RTL_DIR)/async_fifo.v \
	$(RTL_DIR)/multiply_unit.v \
	$(RTL_DIR)/adder_unit.v \
	$(RTL_DIR)/top_async_pipeline.v

TB_SRCS := $(TB_DIR)/tb_top_async_pipeline.v

.PHONY: all dirs lint sim run view clean deps-macos deps-ubuntu
.PHONY: docker-build docker-lint docker-run

all: lint sim

dirs:
	mkdir -p $(SIM_DIR) $(BUILD_DIR)

lint: dirs
	verilator --lint-only --timing --Wall $(RTL_SRCS) $(TB_SRCS)

sim: dirs
	iverilog -g2012 -Wall -o $(SIM_OUT) $(RTL_SRCS) $(TB_SRCS)

run: sim
	vvp $(SIM_OUT)

view: run
	gtkwave $(SIM_DIR)/waves.vcd

clean:
	rm -rf $(BUILD_DIR) $(SIM_DIR)/waves.vcd

deps-macos:
	brew install icarus-verilog verilator gtkwave

deps-ubuntu:
	sudo apt-get update && sudo apt-get install -y iverilog verilator gtkwave

docker-build:
	docker build -t async-fifo-rtl:latest .

docker-lint: docker-build
	docker run --rm -v "$(PWD):/work" -w /work async-fifo-rtl:latest make lint

docker-run: docker-build
	docker run --rm -v "$(PWD):/work" -w /work async-fifo-rtl:latest make run
