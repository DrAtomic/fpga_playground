1) blink an led at 1Hz. Don't use a clock divider, instead use an enable generator.

2) Count at 1Hz in decimal on some seven segment displays. Look into Binary Coded Decimal (BCD).

3a) Output a pattern on a VGA monitor.

3b) Output text on a VGA monitor, using a font ROM and a character frame buffer.

4) Something pipelined: floating point addition, CORDIC vector rotation algorithm, fast fourier transform. (if you do the floating point addition one, look at the resource usage for it. This is generally why we don't do floating point in FPGAs, and instead use fixed point, both the CORDIC and the FFT should use fixed point maths).

5) Talk to the something outside the FPGA: UART to a PC, SPI / I2C to a sensor / flash. External SRAM.

6) combine parts of 3, 4 and 5. Receive data from somewhere, store it in SRAM, process it, and output it over VGA.
