# Metronome on the HCS12 (Dragon12-Plus2)

Final project for EE 3780 Introduction to Microprocessors at UW–Platteville (Fall 2017), by Brandon Dane, Gavin Loescher, Paul Rod, Jason Witt and Hazem Younis.

The program asks for a tempo over the D-Bug12 terminal (30 to 220 beats per minute), converts the typed ASCII digits to a number, and uses the real-time interrupt (RTI) to time each tick, flashing the LEDs and sounding the board's speaker. DIP switches choose between beats per minute and beats per second.

| File | What it is |
|---|---|
| `metronome.asm` | HCS12 assembly (MiniIDE) |
| `docs/report.pdf` | Final report, including design problems we hit and a cost discussion |
| `docs/presentation.pptx` | Final presentation |

`metronome.asm` includes `hcs12.inc`, the register definitions file used in the course.

More projects: [hazem-af-younis.github.io/projects](https://hazem-af-younis.github.io/projects/)
