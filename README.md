# CustomTab — custom tab bar with a navigation stack per tab

A small iOS sample that combines a **custom UIKit tab bar** with **SwiftUI screens**, keeps a **separate `UINavigationController` stack for every tab**, and supports **deep navigation**: switch to another tab and land on a non-root screen in one call.

Routing is **type-safe** (an enum with associated values), the navigation state lives in a `@MainActor @Observable` router, and that router is **covered by unit tests**.

The tab bar, the container and the router live in a reusable Swift package, **[CustomTabKit](https://github.com/kaiserdem/CustomTabKit)**. This repository is the demo app built on top of it.

## Demo

<p align="center">
  <img src="docs/screenshots/navigation-tour.gif" width="300" alt="Push, deep link into another tab, centre tab and back swipe">
</p>

| Main (root) | Pushed details | Deep link into Lobby | Centre Menu tab |
|---|---|---|---|
| <img src="docs/screenshots/01-main.png" width="200"> | <img src="docs/screenshots/02-details.png" width="200"> | <img src="docs/screenshots/03-deep-link.png" width="200"> | <img src="docs/screenshots/04-menu.png" width="200"> |

The GIF shows: push inside a tab → deep link to *Lobby → Lobby details* → back → centre tab → deep link to *Profile details* → **interactive back swipe** → back to *Main*, which still shows the details screen it had (each tab keeps its own stack). The app uses a dark theme only.

## The problem

Real apps often outgrow `UITabBarController` / `TabView`:

- The design needs a **custom tab bar** (notch, raised centre button, animated indicator).
- Each tab must **remember its own flow**, so every tab needs its own navigation stack.
- Product asks for **"open Profile → Profile details"** from anywhere: switch tab *and* build a stack.
- **Back button and interactive back swipe** must keep app state in sync with what UIKit shows.

## Architecture

```
SwiftUI screens ──(router.push / selectTab)──▶ TabRouter ──(TabNavigator)──▶ CustomTabController
      ▲                                           ▲                               │
      │                                           └── syncStackFromNavigator ◀────┤ (back swipe)
      └──────────── RouteViewFactory ◀── UIHostingController per route ◀──────────┘
```

| Type | Where | Role |
|---|---|---|
| `ScreenRoute` | app | A screen as **data**: an enum with one case per tab, each wrapping a per-tab route enum. Conforms to `TabRoute`. |
| `RouteViewFactory` | app | Exhaustive `switch` from `ScreenRoute` to a SwiftUI view (no `AnyView`). |
| `TabRouter<Route>` | CustomTabKit | `@MainActor @Observable` source of truth: selected tab + one stack per tab. Used here as `AppRouter`. |
| `TabNavigator` | CustomTabKit | Protocol for the UIKit side. Lets the router be tested without UIKit. |
| `CustomTabView` / `CustomTabController` | CustomTabKit | UIKit container: one `UINavigationController` per tab, custom tab bar on top. |
| `CustomTabBarView` | CustomTabKit | The custom tab bar: notch shape, centre button, indicator that follows the notch curve. |

### Type-safe routes

```swift
enum ScreenRoute: Hashable, Sendable {
    case main(MainRoute)
    case lobby(LobbyRoute)
    case menu(MenuRoute)
    case bonuses(BonusesRoute)
    case profile(ProfileRoute)

    var tab: TabIdentifier { … }   // derived from the case, can't be wrong
}

enum MainRoute: Hashable, Sendable {
    case root
    case details(itemID: Int)      // parameters are associated values
}
```

- A route **always belongs to exactly one tab**, so you can't put a Lobby screen into the Main stack by mistake.
- Parameters are **typed** (`itemID: Int`, `bonusID: String`) instead of `[String: AnyHashable]`.
- `RouteViewFactory` has **no `default` branch**: a new route that isn't mapped to a view is a compile error, not an "Unknown screen" at runtime.

### How routing works

```swift
// Push inside the current tab
router.push(.main(.details(itemID: 42)))

// Push a route of another tab → switches tab, stack becomes [root, route]
router.push(.profile(.details))

// Deep link: build a whole stack, then switch tab
router.selectTab(.bonuses, setStack: [.bonuses(.root), .bonuses(.details(bonusID: "vip"))])

// Pop / replace the top screen
router.pop()
router.replaceTop(with: .main(.details(itemID: 7)))
```

1. A SwiftUI screen reads the router from the environment (`@Environment(AppRouter.self)`) and calls one of the methods above.
2. `TabRouter` updates its state and **normalises** the stack: routes of other tabs are dropped and the tab's root route is always first.
3. The router sends the change to its `TabNavigator` (`CustomTabController`), which calls `setViewControllers`, `pushViewController` or `popViewController` on that tab's `UINavigationController`. Each route is hosted in its own `UIHostingController`.
4. When UIKit changes a stack on its own (back button, back swipe), `UINavigationControllerDelegate.navigationController(_:didShow:animated:)` reads the routes back from the hosting controllers and calls `router.syncStackFromNavigator(_:for:)`, so the router never drifts from what's on screen.
5. `router.reservesTabBarSpace` is `true` only on a root screen. Screens use it to keep space for the tab bar, and the controller hides the tab bar on deeper screens.

## Project structure

```
CustomTab/
├── App/            App entry point, CustomTabView with the tab bar items
├── Routing/        ScreenRoute, TabIdentifier, RouteViewFactory
└── Screens/        Demo screens (Main, Lobby, Menu, Bonuses, Profile)
CustomTabTests/     Swift Testing tests for the app's routes
CustomTabUITests/   XCUITest smoke test of the full navigation flow
docs/screenshots/   README screenshots and GIF
```

The screens are deliberately simple: they only exist to trigger navigation scenarios.

The project depends on CustomTabKit through Swift Package Manager (`https://github.com/kaiserdem/CustomTabKit`, up to next major from `0.1.0`). Xcode fetches it on first open.

## Running the app

1. Open `CustomTab.xcodeproj` in Xcode.
2. Select the `CustomTab` scheme and an iPhone simulator.
3. Run (`⌘R`).

## Running the tests

In Xcode: `⌘U`. From the command line (pick any installed iPhone simulator):

```bash
xcodebuild test -project CustomTab.xcodeproj -scheme CustomTab -destination 'platform=iOS Simulator,name=iPhone 17'
```

Router tests live in the [CustomTabKit](https://github.com/kaiserdem/CustomTabKit) package (`swift test` there). They use **Swift Testing** and a fake `TabNavigator` that records every command the router sends to UIKit, and cover:

- push inside a tab and push of another tab's route (tab switch + `[root, route]` stack);
- pop, including "never pop the root" and "only the selected tab";
- `setStack` normalisation (empty stack, missing root, routes of other tabs);
- deep links via `selectTab(_:setStack:)`, and `replaceTop`;
- syncing from UIKit (back swipe) without calling back into UIKit;
- `reservesTabBarSpace`, and that the router holds its navigator weakly.

A UI test (`NavigationFlowUITests`) drives the real app through the custom tab bar: push, deep link, back button, centre tab, interactive back swipe, and checks that each tab keeps its own stack. The README media are produced by the same test:

```bash
TEST_RUNNER_SCREENSHOT_DIR="$PWD/docs/screenshots" xcodebuild test -project CustomTab.xcodeproj -scheme CustomTab -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:CustomTabUITests
```

## Requirements

- **iOS 17.0+** (Observation `@Observable`, `@Environment` with an observable type)
- **Xcode 16+** (the project uses synchronized folders and Swift Testing); developed with Xcode 26
- Swift 5 language mode with MainActor default isolation and approachable concurrency (CustomTabKit itself builds in Swift 6 mode)

## Tech

SwiftUI · UIKit · Observation · Swift Concurrency · Swift Testing
