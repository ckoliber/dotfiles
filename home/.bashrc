# Interactive only
[[ $- == *i* ]] || return

# Initialize mise
if command -v mise &>/dev/null; then
  eval "$(mise activate bash)"
fi

# Initialize starship
if command -v starship &>/dev/null; then
  eval "$(starship init bash)"
fi

# Aliases
alias g='git'
alias k='kubectl'
alias ll='ls -lah'
