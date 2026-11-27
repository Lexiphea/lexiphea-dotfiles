if status is-interactive
    set -gx fish_help_browser zen-browser
    direnv hook fish | source
    fastfetch
end

set -gx EDITOR nvim
# uv tools, including the vendored caelestia CLI
fish_add_path -g ~/.local/bin

# Use the system CA store instead of Node's bundled roots (eMudhra intermediate CA compromise, Oct 2026)
set -gx NODE_OPTIONS --use-openssl-ca
