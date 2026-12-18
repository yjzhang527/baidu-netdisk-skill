#!/bin/sh
set -eu
umask 077
die() { echo "$*" >&2; exit 1; }
here=$(CDPATH='' cd -P "$(dirname "$0")" && pwd)
case $(uname -s) in
  Darwin) os=darwin; ext=zip; base="$HOME/Library/Caches" ;;
  Linux) os=linux; ext=tar.gz; base="${XDG_CACHE_HOME:-$HOME/.cache}" ;;
  *) die 'Expected Linux or macOS. Use pan.ps1 on Windows.' ;;
esac
case $(uname -m) in
  x86_64|amd64) arch=amd64 ;;
  arm64|aarch64) arch=arm64 ;;
  *) die "Unsupported CPU: $(uname -m)" ;;
esac
key=$os-$arch
version=v5.0.1
row=$(awk -v k="$key" '$1==k {print $2,$3,$4}' "$here/pant.lock")
read -r archive_sha exe_sha entry <<EOF
$row
EOF
[ -n "$exe_sha" ] && [ "$entry" = "pant-$version-$key/pant" ] || die 'Invalid pant.lock'
cache="${BAIDU_SKILL_CACHE:-$base/baidu-netdisk-skill}/$version/$key"
case "$cache" in /*) ;; *) die 'Cache must be an absolute path' ;; esac
sha() {
  if command -v sha256sum >/dev/null; then sha256sum < "$1"
  else shasum -a 256 < "$1"; fi | awk '{print $1}'
}
bin="$cache/pant"
existing=$(command -v pant || :)
if [ -f "$existing" ] && [ "$(sha "$existing")" = "$exe_sha" ]; then
  bin=$existing
elif [ ! -e "$bin" ]; then
  mkdir -p "$cache"
  tmp=$(mktemp -d "$cache/.stage.XXXXXX")
  trap 'rm -f "$tmp/archive" "$tmp/pant"; rmdir "$tmp"' EXIT
  url="https://github.com/qwerprog/pan-tools/releases/download/$version/pant-$version-$key.$ext"
  curl -fsSL --proto '=https' --proto-redir '=https' --retry 2 --max-time 180 "$url" -o "$tmp/archive"
  [ "$(sha "$tmp/archive")" = "$archive_sha" ] || die 'Archive SHA-256 mismatch'
  if [ "$os" = darwin ]; then unzip -p "$tmp/archive" "$entry" > "$tmp/pant"
  else tar -xOzf "$tmp/archive" "$entry" > "$tmp/pant"; fi
  [ "$(sha "$tmp/pant")" = "$exe_sha" ] || die 'Executable SHA-256 mismatch'
  chmod 700 "$tmp/pant"
  mv -f "$tmp/pant" "$bin"
  rm -f "$tmp/archive"
  rmdir "$tmp"
  trap - EXIT
fi
[ -x "$bin" ] && [ "$(sha "$bin")" = "$exe_sha" ] || die "Invalid cached pant: $bin"
# Single literal paths only: pant expands shell patterns even in quoted arguments.
literal_path() {
  case "$1" in /*) ;; *) die 'Expected /absolute/path' ;; esac
  case "$1" in *'?'*|*'*'*|*'['*|*']'*|*'\'*|*'//'*|*'"'*) die 'Unsafe remote path' ;; esac
  case "$1/" in */./*|*/../*) die 'Traversal is not allowed' ;; esac
  if [ "$1" != / ] && [ "${1%/}" != "$1" ]; then die 'Omit trailing slash'; fi
  [ "$(printf %s "$1" | LC_ALL=C tr -d '[:cntrl:]')" = "$1" ] || die 'Control character'
}
source_item() {
  literal_path "$1"
  [ "$1" != / ] || die 'Root is protected'
  "$bin" meta "$1" >/dev/null || die 'Source unavailable'
}
directory() {
  literal_path "$1"
  meta=$("$bin" meta "$1") || die 'Destination unavailable'
  printf '%s\n' "$meta" | grep -Eq '类型[[:space:]]+目录' || die 'Expected an existing directory'
}
vacant() {
  if result=$("$bin" meta "$1" 2>&1); then die "Already exists: $1"; fi
  case "$result" in *'代码: 31066,'*) ;; *) die 'Cannot verify destination' ;; esac
}
case "${1:-status}" in
  search)
    [ "$#" = 3 ] && [ -n "$3" ] || die 'search /DIR KEYWORD'
    literal_path "$2"
    case "$3" in -*) die 'Invalid keyword' ;; esac
    exec "$bin" search -r "--path=$2" "$3" ;;
  move|copy|rename)
    [ "$#" = 3 ] || die 'Expected source and destination'
    source_item "$2"
    if [ "$1" = rename ]; then
      case "$3" in ''|*/*) die 'Expected a basename' ;; esac
      target="${2%/*}/$3"
      literal_path "$target"
      op=rename
      dest=$target
    else
      directory "$3"
      target="${3%/}/${2##*/}"
      case "$target/" in "$2/"*) die 'Source equals or contains target' ;; esac
      dest=$3
      if [ "$1" = move ]; then op=mv; else op=cp; fi
    fi
    vacant "$target"
    "$bin" "$op" "$2" "$dest" || exit 1
    "$bin" meta "$target" >/dev/null || die 'Write attempted; verify destination before retrying'
    exit 0 ;;
  delete)
    [ "$#" = 3 ] && [ "$3" = CONFIRM ] || die 'delete /ITEM CONFIRM'
    source_item "$2"
    exec "$bin" rm "$2" ;;
  share)
    [ "$#" = 4 ] && [ "$4" = CONFIRM ] || die 'share /ITEM DAYS CONFIRM'
    case "$3" in 1|7|30) ;; *) die 'Expected 1, 7 or 30 days' ;; esac
    source_item "$2"
    exec "$bin" share set --period "$3" "$2" ;;
  unshare)
    [ "$#" = 3 ] && [ "$3" = CONFIRM ] || die 'unshare ID CONFIRM'
    case "$2" in ''|0*|*[!0-9]*) die 'Invalid share ID' ;; esac
    exec "$bin" share cancel "$2" ;;
  install) exec "$bin" --version ;;
  status) exec "$bin" quota ;;
  login) exec "$bin" login -qr ;;
  upload) [ "$#" = 3 ] && [ -f "$2" ] || die 'upload LOCAL_FILE /REMOTE_DIR'
    for path in "$2" "$3"; do case "$path" in /*) ;; *) die 'Use absolute paths' ;; esac; done
    exec "$bin" upload --policy skip "$2" "$3" ;;
  download) [ "$#" = 3 ] || die 'download /REMOTE_FILE NEW_LOCAL_DIR'
    for path in "$2" "$3"; do case "$path" in /*) ;; *) die 'Use absolute paths' ;; esac; done
    mkdir "$3"
    exec "$bin" download --saveto "$3" "$2" ;;
  ls|meta|mkdir) [ "$#" = 2 ] || die 'Expected one remote path'
    case "$2" in /*) exec "$bin" "$1" "$2" ;; *) die 'Use /absolute/path' ;; esac ;;
  *) die 'Expected install, status, login, ls, meta, mkdir, upload or download' ;;
esac
