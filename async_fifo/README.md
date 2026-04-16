# Async FIFO RTL Example

[![RTL CI](https://github.com/<OWNER>/<REPO>/actions/workflows/rtl-ci.yml/badge.svg)](https://github.com/<OWNER>/<REPO>/actions/workflows/rtl-ci.yml)

Simple Verilog RTL project with two computation modules in different clock domains:

- `multiply_unit` runs in `clk_mul` domain and generates products.
- `adder_unit` runs in `clk_add` domain and consumes values received through `async_fifo`.
- `async_fifo` safely bridges the two asynchronous clocks.

## Project layout

- `rtl/async_fifo.v` - asynchronous FIFO with Gray-code pointers
- `rtl/multiply_unit.v` - combinational multiplier module
- `rtl/adder_unit.v` - combinational adder module
- `rtl/top_async_pipeline.v` - top-level integration
- `tb/tb_top_async_pipeline.v` - simulation testbench with two clocks
- `Makefile` - open-source tool commands

## Tool setup

### macOS

```bash
make deps-macos
```

### Ubuntu/Debian

```bash
make deps-ubuntu
```

## Build and simulate

```bash
make lint
make run
```

If you prefer zero local installs, use Docker:

```bash
make docker-lint
make docker-run
```

Expected simulation behavior:

- Two unrelated clocks (`100 MHz` and `~71.4 MHz`) run concurrently.
- Multiplied values cross the async FIFO.
- Add results are printed when valid.
- VCD waveform is generated at `sim/waves.vcd`.

## View waveforms

```bash
make view
```
