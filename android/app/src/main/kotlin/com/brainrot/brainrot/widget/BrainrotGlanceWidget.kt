package com.brainrot.brainrot.widget

import android.graphics.Color as AndroidColor
import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.LocalSize
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import org.json.JSONObject
import java.io.File

/**
 * Brainrot Glance widget.
 *
 * One composable, three layouts driven by [LocalSize]:
 *   - 2×2 home (≤ ~220dp wide): emoji + screen time + level
 *   - 4×2 home (≥ ~220dp wide): emoji left, screen time / top app right
 *   - 4×3 lock (≥ ~250×200dp): header + top apps
 *
 * Data comes from `<filesDir>/today_usage.json`, written by
 * [com.brainrot.brainrot.usage.BrainrotSyncWorker]. If the file is missing or
 * malformed (first launch before any sync, or an unhandled error in the
 * worker), we fall back to a hardcoded mock so the widget never renders blank.
 *
 * Reference: https://developer.android.com/develop/ui/compose/glance
 */
class BrainrotGlanceWidget : GlanceAppWidget() {

    override val sizeMode = SizeMode.Responsive(
        setOf(
            DpSize(110.dp, 110.dp), // 2×2
            DpSize(250.dp, 110.dp), // 4×2
            DpSize(250.dp, 250.dp), // 4×3 (lock screen on Android 16 QPR1+)
        ),
    )

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val data = loadWidgetData(context)
        provideContent {
            val size = LocalSize.current
            when {
                size.width >= 250.dp && size.height >= 200.dp ->
                    LargeContent(data)
                size.width >= 220.dp ->
                    MediumContent(data)
                else ->
                    SmallContent(data)
            }
        }
    }
}

private data class WidgetData(
    val emoji: String,
    val level: String,
    val screenTime: String,
    val topApp: String?,
    val topAppTime: String?,
    val secondaryApp: String?,
    val secondaryAppTime: String?,
)

private val MockBrainrotData = WidgetData(
    emoji = "😩",
    level = "Rotting",
    screenTime = "5h 23m",
    topApp = "TikTok",
    topAppTime = "2h 14m",
    secondaryApp = "Instagram",
    secondaryAppTime = "1h 03m",
)

private fun loadWidgetData(context: Context): WidgetData {
    val file = File(context.filesDir, "today_usage.json")
    if (!file.exists()) return MockBrainrotData
    return runCatching {
        val json = JSONObject(file.readText())
        val totalMinutes = json.optInt("totalMinutes", 0)
        val level = json.optString("level", "sharp")
        val apps = json.optJSONArray("apps")

        val first = apps?.takeIf { it.length() > 0 }?.optJSONObject(0)
        val second = apps?.takeIf { it.length() > 1 }?.optJSONObject(1)

        WidgetData(
            emoji = emojiForLevel(level),
            level = level.replaceFirstChar { it.uppercase() },
            screenTime = formatHm(totalMinutes),
            topApp = first?.optString("name"),
            topAppTime = first?.optInt("minutes")?.let(::formatHm),
            secondaryApp = second?.optString("name"),
            secondaryAppTime = second?.optInt("minutes")?.let(::formatHm),
        )
    }.getOrDefault(MockBrainrotData)
}

private fun emojiForLevel(level: String): String = when (level) {
    "sharp" -> "🤩"
    "healthy" -> "😊"
    "neutral" -> "😐"
    "rotting" -> "😩"
    "cooked" -> "🤯"
    else -> "😐"
}

private fun formatHm(minutes: Int): String {
    val h = minutes / 60
    val m = minutes - h * 60
    return if (h == 0) "${m}m" else "${h}h ${m}m"
}

// ─── Layouts ────────────────────────────────────────────────────────────────

@Composable
private fun SmallContent(data: WidgetData) {
    WidgetCard {
        Column(
            modifier = GlanceModifier.fillMaxSize().padding(12.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(data.emoji, style = TextStyle(fontSize = 44.sp))
            Spacer(GlanceModifier.height(4.dp))
            Text(
                data.screenTime,
                style = TextStyle(
                    fontSize = 18.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary,
                ),
            )
            Text(
                data.level.uppercase(),
                style = TextStyle(
                    fontSize = 9.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextAccent,
                ),
            )
        }
    }
}

@Composable
private fun MediumContent(data: WidgetData) {
    WidgetCard {
        Row(
            modifier = GlanceModifier.fillMaxSize().padding(12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                modifier = GlanceModifier.width(80.dp),
            ) {
                Text(data.emoji, style = TextStyle(fontSize = 48.sp))
                Text(
                    data.level.uppercase(),
                    style = TextStyle(
                        fontSize = 9.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextAccent,
                    ),
                )
            }
            Spacer(GlanceModifier.width(8.dp))
            Column {
                Text(
                    "TODAY",
                    style = TextStyle(
                        fontSize = 9.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextSecondary,
                    ),
                )
                Text(
                    data.screenTime,
                    style = TextStyle(
                        fontSize = 22.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary,
                    ),
                )
                if (data.topApp != null && data.topAppTime != null) {
                    Spacer(GlanceModifier.height(4.dp))
                    Text(
                        "${data.topApp} ${data.topAppTime}",
                        style = TextStyle(fontSize = 11.sp, color = TextSecondary),
                    )
                }
            }
        }
    }
}

@Composable
private fun LargeContent(data: WidgetData) {
    WidgetCard {
        Column(modifier = GlanceModifier.fillMaxSize().padding(14.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(data.emoji, style = TextStyle(fontSize = 40.sp))
                Spacer(GlanceModifier.width(10.dp))
                Column {
                    Text(
                        data.level.uppercase(),
                        style = TextStyle(
                            fontSize = 9.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextAccent,
                        ),
                    )
                    Text(
                        data.screenTime,
                        style = TextStyle(
                            fontSize = 22.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary,
                        ),
                    )
                }
            }
            if (data.topApp != null && data.topAppTime != null) {
                Spacer(GlanceModifier.height(10.dp))
                Row {
                    Text(
                        "${data.topApp} ${data.topAppTime}",
                        style = TextStyle(fontSize = 11.sp, color = TextPrimary),
                    )
                    if (data.secondaryApp != null && data.secondaryAppTime != null) {
                        Spacer(GlanceModifier.width(12.dp))
                        Text(
                            "${data.secondaryApp} ${data.secondaryAppTime}",
                            style = TextStyle(fontSize = 11.sp, color = TextSecondary),
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun WidgetCard(content: @Composable () -> Unit) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .padding(4.dp)
            .background(ColorProvider(Color(AndroidColor.parseColor("#FFFFFF"))))
            .cornerRadius(20.dp),
    ) {
        content()
    }
}

private val TextPrimary = ColorProvider(Color(AndroidColor.parseColor("#111111")))
private val TextSecondary = ColorProvider(Color(AndroidColor.parseColor("#666666")))
private val TextAccent = ColorProvider(Color(AndroidColor.parseColor("#B8731A")))
