# QuickBites — Campus Food App

Browse campus food, add a meal to your cart and choose a pickup time.

**Team members:** Uali Sopygali and [add actual second member, if any].
**Contributions:** [replace with actual division of work]. Both partners must be able to explain the whole app.

## Run the app (no backend needed for the exam)

1. Extract the archive, then open **QuickBites.xcodeproj** in Xcode 16 or newer.
2. Let Xcode resolve the Kingfisher Swift package (internet is required).
3. Select the QuickBites scheme and an iPhone simulator (iOS 16 or newer).
4. Press **Cmd+R**.
5. Tap **Explore Public Demo** on the login screen.
6. Open the buffet menu, choose any live recipe, open its details, choose a quantity in the modal, then view the cart. Select a pickup time and place a demo order.

The public API mode does not need an account, Java, Docker or PostgreSQL. Recipe names, categories, instructions and photos come from TheMealDB. Demo prices (1,200 ₸ per item), pickup times and confirmation codes are local educational examples. Nothing is sent to a real buffet and no money is charged. Demo order history is in memory for the current session.

## Design

[Team's Figma design](https://www.figma.com/design/FWso6Zuz8XmT0lyhwTUzlP/QuickBites-%E2%80%94-Campus-Food-App?node-id=0-1)

The UI follows the team's cream background (#FAF9F6), deep green (#216B46), pale green (#E8F3EC), rounded white meal cards, KBTU brand chip, and pickup ticket. The fields, category filters, cards and buttons are all drawn in Main.storyboard. System typography, native status/navigation bars, segmented controls and an action sheet are used for accessibility and simplicity. Real API meal photos replace the Figma placeholder when available.

## APIs

### Public recipe API — exam mode

- TheMealDB: [API documentation](https://www.themealdb.com/api.php)
- Endpoint: [list recipes beginning with C](https://www.themealdb.com/api/json/v1/1/search.php?f=c)
- This uses the documented public educational test route with identifier 1, not a private API secret.
- PublicMenuService uses URLSession and JSONDecoder. Recipe.CodingKeys maps the response's idMeal, strMeal, strCategory, strArea, strMealThumb and strInstructions fields.
- Names, photos, categories and recipe descriptions are loaded over HTTPS. A sample price is assigned in the app; TheMealDB does not provide actual price or KBTU inventory.
- There is no silent hardcoded catalog fallback: a network failure displays an error and Refresh can retry.
- Confirm with your lecturer that this API is not already taken by another team.

### Campus backend mode (optional)

The team's existing Spring Boot project is preserved in [backend](backend/README.md). Student, staff and admin login still use the campus API. A local server on the same Mac is expected at http://127.0.0.1:8080/api. To use a deployed backend, change baseURL in APIService.swift to the actual HTTPS base URL.

With Java 21, Maven and Docker Desktop installed:

```bash
cd backend
docker compose up -d postgres
export DB_URL=jdbc:postgresql://127.0.0.1:5434/quickbites
export DB_USERNAME=quickbites
export DB_PASSWORD=quickbites
export JWT_SECRET="$(openssl rand -hex 32)"
export DEMO_DATA_ENABLED=true
mvn spring-boot:run
```

Check the backend before using university sign-in:

```bash
curl http://127.0.0.1:8080/actuator/health
curl http://127.0.0.1:8080/api/buffets
```

Use the local fixture accounts documented in backend/README.md, or register a student. Disable demo data and use secure deployment configuration for a real deployment. No physical-device signing team is required for the simulator.

## Swift Package Manager

[Kingfisher](https://github.com/onevcat/Kingfisher), pinned to 8.15.0 using the existing project's Package.resolved, loads and caches remote images. MealCell cancels old image requests and clears its image and action closure in prepareForReuse. DetailViewController also uses Kingfisher.

## Project structure

- Main.storyboard — navigation, all screen layouts, outlets, actions, constraints and custom cells.
- LaunchScreen.storyboard / Assets.xcassets — launch branding and app icon.
- APIService.swift — campus HTTP requests, JSON response/error handling, authentication and mode routing.
- PublicMenuService.swift — public recipe JSON and explicitly simulated local orders.
- Models.swift — small Codable models, enum used for category filters, and computed meal description.
- Cart.swift — shared cart items, quantities and totals.
- Screen.swift — common navigation, loading and error states.
- View controllers — screen behavior only, no programmatic layout constraints.

## Requirement checklist

| Requirement | Where to demonstrate |
| --- | --- |
| Swift + UIKit, no SwiftUI | All controllers use UIKit |
| Public API list | Explore Public Demo → Home or Buffet Menu |
| Custom reusable cell | MealCell in menu, favorites and checkout |
| Forward data passing | Menu passes selected Meal and Buffet to Detail |
| Backward data passing | QuantityDelegate sends quantity back to Detail |
| At least one modal | Choose quantity; pickup-time action sheet |
| At least three screens | Home → Menu → Detail → Quantity → Cart → Receipt |
| Standard UI controls | Labels, buttons, image views, text fields, segmented controls, stepper, spinner |
| Auto Layout and stack views | Main.storyboard and LaunchScreen.storyboard |
| URLSession and Codable | APIService and PublicMenuService |
| Visible loading/error states | Network screen spinner/status and Refresh |
| Swift Package Manager | Kingfisher + Package.resolved |
| App icon and launch screen | Assets.xcassets and LaunchScreen.storyboard |

## Screenshots — capture before submission

The assignment requires actual screenshots of every screen, loading state and error state. Since this archive was edited outside macOS, real simulator screenshots are not included. Do not label the Figma references as actual app screenshots.

On your Mac, run the app and use Simulator **File → Save Screen** (Cmd+S), or:

```bash
mkdir -p screenshots
xcrun simctl io booted screenshot screenshots/home.png
```

Save screenshots for Login, Home, Buffet Menu, Meal Detail, Quantity, Checkout, Receipt, Orders, Profile, Staff, Admin and Analytics. For the loading state, use a slow network; for error, disconnect internet and tap refresh in public mode. Restore internet and retry. Add the actual images below:

<!-- Replace the commented references with real screenshots once captured.
![Home](screenshots/home.png)
![Menu](screenshots/menu.png)
![Detail](screenshots/detail.png)
![Quantity](screenshots/quantity.png)
![Cart](screenshots/cart.png)
![Receipt](screenshots/receipt.png)
![Loading](screenshots/loading.png)
![Error](screenshots/error.png)
-->

## Defense and verification

1. Explain public API → URLSession → HTTP response → Codable → view controller → table.
2. Show forward data passing into Detail and the custom QuantityDelegate callback from the modal.
3. Demonstrate cart total, pickup selection, confirmation and order history.
4. Explain the difference between a class (view controller/shared service) and a struct (data model).
5. Explain the category enum, optional handling, closure and image reuse.
6. Disconnect internet and check that the public menu shows an error. Reconnect and refresh.
7. Run on the smallest and largest available iPhone simulators, check long names and scrolling, and inspect Xcode's console for layout warnings.
8. Test campus mode separately if demonstrating staff or admin roles.

From the root, run `python3 scripts/validate_storyboard.py` to check XML IDs, references, outlet properties, action methods, assets and package lockfile. This is a static check, not an Xcode compile or runtime test. On macOS run:

```bash
xcodebuild -project QuickBites.xcodeproj -scheme QuickBites -resolvePackageDependencies
xcodebuild -project QuickBites.xcodeproj -scheme QuickBites -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

Complete real simulator tests, team names/contributions and screenshot links before submitting. The lecturer asks for a GitHub repository link, not a ZIP: extract this archive, put the project files in your team repository, and commit the changes truthfully.

## Scope

The student flow, role-based campus login, staff status updates and admin forms are retained. Public mode is only an educational catalog and checkout simulation. Native category segmented controls and pickup action sheet replace Figma's separate chips; analytics shows live numerical daily statistics rather than the mock bar chart. No real Apple Pay integration is included. Xcode build, network availability, actual screenshot capture and zero runtime Auto Layout warnings must be confirmed on macOS.
