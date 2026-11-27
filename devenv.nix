{ pkgs, lib, inputs, ... }:

let
  pebble = inputs.pebble.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  stdenv = pkgs.stdenvNoCC;

  packages = [
    pkgs.nodejs
    pebble.pebble-tool
    pebble.pebble-qemu
    pebble.pebble-toolchain-bin
  ];

  env = {
    PEBBLE_EXTRA_PATH = lib.makeBinPath [
      pebble.pebble-qemu
      pebble.pebble-toolchain-bin
    ];
    PEBBLE_EMULATOR = "";
    PEBBLE_PHONE = "";
  };

  scripts.app.exec = ''
    name="''${1:?usage: app <name> <pebble args...>}"
    shift
    cd "$DEVENV_ROOT/apps/$name" && exec pebble "$@"
  '';

  scripts.new-app.exec = ''
    name="''${1:?usage: new-app <name> [new-project flags...]}"
    shift
    mkdir -p "$DEVENV_ROOT/apps" && cd "$DEVENV_ROOT/apps" && exec pebble new-project "$@" "$name"
  '';

  scripts.compdb.exec = ''
    set -e
    for dir in "$DEVENV_ROOT"/apps/*/; do
      [ -f "$dir/wscript" ] || continue
      (cd "$dir" && pebble compile-commands "$@" >/dev/null)
    done
    out="$DEVENV_ROOT/compile_commands.json"
    ${pkgs.jq}/bin/jq -s 'add' "$DEVENV_ROOT"/apps/*/compile_commands.json > "$out.tmp"

    # clangd does not know the libc headers built into arm-none-eabi-gcc, so pass them explicitly
    cc="$(${pkgs.jq}/bin/jq -r '.[0].arguments[0]' "$out.tmp")"
    sysinc="$("$cc" -E -Wp,-v -xc /dev/null 2>&1 \
      | sed -n '/#include </,/End of search/p' | grep '^ ' \
      | while read -r d; do (cd "$d" && pwd -P); done | grep -v '/lib/gcc/')"
    ${pkgs.jq}/bin/jq --arg sysinc "$sysinc" '
      (["--target=arm-none-eabi"] + ($sysinc | split("\n") | map("-isystem", .))) as $extra
      | map(.arguments |= [.[0]] + $extra + .[1:] + ["-Wno-unknown-warning-option", "-Wno-typedef-redefinition", "-Wno-error"])
    ' "$out.tmp" > "$out"
    # clangd picks the nearest compile_commands.json, so keep only the merged one
    rm "$out.tmp" "$DEVENV_ROOT"/apps/*/compile_commands.json
    echo "$DEVENV_ROOT/compile_commands.json: $(${pkgs.jq}/bin/jq length "$DEVENV_ROOT/compile_commands.json") entries"
  '';
}
