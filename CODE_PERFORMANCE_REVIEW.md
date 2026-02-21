# Shazom GPS — Code Performance Review
**Date:** February 20, 2026
**Reviewed by:** Claude (Cowork Mode)
**Scope:** Full Flutter codebase — performance, jank, load-time, and correctness issues

---

## Executive Summary

The app has solid architectural foundations (GetX, clean module structure, cached-first data loading) but suffers from **5 critical performance issues** that directly cause the sluggishness you're experiencing. Most fixes are targeted and do not require structural rewrites.

---

## 🔴 Critical Issues (Fix First)

### 1. Reverse Geocoding Called Every 2 Seconds (Track Screen)
**File:** `track_vehicle_controller.dart` → `_updateVehicleData()` → `getAddressFromLatLng()`

```dart
// ❌ CURRENT — called on every timer tick
if (d.lat != null && d.lng != null) {
  currentAddress.value = await getAddressFromLatLng(d.lat!, d.lng!);
}
```

**Problem:** The tracking timer fires every 2 seconds. Every tick calls `placemarkFromCoordinates()`, which is a full network request to a geocoding service. This means up to 30 geocoding API calls per minute — making the bottom sheet laggy, draining battery, and wasting data.

**Fix:** Cache the last geocoded coordinate and only re-geocode if the vehicle has moved more than ~50 meters.

```dart
// ✅ RECOMMENDED
LatLng? _lastGeocodedLocation;

Future<void> _maybeUpdateAddress(double lat, double lng) async {
  final newLoc = LatLng(lat, lng);
  if (_lastGeocodedLocation != null &&
      _haversineMeters(_lastGeocodedLocation!, newLoc) < 50) return;
  _lastGeocodedLocation = newLoc;
  currentAddress.value = await getAddressFromLatLng(lat, lng);
}
```

---

### 2. Filter Triggers Full API Reload (Vehicle List)
**File:** `vehicle_info_controller.dart` → `applyFilter()`

```dart
// ❌ CURRENT — makes a network call every time user picks a filter
void applyFilter(String filterType) {
  selectedFilter.value = filterType;
  loadVehicleData(); // ← Full API hit!
}
```

**Problem:** Tapping a filter option causes a full server round-trip before the list updates. The data is already in memory inside `originalGroupedVehicles`. This should be a pure local operation.

**Fix:** Apply the filter client-side against `originalGroupedVehicles`, without calling `loadVehicleData()`.

```dart
// ✅ RECOMMENDED
void applyFilter(String filterType) {
  if (filterType == 'Clear Filter') {
    selectedFilter.value = 'All Vehicle';
  } else {
    selectedFilter.value = filterType;
  }
  // No API call — just re-filter what we already have
  if (originalGroupedVehicles.isEmpty) return;
  final result = selectedFilter.value != 'All Vehicle'
      ? _applyFilterToGroups(originalGroupedVehicles.toList())
      : originalGroupedVehicles.toList();
  groupedVehicles.assignAll(result);
}
```

---

### 3. All Dashboard Screens Instantiated at Startup
**File:** `dash_board_controller.dart`

```dart
// ❌ CURRENT — ALL 5 screens are created when the dashboard loads
final List<Widget> screens = [
  HomeScreenModulePage(),   // ← controller init + any API calls
  LocationModulePage(),     // ← controller init + any API calls
  VehicleInfoPage(),        // ← controller init + any API calls
  ReportCategoryModuleScreen(),
  AccountModulePage(),
];
```

**Problem:** `IndexedStack` keeps all widgets alive, but constructing all 5 screens upfront means every controller's `onInit()` runs simultaneously at login — including network calls for vehicle list, location data, etc. This is why the app feels heavy after login.

**Fix:** Use `IndexedStack` with `LazyIndexedStack` or guard each tab with a first-visit flag so off-screen controllers are only created when first visited.

```dart
// ✅ RECOMMENDED — only build a tab when first visited
final _visited = List.filled(5, false);

Widget _buildScreen(int index) {
  if (!_visited[index]) {
    _visited[index] = true;
  }
  // Use AutomaticKeepAliveClientMixin in each tab page to keep state
  return _visited[index] ? screens[index] : const SizedBox.shrink();
}
```

---

### 4. Variable Shadowing Bug in Error Handling (TrackController)
**File:** `track_vehicle_controller.dart` → `_fetchLoop()`

