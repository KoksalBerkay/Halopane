import Foundation

/// Plain checks for app logic that has no UI: typed addresses, search URLs and
/// which sign-in pages move to the phone. Run with Verification/logic-tests.sh.
@main
enum LogicTests {
    static var failures = 0

    static func check(_ condition: Bool, _ message: String, line: Int = #line) {
        if !condition {
            failures += 1
            print("FAIL line \(line): \(message)")
        }
    }

    static func main() {
        checkAddressResolution()
        checkSearchURLs()
        checkWebURLs()
        checkPhoneSignIn()
        checkSafariUserAgent()
        checkInstagramLayout()
        checkReportSites()
        if failures > 0 {
            print("\(failures) logic check(s) failed")
            exit(1)
        }
        print("Logic checks passed: addresses, search, sign-in, Safari user agent, website layouts, and report sites")
    }

    // Reports name only well-known services, never other sites.
    static func checkReportSites() {
        let label = { (address: String?) in
            ReportSite.label(address.flatMap { URL(string: $0) })
        }
        check(label("https://www.youtube.com/watch?v=abc") == "youtube.com", "YouTube is named")
        check(label("https://play.hbomax.com/") == "play.hbomax.com", "HBO Max is named")
        check(label("https://www.netflix.com/") == "netflix.com", "Netflix is named")
        check(label("https://www.instagram.com/reels/") == "other website", "Instagram visits stay anonymous")
        check(label("https://mybank.example/") == "other website", "other sites are not named")
        check(label("https://youtube.com.example/") == "other website", "a lookalike domain is not named")
        check(label("file:///private/var/doc.pdf") == "local page", "local files are not named")
        check(label(nil) == "Home", "no address reads as Home")
    }

    static func checkInstagramLayout() {
        let reel = URL(string: "https://www.instagram.com/reel/fixture/")!
        let home = URL(string: "https://instagram.com/")!
        let lookalike = URL(string: "https://www.instagram.com.example/")!
        for url in [home, reel] {
            let layout = BrowserDestination.websiteLayout(url, overrides: [:], preferDesktop: false)
            check(layout.contentMode == .desktop, "Instagram requests desktop WebKit content mode at \(url.path)")
        }
        check(
            BrowserDestination.websiteLayout(reel, overrides: ["instagram.com": false], preferDesktop: true) == .mobile,
            "Instagram honors a saved mobile choice")
        check(
            BrowserDestination.websiteLayout(lookalike, overrides: [:], preferDesktop: false) == .recommended,
            "a lookalike domain keeps the recommended layout")
    }

    // X and streaming sites get the Safari user agent; other sites keep WebKit's own.
    static func checkSafariUserAgent() {
        let os = OperatingSystemVersion(majorVersion: 27, minorVersion: 2, patchVersion: 1)
        let agent = { (address: String, desktop: Bool) in
            XWebCompatibility.userAgent(for: URL(string: address), desktop: desktop, os: os)
        }
        check(agent("https://pluto.tv/it/shows/1", false)?.contains("Safari/") == true, "Pluto gets Safari")
        check(agent("https://play.hbomax.com/", true)?.contains("Macintosh") == true, "HBO desktop gets Mac Safari")
        check(agent("https://x.com/home", false)?.contains("iPhone") == true, "X still gets iPhone Safari")
        check(
            BrowserDestination.websiteLayout(
                URL(string: "https://www.netflix.com/"), overrides: [:], preferDesktop: false)
                == .desktop, "Netflix opens as the desktop site")
        let layout = { (address: String) in
            BrowserDestination.websiteLayout(URL(string: address), overrides: [:], preferDesktop: false)
        }
        for address in [
            "https://www.disneyplus.com/", "https://www.hulu.com/", "https://www.primevideo.com/",
            "https://www.peacocktv.com/"
        ] {
            check(layout(address) == .desktop, "\(address) opens as the desktop site")
        }
        check(layout("https://tvplus.com.tr/") == .desktop, "TV+ opens as the desktop site")
        check(agent("https://tvplus.com.tr/izle/1", true)?.contains("Macintosh") == true, "TV+ desktop gets Mac Safari")
        check(agent("https://tvplus.com.tr.example/", true) == nil, "a TV+ lookalike is not matched")
        check(layout("https://pluto.tv/") == .recommended, "Pluto keeps the mobile route")
        check(layout("https://play.hbomax.com/") == .recommended, "HBO Max keeps the mobile route for now")
        check(
            BrowserDestination.websiteLayout(
                URL(string: "https://www.disneyplus.com/"), overrides: ["disneyplus.com": false], preferDesktop: false)
                == .mobile, "a saved choice wins over the default")
        for address in ["https://www.youtube.com/", "https://m.youtube.com/", "https://youtube.com/shorts/abc"] {
            check(layout(address) == .desktop, "YouTube opens as the desktop site: " + address)
        }
        check(
            BrowserDestination.websiteLayout(
                URL(string: "https://m.youtube.com/"), overrides: ["m.youtube.com": false], preferDesktop: false)
                == .mobile, "an older saved mobile YouTube choice still wins")
        check(agent("https://www.youtube.com/", false) == nil, "YouTube keeps the WebView agent")
        check(agent("https://notpluto.tv/", false) == nil, "a lookalike domain is not matched")
        check(agent("http://pluto.tv/", false) == nil, "plain http is not matched")
        let chosen = { (address: String, override: Bool) in
            XWebCompatibility.userAgent(for: URL(string: address), desktop: false, os: os, override: override)
        }
        check(chosen("https://example.com/", true)?.contains("Safari/") == true, "a user can turn Safari on")
        check(chosen("https://pluto.tv/", false) == nil, "a user can turn Safari off for a listed site")
        check(chosen("file:///tmp/a.html", true) == nil, "local files never get it")
    }

