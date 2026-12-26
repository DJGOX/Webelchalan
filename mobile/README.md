# Pollos A La Brasa El Chalán, mobile app

iPhone and Android app of Pollos A La Brasa El Chalán, 405 Chelsea St, East Boston. One Flutter codebase, in English and Spanish: it starts in the language of the phone and is changed in Settings. It started from the app of Restaurant El Chalán (`djgox/el-chalan-restaurante`), which is a separate business with its own menu and brand.

## State

First version, in **test mode**: the menu, filters, the order, tips, estimated tax and order tracking work, but nothing is charged and the kitchen receives nothing (`DemoOrderGateway`). To order for real, the "Visit us" tab opens the restaurant's SkyTab page or calls it.

## How it is built

- Flutter 3.50, Riverpod, go_router.
- `lib/src/menu/menu_data.dart`: dishes and prices, the same as the website (`../src/data/menu.ts`). A dish without a price is shown but cannot be ordered.
- `lib/src/menu/menu_filter.dart`: search and filters (main ingredient, price, can be ordered now), in both languages and without accents.
- `lib/src/ui/common.dart`, `Layout`: tabs go to the side on wide screens and on phones held sideways; the menu has one, two or three columns.
- `lib/src/order/order_gateway.dart`: the single door through which orders leave the app.
- `lib/src/restaurant.dart`: address, phone, hours, links and tax.

The folder is called `mobile` because Next.js would take a folder called `app` as the website's own pages.

## Connecting the till (Shift4)

The restaurant already sells online through SkyTab, by Shift4. The app never talks to Shift4 directly, because its keys must not travel inside a phone. A small server holds the keys, reads the menu and creates the order through the [Shift4 Online Ordering API V3](https://conecto-api.shift4payments.com/docs/online-ordering/v3/order.html), and works out every price again. A new `OrderGateway` then replaces `DemoOrderGateway`. The owner has to ask Shift4 for access first.

## Run

```bash
flutter pub get
flutter run
flutter analyze && flutter test
```

`com.rimailabs.polloselchalan.dev` is a test identifier. The final one is registered in the restaurant's own store accounts.

## Use of AI

Written with the help of Claude Code and reviewed by Rimai Labs. The dish pictures come from the website and should be replaced with photos of the real dishes before publishing.
