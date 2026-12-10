#!/usr/bin/env bash
# set -x

SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
SKILLS_SUBDIR="ai/agents/skills"

unameOut="$(uname -s)"
case "${unameOut}" in
    Linux*)     machine=Linux;;
    Darwin*)    machine=Mac;;
    CYGWIN*)    machine=Cygwin;;
    MINGW*)     machine=MinGw;;
    MSYS_NT*)   machine=MSys;;
    *)          machine="UNKNOWN:${unameOut}"
esac
echo "Init-ing [${machine}]"

function link_file(){
  local source="${SCRIPT_DIR}/${1}"
  local destination="${HOME}/${2}"

  mkdir -p "$(dirname "${destination}")"

  if [ -d "${destination}" ]; then

    echo "removing dir (${destination})"
    rm -rf "${destination}"

  elif [ -f "${destination}" ]; then

    echo "removing file (${destination})"
    rm "${destination}"

  elif [ -L "${destination}" ]; then

    echo "removing link (${destination})"
    rm "${destination}"

  fi

  echo "linking (${source}) -> (${destination})"
  ln -s "${source}" "${destination}"
}

function hard_link_file(){
  local source="${SCRIPT_DIR}/${1}"
  local destination="${HOME}/${2}"

  mkdir -p "$(dirname "${destination}")"

  if [ -d "${destination}" ]; then

    echo "removing dir (${destination})"
    rm -rf "${destination}"

  elif [ -f "${destination}" ]; then

    echo "removing file (${destination})"
    rm "${destination}"

  elif [ -L "${destination}" ]; then

    echo "removing link (${destination})"
    rm "${destination}"

  fi

  echo "hard linking (${source}) -> (${destination})"
  ln "${source}" "${destination}"
}