    // Typed text becomes an https address when it looks like one, otherwise a search.
    static func checkAddressResolution() {
        let resolve = { (text: String) in
            BrowserDestination.resolve(text)?.absoluteString
        }
        check(resolve("example.com") == "https://example.com", "bare host gets https")
        check(resolve("  example.com/path  ") == "https://example.com/path", "spaces around an address are ignored")
        check(resolve("http://example.com") == "http://example.com", "explicit http is kept")
        check(resolve("https://example.com/a?b=c") == "https://example.com/a?b=c", "full https address is kept")
        check(resolve("") == nil, "empty input does nothing")
        check(resolve("   ") == nil, "blank input does nothing")
        check(resolve("ftp://example.com") == nil, "other schemes are refused")
        check(resolve("javascript://alert(1)") == nil, "script addresses are refused")
        check(resolve("https://user:secret@example.com") == nil, "addresses with credentials are refused")
        check(
            resolve("user:secret@example.com")?.hasPrefix("https://duckduckgo.com/") == true,
            "credentials without a scheme become a search")
        check(resolve("localhost")?.hasPrefix("https://duckduckgo.com/") == true, "a word without a dot is a search")
        check(
            resolve("hello world")?.hasPrefix("https://duckduckgo.com/?q=hello") == true, "text with spaces is a search"
        )
        let google = BrowserDestination.resolve("cats", searchEngine: .google)?.absoluteString
        check(google == "https://www.google.com/search?q=cats", "the chosen search engine is used")
    }

    static func checkSearchURLs() {
        for engine in BrowserSearchEngine.allCases {
            let url = engine.searchURL(for: "a b")
            check(url?.scheme == "https", "\(engine.rawValue) search uses https")
        }
        let plus = BrowserSearchEngine.duckDuckGo.searchURL(for: "c++")?.absoluteString
        check(plus == "https://duckduckgo.com/?q=c%2B%2B", "a plus sign is sent as a plus, not a space")
        let startPage = BrowserSearchEngine.startPage.searchURL(for: "x")?.absoluteString
        check(startPage == "https://www.startpage.com/sp/search?query=x", "Startpage uses its own parameter name")
    }

    static func checkWebURLs() {
        check(BrowserDestination.isWebURL(URL(string: "https://example.com")!), "https is a web address")
        check(BrowserDestination.isWebURL(URL(string: "HTTP://example.com")!), "the scheme is not case sensitive")
        check(!BrowserDestination.isWebURL(URL(string: "file:///tmp/a.html")!), "local files are not web addresses")
        check(!BrowserDestination.isWebURL(URL(string: "https://")!), "an address needs a host")
    }

    // Sign-in pages for these services open on the phone, where passkeys and password managers work.
    static func checkPhoneSignIn() {
        let provider = { (text: String) in
            BrowserDestination.phoneSignInProvider(URL(string: text))
        }
        check(provider("https://accounts.google.com/signin") == .google, "Google sign-in")
        check(provider("https://login.live.com/oauth") == .microsoft, "Microsoft sign-in")
        check(provider("https://appleid.apple.com/auth/authorize") == .apple, "Apple sign-in")
        check(provider("https://appleid.apple.com/account") == nil, "other Apple ID pages stay in the glasses")
        check(provider("https://github.com/login") == .github, "GitHub sign-in")
        check(provider("https://github.com/sessions/two-factor/app") == .github, "GitHub two-factor")
        check(provider("https://github.com/KoksalBerkay") == nil, "ordinary GitHub pages stay in the glasses")
        check(provider("https://www.facebook.com/v19.0/dialog/oauth") == .facebook, "versioned Facebook OAuth")
        check(provider("https://discord.com/oauth2/authorize") == .discord, "Discord sign-in")
        check(provider("https://www.amazon.it/ap/signin") == .amazon, "Amazon sign-in")
        check(provider("https://www.amazon.it/dp/B000") == nil, "Amazon product pages stay in the glasses")
        check(provider("http://accounts.google.com/signin") == nil, "plain http never moves to the phone")
        check(provider("https://accounts.google.com:8443/") == nil, "unusual ports never move to the phone")
        check(provider("https://accounts.google.com.example.com/") == nil, "lookalike hosts never move to the phone")
        check(BrowserDestination.supportsDirectPhoneSignIn(URL(string: "https://login.live.com/")), "helper agrees")
        check(!BrowserDestination.supportsDirectPhoneSignIn(nil), "no address means no sign-in page")
    }
}
