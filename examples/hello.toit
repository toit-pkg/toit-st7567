// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the EXAMPLES_LICENSE file.

import gpio
import i2c
import pixel-display show *
import pixel-display.two-color show BLACK WHITE
import font show Font
import st7567 show St7567

main:
  sda := gpio.Pin 32
  scl := gpio.Pin 33
  bus := i2c.Bus --sda=sda --scl=scl --frequency=400_000

  devices := bus.scan
  print "I2C devices found: $(devices.map: | a/int | "0x$(%02x a)")"

  address/int := ?
  if devices.contains St7567.I2C-ADDRESS:
    address = St7567.I2C-ADDRESS
  else if devices.contains St7567.I2C-ADDRESS-ALT:
    address = St7567.I2C-ADDRESS-ALT
  else:
    throw "No ST7567 found on the bus"
  print "Using ST7567 at 0x$(%02x address)"

  driver := St7567 (bus.device address)
  display := PixelDisplay.two-color driver
  display.background = WHITE

  sans := Font.get "sans10"
  display.add
      Div --x=0 --y=0 --w=128 --h=64 --background=WHITE [
          Label --x=4  --y=20 --color=BLACK --font=sans --label="Hello,",
          Label --x=4  --y=40 --color=BLACK --font=sans --label="ST7567!",
      ]
  display.draw
  print "Drew to display."
