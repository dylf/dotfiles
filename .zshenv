ZDOTDIR="$HOME/.config/zsh"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Fix: Docker Desktop WSL creates a broken _docker symlink in vendor-completions
# when Docker is not running, causing compinit errors on shell startup.
# When broken symlinks are detected, build a local completion cache without them.
() {
  [[ -o interactive ]] || return 0
  local vendor=/usr/share/zsh/vendor-completions
  [[ -d $vendor ]] || return 0
  local link cache valid
  for link in ${vendor}/*(N@); do
    [[ -e $link ]] && continue
    # Found a broken symlink; build a local completion cache without it
    cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/vendor-completions
    mkdir -p "$cache"
    for valid in ${vendor}/*(N); do
      [[ -e $valid ]] || continue
      cp -pu "$valid" "$cache/${valid:t}" 2>/dev/null
    done
    fpath=("$cache" ${fpath:#"$vendor"})
    return 0
  done
}

# fnm for non-interactive shells; interactive shells set it up (with a smarter
# per-directory hook) in .zshrc. --use-on-cd here would run `fnm use` at startup in
# directories without a version file and print an error.
if [[ ! -o interactive ]]; then
  _fnm=${commands[fnm]:-$HOME/.local/bin/fnm}
  [[ -x $_fnm ]] && eval "$($_fnm env --shell zsh)"
  unset _fnm
fi
