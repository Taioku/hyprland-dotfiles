function fish_greeting
    fastfetch
end
# ~/.config/fish/config.fish

## ── Early Exit ──────────────────────────────────────────────
# Exit immediately if the shell is not interactive
status is-interactive; or return

## ── Fastfetch ───────────────────────────────────────────────
# Display system info if 'fastfetch' is installed
set -l tty_name (tty 2>/dev/null)
if not string match -q '/dev/tty*' "$tty_name"
    if test -x /usr/bin/fastfetch
        #fastfetch
    end
end

## ── History Configuration ───────────────────────────────────
# Fish deduplicates history automatically and ignores commands starting with a space
# by default; no HISTCONTROL, histappend, or PROMPT_COMMAND needed.

## ── Editors ─────────────────────────────────────────────────
set -gx EDITOR nvim
set -gx VISUAL nvim

## ── LS_COLORS ───────────────────────────────────────────────
# Customize colors for 'ls' / 'eza'
set -gx LS_COLORS 'no=00:fi=00:di=00;34:ln=01;36:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01:or=40;31;01:ex=01;32:*.tar=01;31:*.tgz=01;31:*.arj=01;31:*.taz=01;31:*.lzh=01;31:*.zip=01;31:*.z=01;31:*.Z=01;31:*.gz=01;31:*.bz2=01;31:*.deb=01;31:*.rpm=01;31:*.jar=01;31:*.jpg=01;35:*.jpeg=01;35:*.gif=01;35:*.bmp=01;35:*.pbm=01;35:*.pgm=01;35:*.ppm=01;35:*.tga=01;35:*.xbm=01;35:*.xpm=01;35:*.tif=01;35:*.tiff=01;35:*.png=01;35:*.mov=01;35:*.mpg=01;35:*.mpeg=01;35:*.avi=01;35:*.fli=01;35:*.gl=01;35:*.dl=01;35:*.xcf=01;35:*.xwd=01;35:*.ogg=01;35:*.mp3=01;35:*.wav=01;35:*.xml=00;31:'

## ── Prompt ──────────────────────────────────────────────────
# Custom Fish prompt with Git info
function fish_prompt
    set -l git_info (__git_info_prompt)
    set -l sigil (fish_is_root_user; and echo '#'; or echo '$')

    printf '  \e[3m\e[90m┌──(\e[0m\e[3m\e[38;2;255;0;53m%s@%s\e[0m\e[3m\e[90m)-[\e[0m\e[3m\e[38;2;255;0;53m%s\e[0m\e[3m\e[90m]%s\n' \
        "$USER" (prompt_hostname) (prompt_pwd) "$git_info"
    printf '  \e[3m\e[90m└─\e[0m\e[3m\e[38;2;255;0;53m%s\e[0m ' "$sigil"
end

## ── Aliases ─────────────────────────────────────────────────

# Navigation
alias ..='cd ..'

# Safe file operations
alias cp='cp -i'
alias mv='mv -i'
alias mkdir='mkdir -p'

# Listing
alias lsd='eza -Ax --icons'
alias ls='ls -Apx --color=always'
alias lm='ls -alh | more'
alias ll='ls -alh | less'
alias lf='ls -p | grep -v /' # files only
alias ld='ls -d */' # dirs only

# Editors
alias n='nvim'
alias vi='nvim'
alias vim='nvim'

# Search
alias grep='grep --color=always'

# Package helper
alias yayf="yay -Slq | fzf --multi --preview 'yay -Sii {1}' --preview-window=down:75% | xargs -ro yay -S"

# Misc
alias c='clear && fastfetch'
alias bye='sudo shutdown -h now'
alias loop='sudo reboot'
alias fonts='fc-list -f "%{family}\n"'
alias sing='$PWD/.config/hypr/scripts/sing.sh'
alias tm='btop'
alias ss='$PWD/.config/hypr/scripts/screensaver.sh'
alias s='sudo'

# Git shortcuts
alias gita='git add'
alias gitc='git commit'
alias gits='git status'
alias gitb='git branch'
alias gitf='git fetch'

# Search history
alias hs='history | grep '

# Docker cleanup
alias docker-clean='docker container prune -f && docker image prune -f && docker network prune -f && docker volume prune -f'

# The Fuck
if type -q thefuck
    thefuck --alias | source
end

## ── Functions ──────────────────────────────────────────────