```dart
// ❌ CURRENT — local var shadows the class field; self-assignment is a no-op
} on DioException catch (e) {
  var errorMessage = DioInterceptor.getCustomErrorMessage(e); // local "errorMessage"
  ...
  errorMessage = errorMessage; // BUG: assigns local to itself; class field never updated
}
```

**Problem:** `this.errorMessage` (the `RxString`) is never updated on Dio errors. The UI will never show an error state. Additionally, the local variable shadows the reactive field, which is a subtle maintenance trap.

**Fix:** Remove the local `var errorMessage` declaration and assign directly to the field.

```dart
// ✅ RECOMMENDED
} on DioException catch (e) {
  final msg = DioInterceptor.getCustomErrorMessage(e);
  if (!msg.toLowerCase().contains('network') && !msg.toLowerCase().contains('connection')) {
    DioInterceptor.handleApiError(e);
  }
  errorMessage.value = msg; // ← now the UI actually reacts
  ...
}
```

---

### 5. Wrong Field for `idleDuration` (Data Bug)
**File:** `track_vehicle_controller.dart` → `_updateVehicleData()`

```dart
// ❌ CURRENT — copy-paste bug: idleDuration uses stopDuration field
stopDuration.value = d.stopDuration ?? '-';
idleDuration.value = d.stopDuration ?? '-'; // ← should be d.idleDuration
```

**Problem:** The bottom sheet always shows identical values for "Stop Duration" and "Idle Duration" because both pull from `stopDuration`. If `d.idleDuration` exists in the model, this silently shows wrong data.

**Fix:**
```dart
stopDuration.value = d.stopDuration ?? '-';
idleDuration.value = d.idleDuration ?? '-'; // ← correct field
```

---

## 🟡 Significant Issues (Fix Soon)

### 6. Date Parsing Loop on Every Card Build (Vehicle List)
**File:** `vehicle_card_widget.dart` → `_formatDate()`

```dart
// ❌ CURRENT — tries 5 date formats by catching exceptions on every build
final formats = [
  DateFormat('dd-MM-yyyy hh:mm:ss a'),
  DateFormat('MM-dd-yyyy hh:mm:ss a'),
  DateFormat('yyyy-MM-dd hh:mm:ss a'),
  DateFormat('dd/MM/yyyy hh:mm:ss a'),
  DateFormat('MM/dd/yyyy hh:mm:ss a'),
];
for (final fmt in formats) {
  try {
    return DateFormat('...').format(fmt.parse(trimmed));
  } catch (_) { continue; } // exception-as-control-flow is slow
}
```

**Problem:** With 50 vehicles in the list, this runs 50×5 = 250 `DateFormat.parse()` calls (most of which throw and are caught) on every rebuild. This is the primary cause of list scroll jank. Exception-as-control-flow is also a known Flutter performance anti-pattern.

**Fix:** Pre-parse dates in the controller when data arrives and store the formatted string. At minimum, check the format structure before trying to parse.

---

### 7. `print()` Used Instead of `debugPrint()` Throughout TrackController
**File:** `track_vehicle_controller.dart`

```dart
// ❌ CURRENT — print() is synchronous and runs in release builds
print("Down pressed");
print("Up pressed");
print('$label navigation pressed');
print("🚗 ENTERED geofence");
print("🚗 EXITED geofence");
```

**Problem:** `print()` is synchronous I/O that runs in all build modes, including release. On constrained hardware this adds measurable overhead on every 2-second timer tick. `debugPrint()` strips itself in release builds and has built-in line-length protection.

**Fix:** Replace all `print()` with `debugPrint()` throughout the codebase.

---

### 8. `withOpacity()` Deprecated API Usage
**Files:** `track_vehicle_controller.dart`, `vehicle_info_page.dart`, `dash_board_page.dart`

```dart
// ❌ CURRENT — deprecated in Flutter 3.x+
fillColor: Colors.blue.withOpacity(0.15),
Colors.grey.withOpacity(0.3),
Colors.grey.withValues(alpha: 0.55), // mixed — some already fixed
```

**Problem:** `withOpacity()` is deprecated and will be removed in a future Flutter version. Mixing deprecated and new APIs makes the codebase inconsistent.

**Fix:** Replace all `withOpacity(x)` with `.withValues(alpha: x)` or `.withAlpha((255 * x).round())`.

---

### 9. `Get.put()` Called During Widget Initialization (Dashboard)
**File:** `dash_board_page.dart`

