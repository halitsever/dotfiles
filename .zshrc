export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="agnoster"

plugins=(git)

source $ZSH/oh-my-zsh.sh

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# brew
export PATH="/opt/homebrew/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"

# pnpm — guard against double-adding to PATH on reload
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# android
export ANDROID_HOME="$HOME/Library/Android/sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$PATH"

# java: a JDK registered with macOS first, else brew's keg-only openjdk (Apple Silicon or Intel prefix)
if jdk=$(/usr/libexec/java_home 2>/dev/null); then
  export JAVA_HOME="$jdk"
else
  for jdk in /opt/homebrew/opt/openjdk /usr/local/opt/openjdk; do
    if [ -d "$jdk/libexec/openjdk.jdk/Contents/Home" ]; then
      export JAVA_HOME="$jdk/libexec/openjdk.jdk/Contents/Home"
      break
    fi
  done
fi
unset jdk
if [ -n "$JAVA_HOME" ]; then
  case ":$PATH:" in
    *":$JAVA_HOME/bin:"*) ;;
    *) export PATH="$JAVA_HOME/bin:$PATH" ;;
  esac
fi

# only init pyenv if it's actually installed (skips on fresh machines)
if command -v pyenv >/dev/null 2>&1; then
  eval "$(pyenv init -)"
fi

# gvm
[ -s "$HOME/.gvm/scripts/gvm" ] && source "$HOME/.gvm/scripts/gvm"

# shortcuts
alias cls="clear"
alias zshconfig="nano ~/.zshrc"
alias reload="source ~/.zshrc"

alias gs="git status"
alias ga="git add ."
alias gc="git commit -m"
alias gp="git push"

# fastfetch on startup if available (Homebrew dropped neofetch in 2026)
if command -v fastfetch >/dev/null 2>&1; then
  fastfetch
fi

# history: sizes and ~/.zsh_history come from Oh My Zsh (50000 in memory, 10000 saved)
setopt HIST_IGNORE_DUPS
setopt SHARE_HISTORY
