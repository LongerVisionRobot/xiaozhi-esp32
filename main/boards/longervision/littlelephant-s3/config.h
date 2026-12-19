#ifndef _BOARD_CONFIG_H_
#define _BOARD_CONFIG_H_

#include <driver/gpio.h>

// Little Elephant S3 — Longer Vision custom PCB ZNHDWJV1.0
// ESP32-S3 (QFN56, 8 MB embedded octal PSRAM) + 16 MB flash
// ES7210 (U5, 4-ch ADC) + ES8311 (U3, DAC) + NS4150 (U2, PA)
//
// Pins come from the board schematic (ZNHDWJV1.0.pdf) and were used by the
// earlier xiaoxiang-esp32s3 firmware on this board.
//
// ES7210 inputs:
//   MIC1  <- MEMS mic U4 (via JP3)
//   MIC2  <- MEMS mic U6 (via JP4)
//   MIC3  <- ES8311 OUTP/OUTN through the R24-R33 / C13-C18 attenuator:
//            hardware echo reference for AEC
// BoxAudioCodec reads TDM slots in the order MIC1, MIC3, MIC2, MIC4, so with
// AUDIO_INPUT_REFERENCE it captures MIC1 + MIC3 (reference), the same layout
// as the ESP32-S3-BOX-3. MIC2 is not used yet.

#define AUDIO_INPUT_SAMPLE_RATE  16000
#define AUDIO_OUTPUT_SAMPLE_RATE 16000
#define AUDIO_INPUT_REFERENCE    true

// I2S: one bus shared by ES8311 (playback) and ES7210 (capture)
#define AUDIO_I2S_GPIO_MCLK GPIO_NUM_16
#define AUDIO_I2S_GPIO_BCLK GPIO_NUM_9
#define AUDIO_I2S_GPIO_WS   GPIO_NUM_45
#define AUDIO_I2S_GPIO_DOUT GPIO_NUM_8   // CODEC_I2S0_DSDIN -> ES8311
#define AUDIO_I2S_GPIO_DIN  GPIO_NUM_10  // ES7210_SDOUT -> ESP32-S3

// I2C control bus shared by ES7210 and ES8311
#define AUDIO_CODEC_I2C_PORT    I2C_NUM_1
#define AUDIO_CODEC_I2C_SDA_PIN GPIO_NUM_17
#define AUDIO_CODEC_I2C_SCL_PIN GPIO_NUM_18

// 8-bit addresses as BoxAudioCodec expects (7-bit 0x18 and 0x40)
#define AUDIO_CODEC_ES8311_ADDR ES8311_CODEC_DEFAULT_ADDR
#define AUDIO_CODEC_ES7210_ADDR ES7210_CODEC_DEFAULT_ADDR

// NS4150 enable (PA_CTRL), active high
#define AUDIO_CODEC_PA_PIN GPIO_NUM_48

// The board has only the BOOT button (SW2)
#define BOOT_BUTTON_GPIO GPIO_NUM_0

// WS2812 RGB LED (WS2812_DAT)
#define BUILTIN_LED_GPIO GPIO_NUM_38

// Headless: no display on this PCB (the board uses NoDisplay)

#endif // _BOARD_CONFIG_H_
