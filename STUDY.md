//
//  STUDY.md
//  ScreenSaverGUL
//
//  Created by SeungHwan Um on 2026-07-01.
//

# The four new concepts
1. AVFoundation — Apple's framework for audio and video. It's a toolbox (like ScreenSaver was a toolbox). We'll import AVFoundation at the top of the file to get access to it. It contains the next three pieces.
                                            
2. AVPlayer — think of this as the "engine" that plays video. It's like the transport controls of a media player: it knows how to play, pause, seek, and move through a video's frames over time. But — and this is the important part — an AVPlayer has no appearance of its own. It's just the mechanism. It plays, but you can't see it. It needs something to display into.

3. AVPlayerLayer — this is the visible surface the player draws onto. If AVPlayer is the engine, AVPlayerLayer is the screen it projects onto. You create a layer, tell it "your player is this AVPlayer," and place the layer inside your screensaver view. Now the video is visible. Separating "the thing that plays" (player) from "the thing you see" (layer) feels odd at first, but it's how Apple designed it — and it's actually useful, because one player can drive multiple layers, resize independently, etc.

4. A "layer" on the view — a small but new idea: macOS views can be "layer-backed," meaning they host these visual layers. We'll flip a switch (wantsLayer = true) that says "this view can hold layers," then add our AVPlayerLayer to it. Without that switch, the layer has nowhere to live.


The video file (test.mov) → wrapped in an AVPlayer (the engine that plays it) → shown through an AVPlayerLayer (the visible surface) → placed inside your ScreenSaverGULView (which we turn layer-backed). Then in startAnimation() we tell the player "play," and in stopAnimation() we tell it "pause."

Notice startAnimation/stopAnimation come back now — in Step 1 I removed them because a self-drawn square didn't need starting or stopping. Video does: the OS says "you're on screen" → we start the player; "you're dismissed" → we pause it. That's exactly the lifecycle we discussed way back, now finally being used for real.

AVFoundation (toolbox), AVPlayer (engine), AVPlayerLayer (visible surface), placed in a layer-backed view, started/stopped by the OS lifecycle.


A real video screensaver, playing full-screen, silent, and looping the leak-free way with AVPlayerLooper, implemented. You sidestepped the exact bug that plagues Brooklyn, right from the start.

Also worth noting: you just learned the development refresh cycle — rebuild, copy the fresh .saver into place, clear caches, run. You'll use that same loop every time you change code from here on. Keep those Terminal commands handy; they're your test cycle.

