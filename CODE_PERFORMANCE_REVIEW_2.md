# Shazom GPS — Performance Review (Round 2)
**Date:** February 20, 2026
**Scope:** Playback, History, Location, Track, Reports, Notifications, SharedPref, Networking

> Issues from Round 1 (geocoding cache, filter reload, lazy dashboard) are already fixed.
> This report covers everything remaining.

---

## 🔴 Critical Issues

### 1. Nested `ListView` with `shrinkWrap: true` in History Page
**File:** `history_page_screen.dart` (lines ~201–331)

```dart
// ❌ Outer list
ListView.builder(
  itemCount: controller.data.length,
  itemBuilder: (context, outerIndex) {
    // ❌ Inner list — shrinkWrap defeats all virtualisation
    return ListView.builder(
      shrinkWrap: true,
      physics: const ClampingScrollPhysics(),
      itemCount: history.items.length,
      itemBuilder: ...
    );
  },
);
```

**Problem:** `shrinkWrap: true` forces Flutter to lay out every inner item before the outer list can measure itself. With 10 history dates × 20+ stops each = 200+ widgets built at once — none of them virtualised. This is the #1 cause of the History tab freezing.

**Fix:** Flatten into a single `ListView.builder` (or `CustomScrollView + SliverList`) computing the correct item from a pre-flattened list.

---

### 2. Sequential Geocoding Loop in Playback Controller
**File:** `playback_page_controller.dart` — `_processAddressesAsync()`

```dart
// ❌ 200 sequential network calls, one after another
for (int i = 0; i < items.length; i++) {
  final startAddress = await getAddressFromLatLng(startLat, startLng);
  final endAddress   = await getAddressFromLatLng(endLat,   endLng);
}
```

**Problem:** Each `await` blocks the next call. 100 trip segments = 200 sequential geocoding requests. On a standard connection that's 20–60 seconds of blocking. The screen appears frozen.

**Fix:** Batch requests 5 at a time using `Future.wait`:
```dart
// ✅ Process 5 at a time
const batchSize = 5;
for (int i = 0; i < items.length; i += batchSize) {
  final batch = items.sublist(i, min(i + batchSize, items.length));
  await Future.wait(batch.map(_geocodeItem));
}
```

---

### 3. O(n²) Linear Search During Address Updates
**File:** `playback_page_controller.dart` (lines ~989–992, 1029–1032)

```dart
// ❌ Called for every geocoded result — O(n) per update = O(n²) total
final index = historyListItems.indexWhere(
  (element) => element.id == item.id
);
if (index != -1) historyListItems[index] = updatedItem;
```

**Problem:** If there are 500 history items and each geocoding result triggers a linear search, the total is 500 × 500 = 250,000 comparisons just to update addresses. Combined with issue #2 this makes the Playback page the slowest screen in the app.

**Fix:** Build a `Map<String, int>` index once before the loop:
```dart
// ✅ O(1) lookup
final indexMap = { for (int i = 0; i < historyListItems.length; i++)
  historyListItems[i].id: i };

// Then inside the geocoding callback:
final i = indexMap[item.id];
if (i != null) historyListItems[i] = updatedItem;
```

---

### 4. Entire `GoogleMap` Wrapped in One `Obx`
**File:** `track_vehicle_page.dart` (lines ~22–54)

```dart
// ❌ ANY observable change → entire GoogleMap rebuilds
Obx(() => GoogleMap(
  circles:       controller.geofenceCircles.value,
  trafficEnabled: controller.trafficEnabled.value,
  mapType:       controller.mapType.value,
  markers:       controller.markers.toSet(),
  polylines:     controller.polylines.toSet(),
  // ... 20+ more properties
))
```

**Problem:** GoogleMap is a native platform view — rebuilding it is one of the most expensive operations in Flutter. A single marker update (every 2 seconds from the tracking timer) rebuilds the entire map including all properties.

