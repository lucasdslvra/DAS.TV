package io.github.lucasdslvra.dastv

import android.content.Context
import android.graphics.Color
import android.os.Debug
import android.os.Handler
import android.os.Looper
import android.view.SurfaceView
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import androidx.annotation.OptIn
import androidx.media3.common.AudioAttributes
import androidx.media3.common.C
import androidx.media3.common.Format
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.PlaybackException
import androidx.media3.common.Player
import androidx.media3.common.TrackSelectionOverride
import androidx.media3.common.Tracks
import androidx.media3.common.VideoSize
import androidx.media3.common.text.CueGroup
import androidx.media3.common.util.Log
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultDataSource
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.DefaultLoadControl
import androidx.media3.exoplayer.DefaultRenderersFactory
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.analytics.AnalyticsListener
import androidx.media3.exoplayer.source.DefaultMediaSourceFactory
import androidx.media3.extractor.DefaultExtractorsFactory
import androidx.media3.extractor.ts.DefaultTsPayloadReaderFactory
import androidx.media3.ui.AspectRatioFrameLayout
import androidx.media3.ui.SubtitleView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Lecteur ExoPlayer (Media3) des TV, version d'essai (T12, ADR 0035).
///
/// La vidéo va dans une `SurfaceView` placée SOUS la vue Flutter : la puce
/// vidéo l'envoie à l'écran sans passer par le GPU. Flutter y perce un trou
/// transparent à l'endroit de la vidéo et donne sa position (`setRect`).
/// Les sous-titres sont dessinés entre les deux.
///
/// Canal `dastv/exo`. Chaque ouverture porte un numéro (`id`), renvoyé avec
/// ses événements : ceux d'une chaîne quittée sont ignorés côté Dart. Aucune
/// URL ni message d'erreur ne sort d'ici (ADR 0002) : le code d'erreur
/// seulement.
@OptIn(UnstableApi::class)
class ExoVideoPlayer(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, Player.Listener, AnalyticsListener {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val handler = Handler(Looper.getMainLooper())

    private val surface = SurfaceView(context)
    private val subtitles = SubtitleView(context).apply {
        setUserDefaultStyle()
        setUserDefaultTextSize()
    }
    private val videoFrame = AspectRatioFrameLayout(context).apply {
        resizeMode = AspectRatioFrameLayout.RESIZE_MODE_FIT
        addView(surface, matchParent())
    }

    /// Zone de la vidéo, bandes noires comprises. À placer sous la vue
    /// Flutter.
    private val box = FrameLayout(context).apply {
        setBackgroundColor(Color.BLACK)
        addView(videoFrame, matchParent().apply { gravity = android.view.Gravity.CENTER })
        addView(subtitles, matchParent())
        visibility = View.INVISIBLE
    }
    val view: View = FrameLayout(context).apply {
        setBackgroundColor(Color.BLACK)
        isFocusable = false
        descendantFocusability = ViewGroup.FOCUS_BLOCK_DESCENDANTS
        importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS
        addView(box, matchParent())
    }

    private var player: ExoPlayer? = null

    /// Mémoire tampon et taille pour lesquelles [player] a été créé.
    private var loadSettings: Pair<Int, Int>? = null
    private val http = DefaultHttpDataSource.Factory()
        .setAllowCrossProtocolRedirects(true)
        .setConnectTimeoutMs(10_000)
        .setReadTimeoutMs(10_000)

    private var id = 0
    private var url: String? = null

    /// Dernier flux ouvert par [player], même arrêté depuis.
    private var lastUrl: String? = null
    private var live = true
    private var volume = 1f

    /// Flux non reconnu, relancé une fois comme du HLS : beaucoup d'adresses
    /// de playlists n'ont pas d'extension.
    private var triedHls = false

    /// Lecture suspendue par [onStop] (retour à l'accueil de la TV).
    private var suspended = false

    private var decoder: String? = null
    private var dropped = 0

    init {
        // Le journal de Media3 écrit les exceptions brutes, qui peuvent
        // contenir l'adresse du flux et ses identifiants (ADR 0002).
        Log.setLogLevel(Log.LOG_LEVEL_OFF)
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "open" -> open(call)
            "play" -> {
                val p = player
                if (p != null) {
                    if (p.playbackState == Player.STATE_IDLE && url != null) p.prepare()
                    p.play()
                }
            }
            "pause" -> player?.pause()
            "stop" -> stop()
            "seek" -> player?.seekTo(call.argument<Number>("ms")!!.toLong())
            "selectAudio" -> selectTrack(C.TRACK_TYPE_AUDIO, call.argument("track"))
            "selectSubtitle" -> selectTrack(C.TRACK_TYPE_TEXT, call.argument("track"))
            "setVolume" -> {
                volume = call.argument<Number>("volume")!!.toFloat()
                player?.volume = volume
            }
            "setRect" -> setRect(call)
            "stats" -> {
                result.success(stats())
                return
            }
            "dispose" -> releasePlayer()
            else -> {
                result.notImplemented()
                return
            }
        }
        result.success(null)
    }

    private fun open(call: MethodCall) {
        val target = call.argument<String>("url")!!
        id = call.argument<Number>("id")!!.toInt()
        url = target
        live = call.argument<Boolean>("live") == true
        triedHls = false
        suspended = false
        decoder = null
        dropped = 0

        val p = ensurePlayer(
            bufferMs = call.argument<Number>("bufferMs")!!.toInt(),
            maxBytes = call.argument<Number>("maxBytes")!!.toInt(),
        )
        val headers = call.argument<Map<String, String>>("headers").orEmpty()
        http.setUserAgent(headers["User-Agent"])
        http.setDefaultRequestProperties(headers.filterKeys { it != "User-Agent" })

        // Nouveau flux : sous-titres coupés, comme avec mpv, et choix de
        // pistes oubliés. Une reconnexion au même flux les garde.
        if (target != lastUrl) {
            lastUrl = target
            p.trackSelectionParameters = p.trackSelectionParameters.buildUpon()
                .clearOverrides()
                .setTrackTypeDisabled(C.TRACK_TYPE_TEXT, true)
                .build()
        }
        subtitles.setCues(emptyList())
        val start = call.argument<Number>("startMs")?.toLong()
        p.setMediaItem(MediaItem.fromUri(target), start ?: C.TIME_UNSET)
        p.playWhenReady = call.argument<Boolean>("play") == true
        p.prepare()
        box.visibility = View.VISIBLE
        send("playing", p.playWhenReady)
        send("buffering", true)
        handler.removeCallbacks(tick)
        handler.post(tick)
    }

    private fun ensurePlayer(bufferMs: Int, maxBytes: Int): ExoPlayer {
        val settings = bufferMs to maxBytes
        player?.let { if (loadSettings == settings) return it }
        releasePlayer()
        val loadControl = DefaultLoadControl.Builder()
            // Démarrage dès une seconde reçue ; après une coupure, la
            // mémoire tampon des Réglages doit être remplie (comme mpv).
            .setBufferDurationsMs(
                maxOf(MIN_BUFFER_MS, bufferMs),
                maxOf(MAX_BUFFER_MS, bufferMs),
                START_BUFFER_MS,
                maxOf(START_BUFFER_MS, bufferMs),
            )
            .setTargetBufferBytes(maxBytes)
            .setPrioritizeTimeOverSizeThresholds(false)
            .build()
        // Chaînes TS qui commencent sans image IDR, fréquent en IPTV.
        val extractors = DefaultExtractorsFactory()
            .setTsExtractorFlags(
                DefaultTsPayloadReaderFactory.FLAG_ALLOW_NON_IDR_KEYFRAMES,
            )
        val sources = DefaultMediaSourceFactory(
            DefaultDataSource.Factory(context, http),
            extractors,
        )
        // Second décodeur de la puce si le premier refuse la vidéo.
        val renderers = DefaultRenderersFactory(context).setEnableDecoderFallback(true)
        return ExoPlayer.Builder(context, renderers, sources)
            .setLoadControl(loadControl)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(C.USAGE_MEDIA)
                    .setContentType(C.AUDIO_CONTENT_TYPE_MOVIE)
                    .build(),
                false,
            )
            .build()
            .also {
                it.setVideoSurfaceView(surface)
                it.volume = volume
                it.addListener(this)
                it.addAnalyticsListener(this)
                player = it
                loadSettings = settings
            }
    }

    private fun releasePlayer() {
        handler.removeCallbacks(tick)
        player?.release()
        player = null
        loadSettings = null
        lastUrl = null
        box.visibility = View.INVISIBLE
    }

    private fun stop() {
        url = null
        suspended = false
        handler.removeCallbacks(tick)
        player?.stop()
        player?.clearMediaItems()
        subtitles.setCues(emptyList())
        // Cachée, la SurfaceView rend sa mémoire et ne garde pas la
        // dernière image.
        box.visibility = View.INVISIBLE
    }

    private fun setRect(call: MethodCall) {
        fun px(name: String) = call.argument<Number>(name)!!.toInt()
        val width = px("width")
        val height = px("height")
        if (width <= 0 || height <= 0) return
        box.layoutParams = FrameLayout.LayoutParams(width, height).apply {
            leftMargin = px("left")
            topMargin = px("top")
        }
    }

    /// Activité masquée : la lecture s'arrête, le décodeur est rendu au
    /// système.
    fun onStop() {
        val p = player ?: return
        if (url == null || !p.playWhenReady) return
        suspended = true
        p.pause()
    }

    fun onStart() {
        if (!suspended) return
        suspended = false
        val p = player ?: return
        if (url == null) return
        if (live) {
            // Un direct reprend au présent, pas là où il s'était arrêté.
            p.stop()
            p.seekToDefaultPosition()
            p.prepare()
        }
        p.play()
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        releasePlayer()
    }

    // Événements d'ExoPlayer.

    override fun onPlayWhenReadyChanged(playWhenReady: Boolean, reason: Int) =
        send("playing", playWhenReady)

    override fun onPlaybackStateChanged(playbackState: Int) {
        when (playbackState) {
            Player.STATE_BUFFERING -> send("buffering", true)
            Player.STATE_READY -> {
                send("buffering", false)
                sendDuration()
            }
            Player.STATE_ENDED -> send("completed", true)
            else -> {}
        }
    }

    override fun onPlayerError(error: PlaybackException) {
        val p = player ?: return
        val target = url ?: return
        when (error.errorCode) {
            // Direct trop en retard sur le serveur : reprise au présent.
            PlaybackException.ERROR_CODE_BEHIND_LIVE_WINDOW -> {
                p.seekToDefaultPosition()
                p.prepare()
                return
            }
            PlaybackException.ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED ->
                if (!triedHls) {
                    triedHls = true
                    p.setMediaItem(
                        MediaItem.Builder()
                            .setUri(target)
                            .setMimeType(MimeTypes.APPLICATION_M3U8)
                            .build(),
                    )
                    p.prepare()
                    return
                }
        }
        send("buffering", true)
        send(
            "error",
            mapOf("code" to error.errorCodeName, "unsupported" to isUnsupported(error)),
        )
    }

    /// Format que ce lecteur ne sait pas lire : mpv prend le relais.
    private fun isUnsupported(error: PlaybackException): Boolean = when (error.errorCode) {
        PlaybackException.ERROR_CODE_PARSING_CONTAINER_UNSUPPORTED,
        PlaybackException.ERROR_CODE_PARSING_CONTAINER_MALFORMED,
        PlaybackException.ERROR_CODE_PARSING_MANIFEST_UNSUPPORTED,
        PlaybackException.ERROR_CODE_PARSING_MANIFEST_MALFORMED,
        PlaybackException.ERROR_CODE_DECODER_INIT_FAILED,
        PlaybackException.ERROR_CODE_DECODER_QUERY_FAILED,
        PlaybackException.ERROR_CODE_DECODING_FAILED,
        PlaybackException.ERROR_CODE_DECODING_FORMAT_UNSUPPORTED,
        PlaybackException.ERROR_CODE_DECODING_FORMAT_EXCEEDS_CAPABILITIES,
        PlaybackException.ERROR_CODE_AUDIO_TRACK_INIT_FAILED,
        -> true
        else -> false
    }

    override fun onVideoSizeChanged(videoSize: VideoSize) {
        if (videoSize.width == 0 || videoSize.height == 0) return
        videoFrame.setAspectRatio(
            videoSize.width * videoSize.pixelWidthHeightRatio / videoSize.height,
        )
    }

    override fun onCues(cueGroup: CueGroup) = subtitles.setCues(cueGroup.cues)

    override fun onTracksChanged(tracks: Tracks) {
        if (tracks.isEmpty) return
        // Son ou image sans décodeur sur cet appareil : ExoPlayer lirait le
        // reste en silence, ou sur un écran noir.
        for (type in intArrayOf(C.TRACK_TYPE_AUDIO, C.TRACK_TYPE_VIDEO)) {
            if (tracks.containsType(type) && !tracks.isTypeSupported(type, true)) {
                send("error", mapOf("code" to "TRACK_UNSUPPORTED_$type", "unsupported" to true))
                return
            }
        }
        send(
            "tracks",
            mapOf(
                "audio" to describe(tracks, C.TRACK_TYPE_AUDIO),
                "subtitles" to describe(tracks, C.TRACK_TYPE_TEXT),
            ),
        )
        sendDuration()
    }

    override fun onVideoDecoderInitialized(
        eventTime: AnalyticsListener.EventTime,
        decoderName: String,
        initializedTimestampMs: Long,
        initializationDurationMs: Long,
    ) {
        decoder = decoderName
    }

    override fun onDroppedVideoFrames(
        eventTime: AnalyticsListener.EventTime,
        droppedFrames: Int,
        elapsedMs: Long,
    ) {
        dropped += droppedFrames
    }

    // Pistes. Identifiant : « groupe:piste » dans l'ordre d'ExoPlayer.

    private fun describe(tracks: Tracks, type: Int): List<Map<String, Any?>> = buildList {
        tracks.groups.forEachIndexed { g, group ->
            if (group.type != type) return@forEachIndexed
            // Les qualités d'une même piste HLS forment un seul choix.
            val track = (0 until group.length).firstOrNull { group.isTrackSelected(it) }
                ?: (0 until group.length).firstOrNull { group.isTrackSupported(it) }
                ?: return@forEachIndexed
            val format: Format = group.getTrackFormat(track)
            add(
                mapOf(
                    "id" to "$g:$track",
                    "title" to format.label,
                    "language" to format.language,
                    "selected" to group.isSelected,
                ),
            )
        }
    }

    private fun selectTrack(type: Int, track: String?) {
        val p = player ?: return
        val params = p.trackSelectionParameters.buildUpon().clearOverridesOfType(type)
        if (track == null) {
            params.setTrackTypeDisabled(type, true)
        } else {
            val (g, t) = track.split(':').map(String::toInt)
            val group = p.currentTracks.groups.getOrNull(g) ?: return
            if (group.type != type || t >= group.length) return
            params.setTrackTypeDisabled(type, false)
                .addOverride(TrackSelectionOverride(group.mediaTrackGroup, t))
        }
        p.trackSelectionParameters = params.build()
    }

    // Position, durée et mesures.

    private val tick = object : Runnable {
        override fun run() {
            val p = player ?: return
            if (p.playbackState == Player.STATE_READY) {
                send("position", p.currentPosition)
                send("buffer", p.bufferedPosition)
            }
            handler.postDelayed(this, TICK_MS)
        }
    }

    private fun sendDuration() {
        val p = player ?: return
        val known = !live && !p.isCurrentMediaItemLive && p.duration != C.TIME_UNSET
        send("duration", if (known) p.duration else null)
    }

    private fun stats(): Map<String, Any?> {
        val p = player
        val format = p?.videoFormat
        p?.videoDecoderCounters?.ensureUpdated()
        return mapOf(
            "decoder" to decoder,
            "width" to format?.width,
            "height" to format?.height,
            "fps" to format?.frameRate?.takeIf { it > 0 }?.toDouble(),
            "rendered" to p?.videoDecoderCounters?.renderedOutputBufferCount,
            "dropped" to dropped,
            "bufferMs" to p?.totalBufferedDuration,
            "memoryMb" to Debug.getPss() / 1024,
        )
    }

    private fun send(type: String, value: Any?) = channel.invokeMethod(
        "event",
        mapOf("id" to id, "type" to type, "value" to value),
    )

    private companion object {
        const val CHANNEL = "dastv/exo"
        const val TICK_MS = 250L
        const val START_BUFFER_MS = 1_000
        const val MIN_BUFFER_MS = 20_000
        const val MAX_BUFFER_MS = 50_000

        fun matchParent() = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT,
        )
    }
}
