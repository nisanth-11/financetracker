# Finance Tracker

A native iOS personal finance tracker built with SwiftUI and SwiftData. Everything is stored locally on-device — no accounts, no servers, no analytics.

## Features

- **Dashboard** — monthly income/expense summary with a spending-by-category breakdown chart
- **Transactions** — add, edit, search, and filter income/expenses, grouped by day
- **Categories** — customizable expense and income categories with icons and colors
- **Split expenses with friends** — split a bill evenly among friends (optionally excluding your own share), track who's paid you back, and generate a [UPI](https://www.npci.org.in/what-we-do/upi/product-overview) payment request link to share via Messages/WhatsApp
- **Subscriptions** — track recurring charges (weekly/monthly/yearly); the app automatically posts each renewal as an expense when it comes due

## Requirements

- Xcode 15+ (iOS 17 deployment target)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) — only needed if you change `project.yml` and want to regenerate `FinanceTracker.xcodeproj`

## Getting started

```
open FinanceTracker.xcodeproj
```

Select your Apple ID as the signing team under the target's **Signing & Capabilities** tab, then build and run on a simulator or your own device.

If you edit `project.yml` (e.g. to add new source files or change build settings), regenerate the project with:

```
xcodegen generate
```

## Project structure

```
FinanceTracker/
├── App/            App entry point, ModelContainer setup
├── Models/         SwiftData models (Transaction, Category, Friend, SplitShare, Subscription)
├── Views/           SwiftUI views
└── Extensions/      Currency formatting, UPI deep links, subscription billing logic
```

## Data & privacy

All data is stored locally via SwiftData. Nothing leaves the device — there is no backend, sync service, or third-party integration.