**Fix:** Use the `GoogleMapController` API to update markers/polylines imperatively instead of through widget rebuilds. Move only the properties that genuinely need reactive binding into their own granular `Obx`:
```dart
// ✅ Map itself never rebuilds; only markers update
GoogleMap(
  onMapCreated: controller.onMapCreated,
  initialCameraPosition: ...,
),
// Markers handled via controller.addMarker() / controller.updateMarker()
```

---

### 5. `PlaybackPageController` Timer Not Cleaned Up on Navigation Away
**File:** `playback_page_screen.dart` (lines ~23–24, 58–62)

```dart
// In widget:
final controller = Get.put(PlaybackPageController());

// In dispose():
void dispose() {
  _dateListScrollController.dispose();
  super.dispose();  // ← playbackTimer is never cancelled here
}
```

**Problem:** `PlaybackPageController` has a `Timer.periodic` (`playbackTimer`) that is never cancelled when the user navigates back. The controller and its timer live on, animating a marker on a map that no longer exists, making API calls, and holding a reference to the route stack.

**Fix:** Call `controller.stopPlayback()` in the page's `dispose()`, or override `onClose()` in the controller to ensure the timer is always cleaned:
```dart
// In PlaybackPageController:
@override
void onClose() {
  stopPlayback();
  playbackTimer?.cancel();
  super.onClose();
}
```

---

### 6. Unthrottled API Calls on Calendar Date Tap
**File:** `playback_page_screen.dart` (lines ~710–717)

```dart
// ❌ Every tap fires a full API call immediately
onTap: () {
  controller.updateSelectedDate(date);
  controller.getPlayBackHistory(deviceId: controller.deviceId);
},
```

**Problem:** Tapping dates quickly fires multiple simultaneous API requests. Responses arrive out of order; the last-tapped date may show data from a previously-tapped date. No debouncing exists.

**Fix:** Debounce the API call by 400ms:
```dart
Timer? _dateDebounce;
onTap: () {
  controller.updateSelectedDate(date);
  _dateDebounce?.cancel();
  _dateDebounce = Timer(
    const Duration(milliseconds: 400),
    () => controller.getPlayBackHistory(deviceId: controller.deviceId),
  );
},
```

---

## 🟡 High-Severity Issues

### 7. Heavy JSON Parsing on the Main Thread (Playback)
**File:** `playback_page_controller.dart` — `_processHistoryListItems()`

```dart
// ❌ Runs on UI thread — blocks rendering during data load
void _processHistoryListItems(Map<String, dynamic> rawData) {
  final List<HistoryListItem> items = [];
  for (int i = 0; i < (rawData["items"] as List).length; i++) {
    final outerItem = OuterItems.fromJson(rawData["items"][i]);
    // ... complex parsing + sorting
  }
  items.sort(...);
  historyListItems.assignAll(items);
}
```

**Problem:** Parsing 500 items + sorting on the main thread causes a visible freeze (loading spinner stops animating) for 1–2 seconds. The API call itself uses `compute()` (isolate) correctly — but the parsing of the result is back on the main thread.

**Fix:** Move `_processHistoryListItems` into the existing isolate (`playback_isolate.dart`) so parsing happens off-thread.

---

### 8. `TextEditingController` Never Disposed in ReportModuleController
**File:** `report_module_controller.dart` (line ~42)

```dart
// ❌ Never disposed — memory leak every time Reports tab is visited
TextEditingController emailController = TextEditingController();

// No onClose() override
```

**Fix:**
```dart
@override
void onClose() {
  emailController.dispose();
  super.onClose();
}
```

---

### 9. `print()` Used Instead of `debugPrint()` in Hot Paths
**Files:** `playback_page_controller.dart`, `location_module_controller.dart`, `history_page_controller.dart`

```dart
// location_module_controller.dart — inside forEach over all vehicles
controller.allVehicles.forEach((element) {
  print(element.name);      // ❌ fires for every vehicle in release builds
  vehicles.add(...);
});
vehicles.forEach((element) {
  print("${element.lat}-${element.lng}"); // ❌ again for every vehicle
});
```

