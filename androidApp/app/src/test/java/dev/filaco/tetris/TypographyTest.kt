package dev.filaco.tetris

import dev.filaco.tetris.ui.theme.Typography
import org.junit.Assert.assertTrue
import org.junit.Test

class TypographyTest {
    @Test
    fun bodyTextHasRoomBetweenLines() {
        // arrange
        val style = Typography.bodyLarge

        // act
        val lineSpacing = style.lineHeight > style.fontSize

        // assert
        assertTrue(lineSpacing)
    }
}
