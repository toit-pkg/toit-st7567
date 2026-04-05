// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the EXAMPLES_LICENSE file.

import gpio
import i2c
import pixel-display show *
import pixel-display.two-color show BLACK WHITE
import font show Font
import st7567 show St7567

/**
Cycles through the St7567 constructor options (column-offset, contrast,
  inverse) to demonstrate the visible effect of each. Each setting is held
  for one second before moving on.
*/

SANS ::= Font.get "sans10"

show device/i2c.Device title/string value/string
    --column-offset/int=0
    --contrast/int=42
    --inverse/bool=false:
  driver := St7567 device
      --column-offset=column-offset
      --contrast=contrast
      --inverse=inverse
  display := PixelDisplay.two-color driver
  display.background = WHITE
  display.add
      Div --x=0 --y=0 --w=128 --h=64 --background=WHITE [
          Label --x=4 --y=16 --color=BLACK --font=SANS --label=title,
          Label --x=4 --y=40 --color=BLACK --font=SANS --label=value,
      ]
  display.draw
  print "$title = $value"
  sleep --ms=1000

main:
  bus := i2c.Bus --sda=(gpio.Pin 32) --scl=(gpio.Pin 33) --frequency=400_000
  candidates := bus.scan.filter: St7567.I2C-ADDRESS <= it <= St7567.I2C-ADDRESS + 3
  if candidates.is-empty: throw "No ST7567 on the bus"
  device := bus.device candidates.first

  // column-offset: 0, 2, 4.
  [0, 2, 4].do: | offset/int |
    show device "column-offset" "$offset" --column-offset=offset

  // contrast: 10, 30, 50, 63.
  [10, 30, 50, 63].do: | value/int |
    show device "contrast" "$value" --contrast=value

  // inverse: off, on.
  show device "inverse" "false" --no-inverse
  show device "inverse" "true"  --inverse

  print "Done."
