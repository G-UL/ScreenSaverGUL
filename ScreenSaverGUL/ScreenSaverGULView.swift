import ScreenSaver


// This class IS the screensaver. macOS will find it, create it,
// and display it. It inherits from Apple's ScreenSaverView base class.
class
ScreenSaverGULView: ScreenSaverView
{
    // The horizontal position of the square we'll animate.
    // "var" = a value that can change. "CGFloat" = a decimal number type
    // used for screen coordinates.
    private
    var
    squareX: CGFloat = 0

    // ---- SETUP (runs once, when macOS creates the screensaver) ----
    // isPreview is true when this is the small thumbnail in System Settings,
    // false when running full-screen for real.
    override
    init?(frame: NSRect,
          isPreview: Bool)
    {
        super.init(frame: frame,
                   isPreview: isPreview)
        // How often animateOneFrame() gets called: every 1/30th of a
        // second = 30 frames per second.
        animationTimeInterval = 1.0 / 30.0
    }


    // Swift requires this second init to exist. You never call it yourself.
    required
    init?(coder: NSCoder)
    {
        super.init(coder: coder)
    }


    // ---- DRAWING (paints one frame on screen) ----
    override
    func
    draw(_ rect: NSRect)
    {
        // 1. Fill the entire background with a dark blue.
        NSColor(red: 0.05,
                green: 0.10,
                blue: 0.25,
                alpha: 1.0).setFill()
        rect.fill()

        // 2. Draw a white square at the current position, vertically centered.
        let size: CGFloat = 100
        let square = NSRect(x: squareX,
                            y: bounds.midY - size / 2,
                            width: size,
                            height: size)
        NSColor.white.setFill()
        square.fill()
    }


    // ---- ANIMATION TICK (called 30 times per second) ----
    override
    func
    animateOneFrame()
    {
        // Move the square 4 points to the right each tick.
        squareX += 4

        // If it has gone off the right edge, wrap around to the left.
        if (bounds.width < squareX)
        {
            squareX = -100
        }

        // Tell macOS: "the picture changed — please call draw() again."
        setNeedsDisplay(bounds)
    }
}
