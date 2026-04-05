# ST7567

Toit driver for the ST7567 monochrome LCD controller. The ST7567 is a
65x132 dot matrix controller commonly used in 128x64 pixel LCD modules.
This package drives the chip over I2C and integrates with the
[pixel-display](https://pkg.toit.io/package/github.com%2Ftoitware%2Ftoit-pixel-display)
package.

See the [ST7567S datasheet](https://www.buydisplay.com/download/ic/ST7567S.pdf)
for programming information.

## Usage

```toit
import gpio
import i2c
import pixel-display show *
import pixel-display.two-color show BLACK WHITE
import font show Font
import st7567 show St7567

main:
  bus := i2c.Bus --sda=(gpio.Pin 32) --scl=(gpio.Pin 33) --frequency=400_000
  driver := St7567 (bus.device St7567.I2C-ADDRESS)
  display := PixelDisplay.two-color driver
  display.background = WHITE

  sans := Font.get "sans10"
  display.add
      Label --x=4 --y=20 --color=BLACK --font=sans --label="Hello,"
  display.add
      Label --x=4 --y=40 --color=BLACK --font=sans --label="ST7567!"
  display.draw
```

The ST7567S has four possible I2C slave addresses (`0x3c`-`0x3f`),
selected by the `SA0`/`SA1` pins on the module. Use
`St7567.I2C-ADDRESS` (`0x3f`) or `St7567.I2C-ADDRESS-ALT` (`0x3e`) — or
scan the bus with `bus.scan` if you are unsure.

### Column offset

The ST7567 has 132 column drivers, but most modules only expose 128
columns. If you see a narrow strip of noise along one edge, pass
`--column-offset=2` or `--column-offset=4` to the constructor.

### Contrast and inverse

- `--contrast=N` sets the electronic volume (0-63). Default is 42.
- `--inverse` swaps on/off pixels.

## Examples

See the [examples/](examples/) directory.
