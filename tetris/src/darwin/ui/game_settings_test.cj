features {user.tetris.apple, os.darwin}
package tetris.ui

import std.unittest.*
import std.unittest.testmacro.*

@Test
private class GameSettingsTest {
    @TestCase
    private func defaultsToHalfCellAndShortSwipe() {
        // arrange
        let settings = GameSettings()

        // act
        let fullCell = settings.fullCell
        let millis = settings.flickMode.millis

        // assert
        @Expect(false, fullCell)
        @Expect(120, millis)
    }

    @TestCase[initial in [true, false]]
    private func dragTogglesBothWays(initial: Bool) {
        // arrange
        let settings = GameSettings(fullCellDrag: initial)

        // act
        settings.toggleDrag()
        let toggled = settings.fullCell
        settings.toggleDrag()

        // assert
        @Expect(!initial, toggled)
        @Expect(initial, settings.fullCell)
    }

    @TestCase
    private func swipeCyclesBackToShort() {
        // arrange
        let settings = GameSettings()

        // act
        settings.cycleFlick()
        let longSwipe = settings.flickMode
        settings.cycleFlick()
        let disabled = settings.flickMode
        settings.cycleFlick()

        // assert
        @Expect(if (let Long <- longSwipe) { true } else { false })
        @Expect(if (let Disabled <- disabled) { true } else { false })
        @Expect(if (let Short <- settings.flickMode) { true } else { false })
    }

    @TestCase[code in [0, 1, 2]]
    private func preservesStoredSwipeCodes(code: Int64) {
        // arrange
        let expectedMillis = [120, 200, 0]

        // act
        let settings = GameSettings(mode: decodeFlickMode(code))
        let saved = encodeFlickMode(settings.flickMode)

        // assert
        @Expect(expectedMillis[code], settings.flickMode.millis)
        @Expect(code, saved)
    }

    @TestCase[invalid in [-1, 3, 99]]
    private func invalidModeFallsBackToShortSwipe(invalid: Int64) {
        // arrange
        let stored = invalid

        // act
        let mode = decodeFlickMode(stored)

        // assert
        @Expect(if (let Short <- mode) { true } else { false })
        @Expect(0, encodeFlickMode(mode))
    }
}
