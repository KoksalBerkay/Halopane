# Changelog

## 0.2.2 (2026-11-30)

- Fixed Halopane getting stuck on **Waiting for head tracking** when external display updates stall. Verified on iPhone 17.
- Instagram now opens as the desktop site by default so videos open at the correct width. Saved site preferences still apply.

## 0.2.1 (2026-11-23)

- TV+ (tvplus.com.tr) opens as the desktop site and sees Mac Safari, so it no longer asks for a supported browser or sends playback to its mobile app. Its player controls now hide after a few seconds, as they do with a mouse.
- The diagnostics report keeps the last errors from streaming pages, with addresses and IDs removed, so silent playback failures can be traced.

## 0.2.0 (2026-11-18)

- One-tap 2D-to-3D. Tap **3D** in the playback controls to add depth to web video, or in Spatial Player for 2D photos and videos. Depth is estimated on the iPhone with the bundled Depth Anything V2 Small model. A Depth slider and a Pop-out switch tune the effect live. Protected video stays 2D with an explanation.
- Hold **3D** for video that already holds two eye views (side by side or half side by side).
- **Settings → Advanced → Copy the right eye as one picture** fixes pages that show images in only one eye in 3D mode, such as Pluto TV's catalogue. It is off by default.
- Opening a large photo in Spatial Player no longer freezes the glasses for a moment.

## 0.1.1 (2026-11-18)

- YouTube opens as the desktop site. The mobile site kept loading posts and moving the page at the glasses' screen size. A saved choice for YouTube is kept.
- Fullscreen on desktop YouTube opens the video in Halopane's full-screen view.

## 0.1.0 (2026-11-17)

First public version.

- A workspace of up to four browser screens pinned in space with 3DoF head tracking, controlled from the iPhone as a trackpad and keyboard.
- Full Screen, Video view and packed 3D for web video.
- Spatial Player for Apple spatial photos and videos, side-by-side 3D, and 180° and 360° video from Photos or Files.
- Xbox Cloud Gaming and GeForce NOW with a paired controller.
- Ad blocking with a built-in list, your own filter lists and rules, per-site switch, and backup to a file.
- Home page with editable shortcuts.
- Protected video with Apple FairPlay, with per-site Safari identity and desktop site switches for streaming services.
- Drop-down menus on web pages open inside the page, so the pointer can choose an option.
