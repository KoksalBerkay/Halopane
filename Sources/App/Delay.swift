import Dispatch

/// Every fixed delay in the app, by name. `Verification/check.sh` rejects `asyncAfter` anywhere else.
///
/// Prefer reacting to an event. A delay that waits for something else to be ready is a guess that
/// can be too short on a slow page, so it belongs in the second group, with the reason next to it.
struct Delay {
    let seconds: Double

    // MARK: Lasts this long on purpose

    /// One step of the 3-2-1 countdown before the phone pointer is aimed.
    static func countdown(second: Int) -> Delay { Delay(seconds: Double(second)) }
    /// How long a closed screen can be brought back.
    static let undoClosedScreen = Delay(seconds: 10)
    /// How long a notice stays on the screen.
    static let noticeVisible = Delay(seconds: 3)
    /// A 10-second measuring run, plus a margin for its last frames.
    static let measuringRun = Delay(seconds: 10.2)
    /// The scroll thumb stays visible this long after the last movement.
    static let scrollThumbVisible = Delay(seconds: 0.30)
    /// Two fingers rest this long before the recentre cue appears.
    static let recenterCue = Delay(seconds: 0.33)
    /// The input check gives up after this long.
    static let inputCheckTimeout = Delay(seconds: 10)
    /// Pause before a tap is sent again because a finger was still down.
    static let tapRetry = Delay(seconds: 0.04)

    // MARK: Guesses when something else is ready

    /// For the page to report which text field a tap focused.
    static let focusedFieldReport = Delay(seconds: 0.14)
    /// For the page to name the video that asked for cinema.
    static let cinemaRequest = Delay(seconds: 0.16)
    /// For YouTube to move to the next Short. Only used for the diagnostic trace.
    static let shortsOutcome = Delay(seconds: 1.3)
    /// For the keyboard animation to finish. Input check only.
    static let keyboardSettled = Delay(seconds: 0.6)
    /// For the test page to handle a scripted click. Input check only.
    static let testPageReady = Delay(seconds: 0.4)
    /// For the test page to handle a tap. Input check only.
    static let testTapHandled = Delay(seconds: 0.25)

    /// Runs the work on the main queue after the delay.
    func run(_ work: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }

    /// Same, for work that can be cancelled.
    func run(_ work: DispatchWorkItem) {
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
    }
}
