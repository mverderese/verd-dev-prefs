#!/usr/bin/env zsh

xcode-select -p &>/dev/null || xcode-select --install

# zsh doesn't set BASH_SOURCE; ${0:A:h} is the absolute directory of this script.
SCRIPT_DIR="${0:A:h}"

cd "$SCRIPT_DIR/Fonts/JetBrainsMono-2.304/"
sudo cp *.ttf /Library/Fonts
cd $SCRIPT_DIR

if [[ $(uname -m) == 'arm64' ]]; then
    homebrew_location=/opt/homebrew/bin/brew
else
    homebrew_location=/usr/local/bin/brew
fi

if [ ! -e "$homebrew_location" ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    (echo; echo 'eval "$(${homebrew_location} shellenv)"') >> /Users/mike/.zprofile
    eval "$(${homebrew_location} shellenv)"
fi

cd $SCRIPT_DIR

mkdir -p /usr/local/bin/
sudo chown ${USER}:admin /usr/local/bin

# Install oh-my-zsh
file=~/.oh-my-zsh/oh-my-zsh.sh
if [ ! -e "$file" ]; then
    # --unattended skips the chsh prompt and the final `exec zsh` that would end this script;
    # KEEP_ZSHRC leaves ~/.zshrc alone (it gets symlinked below).
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

[ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ] && \
    git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
[ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ] && \
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"

# Newer Homebrew asks for confirmation by default; run unattended.
export HOMEBREW_NO_ASK=1

brew update && brew upgrade

# Create symbolic links for dotfiles
cd ~/

rm -f ./.zshrc
ln -s "$SCRIPT_DIR/dotfiles/dotzshrc" ~/.zshrc

rm -f ./.gitconfig
ln -s "$SCRIPT_DIR/dotfiles/dotgitconfig" ~/.gitconfig

rm -f ./.oh-my-zsh/themes/mverderese.zsh-theme
ln -s "$SCRIPT_DIR/dotfiles/mverderese.zsh-theme" ~/.oh-my-zsh/themes/mverderese.zsh-theme

mkdir -p ~/.config/git
rm -f ./.config/git/ignore
ln -s "$SCRIPT_DIR/dotfiles/dotgitignore_global" ~/.config/git/ignore

mkdir -p ~/.claude
rm -f ./.claude/CLAUDE.md
ln -s "$SCRIPT_DIR/dotfiles/claude-global.md" ~/.claude/CLAUDE.md

rm -f ./.claude/statusline-command.sh
ln -s "$SCRIPT_DIR/dotfiles/statusline-command.sh" ~/.claude/statusline-command.sh

# Link each skill on its own so skills installed by other tools stay in place
mkdir -p ~/.claude/skills
for skill in "$SCRIPT_DIR"/claude-skills/*/; do
    ln -sfn "${skill%/}" ~/.claude/skills/"$(basename "$skill")"
done


brew install --quiet fnm
brew install --quiet uv
brew install --quiet gh
brew install --quiet tree
brew install --quiet coreutils
brew install --quiet tig
brew install --quiet ffmpeg

brew install --cask google-cloud-sdk
brew install --cask docker

# Install/update latest LTS Node via fnm and pin as default.
# This script runs non-interactively, so ~/.zshrc's `fnm env` hasn't run; without it
# `fnm use` can't switch versions and npm isn't on PATH.
eval "$(fnm env --shell zsh)"
fnm install --lts
fnm default lts-latest
fnm use lts-latest
npm install -g npm@latest
npm update -g

# Install/update latest Python via uv and pin as default
uv python install 3
uv python pin $(uv python list --only-installed | grep -oE '3\.[0-9]+\.[0-9]+' | head -1)

gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null | grep -q . || gcloud auth login
gcloud config set project verderese-development

osascript -e 'display notification "Done setting up dev machine" with title "Setup" sound name "Ping"'
