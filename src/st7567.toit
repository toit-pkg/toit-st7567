// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by an MIT-style license that can be
// found in the LICENSE file.

import i2c
import pixel-display show *

/**
Driver for the ST7567 monochrome LCD display.

The ST7567 is a 65x132 dot matrix LCD controller. It is commonly found
  in 128x64 pixel modules. The chip supports I2C, SPI and parallel
  interfaces; this driver uses I2C.

Four 7-bit I2C addresses are reserved for the ST7567S (0x3c, 0x3d, 0x3e,
  0x3f), selected by the SA0/SA1 pins on the module.

See https://www.buydisplay.com/download/ic/ST7567S.pdf for the datasheet.
*/

/** Black-and-white driver for an ST7567 LCD connected over I2C. */
class St7567 extends AbstractDriver:
  /**
  The base I2C slave address of the ST7567S.

  The chip supports four addresses, 0x3c..0x3f
    ($I2C-ADDRESS + 0..3), selected by the SA0/SA1 pins on the module.
  */
  static I2C-ADDRESS ::= 0x3c

  static CO-COMMAND_ ::= 0x00
  static CO-DATA_    ::= 0x40

  width/int  ::= 128
  height/int ::= 64
  flags/int  ::= FLAG-2-COLOR

  device_/i2c.Device
  column-offset_/int

  /**
  Constructs a driver for an ST7567 LCD connected over I2C.

  The $column-offset is added to every column address sent to the chip.
  The ST7567 has 132 column drivers, while most modules only expose 128
    columns. Depending on how the panel is wired, the visible area may
    start at column 0, 2 or 4. If you see a strip of noise on one edge,
    try $column-offset values of 2 or 4.

  The $contrast parameter (0-63) adjusts the electronic volume. The
    default of 42 works for many modules.

  If $inverse is true, the display shows pixels with value 0 as "on".
  */
  constructor device/i2c.Device
      --column-offset/int=0
      --contrast/int=42
      --inverse/bool=false:
    if not 0 <= column-offset <= 4: throw "INVALID_ARGUMENT"
    if not 0 <= contrast <= 63: throw "INVALID_ARGUMENT"
    device_ = device
    column-offset_ = column-offset
    init_ --contrast=contrast --inverse=inverse

  init_ --contrast/int --inverse/bool:
    send-command_ 0xe2  // Soft reset.
    sleep --ms=50
    send-command_ 0xae  // Display off.
    send-command_ 0x40  // Start line = 0.
    send-command_ 0xa2  // LCD bias 1/9.
    send-command_ 0xa0  // Segment direction normal.
    send-command_ 0xc8  // Common direction reversed.

    // Power control sequence (must be strictly sequenced).
    send-command_ 0x2c  // Booster on.
    sleep --ms=5
    send-command_ 0x2e  // Regulator on.
    sleep --ms=5
    send-command_ 0x2f  // Follower on.

    send-command_ 0x24  // Voltage regulator ratio.
    send-command_ 0x81  // Electronic volume mode (contrast).
    send-command_ contrast

    send-command_ (inverse ? 0xa7 : 0xa6)  // Inverse / normal display.
    send-command_ 0xaf  // Display on.

  send-command_ cmd/int -> none:
    device_.write #[CO-COMMAND_, cmd]

  draw-two-color left/int top/int right/int bottom/int pixels/ByteArray -> none:
    page-start := top / 8
    page-end := (bottom - 1) / 8

    for page := page-start; page <= page-end; page++:
      send-command_ 0xb0 + page  // Set page address (0-7).

      col := left + column-offset_
      send-command_ 0x00 + (col & 0x0f)  // Set lower column.
      send-command_ 0x10 + (col >> 4)    // Set upper column.

      data-len := right - left
      chunk := ByteArray data-len + 1
      chunk[0] = CO-DATA_

      source-offset := page * width + left
      chunk.replace 1 pixels source-offset (source-offset + data-len)

      device_.write chunk
