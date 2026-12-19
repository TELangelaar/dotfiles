set -gx EDITOR nvim
set -gx VISUAL nvim

test -d ~/.dotnet; and set -gx DOTNET_ROOT ~/.dotnet
fish_add_path -g ~/.local/bin ~/.aspire/bin ~/.cargo/bin ~/.dotnet ~/.dotnet/tools

if status is-interactive
    set -g fish_greeting
    set -g fish_prompt_pwd_dir_length 0

    set -g fish_key_bindings fish_vi_key_bindings
    bind -M insert ctrl-r history-pager
    bind -M insert ctrl-f forward-char
    bind -M insert ctrl-o 'o; commandline -f repaint'
    set -g fish_cursor_default block
    set -g fish_cursor_insert line
    set -g fish_cursor_replace_one underscore
    set -g fish_cursor_visual block

    alias v nvim
    alias py python3
    alias ll "ls -al"
    alias llg "ls -al | grep"
    alias c clear
    alias gpi "curl -fsS https://api.ipify.org; and echo"

    abbr -a gs git status
    abbr -a co git checkout

    type -q fzf; and fzf --fish | source
end

test -f ~/.config/fish.local.fish; and source ~/.config/fish.local.fish

# Added by get-aspire-cli.sh
fish_add_path $HOME/.aspire/bin
