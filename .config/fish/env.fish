# This file is sourced on login shells only (responsible for setting up the
# initial environment)

set -gx PATH /bin

fish_add_path --path --append /sbin
fish_add_path --path --append /usr/bin
fish_add_path --path --append /usr/local/bin
fish_add_path --path --append /usr/sbin
fish_add_path --path --append ~/bin
fish_add_path --path --append ~/.cargo/bin
fish_add_path --path --append ~/Projects/syncfrom
fish_add_path --path --append ~/Projects/linenos/bin
fish_add_path --path --append "/Applications/Ghostty.app/Contents/MacOS"
fish_add_path --path --append ~/Projects/liveblocks/liveblocks/scripts

# Bun
set --export BUN_INSTALL "$HOME/.bun"
fish_add_path --path --append "$BUN_INSTALL/bin"

# pnpm
set -gx PNPM_HOME "$HOME/Library/pnpm"

# fish_add_path --path --move /opt/homebrew/opt/node@18/bin
fish_add_path --path --move /opt/homebrew/sbin
fish_add_path --path --move /opt/homebrew/bin
fish_add_path --path --move /opt/homebrew/opt/postgresql@17/bin

# Ahead of Homebrew on purpose: locally built (or pipx-installed) tools should
# take precedence over the Homebrew copy of the same name.
fish_add_path --path --move ~/.local/bin

# Old MySQL version (5.7)
# fish_add_path --path --append /opt/homebrew/Cellar/mysql@5.7/5.7.37/bin

# Old MongoDB version (3.0) for Sleutelzorg/Heroku
# fish_add_path --path --append /usr/local/opt/mongodb@3.0/bin

# Python: source pyenv config for fish
set -gx PIP_DOWNLOAD_CACHE ~/Library/Caches/pip-downloads
set -gx PYENV_ROOT $HOME/.pyenv
status is-login; and pyenv init --path | source
pyenv init - | source

# Set locale
set -gx LC_ALL en_US.UTF-8
set -gx LANG en_US.UTF-8

# Opt out of telemetry everywhere
set -gx DO_NOT_TRACK 1
set -gx ASTRO_TELEMETRY_DISABLED 1
set -gx CHECKPOINT_DISABLE 1 # Prisma
set -gx GH_TELEMETRY 0
set -gx HOMEBREW_NO_ANALYTICS 1
set -gx NEXT_TELEMETRY_DISABLED 1
set -gx NUXT_TELEMETRY_DISABLED 1
set -gx STORYBOOK_DISABLE_TELEMETRY 1
set -gx TURBO_TELEMETRY_DISABLED 1
set -gx VERCEL_TELEMETRY_DISABLED 1
set -gx WRANGLER_SEND_METRICS false

# Configure fzf to use fd by default (fd respects .gitignore defaults)
set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
