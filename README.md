# Ninja

A high-performance photo filtering app inspired by the golden era of 90s software and vintage film stocks. **Ninja** combines an authentic retro aesthetic with modern CoreImage processing power.

## Features

- **Film Stock Emulation**: Curated style presets across three categories:
  - **DAILY**: Clean, warm, and natural looks for everyday life.
  - **MOOD**: Cinematic, stylized, and atmospheric color science.
  - **ART**: Bold, dramatic, and high-impact artistic profiles.
- **Precision Controls**:
  - **GLOW**: Adjust bloom and soft-focus effects.
  - **GRAIN**: Add organic film texture.
  - **WARMTH**: Fine-tune color temperature (Cool/Neutral/Warm).
  - **MIX**: Control the overall intensity of the filter effect.
- **Preset System**:
  - **Shareable Codes**: Export edits as short 4-character codes (e.g., `4k2m`).
  - **Management**: Save, load, and organize your favorite looks.
- **High Performance**: Built on Apple's CoreImage framework with asynchronous background processing.
- **Pro Features**:
  - **Pinch-to-Zoom**: Inspect every pixel of your edit.
  - **Source Compare**: Touch and hold the viewport to see your original image instantly.
  - **High-Res Export**: Process and save full-resolution images to the Camera Roll.

## Technical Details

- **Platform**: iOS 16.0+
- **Frameworks**: SwiftUI, CoreImage, PhotosUI.
- **Architecture**: MVVM pattern with `EditorViewModel` managing state.
  - **ImageProcessingService**: Actor-based background processing pipeline.
  - **PresetService**: Handles bit-packed code generation and persistence.

## Installation

1. Clone the repository.
2. Open `Ninja.xcodeproj` in Xcode.
3. Build and Run on your iPhone or Simulator.

---

_Developed with 10ve._
