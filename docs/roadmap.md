# Gameplay roadmap

Work through the numbered milestones in priority order. Keep rules and scoring in [tetris](../tetris/src/) and gestures, drawing and audio in the platform bindings. The UI tasks below apply to [iOS](../tetris_ios/src/), the current playable client.

Use the [2009 Tetris Design Guideline](https://studylib.net/doc/28100586/2009-tetris-design-guideline) as the baseline. The [Hard Drop overview](https://harddrop.com/wiki/Tetris_Guideline) and [scoring tables](https://harddrop.com/wiki/Scoring) describe variations across releases. The mode and bonus choices below are project goals.

## 1. Lock delay and soft drop

- [ ] Start a 500 ms lock timer on contact with a surface. Pause and resume preserve the remaining time. Hard drop still locks immediately.
- [ ] Implement Extended Placement. Successful lateral moves and rotations reset the timer up to the 15-action limit. Blocked inputs consume no resets. Test the limit and the case where a piece reaches a new lowest row.
- [ ] Make soft drop accelerate descent without locking on contact. Verify that dragging down against the floor still leaves time to rotate.

## 2. Ghost piece

- [ ] Show the landing position after each spawn, move and rotation. Verify that a hard drop lands exactly there, including after a wall kick. Keep the active piece visible when the two overlap.

## 3. Hold

- [ ] Add a hold action, touch control and preview. An empty slot takes the active piece and advances the queue. Swapping with an occupied slot leaves the queue unchanged.
- [ ] Return the held piece in its spawn orientation and position. Reject a second hold until lock, check for blocked spawns and empty the slot on restart.

## 4. Levels, lines and gravity

- [ ] Choose and document the Marathon level thresholds and gravity curve. Replace the fixed 800 ms interval with the current level’s interval. Test a multi-line clear that crosses a threshold.
- [ ] Show level and total lines alongside the score. Reset all three on restart.

## 5. Line and drop points

- [ ] Multiply the existing 100, 300, 500 and 800 points for one through four lines by the level. Test scoring at a level boundary.
- [ ] Award 1 point per cell travelled by soft drop and 2 per cell by hard drop. Gravity and blocked steps earn zero.

## 6. T-Spins

- [ ] Distinguish full T-Spins, Minis and ordinary placements at lock. Cover rotation kicks, movement after rotation and spins without a line clear.
- [ ] Award full T-Spins 400, 800, 1200 or 1600 points times the level for zero through three lines. Document and test the Mini values for the chosen scoring rules.

## 7. Chains and bonuses

- [ ] Apply the 1.5× Back-to-Back multiplier to consecutive qualifying clears. A placement without a clear preserves the chain. An ordinary single, double or triple breaks it.
- [ ] Award 50 × combo count × level starting with the second consecutive clear. Reset the combo on a placement without a clear.
- [ ] Decide whether to include the optional Perfect Clear bonus. If enabled, check the entire board after compaction, including hidden rows.

## 8. Pause, countdown and audio

- [ ] Hide the board, next queue and hold contents throughout pause and its submenus.
- [ ] Count down from three on start and resume. Keep gravity and lock timers frozen until play begins.
- [ ] Add sound effects for movement, rotation, lock, line clears and game over. Add music that pauses and resumes with play.

## Optional game modes

- [ ] Marathon — define the finish condition for the progression in milestone 4.
- [ ] Sprint — track elapsed time until the player reaches a line target.
- [ ] Ultra — track score until the time limit expires.

## Regression checks

Preserve the 10 × 20 visible field with 20 hidden rows, seven-piece bags, three previews, spawn positions and entry step, SRS kicks in both directions, simultaneous line clears, block out and full lock out. A partially visible lock remains legal.
