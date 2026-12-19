<div align="center">

# The Court of the 3k+1 King

**A 3k+1 (Collatz) sequence generator on the Nexys A7 FPGA, built two ways.**

![VHDL](https://img.shields.io/badge/VHDL-RTL-orange)
![FPGA](https://img.shields.io/badge/FPGA-Artix--7%20100T-orange)
![Board](https://img.shields.io/badge/Board-Nexys%20A7-orange)


</div>

## Objective

The design searches for the **first number whose 3k+1 sequence has at least 9 terms**:

| Number | Sequence | Terms |
|:---:|:---|:---:|
| 1 | 1 | 1 |
| 2 | 2 1 | 2 |
| 3 | 3 10 5 16 8 4 2 1 | 8 |
| 4 | 4 2 1 | 3 |
| 5 | 5 16 8 4 2 1 | 6 |
| **6** | **6 3 10 5 16 8 4 2 1** | **9** |

When the answer is found, the search freezes, the `done` LED turns on, and the 7-segment display shows the result.

The same algorithm is built **two ways**:

- **Part 1:** one single clocked process
- **Part 2:** an ASM-based control unit (Moore FSM) with a separate datapath

## Demo
<div align="center">


https://github.com/user-attachments/assets/35d76e0e-d342-4619-873c-1124db325b11


</div>


## Part 1: Single clocked process

Each rising edge of a 1 Hz clock does one step of the loop:

| Condition | Action |
|---|---|
| term = 1 and length < 9 | load the next number, length = 1 |
| term = 1 and length ≥ 9 | done = 1, everything freezes |
| term is even (`term(0) = '0'`) | term = term / 2 (right shift) |
| term is odd | term = 3 × term + 1 (resized to 7 bits) |

> **The signal trap:** when a new number starts, `term` is loaded with `number + 1`, not `number`. A signal only takes its new value after the process suspends, so `number` would still give the old value.

**Display:** AN4 shows `number`, AN1 and AN0 show `term` in hexadecimal.


## Part 2: Control unit + datapath

Eight states, each with one clear job. The current state name is shown live on the left four digits.

| State | On display | Job |
|---|:---:|---|
| `reset_state` | `rESt` | number, term, length = 1, done = 0 |
| `test_state` | `tESt` | checks term = 1 and length < 9 |
| `increment_state` | `Inc` | number + 1 |
| `reload_term_state` | `LoAd` | term = number, length = 1 |
| `generate_state` | `GEn` | length + 1, checks if term is even |
| `div_2_state` | `HALF` | term / 2 |
| `mult_add_state` | `Add` | term = 3 × term + 1 |
| `done_state` | `donE` | done = 1, stays here until reset |

- **10 control signals** from the control unit to the datapath
- **3 status signals** back: `term_eq_1`, `term_is_even`, `length_lt_9`
- Every control signal has a default `'0'`, so **no latches are inferred**

**Display:** AN7 to AN4 show the state name, AN3 shows `number`, AN1 and AN0 show `term`.


 ## ASM chart
 <div align="center">
<img src="docs/asm_chart/asm_chart.png" alt="ASM chart" width="500">
 </div>

## Datapath and control unit
 <div align="center">
<img src="docs/datapath_diagram/datapath_control.png" alt="Datapath and control unit" width="700">

</div>



## Synthesis Results

| | Part 1 | Part 2 |
|---|:---:|:---:|
| Structure | One clocked process | Control unit + datapath |
| Clock edges from reset to done | **29** | **87** |
| Flip-flops | 64 | 67 |
| LUT cells after synthesis | 85 | 106 |
| Inferred latches | 0 | 0 |
| Async reset | All algorithm registers | State register only |

Both designs stop at **number = 6 with 9 terms**. Part 2 is three times slower because each new term takes three states, but the FSM makes every operation explicit and easy to follow.

## Board pins

| Signal | Pin | On board |
|---|:---:|---|
| `clk_in` | E3 | 100 MHz oscillator |
| `reset` | N17 | Centre button (BTNC) |
| `done_out` | V11 | Green LED |
| `an[7:0]`, `sseg[7:0]` | — | 7-segment display (active-low) |

## Board photo

<p align="center">
    <img src="docs/board_photo/board_photo.jpg" alt="Board showing donE 6" width="450">
</p>

---

Schematics: [Part 1 RTL](docs/schematics/part1_process/RTL_schematic.pdf) · [Part 2 RTL](docs/schematics/part2_asm/RTL_schematic.pdf)
Waveforms: [Part 1](docs/waveforms/part1_process/waveP1.pdf) · [Part 2 full](docs/waveforms/part2_asm/fullWaveP2.pdf)

