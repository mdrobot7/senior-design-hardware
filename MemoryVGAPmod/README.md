# Hardware
## VGA
The VGA spec is below:
- Color (R, G, B): Analog signal, 0 - 0.7VDC for off - full color. Terminated with a 75R load in the display.
- Sync (HSync, VSync): 3.3V TTL logic

We need a DAC to convert our 8 bit pixels (3 bits red, 3 green, 2 blue) to analog color signals. The method with the fewest components is a resistor network with one resistor per bit. You could use an R2R ladder (Digilent does it in their [VGA PMOD](https://digilent.com/shop/pmod-vga-video-graphics-array/)), but that's more parts. We will eventually move this on-chip, so fewer parts is better.

To find the resistances, we set up the circuit as a resistor divider with one bit's resistor on top and the remaining resistors and the 75 ohm termination on the bottom. From there it's a simple system solve. $B_0$ is the LSB here and we're using 3.3V IO.

$$
\text{Blue channel: } B_0, B_1 \\

\text{Blue channel voltage steps: } \frac{0.7V}{B_{max} - 1} = 0.233V/LSB
$$

$$ 0.233V = 3.3V \frac{R_{B1}\ ||\ 75\Omega}{R_{B0} + R_{B1}\ ||\ 75\Omega} $$

$$ 0.466V = 3.3V \frac{R_{B0}\ ||\ 75\Omega}{R_{B1} + R_{B0}\ ||\ 75\Omega} $$

$$ \text{Solve with a calculator: } R_{B0} = 837\Omega, R_{B1} = 418\Omega $$

Red and green channels use identical ladders, using 3 bits and 3 resistors this time. We'll use red.

$$
\text{Red channel: } R_0, R_1, R_2 \\

\text{Red channel voltage steps: } \frac{0.7V}{R_{max} - 1} = 0.1V/LSB
$$

$$ 0.1V = 3.3V \frac{R_{R1}\ ||\ R_{R2}\ ||\ 75\Omega}{R_{R0} + R_{R1}\ ||\ R_{R2}\ ||\ 75\Omega} $$

$$ 0.2V = 3.3V \frac{R_{R0}\ ||\ R_{R2}\ ||\ 75\Omega}{R_{R1} + R_{R0}\ ||\ R_{R2}\ ||\ 75\Omega} $$

$$ 0.4V = 3.3V \frac{R_{R0}\ ||\ R_{R1}\ ||\ 75\Omega}{R_{R2} + R_{R0}\ ||\ R_{R1}\ ||\ 75\Omega} $$

$$ \text{Solve with a calculator: } R_{R0} = 1950\Omega, R_{R1} = 975\Omega, R_{R2} = 487\Omega $$



matching parameters: matching one resistor to another on a single die

typically multiple resistors on the same die will be very close to each other, but not close to the absolute truth

variability of params for transistors is going to be bigger than the variability of resistors. Just use resistors


resistor trim topology. art of analog layout by alan hastings

analog test bus
