# zod.tf .zshrc macOS 14.5 Sonoma
# .zshrc v2.5.1
# ------------------
if [[ "$ZSHRC_DEBUG" == "1" ]]; then
    zmodload zsh/zprof
fi
#
# CHANGELOG
#
# v2.5.1
# - put ~/.nvm/current/bin on PATH so node + global npm bins follow the NVM_SYMLINK_CURRENT symlink
# - replaced per-command lazy wrappers (node, npm, npx, ...) with a single lazy nvm() loaded with --no-use
# - removed dead cursor-tools alias pointing at uninstalled node v18.18.2
#
# v2.4.0
# - removed imgurbash2 auto-update functionality to improve shell startup time
# - removed unused imgurbash2 related code and comments
#
# v2.3.2
# - supports 'ZSHRC_DEBUG=1' debug logging
# - added more aggressive timeouts to network requests so the script doesnt take as long to run
#
# v2.3.1 
# - adding pyenv support 
#
# v2.3.0 
# - Added internet connectivity check to auto-update function
# - Updated tested macOS version of deployment
#
# v2.2.2 - added pss() function to create file from current clipboard contents CREDIT: (https://apple.stackexchange.com/a/391795/497602)
# v2.2.1 - fix an oopsie (arg check in setTerminalText)
# v2.2.0 
# - added window / tab title changing functionality with SetTerminalText function & shortcuts
# 
# v2.1.4 - added NVM_SYMLINK_CURRENT true for nvm quality of life in IDE
# v2.1.3 
# - remove (?) bash-like bindings in favor of zsh & brew dependent binding style
#
# v2.1.2 - fix more bugs
# v2.1.1 - fix bugs
# v2.1.0
# - added update notifications for this file itself
# - added an autoupdate_zshrc alias which will do as the name suggests. 
#
# v2.0.5
# - remove redundant nvm bindings added in 2.0.3 (lol)
# - added imgurbash2 auto-download & update for imgur upload from CLI
# 
# v2.0.4
# - reformatted header
# 
# v2.0.3 
# - added nvm bindings (assumes `brew install nvm` has been run, idk if this is the default behavior I want)
# 
# by @zudsniper
# ------------------

####################################################
# UPDATE NOTIFICATIONS & AUTO-UPDATE FUNCTIONALITY #
#      -- written by chatgpt4o, claude 3.7 sonnet mostly --         # 
#################################################### 
# > use env var ZSHRC_CHECKUPDATE to disable the update notifications if desired. 

# Define a function to print messages with ANSI escape codes for color and italics
function print_msg() {
  local msg=$1
  local color=$2
  echo -e "\033[3;${color}m${msg}\033[0m"
}

