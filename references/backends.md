# Connecting a backend

Every app starts with `FAKE_DATA` in `env/dev.json`: sample items, and a sign-in that accepts anyone. Fill in the rest, take that line out, and the real one is used. An app built with `env/prod.json` refuses to start on fake data.

Nothing in `env/` is a secret. It all ships inside the app.

## Your own API

Put the address in `API_URL`, without a slash at the end. The generated code expects:

| Call | Answer |
| --- | --- |
| `GET /orders` | `[{"id": 1, "title": "..."}]` |
| `POST /orders` with `{"title"}` | the new item |
| `DELETE /orders/:id` | anything in the 200s |
| `POST /auth/login` with `{"email", "password"}` | `{"accessToken", "refreshToken"}` |
| `POST /auth/refresh` with `{"refreshToken"}` | the same, renewed. 401 when the session is over |

If theirs differs, change `parse` in the repository and `_messageIn` in `api_client.dart`. Keep the rest: it renews a refused token once, shares that renewal between requests, and signs out only when the server says so, not when the phone is offline.

A phone can't reach `localhost` on your computer. The Android emulator uses `http://10.0.2.2:3000`. A real phone needs your computer's address on the network, or a tunnel. Android and iOS both block plain `http` by default, so allow it for debug builds only.

## Firebase

Only the owner can do the first part: make a project for each environment at console.firebase.google.com. One project for both means test pushes reach real people.

Then, once for each environment, with its own project and app ids:

```bash
dart pub global activate flutterfire_cli
```

```bash
flutterfire configure --project=my-shop-dev --android-package-name=com.mycompany.shop.dev --ios-bundle-id=com.mycompany.shop.dev --android-out=android/app/src/dev/google-services.json --ios-out=ios/flavors/dev/GoogleService-Info.plist --ios-build-config=Debug-dev
```

It asks about build configurations on iOS. Each flavor needs its file for all three: `Debug-dev`, `Profile-dev` and `Release-dev`.

The app calls `Firebase.initializeApp()` without options, so each flavor reads its own native files. Web and desktop have no such files. There, pass `DefaultFirebaseOptions.currentPlatform` from the generated `firebase_options.dart`.

Before real people use it, write Firestore rules. This one lets signed-in people read and write, which is a start and not a finish:

```text
match /orders/{id} { allow read, write: if request.auth != null; }
```

If a new Firebase version asks for a newer iOS, raise `IPHONEOS_DEPLOYMENT_TARGET` in the Xcode project.

## Supabase

Put the project's address in `SUPABASE_URL` and its **publishable** key in `SUPABASE_KEY`. Never the secret or `service_role` key: it skips every rule.

```sql
create table orders (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  owner uuid not null default auth.uid() references auth.users,
  created_at timestamptz not null default now()
);
alter table orders enable row level security;
create policy "own orders" on orders for all to authenticated
  using (owner = (select auth.uid())) with check (owner = (select auth.uid()));
```

Without row level security, anyone with the app can read the whole table.

## Your API with Firebase or Supabase sign-in

Requests carry that service's token. The API must verify it on every request: with the Firebase Admin SDK, or against the Supabase project's signing keys. Reading the token without verifying it lets anyone be anyone.
