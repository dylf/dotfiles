# Loaded last in .zshrc, after the shell's directory and tool-version hooks.
export HERDR_NAV_PASSTHROUGH_RE='^fzf$'

if [[ -n ${HERDR_PANE_ID:-} ]]; then
  autoload -Uz add-zsh-hook
  _herdr_sessionizer_ready() {
    if "${HERDR_BIN_PATH:-herdr}" pane report-metadata "$HERDR_PANE_ID" \
      --source sessionizer --token sessionizer_ready=1 >/dev/null 2>&1; then
      add-zsh-hook -d precmd _herdr_sessionizer_ready
    fi
  }
  add-zsh-hook -d precmd _herdr_sessionizer_ready 2>/dev/null
  add-zsh-hook precmd _herdr_sessionizer_ready
fi

_project_sessionizer() {
  # Existing tmux shells keep working during the migration.
  if [[ -n ${TMUX:-} && -z ${HERDR_ENV:-} ]]; then
    command tmux-sessionizer "$@"
  else
    command herdr-sessionizer "$@"
  fi
}

_herdr_picker_widget() {
  # A full-screen client must start after ZLE releases the terminal. Running
  # Herdr inside the widget leaves it visible but unable to receive input.
  # push-input restores any partially typed command at the next shell prompt.
  zle push-input
  BUFFER='_project_sessionizer'
  zle accept-line
}

zle -N herdr-picker _herdr_picker_widget
# This widget submits a command rather than editing text; don't suggest a
# completion for the temporary command over the restored input buffer.
(( ${ZSH_AUTOSUGGEST_CLEAR_WIDGETS[(Ie)herdr-picker]} )) || ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(herdr-picker)
for _herdr_keymap in viins vicmd; do
  bindkey -M "$_herdr_keymap" '^F' herdr-picker
  # Clear old sessionizer bindings when re-sourcing an existing shell too.
  bindkey -r -M "$_herdr_keymap" '\eh' '\et' '\en'
done
unset _herdr_keymap

# Start/attach from a fresh Ghostty shell; do not nest inside an existing tmux.
unalias tma 2>/dev/null
tma() {
  if [[ -n ${HERDR_ENV:-} ]]; then
    return 0
  elif [[ -n ${TMUX:-} ]]; then
    print 'Already in tmux. Detach with Ctrl+A d, then run tma to open Herdr.'
  else
    command herdr
  fi
}
alias hma='herdr'
alias tmuxa='tmux a || tmux new'
hclaude() { command herdr-sessionizer -s claude "$@"; }
hoc() {
  local slot=${1:-0}
  (( $# == 0 )) || shift
  _project_sessionizer -s "$slot" "$@"
}
