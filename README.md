# flutter-scalable-scaffold

**Answer a few questions. Get a Flutter app that signs people in, loads data, handles failure and passes its tests.**

Run it yourself as a command, or give it to an AI agent as a skill. The agent asks the questions, recommends answers and runs the same command.

![Three screens from a new app: signing in, a list of orders, and adding one in dark mode](docs/app.png)

That's a new app on its first run, with no backend yet.

## Why

`flutter create` gives you a counter. Before your first real feature you still need sign-in, a network layer that renews tokens, routing, separate dev and prod apps, error handling and tests. Most of us rebuild that for every app.

This writes it into your project as ordinary code. It isn't a package you depend on, so all of it is yours to change.

## Start

You need Git and a recent stable Flutter on your PATH. It was last checked with Flutter 3.50.1 on macOS. Linux and Windows should work but haven't been tried.

```bash
dart pub global activate --source git https://github.com/Obalolu/flutter-scalable-scaffold.git
```

```bash
scalable_scaffold
```

If your terminal can't find it, add Dart's tools to your PATH: `export PATH="$PATH:$HOME/.pub-cache/bin"`.

It asks its questions, makes the app, then runs the analyzer and tests before handing it over. Start it with the command it prints:

```bash
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

It runs on sample data, sign-in included, so you can build screens before there's a backend. When yours is ready, put its address in `env/dev.json` and take `FAKE_DATA` out.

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

Then say what you want:

> Start a Flutter app for ordering food. I have an API.

The agent asks only what's missing and shapes the result around your data. The code comes from the tested command, not the agent's memory.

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
- **Current packages.** It stores no version numbers. It asks pub for the newest that fit your Flutter.
- **No code generation** to wait for, apart from translations if you ask for them.

## What you don't get

Push notifications, offline storage, payments and app icons. Most apps need only some of these, and each comes with a decision. [references/extras.md](references/extras.md) says where to start.

## Add to it

Another feature, wired the same way:

```bash
scalable_scaffold feature --feature invoices
```

The core and one feature, into an app you already have. It never replaces a file, and `--dry-run` shows what it would add:

```bash
scalable_scaffold add --feature orders --dry-run
```

Then [references/existing-app.md](references/existing-app.md) joins the two.

## Is this Very Good CLI?

No, though it learned from it. [Very Good CLI](https://cli.vgv.dev) gives you a strict, polished Bloc starter with flavors and translations. This one also asks about your backend and sign-in, writes both, and lets you pick Riverpod.

## Contributing

Issues and pull requests are welcome. If an app came out broken, please include the command you ran and what it printed.

`templates/` is one app with `// #if` lines for the choices.

```bash
dart test
```

```bash
sh tool/try_all.sh /tmp/scaffold-check
```

The second makes eight real apps and runs all their checks. It needs a connection and takes a few minutes.

## License

This tool is [MIT](LICENSE) licensed, copyright Obalolu Okeowo.

The apps you make with it are yours. Use, sell and license them however you like, with no credit or copy of this license needed.
