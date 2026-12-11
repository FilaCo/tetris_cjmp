# Prior art

## Game logic, input, and rendering

**vitetris** (BSD-2-Clause) organizes its C sources into separate directories for game logic, input, and drawing. The same distinction appears in our project when a drag moves a piece. The platform module interprets the gesture and draws the result, while the core checks whether the move fits. vitetris illustrates this division of responsibilities at the source level. Our native view boundary is a separate integration decision. [vitetris source tree](https://github.com/vicgeralds/vitetris/tree/master/src) · [Project and license](https://victornils.net/tetris/)

## Tetromino orientations

**Tis** (BSD-3-Clause) encodes each tetromino orientation as a bitmask. Its author stores the masks in a base64 string to keep the JavaScript distribution small. Our core uses the same idea of a fixed occupancy mask per orientation. It packs the piece kind and rotation into a byte, then indexes a shared array to select a 4×4 mask represented by a `UInt16`. Collision checks and board snapshots both use that mask. [Tis implementation notes](https://github.com/ttencate/tis#game-data) · [Tis source](https://github.com/ttencate/tis/blob/master/tis.js) · [Our core](../tetris/src/tetris.cj)

**Adam Rogoyski’s Tetris implementations** illustrate another way to precompute rotations. Each piece has four block coordinates and an orientation. A table gives the coordinate changes for the next rotation. This separates two questions for our core ADR: how to represent an orientation, and how to look it up. Tis provides a precedent for bitmasks, and our mask ADR compares Cangjie lookup costs. [Mask decision and measurements](adr/0004-tetromino-masks.md) [Rotation design](https://github.com/adamrogoyski/tetris#rotating-a-piece)

## Official mobile game

The Tetris Company lists PLAYSTUDIOS’ Tetris as the official mobile game and links to the iOS and Android stores. We found no publisher-provided source repository or open-source license for the game itself. Its published controls are available for gameplay comparison; its internal architecture is unverified. [Official product page](https://tetris.com/products/video-game/tetris)
