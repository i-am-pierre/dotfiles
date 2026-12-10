#!/usr/bin/env bash
# File: macOS.sh
#
# Apply macOS defaults. Run by install.sh, or on its own:
#   bash scripts/macOS.sh

# Quit System Settings so it does not overwrite the values written below
# (named "System Preferences" before macOS 13 Ventura). Check first: a
# plain "tell ... to quit" launches the app when it is not running.
osascript -e 'if application "System Settings" is running then tell application "System Settings" to quit'

echo "Setting up my Defaults:"

###############################################################################
# Finder                                                                      #
###############################################################################
echo "Finder..."

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Use column view in all Finder windows by default. View codes:
# `icnv` icon, `Nlsv` list, `clmv` column, `glyv` gallery.
# Folders with their own saved view (in .DS_Store) keep it.
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"

# Finder: show path bar
defaults write com.apple.finder ShowPathbar -bool true

# Finder: show status bar
defaults write com.apple.finder ShowStatusBar -bool true

# Finder: show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true

# Save to disk (not to iCloud) by default
defaults write NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false

# Show icons for hard drives, servers, and removable media on the desktop
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

###############################################################################
# Dock and hot corners                                                        #
###############################################################################

echo "Dock and hot corners..."

# Set the icon size of Dock items to 16 pixels
defaults write com.apple.dock tilesize -integer 16

# Automatically hide and show the Dock, and magnify icons on hover
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock magnification -bool true
# Use the macOS default magnified size (no largesize key)
defaults delete com.apple.dock largesize 2> /dev/null || true

# Setting hot corners
# Set Top left to Start screen Saver
defaults write com.apple.dock wvous-tl-corner -integer 5
# Set Bottom left to Mission Control
defaults write com.apple.dock wvous-bl-corner -integer 2
# Set Bottom right to Desktop
defaults write com.apple.dock wvous-br-corner -integer 4


# Restart the apps whose settings changed so they pick up the new values.
# killall fails when an app is not running; that is fine.
for app in "Dock" "Finder"; do
	killall "${app}" &> /dev/null || true
done

echo -e "Done. Some of these changes may require a logout/restart to take effect."
