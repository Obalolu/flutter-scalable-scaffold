# flutter-scalable-scaffold

**Answer a few questions. Get a Flutter app that already signs in, loads data, handles failure and passes its tests.**

It works two ways: as a command you run, and as an Agent Skill that asks the questions, recommends answers and runs the command for you.

## Why

`flutter create` gives you a counter. Before the first real feature you still need sign-in, a network layer that renews tokens, routing, environments that install side by side, error handling, tests and rules that keep it tidy. Everyone rebuilds that, a little differently and a little wrong.

This writes it into your project as ordinary code. Nothing to import, nothing to keep up with, and all of it yours to change.

## Start

You need Flutter on your PATH.

```bash
dart pub global activate --source git https://github.com/Obalolu/flutter-scalable-scaffold.git
```

```bash
scalable_scaffold
```

It asks what your app is, where its data lives, who handles sign-in, Bloc or Riverpod, which environments and which languages. Then it builds it, and runs the analyzer and tests before handing it over.

The app works straight away on sample data, sign-in included, so you can build screens before there's a backend.

Already know what you want?

```bash
scalable_scaffold create --name corner_shop --org com.mycompany --feature orders --backend custom --auth custom --state riverpod
```

`scalable_scaffold --help` lists everything.

## Use it with an AI agent

Clone it where your agent keeps skills. For Claude Code:

```bash
git clone https://github.com/Obalolu/flutter-scalable-scaffold.git ~/.claude/skills/flutter-scalable-scaffold
```

Then say what you want: "Start a Flutter app for ordering food. I have an API." The agent asks only what's missing, explains its recommendations, and shapes the result around your data. The code comes from the tested command, not from the agent's memory.

## What you choose

| | Options |
| --- | --- |
| Backend | Your own API, Firebase, Supabase, your API with either, or none yet |
| Sign-in | Your API, Firebase, Supabase, or no accounts |
| State | Bloc or Riverpod |
| Environments | Dev and prod, with staging if you want it |
| Languages | English, or translation files for as many as you need |

## What you get

```text
lib/
  bootstrap.dart     start-up, uncaught errors, a "try again" instead of a blank screen
  app/               the app widget, routes, shared wiring
  core/              settings, network, errors, logging, theme
  shared/widgets/    widgets that several features use
  features/
    auth/            sign in, sign out, coming back signed in
    orders/          your first feature: domain, data, presentation
test/                what people see, what the data layer promises, and the rules below
env/                 one settings file for each environment
AGENTS.md            the rules, for people and for AI agents
```

- **Sign-in that holds up.** Ten requests refused at once share one renewal. Losing signal doesn't sign anyone out. Signing out halfway through a renewal stays signed out. There are tests for each.
- **Failures people can read.** Repositories return a value or a `Failure`, and the compiler makes you handle both.
- **Dev and prod side by side**, with their own names and ids, on Android and iOS. If the native flavor and the settings file don't match, the app refuses to start.
- **Rules that are checked.** A test fails when a feature reaches into another, a screen talks to the network, or a colour appears outside the theme.
- **Current packages.** There are no version numbers in here to go stale. It asks pub for the newest that fit your Flutter.
- **No code generation** to wait for, apart from translations if you ask for them.

## Add to it

Another feature, wired the same way:

```bash
scalable_scaffold feature --feature invoices
```

The core and one feature, into an app you already have. It never replaces a file:

```bash
scalable_scaffold add --feature orders --dry-run
```

## Is this Very Good CLI?

No, though it learned from it. [Very Good CLI](https://cli.vgv.dev) gives a strict, polished Bloc starter with flavors and translations, and it's a fine choice if that's what you want. This one asks about your backend and sign-in, writes both, and lets you pick Riverpod.

## Working on this repo

`templates/` is one app with `// #if` lines for the choices.

```bash
dart test
```

```bash
sh tool/try_all.sh /tmp/scaffold-check
```

The second makes eight real apps and runs all their checks.

## License

[MIT](LICENSE)
