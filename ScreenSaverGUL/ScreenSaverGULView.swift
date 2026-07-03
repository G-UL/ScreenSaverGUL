import ScreenSaver
import AVFoundation   // Apple's audio/video toolbox


class
ScreenSaverGULView: ScreenSaverView
{
    // The "engine" that plays video. AVQueuePlayer is a player that can
    // hold a queue of items — we use it because AVPlayerLooper (our
    // leak-free looping helper) requires this specific player type.
    private
    var
    player: AVQueuePlayer!

    // The looping helper. It watches the player and seamlessly repeats
    // the video forever WITHOUT the memory growth Brooklyn had.
    private
    var
    looper: AVPlayerLooper?

    // The visible surface the player draws onto.
    private
    var
    playerLayer: AVPlayerLayer!


    // ---- SETUP (runs once when macOS creates the screensaver) ----
    override
    init?(frame: NSRect,
          isPreview: Bool)
    {
        super.init(frame: frame,
                   isPreview: isPreview)
        setupVideo()
    }


    required
    init?(coder: NSCoder)
    {
        super.init(coder: coder)
        setupVideo()
    }


    private
    func
    setupVideo()
    {
        // Turn this view into a "layer-backed" view so it can host layers.
        wantsLayer = true

        // Find test.mov INSIDE our screensaver bundle. Bundle(for:) points
        // at THIS screensaver's bundle (not the system), which is where our
        // video was copied. If it's missing, we stop here safely.
        guard
        let
        url = Bundle(for: ScreenSaverGULView.self).url(forResource: "test",
                                                       withExtension: "mov")
        else
        {
            return
        }

        // Wrap the file in a "player item" — one playable piece of media.
        let item = AVPlayerItem(url: url)

        // Create the queue player starting with that item.
        player = AVQueuePlayer(playerItem: item)

        // Mute it — screensavers should be silent.
        player.isMuted = true

        // Set up seamless looping of that single item, forever.
        looper = AVPlayerLooper(player: player,
                                templateItem: item)

        // Create the visible layer and connect it to the player.
        playerLayer = AVPlayerLayer(player: player)
        // Make the video fill the view, cropping if needed (no black bars).
        playerLayer.videoGravity = .resizeAspectFill
        // The layer should cover the whole view area.
        playerLayer.frame = bounds

        // Put the layer onto our view so the video becomes visible.
        layer?.addSublayer(playerLayer)
    }


    // ---- KEEP THE VIDEO SIZED TO THE VIEW ----
    // Called when the view's size changes; keep the layer matching it.
    override
    func
    layout()
    {
        super.layout()
        playerLayer?.frame = bounds
    }


    // ---- ON / OFF (the OS lifecycle) ----
    override
    func
    startAnimation()
    {
        super.startAnimation()
        player?.play()    // macOS says "you're on screen" → play
    }


    override
    func
    stopAnimation()
    {
        super.stopAnimation()
        player?.pause()   // macOS says "you're dismissed" → pause
    }
}
