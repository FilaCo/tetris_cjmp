package dev.filaco.tetris

import android.content.ComponentName
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class LauncherActivityTest {
    @Test
    fun launcherOpensMainActivity() {
        // arrange
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val expected = ComponentName(context, MainActivity::class.java)

        // act
        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)

        // assert
        assertEquals(expected, launchIntent?.component)
    }
}
