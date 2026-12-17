# Prior art

## Game logic, input, and rendering

**vitetris** (BSD-2-Clause) organizes its C sources into separate directories for game logic, input, and drawing. In this project, the platform view handles the drag and draws the piece. The core checks whether the move fits. [vitetris source tree](https://github.com/vicgeralds/vitetris/tree/master/src) · [Project and license](https://victornils.net/tetris/)

## Tetromino orientations

**Tis** (BSD-3-Clause) encodes each tetromino orientation as a bitmask. Its author stores the masks in a base64 string to keep the JavaScript distribution small. Our core packs the piece kind and rotation into a byte, then indexes a shared array to select a 4×4 mask represented by a `UInt16`. Collision checks and board snapshots both use that mask. [Tis implementation notes](https://github.com/ttencate/tis#game-data) · [Tis source](https://github.com/ttencate/tis/blob/master/tis.js) · [Our core](../tetris/src/common/game/piece.cj)

**Adam Rogoyski’s Tetris implementations** store four block coordinates and an orientation for each piece. A table gives the coordinate changes for the next rotation. ADR 0004 compares the cost of looking up orientation masks in Cangjie. [Mask decision and measurements](adr/0004-tetromino-masks.md) [Rotation design](https://github.com/adamrogoyski/tetris#rotating-a-piece)

## Official mobile game

The Tetris Company lists PLAYSTUDIOS’ Tetris as the official mobile game and links to the iOS and Android stores. We found no publisher-provided source repository or open-source license for the game itself. The published controls describe how players move and rotate pieces. [Official product page](https://tetris.com/products/video-game/tetris)