```dart
// ❌ CURRENT — called at field initialization, not inside initState
class DashBoardPage extends StatelessWidget {
  final DashBoardController controller = Get.put(DashBoardController());
  final LocationModuleController locationModuleController = Get.put(LocationModuleController());
```

**Problem:** `Get.put()` at field initialization level runs before the widget is fully mounted. For `StatelessWidget` this is generally safe but not the recommended GetX pattern. Prefer using bindings or lazy-put to align with the rest of the app's architecture.

**Fix:** Use `Get.find()` (with the binding handling registration) or move to `Get.lazyPut()` inside the binding file.

---

### 10. Massive Commented-Out Code Block in TrackController
**File:** `track_vehicle_controller.dart` — lines 1001–1446

The file contains ~445 lines of fully commented-out old implementation. This:
- Makes the file ~1,400 lines when the active logic is only ~600 lines
- Makes navigation and code review significantly harder
- Can mislead developers into thinking the old patterns are still valid

**Fix:** Remove the commented-out block entirely. It is preserved in Git history.

---

## 🟢 Minor / Code Quality Issues

### 11. Background Timer Can Start Twice
**File:** `vehicle_info_controller.dart`

`_startBackgroundTimer()` is called in `onInit()` and also `onScreenVisible()` is called from the page's `initState` → `addPostFrameCallback`. The `??=` guard in `onScreenVisible` prevents duplication, but `_startBackgroundTimer` unconditionally calls `_createTimer()` which replaces any existing timer. On fast widget remounts this could result in a brief double-timer window.

---

### 12. `_navVehicles.cast<>()` Could Throw in `loadData`
**File:** `track_vehicle_controller.dart` → `loadData()`

```dart
_navVehicles = nav.cast<vehicleResponse.Items>(); // throws if any element isn't Items
```

Use `.whereType<vehicleResponse.Items>().toList()` for a safe cast that silently drops non-conforming elements rather than throwing at runtime.

---

### 13. Null Safety Warning: `_updateVehicleData` Null Check on Non-Nullable
**File:** `track_vehicle_controller.dart` line 458

```dart
Future<void> _updateVehicleData(latestUpdate.Items d, ...) async {
  if (d == null) return; // ← unnecessary: d is non-nullable Items
```

The parameter type is `latestUpdate.Items` (non-nullable) so `if (d == null)` is dead code. Remove it.

---

## Summary Table

| # | Severity | Issue | File | Impact |
|---|----------|-------|------|--------|
| 1 | 🔴 Critical | Geocoding every 2s | `track_vehicle_controller.dart` | Battery drain, API overload, jank |
| 2 | 🔴 Critical | Filter triggers API reload | `vehicle_info_controller.dart` | Slow filter response |
| 3 | 🔴 Critical | All 5 screens built at login | `dash_board_controller.dart` | Slow login / startup |
| 4 | 🔴 Critical | Variable shadowing bug | `track_vehicle_controller.dart` | Error state never shown |
| 5 | 🔴 Critical | Wrong field for idleDuration | `track_vehicle_controller.dart` | Wrong data displayed |
| 6 | 🟡 High | Exception-based date parsing | `vehicle_card_widget.dart` | Scroll jank |
| 7 | 🟡 High | `print()` in release builds | `track_vehicle_controller.dart` | Slight overhead |
| 8 | 🟡 Medium | Deprecated `withOpacity()` | Multiple files | Future breakage |
| 9 | 🟡 Medium | `Get.put()` at field init | `dash_board_page.dart` | Architecture smell |
| 10 | 🟡 Medium | 445 lines commented-out code | `track_vehicle_controller.dart` | Maintainability |
| 11 | 🟢 Low | Timer double-start risk | `vehicle_info_controller.dart` | Edge case |
| 12 | 🟢 Low | Unsafe `.cast<>()` | `track_vehicle_controller.dart` | Potential crash |
| 13 | 🟢 Low | Dead null check | `track_vehicle_controller.dart` | Code clarity |

---

## Recommended Fix Order

1. **Fix #2 first** — filter client-side. Zero risk, instant user-visible win.
2. **Fix #1** — add geocoding cache with 50m threshold. Biggest performance gain.
3. **Fix #4 and #5** — one-line fixes for real bugs.
4. **Fix #6** — move date formatting out of the `build()` method.
5. **Fix #3** — defer off-screen tab construction.
6. **Fix #7, #8, #10** — cleanup pass (can be done in one PR).

---

*This review covers the core business logic files. Map rendering performance (Google Maps tile loading) is network/platform-dependent and outside the scope of the Dart codebase.*
