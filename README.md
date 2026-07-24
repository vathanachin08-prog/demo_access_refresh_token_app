# GetX + Dio + Access/Refresh Token — Migration Notes

This document explains what changed in the app, why, and how to wire it into
your existing project.

## What changed, at a glance

| Area | Before | After |
|---|---|---|
| Navigation | `Get.offAll(SomeView())` | `Get.offAllNamed(Routes.X)` |
| Controller creation | `Get.put(XController())` inside `build()` | `Bindings` register it; View is `GetView<XController>` |
| ApiService access | `ApiServiceImpl()` created fresh in every controller | `Get.find<ApiService>()`, one instance shared via DI |
| Route protection | none | `AuthMiddleware` guards `/home` |
| HTTP client | `http` package (partially already moved to Dio) | Single shared `Dio` instance via `DioClient` |
| Token attach | manual header on every call | `onRequest` interceptor, automatic |
| 401 handling | manual check + manual retry per method | `onError` interceptor: refresh + retry, transparent to callers |
| Concurrent refresh | no protection — could fire N refresh calls at once | `Completer`-based lock — only one refresh call in flight ever |
| Logout on refresh failure | manual `Get.offAll(LoginView())` in each call site | automatic, from inside the interceptor |

## File map

```
lib/
├── main.dart                          # GetMaterialApp, named routes
├── constants/
│   └── constant_uri.dart              # baseUri + relative endpoint paths
├── data/local/
│   └── token_store_local.dart         # GetStorage wrapper for tokens
├── models/login/                      # unchanged data models
├── core/
│   ├── network/
│   │   └── dio_client.dart            # NEW — shared Dio + interceptor
│   └── services/
│       ├── api_service.dart           # interface
│       └── api_service_impl.dart      # implementation, now interceptor-backed
├── middleware/
│   └── auth_middleware.dart           # NEW — guards protected routes
├── routes/
│   ├── app_routes.dart                # NEW — route name constants
│   └── app_pages.dart                 # NEW — GetPage table (page+binding+middleware)
└── modules/
    ├── splash/  (binding, controller, view)
    ├── login/   (binding, controller, view)
    └── home/    (binding, controller, view)
```

## 1. GetX pattern (Binding / Route / DI / Middleware)

- Each module now has a `*_binding.dart` that registers its controller (and
  `ApiService`, where needed) with `Get.lazyPut`.
- Controllers no longer build their own dependencies — they ask for them:
  `Get.find<ApiService>()` instead of `ApiServiceImpl()`.
- Views extend `GetView<XController>` and just use `controller.xxx` — no more
  `Get.put()` calls inside `build()`.
- `routes/app_routes.dart` + `routes/app_pages.dart` replace direct
  `Get.offAll(SomeView())` calls with named routes (`Get.offAllNamed(Routes.HOME)`).
- `AuthMiddleware` is attached to the `/home` `GetPage` and redirects to
  `/login` before the page even builds, if there's no access token.

## 2. HTTP → Dio

All network calls go through one `Dio` instance, created once in
`DioClient` (singleton) instead of a fresh `Dio()`/`http` client per call.

## 3. Access token + refresh

This is the core of `core/network/dio_client.dart`:

- **`onRequest`** — reads the current access token from `TokenStoreLocal`
  and attaches it as `Authorization: Bearer <token>` to every outgoing
  request. Callers never set this header themselves.
- **`onError`** — if a request comes back `401` (and it isn't the refresh
  call itself, to avoid recursion):
  1. calls `_refreshAccessToken()`
  2. on success, retries the *original* request with the new token and
     resolves it transparently — the caller's `await apiService.getApi(...)`
     just returns the data as if nothing happened
  3. on failure, clears stored tokens and routes to `/login`
- **Concurrency guard** — `_refreshAccessToken()` uses a `Completer<String?>`.
  If a refresh is already in progress when a second 401 comes in, the second
  caller awaits the *same* future instead of firing a second `/refresh`
  network call. This prevents refresh-token race conditions when several
  requests expire at the same time.
- A separate plain `Dio` (`_refreshDio`, no interceptors) is used only for
  the refresh call itself, so it can never trigger its own 401 handler.

Because all of this lives in one place, `api_service_impl.dart` shrank down
to plain Dio calls — no token headers, no 401 checks, no retry logic.

## Setup checklist

1. Copy `lib/` on top of your existing project (or extract the provided zip).
2. Confirm `pubspec.yaml` has `dio`, `get`, `get_storage`, and
   `device_preview` as dependencies.
3. Update `constants/constant_uri.dart` — `baseUri` should point at your real
   backend, and the three path constants should match your actual API routes.
4. Run `flutter pub get`.
5. Test the flow:
   - Fresh install → splash → no token → login screen.
   - Log in → token stored → redirected to home.
   - Manually expire/invalidate the access token server-side → next API call
     should refresh silently and still return data (check network logs to
     confirm only one `/refresh` call fires even if multiple requests are
     in flight).
   - Invalidate the refresh token too → next API call should force logout
     back to `/login`.

## Known limitation

This was built and reviewed against your original files, but there's no
live backend to test the actual login/refresh network round-trip against.
Double-check the `onError` interceptor's response-shape assumptions
(`LoginResponse.fromJson(response.data)` on refresh) match what your real
`/api/oauth/refresh` endpoint returns before shipping.
