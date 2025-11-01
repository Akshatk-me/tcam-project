# TCAM array VLSI project

Creating a short 16x32 TCAM with single-cycle lookup and priority encoder 

## Design rationale / decisions (keeps implementation simple and robust)

Storage primitive: implement TCAM cells as simple registers (synthesizable reg [31:0] data [0:15] and reg [31:0] mask [0:15]). For a small project and no physical tapeout this is simplest and maps to block-RAM / flops in ASIC flow.

Ternary match semantics: choose mask=1 → “don’t care” for that bit (i.e., masked bit always matches). So per-bit match = mask[b] | (data[b] == key[b]).

Single-cycle lookup latency: define as “one clock cycle from issuing a search request to result valid.” Implementation: sample search key and do combinational match in the cycle, register result so it is presented one cycle later (this gives deterministic timing and is synthesis-friendly). If you want zero-cycle (combinational) latency, you can, but that stresses timing. One cycle is safer.

Writes: separate write enables for data and mask bits. Writes are synchronous on clock edge. Define policy: avoid concurrent write + search to the same row in same cycle (policy: software/host must not issue both in same cycle). If both are issued, behavior is implementation dependent; recommend arbiter for real system. For the project, document that write and search must be separate cycles.

Priority encoder: choose lowest-address-first priority by default (row 0 highest priority). Parameterizable if you want MSB-first.

Concurrency model: either stall search while write occurs or let write take effect next cycle—pick one and document. In the provided RTL we will require that writes not be concurrent with search requests


## Verification plan 

1. Unit tests (RTL-level):

- deterministic tests: write then readback via searches; mask-only writes; data-only writes.

- edge cases: all-zero key, all-ones key, all-mask (every row masked), no-match case, multiple-match case (ensure priority).

- concurrency checks: write + search same cycle (document expected behaviour).

2. Randomized tests: random writes and random searches; maintain golden model in Python/Perl that simulates memory+mask and check RTL outputs for many cycles.

3. Formal checks / assertions: use SVA to assert that valid is asserted only when search_req was asserted previous cycle; assert that match_index corresponds to first set bit of match_vector.

4. Synthesis & linting: run lint (e.g., verilator or yosys lint). Synthesize with your target flow to check inferred latches etc.

5. Timing: run static timing analysis after synthesis to ensure single-cycle path fits your target frequency (the search combinational logic depth is: 32-bit XNOR + OR-with-mask + 32-bit reduction AND + 16-to-4 encoder -> that can be fairly deep; if frequency is too aggressive, pipeline the search). 
