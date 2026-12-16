# commands for working with rapidhash
mod rapidhash

set shell := ["bash", "-euo", "pipefail", "-c"]
set windows-shell := ["bash", "-euo", "pipefail", "-c"]

system := `nix eval --raw --impure --expr builtins.currentSystem 2>/dev/null || true`
ifd := "--option allow-import-from-derivation true"
profile := "lithon-codegen/data/vulkan/profiles/lithon-core.json"

default:
    @just --list

# == formatting, linting, independent testing ==

fmt *args:
    nix fmt {{ args }}

fmt-no-cache *args:
    TREEFMT_NO_CACHE=true nix fmt {{ args }}

fmt-clear-cache *args:
    TREEFMT_CLEAR_CACHE=true nix fmt {{ args }}

haddock *targets="all":
    cabal haddock {{ targets }}

links:
    lychee '**/*.md' '**/*.cabal' '**/package.yaml' '**/*.hs' '**/*.nix' '.github/**/*.yml'

# == nix checks ==

# Runs all checks, including formatting checks
check *args:
    nix-fast-build --flake '.#checks.{{ system }}' {{ ifd }} {{ args }}

check-one name:
    nix-fast-build --flake '.#checks.{{ system }}.{{ name }}' {{ ifd }}

# == Explicit tests via cabal ==

test *targets="all":
    cabal test {{ targets }}

# == hpack ==

hpack:
    nu scripts/hpack.nu

hpack-check:
    nu scripts/hpack.nu -c

# == bindgen packages ==

# Build a bindgen package from its sdist as a consumer would
sdist-consumer package pkgconfig strict="false":
    ./scripts/consumer-bindgen-sys.sh {{ package }} {{ pkgconfig }} {{ strict }}

# == codegen ==

build-codegen:
    cabal build lithon-codegen

# Regenerate every binding
[parallel]
codegen: codegen-vulkan codegen-mpv codegen-sdl3

codegen-vulkan: build-codegen
    cabal run lithon-codegen -- vulkan generate --profile {{ profile }}

codegen-mpv: build-codegen
    cabal run lithon-codegen -- mpv generate --yes

codegen-sdl3: build-codegen
    cabal run lithon-codegen -- sdl3 generate --yes

# Fail if any generated tree is stale
[parallel]
codegen-check: codegen-check-vulkan codegen-check-mpv codegen-check-sdl3

codegen-check-vulkan: build-codegen
    cabal run lithon-codegen -- vulkan generate --profile {{ profile }} --check

codegen-check-mpv: build-codegen
    cabal run lithon-codegen -- mpv generate --check

codegen-check-sdl3: build-codegen
    cabal run lithon-codegen -- sdl3 generate --check
