# Architecture decision records

Write one decision per file. Use the next four-digit number and a short title for the filename, starting with `0001-short-title.md`. Link the file in the table below.

Each record has a title, a date, a status, and three short sections: **Context**, **Decision**, and **Consequences**. Start a proposal as `proposed` and mark it `accepted` once agreed. If a later decision replaces it, mark the old record `superseded` and link to its replacement.

| Number | Decision | Status |
| --- | --- | --- |
| 0001 | [Keep the core and platform bindings in separate packages](0001-core-and-platform-modules.md) | superseded by 0008 |
| 0002 | [Access the core through GameSession](0002-game-session-api.md) | superseded by 0006 |
| 0003 | [Export a self-contained native game view](0003-self-contained-game-view.md) | accepted |
| 0004 | [Store tetromino occupancy masks in a shared array](0004-tetromino-masks.md) | accepted |
| 0005 | [Check collisions one row at a time](0005-row-collision-checks.md) | accepted |
| 0006 | [Expose packed cell codes through GameSession](0006-packed-session-snapshots.md) | accepted |
| 0007 | [Build native bindings from one UI package](0007-ui-source-sets.md) | superseded by 0008 |
| 0008 | [Build the game and UI in one module](0008-single-module.md) | superseded by 0009 |
| 0009 | [Test common code without a native product](0009-common-tests.md) | accepted |
| 0010 | [Compose native views through specific classes](0010-specific-views.md) | proposed |
