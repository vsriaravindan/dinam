package app.dinam.calendar

import android.content.Context
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.sin

/**
 * Minimal port of the ephemeris lookups the background receivers need:
 * tithi at sunrise/sunset (for the daily wallpaper swap) and Moon-sign
 * windows (for the Chandra Ashtamam alert). Tables are the same JSON assets
 * the Flutter UI reads.
 */
object TithiNative {
    const val IST_OFFSET_MS = 19800000L
    private const val BASE_MS = -631152000000L // 1950-01-01T00:00:00Z
    private const val BASE_MIN = BASE_MS / 60000L

    private val tithiNamesEn = arrayOf(
        "Pratipada", "Dwitiya", "Tritiya", "Chaturthi", "Panchami", "Shashthi", "Saptami",
        "Ashtami", "Navami", "Dasami", "Ekadasi", "Dwadasi", "Trayodasi", "Chaturdasi", "Pournami",
        "Pratipada", "Dwitiya", "Tritiya", "Chaturthi", "Panchami", "Shashthi", "Saptami",
        "Ashtami", "Navami", "Dasami", "Ekadasi", "Dwadasi", "Trayodasi", "Chaturdasi", "Amavasya",
    )
    private val tithiNamesTa = arrayOf(
        "பிரதமை", "துவிதியை", "திருதியை", "சதுர்த்தி", "பஞ்சமி", "சஷ்டி", "சப்தமி",
        "அஷ்டமி", "நவமி", "தசமி", "ஏகாதசி", "துவாதசி", "திரயோதசி", "சதுர்தசி", "பௌர்ணமி",
        "பிரதமை", "துவிதியை", "திருதியை", "சதுர்த்தி", "பஞ்சமி", "சஷ்டி", "சப்தமி",
        "அஷ்டமி", "நவமி", "தசமி", "ஏகாதசி", "துவாதசி", "திரயோதசி", "சதுர்தசி", "அமாவாசை",
    )

    val signs = arrayOf(
        "Mesham", "Rishabam", "Mithunam", "Kadagam", "Simmam", "Kanni",
        "Thulaam", "Vrichigam", "Dhanusu", "Makaram", "Kumbam", "Meenam",
    )

    private val istZone: TimeZone = TimeZone.getTimeZone("GMT+05:30")

    private var loaded = false
    private var tN = IntArray(0)
    private var tStart = IntArray(0)
    private var mSign = IntArray(0)
    private var mStart = IntArray(0)

    @Synchronized
    fun load(ctx: Context) {
        if (loaded) return
        runCatching {
            val tr = rows(ctx.assets.open("tithi.json").bufferedReader().use { it.readText() })
            tN = tr.first
            tStart = tr.second
            val mr = rows(ctx.assets.open("moon.json").bufferedReader().use { it.readText() })
            mSign = mr.first
            mStart = mr.second
            loaded = tN.isNotEmpty() && mSign.isNotEmpty()
        }
    }

    private fun rows(raw: String): Pair<IntArray, IntArray> {
        val arr = JSONObject(raw).getJSONArray("rows")
        val sign = IntArray(arr.length())
        val start = IntArray(arr.length())
        for (i in 0 until arr.length()) {
            val r = arr.getJSONArray(i)
            sign[i] = r.getInt(0)
            start[i] = r.getInt(1)
        }
        return Pair(sign, start)
    }

    private fun minutes(ms: Long): Int = ((ms - BASE_MS) / 60000L).toInt()

    private fun indexAt(min: Int, starts: IntArray): Int {
        var lo = 0
        var hi = starts.size - 1
        var ans = 0
        while (lo <= hi) {
            val mid = (lo + hi) ushr 1
            if (starts[mid] <= min) {
                ans = mid
                lo = mid + 1
            } else {
                hi = mid - 1
            }
        }
        return ans
    }

    fun at(ms: Long): IntArray {
        val m = minutes(ms)
        val i = indexAt(m, tStart)
        val start = BASE_MIN.toInt() + tStart[i]
        val end = if (i + 1 < tStart.size) BASE_MIN.toInt() + tStart[i + 1] else start
        return intArrayOf(tN[i], start, end)
    }

