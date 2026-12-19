# Little Elephant S3 (ZNHDWJV1.0)

Longer Vision's custom ESP32-S3 voice board.

| Part | Detail |
|---|---|
| SoC | ESP32-S3 (QFN56), 8 MB embedded octal PSRAM, 16 MB flash, USB-Serial/JTAG |
| Audio | ES7210 4-ch ADC (U5) + ES8311 DAC (U3) + NS4150 PA (U2, enable GPIO48) |
| Microphones | 2 MEMS mics on ES7210 MIC1 / MIC2 |
| Echo reference | ES8311 OUTP/OUTN -> attenuator -> ES7210 MIC3 (hardware loopback) |
| Buttons | BOOT (GPIO0) only |
| LED | WS2812 on GPIO38 |
| Display | none |

## Audio path

`BoxAudioCodec` is used unchanged, so the board captures **MIC1 + MIC3
(reference)**, as on the ESP32-S3-BOX-3. With `CONFIG_USE_DEVICE_AEC` the AFE
input format is `MR`. MIC2 is wired but not used yet; capturing both mics plus
the reference (`MMR`) would need changes to `BoxAudioCodec`.

## Pin map

| Signal | GPIO |
|---|---|
| I2S MCLK / BCLK / WS | 16 / 9 / 45 |
| I2S DOUT (to ES8311 DSDIN) | 8 |
| I2S DIN (from ES7210 SDOUT) | 10 |
| I2C SDA / SCL (I2C1) | 17 / 18 |
| PA_CTRL | 48 |
| BOOT | 0 |
| WS2812 | 38 |

## Button

Before Wi-Fi is connected, a click enters network setup; afterwards a click
starts or stops a conversation.
