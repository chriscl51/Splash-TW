# NextLevel EX: Taiwan water experiences

Photo-first app for foreign visitors: swipe photos, match your vibe, book in one screen.
Place names are supporting detail, never the headline.

## Open and build

1. Open `NextLevelEX.xcodeproj` in Xcode.
2. Xcode resolves the local package `Packages/NextLevelKit` automatically.
3. Pick an iPhone simulator or your phone and press Run.
   If signing complains, select the NextLevelEX target, open Signing & Capabilities, and choose your team.

Minimum iOS 17. Swift 6 language mode (strict concurrency).

## Structure

```
NextLevelEX/                 App target: @main + Assets only
Packages/NextLevelKit/
  CoreModels                 Experience, Booking, Slot, filters, vibe matcher (Foundation only)
  AppStrings                 All UI text in EN / 中文 / 日本語 / 한국어
  DataServices               Service protocols + demo versions + 12 sample experiences
  DesignSystem               Colors, fonts, photo view, buttons, QR code
  AppEnvironment             AppServices container, BookingStore, environment keys
  FeatureDiscover            Full-screen photo feed + feeling-based filters
  FeatureVibeMatch           3 photo picks → 3 recommendations
  FeatureExperience          Detail page (what you'll do first, place name last)
  FeatureBooking             Date → time → guests → pay → ticket, on one screen
  FeatureTrips               My trips, QR ticket, change date, cancel, reminders
  FeatureProfile             Language and home city
  AppFeature                 Composition root: tabs, navigation, wiring
  Tests/                     CoreModels, AppStrings, DataServices unit tests
```

Rules: feature modules never import each other. They hand control back through closures,
and `AppFeature` decides where to go next. To connect a real backend or payment
provider, implement the protocols in `DataServices/ServiceProtocols.swift` and swap
them into `AppServices.live`.

## Sample data

Prices, start times, seats and travel times are demo values. Checkout is a demo:
no money moves. Screens show a "Sample data" badge while this is true.

## Photos

Images live in `NextLevelEX/Assets.xcassets`. Any slot without an image shows a
blue placeholder with its name. To add one, drag the photo into Assets and name the
image set exactly as below.

| Experience | Hero | Gallery |
|---|---|---|
| Swim with sea turtles (Xiaoliuqiu) | `exp_xiaoliuqiu_hero` ✅ | `exp_xiaoliuqiu_1` ✅, `exp_xiaoliuqiu_2` ✅ |
| Coral reefs (Kenting) | `exp_kenting_hero` ✅ | `exp_kenting_1` ✅, `exp_kenting_2` |
| Whales & dolphins (Guishan Island) | `exp_guishan_hero` ✅ | `exp_guishan_1`, `exp_guishan_2` |
| Rafting (Xiuguluan River) | `exp_xiuguluan_hero` ✅ | `exp_xiuguluan_1`, `exp_xiuguluan_2` |
| Kayak under cliffs (Qingshui) | `exp_qingshui_hero` ✅ | `exp_qingshui_1` ✅, `exp_qingshui_2` |
| SUP at sunrise (Sun Moon Lake) | `exp_sunmoonlake_hero` ✅ | `exp_sunmoonlake_1`, `exp_sunmoonlake_2` |
| Snorkel volcanic bay (Longdong) | `exp_longdong_hero` ✅ | `exp_longdong_1`, `exp_longdong_2` |
| River tracing (Wulai) | `exp_wulai_hero` ✅ | `exp_wulai_1`, `exp_wulai_2` |
| Surf lesson (Wai'ao) | `exp_waiao_hero` | `exp_waiao_1`, `exp_waiao_2` |
| SUP under a bridge (Bitan) | `exp_bitan_hero` | `exp_bitan_1`, `exp_bitan_2` |
| Hot springs (Jiaoxi) | `exp_jiaoxi_hero` ✅ | `exp_jiaoxi_1`, `exp_jiaoxi_2` |
| Mud hot springs (Guanziling) | `exp_guanziling_hero` ✅ (+ `_zh`) | `exp_guanziling_1`, `exp_guanziling_2` |
| App icon | `AppIcon` (1024×1024, no transparency) | |

The vibe-match quiz reuses the experience photos above, so it needs no extra images.
The hot-spring choice uses `exp_jiaoxi_hero`.

### Language versions

When the app is set to Chinese, `PhotoView` first looks for an image named
`<name>_zh` (e.g. `exp_guanziling_hero_zh`) and falls back to `<name>`.
English, Japanese and Korean always use `<name>`. To add a Chinese version of any
photo, add an image set with the same name plus `_zh`.
