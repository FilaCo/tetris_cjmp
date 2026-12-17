package dev.filaco.tetris

import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.Espresso.pressBack
import androidx.test.espresso.action.ViewActions.click
import androidx.test.espresso.action.ViewActions.swipeDown
import androidx.test.espresso.action.ViewActions.swipeLeft
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.isAssignableFrom
import androidx.test.espresso.matcher.ViewMatchers.isDisplayed
import androidx.test.espresso.matcher.ViewMatchers.withContentDescription
import androidx.test.espresso.matcher.ViewMatchers.withText
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.hamcrest.Matchers.startsWith
import org.junit.Test
import org.junit.runner.RunWith
import tetris.GameView

@RunWith(AndroidJUnit4::class)
class GameViewTest {
    @Test
    fun backPausesAndResumesTheGame() {
        // arrange
        ActivityScenario.launch(MainActivity::class.java).use {
            onView(withText("PLAY")).perform(click())

            // act
            pressBack()

            // assert
            onView(withText("PAUSED")).check(matches(isDisplayed()))

            // act
            pressBack()

            // assert
            onView(withContentDescription("Pause")).check(matches(isDisplayed()))
        }
    }

    @Test
    fun backFromPauseSubmenusKeepsTheGamePaused() {
        // arrange
        ActivityScenario.launch(MainActivity::class.java).use {
            onView(withText("PLAY")).perform(click())
            pressBack()

            // act
            for (option in listOf("SETTINGS", "RESTART", "MAIN MENU")) {
                onView(withText(option)).perform(click())
                pressBack()

                // assert
                onView(withText("RESUME")).check(matches(isDisplayed()))
            }
        }
    }

    @Test
    fun boardAcceptsGesturesAndCanStillPause() {
        // arrange
        ActivityScenario.launch(MainActivity::class.java).use {
            onView(withText("PLAY")).perform(click())

            // act
            onView(isAssignableFrom(GameView::class.java)).perform(click(), swipeLeft(), swipeDown())
            onView(withContentDescription("Pause")).perform(click())

            // assert
            onView(withText("PAUSED")).check(matches(isDisplayed()))
        }
    }

    @Test
    fun settingsOpenedDuringPlayReturnToPause() {
        // arrange
        ActivityScenario.launch(MainActivity::class.java).use {
            onView(withText("PLAY")).perform(click())
            onView(withContentDescription("Pause")).perform(click())

            // act
            onView(withText("SETTINGS")).perform(click())

            // assert
            onView(withText(startsWith("HARD DROP SWIPE"))).check(matches(isDisplayed()))

            // act
            onView(withText("BACK")).perform(click())

            // assert
            onView(withText("PAUSED")).check(matches(isDisplayed()))
        }
    }

    @Test
    fun leavingAPausedGameRequiresConfirmation() {
        // arrange
        ActivityScenario.launch(MainActivity::class.java).use {
            onView(withText("PLAY")).perform(click())
            onView(withContentDescription("Pause")).perform(click())

            // act
            onView(withText("MAIN MENU")).perform(click())
            onView(withText("CANCEL")).perform(click())

            // assert
            onView(withText("RESUME")).check(matches(isDisplayed()))

            // act
            onView(withText("RESUME")).perform(click())

            // assert
            onView(withContentDescription("Pause")).check(matches(isDisplayed()))
        }
    }
}
