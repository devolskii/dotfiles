#            _
#    _______| |__  _ __ ___
#   |_  / __| '_ \| '__/ __|
#  _ / /\__ \ | | | | | (__
# (_)___|___/_| |_|_|  \___|
#
# -----------------------------------------------------
# ML4W zshrc loader
# -----------------------------------------------------

# DON'T CHANGE THIS FILE

# You can define your custom configuration by adding
# files in ~/.config/zshrc
# or by creating a folder ~/.config/zshrc/custom
# with you own zshrc configuration
# -----------------------------------------------------

if [ -d ~/.config/zshrc/custom ]; then
    for f in ~/.config/zshrc/custom/*; do source $f; done
else
    for f in ~/.config/zshrc/*; do source $f; done
fi

help() {
bash -c "help $*"
}


# Added by Antigravity CLI installer
export PATH="/home/devolskii/.local/bin:$PATH"

#Since you installed 9router globally via npm, you must inject the
#ENABLE_EDGE_TTS=true variable directly into the terminal command
#when launching it.
export ENABLE_EDGE_TTS=true

alias config='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
