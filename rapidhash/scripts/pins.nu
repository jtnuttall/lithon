#!/usr/bin/env nu

use std/log

const PACKAGE_DIR = path self ..
const RAPIDHASH_V3_PIN = [$PACKAGE_DIR test pin rapidhash-v3-pin.txt] | path join
const RAPIDHASH_V3_PIN_SRC = [$PACKAGE_DIR test pin pin.c] | path join

# Verify or regenerate rapidhash pins (i.e., samples of upstream rapidhash output).
def main [
  --regenerate(-r) # Regenerate the pins
] {
  let tmpdir = mktemp -d

  let cc: string = $env.CC? | default cc

  let pin_exe = [$tmpdir pin] | path join

  let pin_tmp_file = [$tmpdir pin.txt] | path join

  try {
    log info "generating pins" --context { tmpdir: $tmpdir, cc: $cc, pin_file: $RAPIDHASH_V3_PIN, pin_src: $RAPIDHASH_V3_PIN_SRC }

    ^$cc -O2 -I$"($PACKAGE_DIR)/cbits" -o $"($tmpdir)/pin" $RAPIDHASH_V3_PIN_SRC

    ^$pin_exe | save $pin_tmp_file

    if $regenerate {
      log info "regerating"

      mv --force $pin_tmp_file $RAPIDHASH_V3_PIN
    } else {
      log info "checking"

      diff -u $RAPIDHASH_V3_PIN $pin_tmp_file
    }
  } finally {
    log info "deleting tmpdir"

    rm -rf $tmpdir
  }

  let n_vectors = open --raw $RAPIDHASH_V3_PIN | lines | length

  print $"(ansi green)OK: ($n_vectors) vectors(ansi reset)"
}