# Show Git branch info in prompt
function __git_info_prompt
    git rev-parse --is-inside-work-tree >/dev/null 2>&1; or return

    set -l branch (git symbolic-ref --short HEAD 2>/dev/null; or git rev-parse --short HEAD 2>/dev/null)
    test -n "$branch"; or return

    # Dirty / staged / untracked indicators (similar to GIT_PS1_SHOWDIRTYSTATE & UNTRACKEDFILES)
    set -l status_lines (git status --porcelain 2>/dev/null)
    set -l dirty ''
    if test -n "$status_lines"
        if string match -q -r '^[MADRC]' $status_lines
            set dirty "$dirty+"
        end
        if string match -q -r '^.[MADRC]' $status_lines
            set dirty "$dirty*"
        end
        if string match -q -r '^\?\?' $status_lines
            set dirty "$dirty%"
        end
    end

    # Upstream ahead/behind indicator (similar to GIT_PS1_SHOWUPSTREAM=auto)
    set -l upstream ''
    set -l counts (git rev-list --count --left-right '@{upstream}...HEAD' 2>/dev/null)
    if test -n "$counts"
        set -l behind (string split \t -- "$counts")[1]
        set -l ahead (string split \t -- "$counts")[2]
        if test "$behind" -gt 0 -a "$ahead" -gt 0
            set upstream '<>'
        else if test "$behind" -gt 0
            set upstream '<'
        else if test "$ahead" -gt 0
            set upstream '>'
        end
    end

    printf '\e[90m-{\e[97m%s%s%s\e[90m}' "$branch" "$dirty" "$upstream"
end

# Override 'cd' to use 'z'
function cd
    if test (count $argv) -eq 0
        builtin cd ~
    else
        z $argv
        ls
    end
end

# IP lookup portable
alias whatismyip='whatsmyip'
function whatsmyip
    echo -n "Internal IP: "
    if type -q ip
        ip addr show | awk '/inet / && $2 !~ /^127/ {print $2}' | cut -d/ -f1 | head -n1
    else if type -q ifconfig
        ifconfig | awk '/inet / && $2 != "127.0.0.1" {print $2}' | head -n1
    else
        echo unknown
    end

    echo -n " | External IP: "
    if type -q curl
        curl -s -4 ifconfig.me
    else
        echo unknown
    end
    echo
end

# Git add+commit
function gcom
    git add . && git commit -m "$argv[1]"
end

function lazyg
    git add . && git commit -m "$argv[1]" && git push
end

# Prettyfetch using kitten icat and fastfetch
function prettyfetch
    kitten icat \
        --align left \
        --place 35x35@5x2 \
        ~/.config/fastfetch/logo/logo-0.gif |
        fastfetch --raw - --logo-width 38
end

# Firefox webapp launcher
function fwa
    if test -z "$argv[1]"
        echo "Usage: fwa <url>"
        return 1
    end

    set -l URL "$argv[1]"

    # Auto-generate profile name: "webapp-<domain>"
    set -l DOMAIN (echo "$URL" | awk -F/ '{print $3}')
    set -l PROFILE "webapp-$DOMAIN"

    set -l PROFILE_DIR "$HOME/.mozilla/firefox"
    set -l PROFILES_INI "$PROFILE_DIR/profiles.ini"

    set -l PROFILE_FOLDER ''

    # Check if profile exists
    if not grep -q "\[$PROFILE\]" "$PROFILES_INI"
        echo "Creating Firefox profile: $PROFILE"
        firefox -CreateProfile "$PROFILE"

        # Find profile folder name
        set PROFILE_FOLDER (grep -A 2 "\[$PROFILE\]" "$PROFILES_INI" | grep Path= | cut -d= -f2)

        # Enable userChrome.css
        echo 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);' >>"$PROFILE_DIR/$PROFILE_FOLDER/user.js"

        # Add userChrome.css
        mkdir -p "$PROFILE_DIR/$PROFILE_FOLDER/chrome"
        printf '%s\n' \
            '/* Hide tabs and navigation bar */' \
            '#TabsToolbar, #nav-bar {' \
            '  visibility: collapse !important;' \
            '}' \
            '#PersonalToolbar {' \
            '  visibility: collapse !important;' \
            '}' >"$PROFILE_DIR/$PROFILE_FOLDER/chrome/userChrome.css"

        echo "Profile '$PROFILE' created with userChrome.css."
    else
        # Find profile folder name
        set PROFILE_FOLDER (grep -A 2 "\[$PROFILE\]" "$PROFILES_INI" | grep Path= | cut -d= -f2)
    end

    echo "Launching $URL with profile '$PROFILE'..."
    firefox --no-remote --profile "$PROFILE_DIR/$PROFILE_FOLDER" --new-window "$URL"
end

## ── Startup Bindings ───────────────────────────────────────
# Ctrl-F runs zoxide interactive mode
if status is-interactive
    bind \cf 'cdi; commandline -f repaint'
end

# Initialize zoxide (smarter cd)
if type -q zoxide
    zoxide init --cmd cd fish | source
end