function link_skills(){
  local source="${SCRIPT_DIR}/${SKILLS_SUBDIR}"

  for i in "${source}"/*;do

    if [ -n "$(ls -A "${source}" 2>/dev/null)" ]; then
      link_file "${SKILLS_SUBDIR}/$(basename ${i})" ".agents/skills/$(basename ${i})"
    else
      echo "> skipping skills, none listed"
    fi
  done
}

mkdir -p "${HOME}/.config"
mkdir -p "${HOME}/.config/systemd/user"

############
# BashRC
############
link_file "shell/bash/bashrc" ".bashrc"

############
#   zsh
############
link_file "shell/zsh/zshrc" ".zshrc"
link_file "shell/zsh/zprofile" ".zprofile"
link_file "shell/zsh/zshenv" ".zshenv"

############
# SaRC
############
link_file ".sarc" ".sarc"
link_file ".bk" ".bk"

############
# profile
############
link_file ".profile" ".profile"

############
# Starship
############
link_file "shell/util/starship/starship.toml" ".config/starship.toml"

############
#  FONTS
############
link_file "font/fonts.conf" ".config/fontconfig/fonts.conf"

############
#   VIM
############
link_file "vim/.vimrc" ".vimrc"
link_file "vim/plugins.vim" ".vim/plugins.vim"

if [ ! -d "$HOME/.vim" ]; then
    # Directory does not exist, so create it
    mkdir "$HOME/.vim"
fi
if [ ! -d "$HOME/.vim/bundle" ]; then
    git clone https://github.com/VundleVim/Vundle.vim.git $HOME/.vim/bundle/Vundle.vim
fi
vim +PluginInstall +qall

############
#  NEOVIM
############
link_file "neovim" ".config/nvim"

############
#  RANGER
############
link_file "ranger" ".config/ranger"

############
#  YAZI
############
link_file "yazi" ".config/yazi"

############
# ALACRITTY
############
link_file "shell/emu/alacritty" ".config/alacritty"

############
#  KITTY
############
link_file "shell/emu/kitty/kitty.conf" ".config/kitty/kitty.conf"
link_file "shell/emu/kitty/themes" ".config/kitty/themes"

############
#  HALLOY
############
link_file "halloy" ".var/app/org.squidowl.halloy/config/halloy"

############
#  ZED
############
if [[ -z "${SAR_SKIP_ZED}" ]]; then
  link_file "zed/settings.json" ".config/zed/settings.json"
  link_file "zed/keymap.json" ".config/zed/keymap.json"
  link_file "zed/tasks.json" ".config/zed/tasks.json"
else
  echo "> Skipping Zed config"
fi

############
#  FRESH
############
if [[ -z "${SAR_SKIP_FRESH}" ]]; then
  link_file "fresh/config.json" ".config/fresh/config.json"
  link_file "fresh/themes" ".config/fresh/themes"
else
  echo "> Skipping Fresh config"
fi

############
#  VSCODE
############

if [[ -z "${SAR_SKIP_VSCODE}" ]]; then
  case $machine in

      Mac)
          link_file "vscode/settings.json" "Library/Application Support/Code/User/settings.json"
      ;;

      Linux)
          link_file "vscode/settings.json" ".config/Code/User/settings.json"
      ;;

  esac
else
  echo "> Skipping VSCode config"
fi

############
#  HTOP
############
link_file "htop/htoprc" ".config/htop/htoprc"

############
#  LINEAR MOUSE
############
link_file "mac/linearmouse" ".config/linearmouse"

############
#  npm
############
link_file "npm/npmrc" ".npmrc"

############
#   K9S
############

if [[ -z "${SAR_SKIP_K9S}" ]]; then
  case $machine in

      Mac)
          link_file "ctr/k9s/aliases.yaml" "Library/Application Support/k9s/aliases.yaml"
          link_file "ctr/k9s/config.yaml" "Library/Application Support/k9s/config.yaml"
          link_file "ctr/k9s/views.yaml" "Library/Application Support/k9s/views.yaml"
      ;;

      Linux)
          link_file "ctr/k9s/aliases.yaml" ".config/k9s/aliases.yaml"
          link_file "ctr/k9s/config.yaml" ".config/k9s/config.yaml"
          link_file "ctr/k9s/views.yaml" ".config/k9s/views.yaml"
      ;;

  esac
else
  echo "> Skipping K9s config"
fi

############
#  flux9s
############
link_file "ctr/flux9s" ".config/flux9s"

############
# opencode
############
if [[ -z "${SAR_SKIP_OPENCODE}" ]]; then
  link_file "ai/opencode/opencode.jsonc" ".config/opencode/opencode.jsonc"
  link_file "ai/opencode/tui.jsonc" ".config/opencode/tui.jsonc"
  link_file "ai/opencode/cli.json" ".config/opencode/cli.json"

  link_file "ai/opencode/commands" ".config/opencode/commands"
  link_file "ai/opencode/agents" ".config/opencode/agents"
else
  echo "> Skipping OpenCode config"
fi

############
# hindsight
############
if [[ -z "${SAR_SKIP_HINDSIGHT}" ]]; then
  link_file "ai/hindsight/coding-agent.json" ".hindsight/coding-agent.json"
else
  echo "> Skipping Hindsight config"
fi

############
#   pi
############
if [[ -z "${SAR_SKIP_PI}" ]]; then
  link_file "ai/pi/models.json" ".pi/agent/models.json"
  link_file "ai/pi/settings.json" ".pi/agent/settings.json"
  link_file "ai/pi/mcp.json" ".pi/agent/mcp.json"
  link_file "ai/mcp/kube.toml" ".mcp/kube.toml"

  link_file "ai/pi/catpuccin-frappe.json" ".pi/agent/themes/catpuccin-frappe.json"

  link_file "ai/pi/pi-permission-system-config.json" ".pi/agent/extensions/pi-permission-system/config.json"
  hard_link_file "ai/pi/pi-plan-mode.json" ".pi/agent/pi-plan-mode.json"

  link_file "ai/pi/advisor.json" ".pi/agent/advisor.json"

  link_file "ai/pi/hermes-memory-config.json" ".pi/agent/hermes-memory-config.json"

  link_file "ai/pi/agents" ".pi/agents"
  link_file "ai/pi/subagents.json" ".pi/agent/subagents.json"

  link_file "ai/pi/ui-panels.json" ".pi/agent/ui-panels.json"
else
  echo "> Skipping Pi config"
fi

############
# skills
############
# if [[ -z "${SAR_SKIP_SKILLS}" ]]; then
#   link_file "ai/agents/skill-lock.json" ".agents/.skill-lock.json"
#   link_file "ai/agents/skill-lock.json" "skills-lock.json"
#   pushd ~ && npx -y skills@latest install -g && popd
# else
#   echo "> Skipping agent skills"
# fi

if [[ -z "${SAR_SKIP_PERSONAL_SKILLS}" ]]; then
  link_skills
else
  echo "> Skipping personal agent skills"
fi

############
#  herdr
############
link_file "ai/herdr/config.toml" ".config/herdr/config.toml"

################
#  aerospace
################
link_file "mac/aerospace/.aerospace.toml" ".aerospace.toml"

################
#   tmux
################
if [[ -d "${HOME}/.tmux/plugins/tpm" ]]; then
  pushd ~/.tmux/plugins/tpm
  git pull
  popd
else
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi
link_file "tmux/tmux.conf" ".tmux.conf"
link_file "tmux/tmux.remote.conf" ".config/tmux/tmux.remote.conf"
catpuccin_version="v2.3.0"
if [[ -d "${HOME}/.config/tmux/plugins/catppuccin" ]]; then
  rm -rf "${HOME}/.config/tmux/plugins/catppuccin/tmux"
fi
mkdir -p ~/.config/tmux/plugins/catppuccin
git clone -b "${catpuccin_version}" https://github.com/catppuccin/tmux.git "${HOME}/.config/tmux/plugins/catppuccin/tmux"

################
#   sway
################
link_file "wm/sway/config" ".config/sway/config"
link_file "wm/sway/keybindings" ".config/sway/keybindings"
link_file "wm/sway/mac" ".config/sway/mac"

# swaybar
link_file "wm/sway/status.sh" ".config/sway/status.sh"
link_file "wm/sway/swaybar" ".config/sway/swaybar"
# waybar
link_file "wm/sway/waybar" ".config/sway/waybar"

################
#   waybar
################
link_file "wm/util/waybar/config.jsonc" ".config/waybar/config.jsonc"

################
#   rofi
################
link_file "wm/util/rofi/config.rasi" ".config/rofi/config.rasi"
link_file "wm/util/rofi/scripts/slaunch.sh" ".config/rofi/scripts/slaunch.sh"

link_file "wm/niri/config.kdl" ".config/niri/config.kdl"

################
#  distrobox
################
link_file "ctr/distrobox/distrobox.conf" ".config/distrobox/distrobox.conf"

############
#  GITUI
############
link_file "gitui/theme.ron" ".config/gitui/theme.ron"

############
#  GIT
############
if [[ -z "${SAR_SKIP_GITCONFIG}" ]]; then
  case $machine in

      Mac)
          link_file "git/mac.gitconfig" ".gitconfig"
      ;;

  esac
fi

############
# LAZYGIT
############

case $machine in

    Mac)
        link_file "lazygit/config.yml" "Library/Application Support/lazygit/config.yml"
    ;;

    Linux)
        link_file "lazygit/config.yml" ".config/lazygit/config.yml"
    ;;

esac

############
#   vja
############
link_file "vja/config.rc" ".config/vja/config.rc"

############
#  AW
############
case $machine in

    Mac)
        link_file "activitywatch/server-config.toml" "Library/Application Support/activitywatch/aw-server-rust/config.toml"
        link_file "activitywatch/sync-config.toml" "Library/Application Support/activitywatch/aw-sync/config.toml"
        link_file "activitywatch/notify-config.toml" "Library/Application Support/activitywatch/aw-notify/config.toml"
        link_file "activitywatch/tauri-config.toml" "Library/Application Support/activitywatch/aw-tauri/config.toml"
    ;;

esac

############
#   aerc
############

case $machine in

    Mac)
        link_file "aerc/aerc.conf" "Library/Preferences/aerc/aerc.conf"
        link_file "aerc/binds.conf" "Library/Preferences/aerc/binds.conf"
        link_file "aerc/catppuccin-frappe" "Library/Preferences/aerc/stylesets/catppuccin-frappe"
    ;;

    Linux)
        link_file "aerc/aerc.conf" ".config/aerc/aerc.conf"
        link_file "aerc/binds.conf" ".config/aerc/binds.conf"
        link_file "aerc/catppuccin-frappe" ".config/aerc/stylesets/catppuccin-frappe"
    ;;

esac
