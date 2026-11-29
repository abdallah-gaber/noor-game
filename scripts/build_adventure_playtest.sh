#!/usr/bin/env bash
set -euo pipefail

adult_review=false
if [[ "${1:-}" == "--adult-review" && "$#" == 1 ]]; then
  adult_review=true
elif [[ "$#" != 0 ]]; then
  printf 'Usage: %s [--adult-review]\n' "$0" >&2
  exit 2
fi

repo="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
scratch="$(mktemp -d "${TMPDIR:-/tmp}/noor-adventure.XXXXXX")"
trap 'rm -rf -- "$scratch"' EXIT

# Build separately from existing signed APKs and ignore local authoring files.
(
  cd "$repo"
  git ls-files -z --cached --others --exclude-standard -- \
    .metadata android assets lib pubspec.yaml pubspec.lock |
    tar --null -cf - -T -
) | tar -xf - -C "$scratch"

(
  cd "$scratch"
  flutter pub get --offline --enforce-lockfile
  flutter_args=(--dart-define=NOOR_ADVENTURE_PLAYTEST=true --build-name=0.2.0 --build-number=6)
  if "$adult_review"; then
    flutter_args+=(--dart-define=NOOR_ADVENTURE_ADULT_REVIEW=true)
    export ORG_GRADLE_PROJECT_noorAdventureAdultReview=true
  fi
  ORG_GRADLE_PROJECT_noorAdventurePlaytest=true flutter build apk \
    --release --no-pub --target lib/adventure_main.dart \
    "${flutter_args[@]}"
)

output="$repo/build/playtest/noor-adventure-0.2.0-build6.apk"
if "$adult_review"; then
  output="$repo/build/playtest/noor-adventure-adult-review-0.2.0-build6.apk"
fi
mkdir -p "$(dirname "$output")"
install -m 644 "$scratch/build/app/outputs/flutter-apk/app-release.apk" "$output"
printf '%s\n' "$output"
