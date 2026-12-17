# Android input and frame timing

## Gesture latency

A downward drag can appear to stall while [BoardGesture](../tetris/src/common/ui/board_gesture.cj) distinguishes a hard drop from an ordinary descent. While the finger is down, the first soft drop waits for a movement sample past the configured window. The default is 120 ms and the long setting is 200 ms. Releasing early can resolve the gesture sooner. Choose **Settings → Hard Drop Swipe → Off** to remove that wait. This affects both platforms. [Gesture tests](../tetris/src/common/ui/board_gesture_test.cj) cover all three settings.

Android now requests unbuffered delivery at touch down. The painter rebuilds its rounded clip on resize and uses a separate grid paint. This saves two path operations, 28 grid color changes and a color change per additional tile on each board redraw. A move invalidates only the board view, which redraws the entire field. The score and each preview update independently.

## Emulator measurements on 2026-12-17

These measurements predate the split into separate board and HUD views. The debug APK used the release Cangjie library on a 60 Hz arm64 Medium Phone API 37 emulator. Each run started a new game with the default controls. The baseline was commit `1ccd38a`. One run per configuration gives a diagnostic sample. The sequence of pieces varies.

| Configuration | Frames | Missed deadlines | Slow UI thread | Frame p95 | Median DrawStart to SyncQueued |
| --- | ---: | ---: | ---: | ---: | ---: |
| Baseline, SwiftShader | 189 | 178 | 0 | 17 ms | 0.286 ms |
| Updated, SwiftShader | 190 | 179 | 0 | 17 ms | 0.333 ms |
| Updated, host GPU | 186 | 171 | 0 | 17 ms | 0.292 ms |

The first four metrics come from the full gfxinfo sample. Timing differences use its last 120 frames with zero flags. The median interval from SwapBuffers to GpuCompleted was 15.6–16.0 ms across the three runs. Completion was close to the 16.67 ms deadline even with host GPU acceleration. These results show no improvement in overall frame time. They cannot isolate emulator synchronization from GPU work or establish touch-to-display latency on a physical phone.

Drawing the grid as one Path and caching the full background in a bitmap yielded p95 values of 19 ms and 17 ms respectively on SwiftShader. Neither change was retained.

## Reproduce

Start a fresh game and run the following against the selected device. Adapt the swipe endpoints to the board size. Keep the emulator GPU mode and screen refresh rate fixed for comparisons.

```sh
adb shell '
    dumpsys gfxinfo dev.filaco.tetris reset >/dev/null
    for i in $(seq 1 11); do
        input swipe 180 1300 980 1300 550
        input swipe 980 1300 180 1300 550
    done
    dumpsys gfxinfo dev.filaco.tetris framestats
'
```