# Compare version strings (returns true if version2 is newer than version1)
version_gt() {
    local v1=( ${1//./ } )
    local v2=( ${2//./ } )
    for (( i=0; i<${#v1[@]}; i++ )); do
        if [[ ${v2[$i]} -gt ${v1[$i]} ]]; then
            return 0
        elif [[ ${v2[$i]} -lt ${v1[$i]} ]]; then
            return 1
        fi
    done
    return 1
}

# Auto-update .zshrc if a newer version is available
function update_zshrc() {
    if [[ "$ZSHRC_AUTOUPDATE" == "0" || "$ZSHRC_AUTOUPDATE" == "false" || "$ZSHRC_AUTOUPDATE" == "FALSE" ]]; then
        return
    fi

    local check_file="$HOME/.zshrc_last_check"
    local current_time=$(date +%s)
    local check_interval=$((60 * 60 * 24))  # 24 hours in seconds

    # Check if we need to run the update check
    if [[ -f "$check_file" ]]; then
        local last_check=$(cat "$check_file")
        local time_diff=$((current_time - last_check))
        if (( time_diff < check_interval )); then
            return 0
        fi
    fi

    # Update the timestamp file
    echo "$current_time" > "$check_file"

    # Run the actual update check
    local zshrc_path="$HOME/.zshrc"
    local github_url="https://github.com/zudsniper/bashbits/raw/master/.zshrc"
    local local_version=$(grep -o "# \.zshrc v[0-9]\+\.[0-9]\+\.[0-9]\+" "$zshrc_path" | grep -o "v[0-9]\+\.[0-9]\+\.[0-9]\+" | sed 's/v//')
    local remote_version=$(curl -sSL --connect-timeout 1 -m 1 "$github_url" | grep -o "# \.zshrc v[0-9]\+\.[0-9]\+\.[0-9]\+" | grep -o "v[0-9]\+\.[0-9]\+\.[0-9]\+" | sed 's/v//')

    # Only proceed with version comparison if we got valid versions
    if [[ -n "$local_version" && -n "$remote_version" && \
        "$local_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && \
        "$remote_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        if version_gt "$remote_version" "$local_version"; then
            echo -e "A new version of .zshrc is available. Current: \033[0;31m$local_version\033[0m -> New: \033[0;32m$remote_version\033[0m"
            echo "To update, run: autoupdate_zshrc"
        fi
    fi
}

# Alias to auto-update .zshrc
alias autoupdate_zshrc="curl -sSL --connect-timeout 1 -m 1 -o $HOME/.zshrc https://github.com/zudsniper/bashbits/raw/master/.zshrc && source $HOME/.zshrc && echo 'Updated and sourced .zshrc'"

# Auto-update disabled for shell startup speed
# update_zshrc


#################################################### 

# enable CLI color for zsh
export CLICOLOR=1

# ======== silly terminal prompts ======== #

# add color prompt
function long_prompt() {
	export PROMPT='🐟%B%F{51}%n%f%b@%F{green}%m%f: %F{02}%F{light-gray}%~%f%f$ '
}

# toggleable short prompt
function short_prompt() {
    export PROMPT='🐳%B%F{51}%n%f%b@%F{green}%m%f: 📂/%F{04}%F{magenta}%1d%f%f$ '
}

short_prompt

# ============ simple aliases ============ #

# simple shortcuts
alias lsa="ls -lhrtaG"
alias ls="ls -G"

# python interpreter setup
# Check if pyenv is installed
#if command -v pyenv 1>/dev/null 2>&1; then
  # If pyenv is installed, initialize pyenv and set up virtualenv integration
#eval "$(pyenv init --path)"
#eval "$(pyenv virtualenv-init -)"   # Initialize pyenv-virtualenv
  
  # Alias python and python3 to pyenv's global Python interpreter
#alias python="$(pyenv which python)"
#alias python3="$(pyenv which python3)"
#else
  # If pyenv is not installed, alias python and python3 to Homebrew Python 3
#  alias python="/usr/local/bin/python3"
#  alias python3="/usr/local/bin/python3"
#fi


# ====== gist convenience functions ====== #
# NOTE: development in gists helper functions

export GIST_ACTIVE=""

function save_gist() {
    if [ $# -lt 1 ]
    then
        export GIST_ACTIVE=""
        echo "❇️  Cleared active gist file URL."
        return
    fi

    export GIST_ACTIVE="$1"
    echo "✅ saved active gist file URL."
}

function refresh_gist() {
    if [ $# -lt 1 ]
    then
        if [ -z "${GIST_ACTIVE}" ]
        then
            echo "❌ provide an argument that is a gist raw file URL"
            return
        else
            echo "🔰 Using active gist url..."
            url="${GIST_ACTIVE}"

        fi
    else
        url="$1"
    fi

    local filename=$(basename ${url})
    echo "🔰 removing old $filename and pulling new..."
    rm -f "${filename}"
    curl -sL "${url}" -O
    chmod +x "${filename}"
    echo "✅ refreshed gist."

    # get version
    line=$(sed -n '2p' "${filename}")
    version=$(echo $line | awk '{for(i=1;i<=NF;i++){if($i ~ /^v/){print substr($0, index($0,$i)); exit}}}')

    echo "ℹ️  ${filename}"
    echo "ℹ️  ${version}"
    return
}

alias update_gist=refresh_gist


# ======== modify title text shortcut funcs ======= # 

# CREDIT: https://superuser.com/a/344397/1797735
# Thank you @Orangenhain on StackExchange! 
# > Somewhat modified for quality of life

# $1 = type; 0 - both, 1 - tab, 2 - title
# rest = text
setTerminalText () {
    if [ "$#" -eq 0 ]; then 
      echo "usage: setTerminalText [header-set-type] (any amount of text)"
      echo ""
      echo "    header-set-type [0-2]"
      echo "    0 - both"
      echo "    1 - tab"
      echo "    2 - title"
      echo ""
      echo "* if you're using zod's ~/.zshrc, here are shortcut functions you can use *"
      echo "    stt_both (text)"
      echo "    stt_tab (text)"
      echo "    stt_title (text)"
    fi 

    # echo works in bash & zsh
    local mode=$1 ; shift
    echo -ne "\033]$mode;$@\007"
}
stt_both  () { setTerminalText 0 $@; }
stt_tab   () { setTerminalText 1 $@; }
stt_title () { setTerminalText 2 $@; }


# ======== image / video conversion automation ======== #

# Paste Screen Shot to file (in folder provided as arg1)
# - only works with PNG encoded images! 
# 
# credit to https://apple.stackexchange.com/a/391795/497602 ! 
function pss() {
    folder=$(pwd)
    filename="clipboard_$(date +%Y-%m-%d-%H_%M_%S).png"

    if [ $# -ne 0 ]; then
        if [[ -d $1 ]]; then
            if [ "$1" != "." ]; then folder=$1; fi
        else
            a=$(dirname "$1")
            b=$(basename "$1" .png)

            if [ "$b" != "" ]; then filename=$b.png; fi

            if [ "$a" != "." ]; then folder=$a; fi
        fi
    fi

    osascript -e "tell application \"System Events\" to ¬
            write (the clipboard as «class PNGf») to ¬
            (make new file at folder \"$folder\" ¬
            with properties {name:\"$filename\"})"
}


# video_to_gif
# ------------
# this is for quicktime mov -> gif
# from https://gist.github.com/SheldonWangRJT/8d3f44a35c8d1386a396b9b49b43c385
alias video_to_gif='function video_to_gif(){ ffmpeg -i "$1" "${1%.*}.gif" && gifsicle -O3 "${1%.*}.gif" -o "${1%.*}.gif" && osascript -e "display notification \"${1%.*}.gif successfully converted and saved\" with title \"MOV2GIF SUCCESS!\""};video_to_gif'
# ------------

# ===================== nvm bindings ================== #

# ---------------------------------- # 
# THIS IS FOR BASH, WE ARE USING ZSH
# 
# node version manager (nvm) linking
# export NVM_DIR="$HOME/.nvm"
#   [ -s "/usr/local/opt/nvm/nvm.sh" ] && \. "/usr/local/opt/nvm/nvm.sh"  # This loads nvm
#   [ -s "/usr/local/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/usr/local/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion
# ---------------------------------- # 

# add nvm env var to enable a symlink ~/.nvm/current for use with IDEs to make shit less annoying
# credit: https://medium.com/@danielzen/using-nvm-with-webstorm-or-other-ide-d7d374a84eb1
export NVM_SYMLINK_CURRENT=true

# ===================== nvm lazy loading ================= #

export NVM_DIR="$HOME/.nvm"

# node, npm, npx and global npm bins resolve through the ~/.nvm/current symlink, so they
# work without loading nvm and follow whatever version `nvm use` last selected.
# must sit ahead of /opt/homebrew/bin, otherwise brew's node (a gemini-cli dependency) wins
path=("$NVM_DIR/current/bin" ${path:#"$NVM_DIR/current/bin"})

# lazy load nvm itself. --no-use stops nvm.sh from running `nvm use default` on load,
# which would reset the shared current symlink every time any shell first calls nvm
nvm() {
    unset -f nvm
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use
    nvm "$@"
}

# ===================== Auto nvm use on directory change ================= #

# Run 'nvm use' automatically when there's a .nvmrc file in the directory.
# Reverts to default when entering a directory without .nvmrc
# enter_directory() {
#     if [[ $PWD == $PREV_PWD ]]; then
#         return
#     fi

#     PREV_PWD=$PWD

#     if [[ -f ".nvmrc" ]]; then
#         nvm use
#         NVM_DIRTY=true
#     elif [[ $NVM_DIRTY = true ]]; then
#         nvm use default
#         NVM_DIRTY=false
#     fi
# }

# # Ensure enter_directory triggers correctly on directory changes
# autoload -Uz add-zsh-hook
# add-zsh-hook chpwd enter_directory

# ===================== miscellaneous ================= #

# test iterm2 shell integration
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# fix capacitor open
#export CAPACITOR_ANDROID_STUDIO_PATH="/usr/local/bin/scripts/studio"

# 🚫 removed because 13.5.1
# macOS 10.15 moment
# export PATH="/usr/local/sbin:$PATH"

# Added by Amplify CLI binary installer
#export PATH="$HOME/.amplify/bin:$PATH"
#export PATH="/Applications/Sublime Text.app/Contents/SharedSupport/bin:$PATH"


# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/jason/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/jason/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/jason/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/jason/google-cloud-sdk/completion.zsh.inc'; fi

# pyenv disabled — was causing rehash lock issues
#export PYENV_ROOT="$HOME/.pyenv"
#export PATH="$PYENV_ROOT/bin:$PATH"
#eval "$(pyenv init -)"
# eval "$(pyenv virtualenv-init -)"
#export PATH=$PATH:/Users/jason/bin
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"
export PATH="/opt/homebrew/opt/postgresql@16/bin:$PATH"

if [[ "$ZSHRC_DEBUG" == "1" ]]; then
    zprof
fi
export PATH="/opt/homebrew/opt/e2fsprogs/bin:$PATH"
export PATH="/opt/homebrew/opt/e2fsprogs/sbin:$PATH"

export EDITOR=vim

export SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
export PATH="$HOME/bin:$PATH"
source ~/bin/cursor-aliases.sh
#source ~/.cursor-pyenv-prompt-hook
#export PATH="$HOME/.cursor-pyenv/bin:$PATH"
#source $HOME/.cursor-pyenv/cursor-aliases.sh
#source $HOME/.cursor-pyenv/cursor-pyenv-prompt-hook
# nvm bash_completion disabled — nvm is lazy-loaded, completion loads with it

# pnpm
export PNPM_HOME="/Users/jason/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
export PATH="$HOME/.local/share/pnpm:$PATH"

# ciao/prolog removed

alias cursor-tools='/Users/jason/.nvm/versions/node/v22.14.0/bin/vibe-tools'
alias vibe-tools='/Users/jason/.nvm/versions/node/v22.14.0/bin/vibe-tools'
export PATH="/opt/homebrew/opt/php@8.1/bin:$PATH"
export PATH="/opt/homebrew/opt/php@8.1/sbin:$PATH"

set -o emacs

# Added by Windsurf
export PATH="/Users/jason/.codeium/windsurf/bin:$PATH"

alias devchrome='/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --user-data-dir="/Users/jason/Library/Application Support/Google/Chrome/DevProfile" --remote-debugging-port=9222'

vpn() {
    if [ "$1" = "stop" ]; then
        launchctl bootout gui/$(id -u) /Library/LaunchAgents/com.paloaltonetworks.gp.pangps.plist > /dev/null 2>&1
        launchctl bootout gui/$(id -u) /Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist > /dev/null 2>&1
        echo "VPN unloaded"
    elif [ "$1" = "start" ]; then
        #statements
        launchctl bootstrap gui/$(id -u) /Library/LaunchAgents/com.paloaltonetworks.gp.pangps.plist
        launchctl bootstrap gui/$(id -u) /Library/LaunchAgents/com.paloaltonetworks.gp.pangpa.plist
        echo "VPN loaded"
    fi
}

alias mount_linux='ext4fuse -o allow_other,defer_permissions'
export PATH="/opt/homebrew/opt/php@8.2/bin:$PATH"
export PATH="/opt/homebrew/opt/php@8.2/sbin:$PATH"

# Task Master aliases added on 7/13/2025
alias tm='task-master'
alias taskmaster='task-master'
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/jason/.docker/completions $fpath)
autoload -Uz compinit
compinit
# End of Docker CLI completions

export PATH="$HOME/.local/bin:$PATH"

alias curse="open -a '/Applications/Cursor.app/Contents/MacOS/Cursor' --args --disable-gpu-compositingG"

# Added by Antigravity
export PATH="/Users/jason/.antigravity/antigravity/bin:$PATH"

# agent cli stop asking for consent
alias claude-yolo="claude --dangerously-skip-permissions"

export CLAUDE_CODE_CHILD_SESSION="false"
