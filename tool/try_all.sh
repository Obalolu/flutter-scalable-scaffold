#!/bin/sh
# Makes real apps and runs their analyzer and tests: sh tool/try_all.sh folder
# Two at a time, about five minutes in all. Run it before a release.
set -u
cd "$(dirname "$0")/.." || exit 1
out="$(mkdir -p "${1:?give me an empty folder}" && cd "$1" && pwd)"
dart pub get >/dev/null || exit 1

make() {
  name=$1; shift
  if dart --packages=.dart_tool/package_config.json bin/scalable_scaffold.dart create \
    --name "$name" --org com.example --dir "$out" "$@" >"$out/$name.log" 2>&1
  then echo "ok    $name $*"
  else echo "FAIL  $name $*, see $out/$name.log"; touch "$out/failed"; fi
}

make api_bloc --auth custom --feature user_orders & make api_river --auth custom --state riverpod --languages en,fr & wait
make fire_bloc --backend firebase --firebase firestore,crashlytics,messaging --flavors dev,staging,prod & make supa_river --backend supabase --state riverpod & wait
make api_fire --backend custom+firebase --state riverpod & make api_supa --backend custom+supabase & wait
make none_bloc --backend none & make open_river --auth none --state riverpod & wait
[ ! -e "$out/failed" ]
