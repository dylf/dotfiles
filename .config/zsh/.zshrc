# Path to your oh-my-zsh installation.
export ZSH="$ZDOTDIR/.oh-my-zsh"
ZSH_CUSTOM="$ZDOTDIR"
ZSH_THEME=""

# Uncomment the following line to automatically update without prompting.
DISABLE_UPDATE_PROMPT="true"

## Plugins
plugins=(git)
plugins+=(colored-man-pages)
plugins+=(direnv)
plugins+=(docker)
plugins+=(docker-compose)
plugins+=(alias-finder)
plugins+=(aws)
plugins+=(yarn)
plugins+=(zsh-completions)
plugins+=(zsh-interactive-cd)
plugins+=(zsh-autosuggestions)
plugins+=(zsh-syntax-highlighting)
## Source a tool's generated init script from a cache, regenerating it when the
## tool's binary is newer than the cache (e.g. after brew upgrade).
## Only for init output that is static; per-shell output (like `fnm env`) can't be cached.
_cached_init() {
  local name=$1; shift
  local bin=${commands[$1]}
  [[ -n $bin ]] || return 1
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh-init/$name.zsh"
  if [[ ! -s $cache || $bin -nt $cache ]]; then
    mkdir -p "${cache:h}"
    "$@" >| "$cache" || { rm -f "$cache"; return 1; }
  fi
  source "$cache"
}

## If zoxide is installed init it otherwise use z plugin
if (( $+commands[zoxide] )); then
  _cached_init zoxide zoxide init zsh
else
  plugins+=(z)
fi

## Completion dirs must be on fpath before oh-my-zsh runs compinit (the only compinit call)
fpath+="$ZDOTDIR/completion"
[ -d "$HOME/Library/Caches/sf/autocomplete/functions/zsh" ] && fpath=("$HOME/Library/Caches/sf/autocomplete/functions/zsh" $fpath)

source $ZSH/oh-my-zsh.sh

# User configuration
ZSH_ALIAS_FINDER_AUTOMATIC=true

# Preferred editor for local and remote sessions
 if [[ -n $SSH_CONNECTION ]]; then
   export EDITOR='vim'
 else
   export EDITOR='nvim'
 fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"
bindkey -v

## Lazy load custom functions
fpath=($ZDOTDIR/functions "${fpath[@]}")
autoload -Uz b reboot-to-windows rebuild-neovim drips brewdump tile

## Include config from includes dir
for f in ${ZDOTDIR}/includes/*(.) ; do
  . ${f}
done

# pnpm
if [[ $OSTYPE == darwin* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
fi
export PATH="$PNPM_HOME:$PATH"
# pnpm end%

# Completion fpath + compinit are handled before oh-my-zsh is sourced (see top of file)

_cached_init starship starship init zsh --print-full-init
# starship's init always sets these to spawn starship; avoid the extra processes:
# no right prompt (right_format is unused), and a static copy of the continuation prompt.
RPROMPT=''
PROMPT2=$'%{\e[90m%}∙%{\e[0m%} '

# opam configuration
[[ ! -r $HOME/.opam/opam-init/init.zsh ]] || source $HOME/.opam/opam-init/init.zsh  > /dev/null 2> /dev/null

[ -f ~/.nx-completion/nx-completion.plugin.zsh ] && source ~/.nx-completion/nx-completion.plugin.zsh
# AWS_PROFILE is machine-specific: set it in includes/secrets.zsh (not tracked)

# homebrew
[ -f /home/linuxbrew/.linuxbrew/bin/brew ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# Tool versions
# mise in shims mode (same as `mise activate zsh --shims`): no per-prompt hook-env,
# tools resolve their version per-directory when invoked. Full activation cost ~1s/shell.
[ -d "$HOME/.local/share/mise/shims" ] && export PATH="$HOME/.local/share/mise/shims:$PATH"

if command -v fnm >/dev/null 2>&1; then
  eval "$(fnm env --shell zsh)"

  autoload -Uz add-zsh-hook
  _fnm_use_on_cd() {
    local dir="$PWD"
    local tool_versions tool version rest

    while true; do
      tool_versions="$dir/.tool-versions"
      if [[ -r "$tool_versions" ]]; then
        while IFS=$' \t' read -r tool version rest; do
          version="${version%$'\r'}"
          if [[ "$tool" == nodejs && -n "$version" && "$version" != \#* ]]; then
            fnm use --silent-if-unchanged "$version"
            return
          fi
        done < "$tool_versions"
      fi

      [[ "$dir" == / ]] && break
      dir="${dir:h}"
    done

    # fnm only reads package.json (engines.node) in newer versions (--resolve-engines);
    # older ones fail with "Can't find version in dotfiles".
    if [[ -f .node-version || -f .nvmrc ]] || {
      [[ -f package.json ]] && grep -qs '"engines"' package.json \
        && fnm use --help 2>&1 | grep -q resolve-engines
    }; then
      fnm use --silent-if-unchanged
    fi
  }

  add-zsh-hook -d chpwd _fnm_use_on_cd 2>/dev/null
  add-zsh-hook chpwd _fnm_use_on_cd
  _fnm_use_on_cd
fi

export HUSKY=1

## sessionizer
source "$ZDOTDIR/herdr.zsh"
##
