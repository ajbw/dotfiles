
[[ -s "$HOME/.profile" ]] && source "$HOME/.profile" # Load the default .profile
export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"

# Netskope CLI Certificate Fix
source /opt/montu-kandji/netskope-cli-certificate-fix.sh
