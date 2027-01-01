export NVM_DIR="$HOME/.nvm"
# Lazy-load nvm: first use of nvm/node/npm/npx sources nvm.sh, then re-runs.
__load_nvm() {
  unset -f nvm node npm npx 2>/dev/null
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}
nvm()  { __load_nvm; nvm "$@"; }
node() { __load_nvm; node "$@"; }
npm()  { __load_nvm; npm "$@"; }
npx()  { __load_nvm; npx "$@"; }

[ -f "$HOME/.local/share/vastai/env.sh" ] && . "$HOME/.local/share/vastai/env.sh"

# note.sh: skip the tun0 egress allowlist (unset for one run to re-enable)
export NOTE_SKIP_SCOPE=1

export PYENV_ROOT="$HOME/.pyenv"
[ -d "$PYENV_ROOT/bin" ] && export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv >/dev/null 2>&1; then
  eval "$(pyenv init - bash)"
  eval "$(pyenv virtualenv-init -)"
fi