**Problem:** `print()` is synchronous I/O that runs in release builds. Inside a `forEach` over all vehicles (could be 100+) this runs on every location refresh, adding measurable overhead.

**Fix:** Replace all `print()` with `debugPrint()` (already done in some files — finish the sweep in the remaining ones).

---

### 10. Large Commented-Out Dead Code Blocks
**Files:**
- `playback_page_screen.dart` — lines 1457–1471
- `history_page_screen.dart` — lines 335–434 (~100 lines)
- `report_module_controller.dart` — lines 453–645 (~200 lines)

**Problem:** Dead code makes these files 20–40% larger than they need to be. It also misleads the Dart analyser into processing it as part of the AST, slightly increasing compile time.

**Fix:** Delete all commented-out code. Git history preserves it if ever needed.

---

### 11. Race Condition Risk on Playback Speed Change
**File:** `playback_page_controller.dart` (lines ~613–616, 653–666)

```dart
// Changing speed while playing cancels + recreates timer — rapid changes
// can leave orphaned timers if cancellation races with the callback
void changeSpeed(double speed) {
  playbackSpeed.value = speed;
  if (isPlaying.value) {
    stopPlayback();
    startPlayback(); // ← creates new timer based on new speed
  }
}
```

**Problem:** If `changeSpeed` is called rapidly (e.g., user double-taps speed button), there's a brief window where both the old and new timers exist simultaneously, causing double-speed animation.

**Fix:** Always set `playbackTimer = null` immediately after cancel:
```dart
void stopPlayback() {
  playbackTimer?.cancel();
  playbackTimer = null;  // ← guard against double-fire
  isPlaying.value = false;
}
```

---

## 🟢 Minor Issues

### 12. `SharedPrefHelper.getToken()` Called Without `await` in EventsPageController
**File:** `events_page_controller.dart` (line ~106)

```dart
final userApiHash = SharedPrefHelper.getToken(); // ❌ missing await if async
```

Other controllers (e.g., `summary_page_controller.dart`) correctly use `await SharedPrefHelper.getToken()`. If the method is async, a null token is passed to the API causing silent 401 failures on the Events tab.

---

### 13. Magic Number `1000` in Playback Timer
**File:** `playback_page_controller.dart` (line ~655)

```dart
final interval = Duration(milliseconds: (1000 ~/ playbackSpeed.value));
```

Extract to a named constant for clarity and future tunability:
```dart
const int _kPlaybackBaseMs = 1000;
final interval = Duration(milliseconds: _kPlaybackBaseMs ~/ playbackSpeed.value);
```

---

### 14. Duplicate Date-Formatting Code Across 3 Controllers
**Files:** `summary_page_controller.dart`, `events_page_controller.dart`, `history_page_controller.dart`

The same date-range validation and formatting logic appears nearly identically in all three. A shared `DateRangeHelper` utility would reduce ~90 lines of duplication and make bug fixes apply everywhere.

---

## Priority Fix Order

| Priority | Issue | Effort | Impact |
|----------|-------|--------|--------|
| 1 | **#1 — Nested ListView (History)** | Medium | Fixes History tab freeze entirely |
| 2 | **#2 + #3 — Geocoding loop + O(n²) search (Playback)** | Medium | Fixes Playback tab 20-60s hang |
| 3 | **#5 — Playback timer not cancelled** | Low (1 line) | Fixes background CPU leak |
| 4 | **#6 — Unthrottled date API calls** | Low (5 lines) | Fixes race condition + server load |
| 5 | **#4 — GoogleMap single Obx** | High | Fixes tracking screen jank |
| 6 | **#7 — JSON parsing on main thread** | Medium | Fixes loading freeze |
| 7 | **#8 — TextEditingController leak** | Low (3 lines) | Fixes memory leak |
| 8 | **#9 — print() in loops** | Low (sweep) | Release build overhead |
| 9 | **#10 — Dead code** | Low | Compile time + readability |

---

*Round 1 fixes already applied: geocoding cache (50m threshold), filter client-side, lazy dashboard tabs, allVehicles getter.*
