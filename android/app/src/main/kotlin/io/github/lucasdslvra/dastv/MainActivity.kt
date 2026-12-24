package io.github.lucasdslvra.dastv

import android.app.ActivityManager
import android.app.PictureInPictureParams
import android.app.UiModeManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Build
import android.os.Bundle
import android.util.Rational
import android.view.ViewGroup
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.FlutterActivityLaunchConfigs.BackgroundMode
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// Activité unique. Expose au code Dart :
/// - la détection Android TV et Fire TV (T09, ADR 0030) et des appareils
///   faibles (T11, ADR 0034) sur `dastv/device` ;
/// - la vignette pendant la lecture (T10) sur `dastv/pip` ;
/// - le lecteur ExoPlayer de la version d'essai TV (T12) sur `dastv/exo`.
class MainActivity : FlutterActivity() {
    private var pipChannel: MethodChannel? = null

    /// Vignette armée par le lecteur : quitter l'app y réduit la vidéo.
    private var autoEnter = false

    /// Activité arrêtée : une sortie de vignette à ce moment est une
    /// fermeture.
    private var stopped = false

    private var exoPlayer: ExoVideoPlayer? = null

    /// Version d'essai (T12) : Flutter se dessine sur une surface
    /// transparente, au-dessus de la vidéo d'ExoPlayer.
    override fun getBackgroundMode(): BackgroundMode =
        if (BuildConfig.ESSAI) BackgroundMode.transparent else super.getBackgroundMode()

    override fun getRenderMode(): RenderMode =
        if (BuildConfig.ESSAI) RenderMode.surface else super.getRenderMode()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        exoPlayer?.let { findViewById<ViewGroup>(android.R.id.content).addView(it.view, 0) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        exoPlayer?.dispose()
        exoPlayer = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        if (BuildConfig.ESSAI) exoPlayer = ExoVideoPlayer(this, messenger)
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isTelevision" -> result.success(isTelevision())
                "isLowEndDevice" -> result.success(isLowEndDevice())
                else -> result.notImplemented()
            }
        }
        pipChannel = MethodChannel(messenger, PIP_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "setAutoEnter" -> {
                        setAutoEnter(call.argument<Boolean>("enabled") == true)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    private fun pipSupported(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)

    private fun setAutoEnter(enabled: Boolean) {
        autoEnter = enabled && pipSupported()
        // Android 12 et plus : le système passe seul en vignette, avec une
        // animation fluide ; avant, onUserLeaveHint s'en charge.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && pipSupported()) {
            setPictureInPictureParams(pipParams(autoEnter))
        }
    }

    private fun pipParams(autoEnterEnabled: Boolean): PictureInPictureParams {
        val builder = PictureInPictureParams.Builder()
            .setAspectRatio(Rational(16, 9))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setAutoEnterEnabled(autoEnterEnabled)
            builder.setSeamlessResizeEnabled(true)
        }
        return builder.build()
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (autoEnter &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            Build.VERSION.SDK_INT < Build.VERSION_CODES.S &&
            !isInPictureInPictureMode
        ) {
            try {
                enterPictureInPictureMode(pipParams(true))
            } catch (_: IllegalStateException) {
                // Vignette refusée (réglage du système) : l'app passe en
                // arrière-plan comme avant.
            }
        }
    }

    override fun onStart() {
        super.onStart()
        stopped = false
        exoPlayer?.onStart()
    }

    override fun onStop() {
        stopped = true
        exoPlayer?.onStop()
        super.onStop()
    }

    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration,
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        pipChannel?.invokeMethod(
            "changed",
            mapOf(
                "active" to isInPictureInPictureMode,
                "dismissed" to (!isInPictureInPictureMode && stopped),
            ),
        )
    }

    /// Android TV (fonction leanback ou mode d'interface télévision) ou
    /// Fire TV (fonction `amazon.hardware.fire_tv`).
    private fun isTelevision(): Boolean {
        val pm = packageManager
        if (pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK)) return true
        if (pm.hasSystemFeature(FIRE_TV_FEATURE)) return true
        val uiMode = getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
        return uiMode?.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION
    }

    /// Appareil faible : déclaré « peu de mémoire » par le système, ou
    /// 1,5 Go de mémoire vive au plus (Fire TV Stick HD et Lite, 1 Go).
    private fun isLowEndDevice(): Boolean {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
            ?: return false
        if (am.isLowRamDevice) return true
        val info = ActivityManager.MemoryInfo()
        am.getMemoryInfo(info)
        return info.totalMem in 1..LOW_END_MAX_MEMORY
    }

    private companion object {
        const val CHANNEL = "dastv/device"
        const val LOW_END_MAX_MEMORY = 1536L * 1024 * 1024
        const val PIP_CHANNEL = "dastv/pip"
        const val FIRE_TV_FEATURE = "amazon.hardware.fire_tv"
    }
}
