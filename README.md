# Gourmet Recipes App

A production-ready Flutter application built to demonstrate **Clean Architecture**, **BLoC State Management**, **Dio Networking with Interceptors**, and **Offline-first Caching** via SharedPreferences & Secure Storage.

## 🚀 Getting Started

1. **Requirements:** Flutter SDK (3.22.x or higher) and Dart SDK.
2. **Setup:**
   ```bash
   cd recipe_app
   flutter pub get
   ```
3. **Run Application:**
   ```bash
   flutter run
   ```
   *Note: For testing, you can use the default credentials:*
   * **Username:** `emilys`
   * **Password:** `emilyspass`

---

## 🏛️ Architecture Explanation

The project uses **Feature-First Clean Architecture**, separating the project into standalone feature modules under `lib/features/` (e.g., `auth`, `recipes`) and shared infrastructure under `lib/core/`.

Each feature module is structured into three layers:
1. **Domain Layer (Core Business Logic):** Contains purely Dart code defining the blueprint:
   * **Entities:** Core models representing the business data (`AuthUser`, `Recipe`).
   * **Use Cases:** Atomic operation logic (e.g., `LoginUseCase`, `GetRecipesUseCase`).
   * **Repositories Contract:** Interfaces declaring details of required data actions.
2. **Data Layer (Data Source & Implementation):**
   * **Models:** Serialization & mapping classes extending the entities (`AuthModel`, `RecipeModel`).
   * **Data Sources:** API requests (Remote) and database CRUD (Local).
   * **Repository Impl:** Concrete implementations of repository interfaces coordinating local caching and remote network requests.
3. **Presentation Layer (UI & State):**
   * **BLoCs:** Manages UI states and transforms events to states.
   * **Screens / Widgets:** Plain UI layouts listening to BLoC states.

---

## 🛠️ Tech Stack & Design Approach

* **State Management:** **BLoC** (via `flutter_bloc`) was selected for robust state predictability. All UI components are state consumers; API/caching operations are decoupled from widgets.
* **Networking Layer:** Built on **Dio**, incorporating custom interceptors for Bearer Token Auth headers, logging (via `logger`), and token refresh handling.
* **Storage & Caching:**
  * **Tokens:** Saved in `flutter_secure_storage` to ensure security guidelines are satisfied.
  * **Recipes & Caches:** Serialized as JSON lists and persisted via `shared_preferences`.

---

## 🔄 Token Refresh Strategy

When the backend access token expires, requests return a `401 Unauthorized` status. The networking layer intercepts this via `RefreshTokenInterceptor`:
1. Checks for a cached refresh token in secure storage.
2. Calls `POST /auth/refresh` on a clean, isolated `Dio` instance to avoid recursion.
3. On success: Saves the new access/refresh tokens securely and retries the original request with updated headers.
4. On failure: Clears credentials and triggers a global logout flow in `AuthBloc` (using the stream subscription on `AuthRepository.authStatusStream`) which redirects the user to the login screen.

---

## 📁 Caching Strategy

The app utilizes an **offline-first caching strategy** inside the repository implementation (`RecipesRepositoryImpl`):
1. **Immediate Load:** Fetches the cache from `shared_preferences` and yields it immediately so the user doesn't wait for network requests.
2. **Silent Sync:** If online, it sends a remote request to retrieve fresh recipes. Once retrieved, the local cache is updated and the stream yields the new list.
3. **Connection Failure Fallback:** If the network request fails due to no internet, the stream terminates gracefully without throwing a UI exception, allowing the user to view the cached recipes without any disruption.

---

## ✨ Features Implemented

* **Secure Authentication Flow:** Secure token storage with automatic silent token refresh, auto-login on startup, and redirection on token validation failure (force logout).
* **Recipe Listing & Feeds:**
  * **Search:** Filter recipes instantly by name or tags.
  * **Cuisine Filters:** Horizontal pill selector to filter by recipe cuisine.
  * **Sorting:** Sort recipes dynamically by **Name**, **Rating** (highest first), or **Cook Time** (shortest first).
  * **Shimmer Shimmer loaders** (skeleton UI) while recipes are loading.
  * **Pull-to-Refresh** to force-trigger fresh sync.
* **Sliver Detail View:** Beautiful details page showing recipe image, cooking/prep time, cuisine, rating, tick-box formatted ingredients, and circular step numbered cards for instructions.
* **Responsive Dark/Light mode:** Fluidly adapts color schemes based on the host platform's light/dark mode preference.

