import ScreenSaver
// Apple's audio/video toolbox
import AVFoundation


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


    // The ordered list of video URLs we'll play. This is the key hook for
    // your future feature: today we fill it alphabetically, but later your
    // app can supply a user-defined order here instead.
    private
    var
    videoURLs: [URL] = []


    // ---- SETUP (runs once when macOS creates the screensaver) ----
    override
    init?(frame: NSRect,
          isPreview: Bool)
    {
        super.init(frame: frame,
                   isPreview: isPreview)
        setupVideos()
    }


    required
    init?(coder: NSCoder)
    {
        super.init(coder: coder)
        setupVideos()
    }


    private
    func
    setupVideos()
    {
        // Turn this view into a "layer-backed" view so it can host layers.
        wantsLayer = true
        // --- DISCOVER all .mov files inside our bundle ---
        let bundle = Bundle(for: ScreenSaverGULView.self)
        // The Apple-native video formats AVFoundation plays reliably.
        let videoExtensions = ["mov",
                               "mp4",
                               "m4v",
                               "mpg",
                               "mpeg"]
        // List the Resources folder DIRECTLY. We can't use the bundle-resource
        // API because videos are injected after build time — the bundle has no
        // record of them. FileManager sees whatever is physically there.
        var found: [URL] = []
        if let resourcesURL = bundle.resourceURL,
           let contents = try? FileManager.default.contentsOfDirectory(
                at: resourcesURL,
                includingPropertiesForKeys: nil
           )
        {
            found = contents.filter
            {
                url in videoExtensions.contains(url.pathExtension.lowercased())
            }
        }
        // TEMPORARY DIAGNOSTIC — remove later.
        NSLog("GUL-SAVER: bundle path = \(bundle.bundlePath)")
        NSLog("GUL-SAVER: resourceURL = \(String(describing: bundle.resourceURL))")
        NSLog("GUL-SAVER: found \(found.count) videos")
        for u in found {
            NSLog("GUL-SAVER: video = \(u.lastPathComponent)")
        }
        // Try to read the user's chosen order from "order.txt".
        if let orderURL = bundle.url(forResource: "order",
                                     withExtension: "txt"),
           let orderText = try? String(contentsOf: orderURL,
                                       encoding: .utf8)
        {
            // Each non-empty line is a filename, in play order.
            let orderedNames = orderText
                .split(separator: "\n")
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }

            // Match each name to its actual file URL, keeping the order.
            var ordered: [URL] = []
            for name in orderedNames
            {
                if let match = found.first(where: { $0.lastPathComponent == name })
                {
                    ordered.append(match)
                }
            }

            // Use the ordered list if we matched anything; otherwise fall back.
            videoURLs = ordered.isEmpty ?
                        found.sorted { $0.lastPathComponent < $1.lastPathComponent } :
                        ordered
        }
        else
        {
            // No order file — fall back to alphabetical (engine still works).
            videoURLs = found.sorted { $0.lastPathComponent < $1.lastPathComponent }
        }

        // If no videos were found, stop safely.
        guard !videoURLs.isEmpty else { return }

        // --- BUILD the player with all videos queued up ---
        player = AVQueuePlayer()
        player.isMuted = true
        fillQueue()

        // --- Visible layer ---
        playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.frame = bounds
        layer?.addSublayer(playerLayer)

        // --- Watch for the LAST video finishing, so we can loop the set ---
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(didReachEnd),
                                               name: .AVPlayerItemDidPlayToEndTime,
                                               object: nil)
    }


    // Load a fresh AVPlayerItem for each URL into the queue, in order.
    private func fillQueue() {
        player.removeAllItems()
        for url in videoURLs
        {
            let item = AVPlayerItem(url: url)
            if player.canInsert(item, after: nil)
            {
                player.insert(item, after: nil)
            }
        }
    }


    // Called each time ANY video finishes. When the queue empties (the last
    // one just ended), we refill it to loop the whole set. This is the
    // leak-free approach: we rebuild fresh instead of endlessly appending.
    @objc
    private
    func
    didReachEnd(_ note: Notification)
    {
        // Only react to items from OUR player.
        guard
            let
                finished = note.object as? AVPlayerItem,
            player.items().contains(finished) ||
                player.items().isEmpty else { return }
        if player.items().count <= 1
        {
            fillQueue()
            player.play()
        }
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


    // Clean up the observer when this view goes away (good practice —
    // avoids the kind of dangling references Brooklyn had trouble with).
    deinit
    {
        NotificationCenter.default.removeObserver(self)
    }
}
