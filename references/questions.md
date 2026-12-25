# Questions

Skip what you already know. Offer the default as an answer, so "you choose" works for everything.

## First: what is it?

| Ask | Why | Option |
| --- | --- | --- |
| What does the app do, and what's the first thing someone does in it? | Names the first feature. "Order food" gives `orders` | `--feature` |
| What should people see under the icon? | Also gives the package name: "Corner Shop" gives `corner_shop` | `--title`, `--name` |
| Do you have a domain or company name? | It becomes the app id. Changing it after release makes a new app in the stores | `--org` |
| Phones only, or web and desktop too? | Default is Android and iOS | `--platforms` |

## Then: where does its data live?

| They say | Use | Tell them |
| --- | --- | --- |
| "I have an API", "my backend team…" | `custom` | Ask for the address and one example response |
| "No backend yet, I'll write one" | `custom` | It runs on sample data until then |
| "No backend, and I don't want to write one" | `supabase` or `firebase` | See below |
| "My own API, but Firebase for push or sign-in" | `custom+firebase` | The API gets Firebase's token and must verify it |
| "My own API and Supabase sign-in" | `custom+supabase` | The same, with Supabase's token |
| "Everything stays on the phone" | `none` | Then see local storage in extras |

**Supabase or Firebase?** Supabase when the data is related, like orders that belong to customers, or when they know SQL. Firebase when they need offline sync, or already use Google's tools. Either way, the rules on the server are the only protection the data has.

For Firebase, also ask which services they need: `--firebase firestore,messaging,crashlytics`. Suggest Crashlytics for anything that will be released.

## Then: do people sign in?

| They say | Use |
| --- | --- |
| No accounts | `--auth none` |
| Email and password on their own API | `--auth custom` |
| Google, Apple, phone number, or "whatever is easiest" | `--auth firebase` or `supabase`, whichever they have. The email screen is generated. Add the buttons after |

If they offer Google sign-in on iOS, Apple's rules generally ask for a private option like Sign in with Apple too. Check the current rule.

## Then: how should it be built?

**State.** Both are good, and both come out with the same screens and tests.

- They already know one, or their team does: use that one. This beats every other reason.
- Several people, or strict flows like payments: `bloc`. Every state has a name, so there's one way to do things.
- One person, or lots of data loaded from many places: `riverpod`. Less to write, and it caches and reloads for you.
- No preference: `bloc`.

**Environments.** `dev,prod` for most. Add `staging` when someone other than the developer tests before a release.

**Languages.** English only needs nothing. For more, `--languages en,fr` sets up translation files. If they expect more later, set it up now: moving text out of screens afterwards is slow.

## Last: anything it must do from the start?

Working offline, push notifications, payments, maps, analytics. None of these is in the command. Note what they say, build the app first, then use [extras.md](extras.md).

## Say it back

> **Corner Shop** (`corner_shop`, com.cornershop), for Android and iOS.
> Your own API with email sign-in, Bloc, and dev and prod side by side.
> It'll run on sample data until your API is ready. Shall I make it?
