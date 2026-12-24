<div align="center">

<img src="docs/branding/logo.png" width="140" alt="SmartBus logo" />

# SmartBus

**Find it, book it, track it. Your bus, all the way.**

SmartBus is an intercity bus app for passengers and conductors. Search buses between cities, see the exact fare, pay, and board with a QR ticket, then follow the bus on a live map. Conductors sign in to the same app to run their trip and check tickets.

![Platforms](https://img.shields.io/badge/Android%20%C2%B7%20iOS%20%C2%B7%20Web-2563EB)
![For](https://img.shields.io/badge/For-Passengers%20%26%20Conductors-123B73)
![Currency](https://img.shields.io/badge/Fares-%E2%82%B9%20INR-16A34A)
![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-64748B)

</div>

---

Works together with the [**SmartBus Admin**](https://github.com/DarkWizardCK-24/Smart-Bus-Admin) panel, where operators manage buses, routes, schedules and fares.

## Screenshots

> The screenshots use a sample Maharashtra network with made-up passengers and fares in ₹ (INR). Payments in them are simulated.

**Get started**

| Welcome | Sign in | Home by day | Home at night | Choose a stop |
|:--:|:--:|:--:|:--:|:--:|
| <img src="docs/screenshots/onboarding.png" width="150" /> | <img src="docs/screenshots/login.png" width="150" /> | <img src="docs/screenshots/home-day.png" width="150" /> | <img src="docs/screenshots/home-night.png" width="150" /> | <img src="docs/screenshots/stop-picker.png" width="150" /> |

**Book a seat**

| Results | Filters | Route & stops | Passengers | Review & pay |
|:--:|:--:|:--:|:--:|:--:|
| <img src="docs/screenshots/search-results.png" width="150" /> | <img src="docs/screenshots/filters.png" width="150" /> | <img src="docs/screenshots/route-map.png" width="150" /> | <img src="docs/screenshots/passengers.png" width="150" /> | <img src="docs/screenshots/review.png" width="150" /> |

**Travel**

| Confirmed | QR ticket | Live tracking | My tickets | Booking details |
|:--:|:--:|:--:|:--:|:--:|
| <img src="docs/screenshots/booking-confirmed.png" width="150" /> | <img src="docs/screenshots/ticket.png" width="150" /> | <img src="docs/screenshots/live-tracking.png" width="150" /> | <img src="docs/screenshots/tickets.png" width="150" /> | <img src="docs/screenshots/booking-details.png" width="150" /> |

**Account & conductor**

| Bus number search | Alerts | Profile | Conductor dashboard | Ticket valid |
|:--:|:--:|:--:|:--:|:--:|
| <img src="docs/screenshots/bus-search.png" width="150" /> | <img src="docs/screenshots/notifications.png" width="150" /> | <img src="docs/screenshots/profile.png" width="150" /> | <img src="docs/screenshots/conductor.png" width="150" /> | <img src="docs/screenshots/scan-valid.png" width="150" /> |

## Logo & launcher icons

The mark is a bus seen from the front with a signal rising from its roof, on a navy-to-royal-blue gradient.

| Logo | Android adaptive | Web |
|:--:|:--:|:--:|
| <img src="docs/branding/logo.png" width="96" /> | <img src="docs/branding/app_icon_foreground.png" width="96" /> | <img src="docs/branding/icon_192.png" width="96" /> |

Vector original: [`logo.svg`](docs/branding/logo.svg).

## Design

- **A road through the Western Ghats:** the home, sign-in and conductor screens open on a hill road with a SmartBus driving in. The sky follows the time of day: dawn, day, dusk and night
- **One colour for the next step:** marigold, like a bus destination board, marks the main action on a screen, so it is always clear what to tap
- **One route line everywhere:** an open ring where you board, a dotted road, and a marigold dot where you get off
- **Palette:** night `#0B2350`, navy `#123B73`, royal blue `#2563EB`, soft blue `#DBEAFE`, marigold `#FFB224`, success green `#16A34A`
- **Fonts:** Manrope for headings, Inter for text
- **Compact by default:** small cards, icon buttons with tooltips, and a bottom bar for Home, Tickets, Alerts and Profile
- **Motion:** gentle entrances, press feedback and counting numbers, all switched off when your device asks for reduced motion

## Features

### Search
- Search by **city or stop**, with a one-tap swap and Today / Tomorrow shortcuts
- Look up a bus directly by its **number**
- Find stops **near you**, plus popular routes and the ones you use most
- Filter by AC / Non-AC, departure time, operator, fare and duration, and sort by earliest, cheapest or fastest

### Booking
- See the full route on a map and pick exactly where you **board and get off**
- Adult, kids and ladies fares, with concessions applied automatically
- The fare is worked out for the distance you travel and shown line by line before you pay
- If a payment fails, you can try again

### Tickets
- A **QR ticket** with journey, passengers, fare and operator support number
- Changes to *Verified* by itself once the conductor scans it
- Download as PDF, share, open the route or see the booking details
- Upcoming, used, cancelled and expired tickets in separate tabs
- Cancel from the app, with the **refund amount shown first**

### Live tracking
- Follow the bus on the map, with the time of its last update
- Delays and status notes from the operator
- If a bus isn't sharing its position the app says so, and never shows a guess

### For conductors
- Current trip with bookings, passengers and validated counts
- **Scan tickets** with the camera, or type the ticket number
- Clear results: valid, already used, wrong trip, expired, cancelled or not yet valid
- Start and complete the trip, and share the bus's live location
- Today's trips and recent scans at a glance, and a switch to passenger view

### Your account
- Sign in, create an account or reset a forgotten password
- Edit your profile and see your booking and payment history
- Alerts for confirmed tickets, delays and cancellations

### Polish
- Loading skeletons, friendly empty and error states, and toast messages

## Good to know

- A ticket can be used only once. A second scan reports that it was already used.
- The fare is fixed when you book, so later fare changes never affect a ticket you already have.
- All times are shown in Indian Standard Time.

## License

Copyright © 2026 Chaitanya Katare. All rights reserved.

The source is public for portfolio and review purposes only. Using, copying, modifying or distributing it needs prior written permission. See [`LICENSE`](LICENSE).

## Author

**Chaitanya Katare** · [@DarkWizardCK-24](https://github.com/DarkWizardCK-24)