    /** `(startMs, endMs)` windows where the Moon is in [sign], from [fromMs]. */
    fun transitWindows(sign: Int, fromMs: Long, count: Int): List<Pair<Long, Long>> {
        val out = ArrayList<Pair<Long, Long>>()
        var i = indexAt(minutes(fromMs), mStart)
        while (i + 1 < mStart.size && out.size < count) {
            if (mSign[i] == sign) {
                out.add(Pair(BASE_MS + mStart[i] * 60000L, BASE_MS + mStart[i + 1] * 60000L))
                while (i + 1 < mStart.size && mSign[i] == sign) i++
            } else {
                i++
            }
        }
        return out
    }

    private fun utcMs(y: Int, m: Int, d: Int, hh: Int, mm: Int): Long {
        val c = Calendar.getInstance(TimeZone.getTimeZone("UTC"))
        c.clear()
        c.set(y, m - 1, d, hh, mm, 0)
        return c.timeInMillis
    }

    private fun ist(ms: Long): Calendar {
        val c = Calendar.getInstance(istZone)
        c.timeInMillis = ms
        return c
    }

    fun solar(noonUtcMs: Long, lat: Double, lon: Double): DoubleArray {
        val n = (noonUtcMs - utcMs(2000, 1, 1, 12, 0)) / 8.64e7
        val l = ((0.9856474 * n) + 280.46) % 360.0
        val g = Math.toRadians(((0.9856003 * n) + 357.528) % 360.0)
        val lambda = Math.toRadians((sin(g) * 1.915) + l + (sin(2.0 * g) * 0.02))
        val eps = Math.toRadians(23.439 - (4.0e-7 * n))
        val dec = asin(sin(eps) * sin(lambda))
        val ra = Math.atan2(cos(eps) * sin(lambda), cos(lambda))
        var eqt = (((Math.toRadians(l) - ra) * 4.0) * 180.0) / Math.PI
        while (eqt > 20.0) eqt -= 360.0
        while (eqt < -20.0) eqt += 360.0
        val cosH = (cos(Math.toRadians(90.833)) - (sin(Math.toRadians(lat)) * sin(dec))) /
            (cos(Math.toRadians(lat)) * cos(dec))
        val h = acos(cosH.coerceIn(-1.0, 1.0))
        val noon = (720.0 - (lon * 4.0)) - eqt
        val rise = (noon - (Math.toDegrees(h) * 4.0)) + 330.0
        val set = noon + (Math.toDegrees(h) * 4.0) + 330.0
        return doubleArrayOf(rise, set)
    }

    fun sunriseFor(ms: Long, lat: Double, lon: Double): Long {
        val c = ist(ms)
        val y = c.get(Calendar.YEAR)
        val m = c.get(Calendar.MONTH) + 1
        val d = c.get(Calendar.DAY_OF_MONTH)
        val noon = utcMs(y, m, d, 12, 0) - IST_OFFSET_MS
        val se = solar(noon, lat, lon)
        val dayStart = utcMs(y, m, d, 0, 0) - IST_OFFSET_MS
        return (se[0] * 60000.0).toLong() + dayStart
    }

    fun sunsetFor(ms: Long, lat: Double, lon: Double): Long {
        val c = ist(ms)
        val y = c.get(Calendar.YEAR)
        val m = c.get(Calendar.MONTH) + 1
        val d = c.get(Calendar.DAY_OF_MONTH)
        val noon = utcMs(y, m, d, 12, 0) - IST_OFFSET_MS
        val se = solar(noon, lat, lon)
        val dayStart = utcMs(y, m, d, 0, 0) - IST_OFFSET_MS
        return (se[1] * 60000.0).toLong() + dayStart
    }

    fun tithiAtSunriseToday(lat: Double, lon: Double, nowMs: Long): Int =
        at(sunriseFor(nowMs, lat, lon))[0]

    fun tithiAtSunsetToday(lat: Double, lon: Double, nowMs: Long): Int =
        at(sunsetFor(nowMs, lat, lon))[0]

    fun dayStart(ms: Long): Long {
        val c = ist(ms)
        c.set(Calendar.HOUR_OF_DAY, 0)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return c.timeInMillis
    }

    fun tithiName(n: Int, ta: Boolean): String {
        val i = (n - 1).coerceIn(0, 29)
        return if (ta) tithiNamesTa[i] else tithiNamesEn[i]
    }
}
