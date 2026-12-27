# Asynchronous FIFO | Dual-Clock RTL Design

**Parameterized asynchronous first-in, first-out buffer in Verilog** · Ritesh Bhakare

A dual-clock FIFO that transfers buffered data between independent write and read clock domains. Binary pointers address the memory; Gray-coded pointers cross the clock boundary through two-stage synchronizers and are used for full/empty detection.

## Design highlights

- Independent write and read clocks, with active-low domain-local resets.
- Parameterized data width and FIFO depth (default: 8 entries × 8 bits).
- Binary-to-Gray conversion for cross-domain pointer exchange.
- Two-flip-flop pointer synchronizers in both directions.
- Registered full and empty flags using next-pointer comparisons.
- Write and read operations are blocked while full and empty, respectively.
- Registered read data from a dual-clock RTL memory array.

## Architecture

```mermaid
flowchart LR
    subgraph W["Write clock domain"]
        WI["data_in / w_en"]
        WP["Write pointer handler"]
        RS["2-stage read pointer synchronizer"]
        WF["full"]
        RS --> WP
        WP --> WF
    end
    subgraph R["Read clock domain"]
        RI["r_en"]
        RP["Read pointer handler"]
        WS["2-stage write pointer synchronizer"]
        RE["empty"]
        DO["data_out"]
        WS --> RP
        RP --> RE
    end
    MEM["Dual-clock FIFO memory"]
    WI --> MEM
    WI --> WP
    WP -->|"binary write address"| MEM
    RP -->|"binary read address"| MEM
    RI --> RP
    RI --> MEM
    WF --> MEM
    RE --> MEM
    WP -->|"Gray write pointer"| WS
    RP -->|"Gray read pointer"| RS
    MEM --> DO
```

The illustration is a functional architecture, not a synthesized netlist. Pointer synchronization reduces metastability propagation risk; implementation and timing constraints are still required for reliable hardware CDC.

## Module hierarchy

| Module | Responsibility |
|---|---|
| `top_async_fifo` | Top-level integration and pointer-width calculation |
| `fifo_memory` | Write/read storage with separate clocked ports |
| `wptr_handler` | Binary and Gray write pointers; registered full detection |
| `rptr_handler` | Binary and Gray read pointers; registered empty detection |
| `two_flip_flop_synchronizer` | Two-stage synchronization of a Gray-coded pointer |

## Parameters

| Parameter | Default | Supported configuration |
|---|---:|---|
| DEPTH | 8 | Power of two, at least 4 for the current full-comparison expression |
| DATA_WIDTH | 8 | Positive data width |
| PTR_WIDTH | 3 for DEPTH=8 | Derived internally as $clog2(DEPTH); pointers have one extra wrap bit |

## Interface

| Signal | Direction | Domain | Function |
|---|---|---|---|
| wclk | Input | Write | Write clock |
| wrst_n | Input | Write | Active-low asynchronous write-side reset |
| w_en | Input | Write | Write request |
| data_in | Input | Write | Data to enqueue |
| full | Output | Write | Write blocked when asserted |
| rclk | Input | Read | Read clock |
| rrst_n | Input | Read | Active-low asynchronous read-side reset |
| r_en | Input | Read | Read request |
| data_out | Output | Read | Registered data from an accepted read |
| empty | Output | Read | Read blocked when asserted |

A write is accepted on a rising edge of wclk when w_en is high and full is low. A read is accepted on a rising edge of rclk when r_en is high and empty is low. data_out is not initialized by reset; it becomes meaningful after a successful read and otherwise holds its previous value.

## Pointer and flag logic

For a binary pointer b, the Gray encoding is g = b XOR (b >> 1). Each domain updates its own binary and Gray pointers and receives the opposite Gray pointer through a two-stage synchronizer.

- **Empty:** the next read Gray pointer equals the synchronized write Gray pointer.
- **Full:** the next write Gray pointer equals the synchronized read Gray pointer with its two most significant bits inverted.
- Flag deassertion may be delayed by synchronization and flag-register latency.

## Verification

The supplied directed Verilog testbench uses independent 10 ns write and 14 ns read clock periods and exercises:

1. Filling the default eight-entry FIFO.
2. Checking the full flag.
3. Reading eight entries (data values printed for inspection).
4. Checking the empty flag.
5. Overlapping read and write requests.

The original testbench checks full/empty with printed PASS/FAIL messages; it does not compare all data against a scoreboard or automatically fail the simulator. The uploaded archive contains no simulation logs or waveform screenshot. Simulation has **not been independently rerun** for this repository preparation.

See [verification notes](docs/verification.md) for expected behavior and recommended corner cases.

## Run the supplied testbench

### Vivado

1. Create an RTL project for your target FPGA.
2. Add all five files in `rtl/` as design sources and set `top_async_fifo` as the design top.
3. Add `tb/top_async_fifo_tb.v` as a simulation source and set `top_async_fifo_tb` as the simulation top.
4. Run behavioral simulation until the testbench finishes; inspect full/empty, data signals and binary/Gray pointers.

### Icarus Verilog (alternative)

From the repository root, with Icarus Verilog installed:

```sh
mkdir -p build
iverilog -g2012 -s top_async_fifo_tb -o build/fifo.vvp rtl/*.v tb/top_async_fifo_tb.v
vvp build/fifo.vvp
```

## Repository layout

```text
rtl/
  top_async_fifo.v
  fifo_memory.v
  wptr_handler.v
  rptr_handler.v
  two_flip_flop_synchronizer.v
tb/
  top_async_fifo_tb.v
docs/
  verification.md
.gitignore
README.md
```

## Scope and limitations

This is a functional RTL implementation. Use coordinated initialization of both domains with requests held inactive during reset; arbitrary unilateral resets during traffic are not verified and can invalidate FIFO contents. Synchronize reset deassertion and constrain Gray-pointer crossing paths appropriately for the target technology. The current depth range is limited as noted above; no synthesis, static timing, formal CDC, or board-validation evidence was supplied. RTL and testbench are retained as provided.

**Author:** Ritesh Diliprao Bhakare · RTL Design and Digital Hardware
