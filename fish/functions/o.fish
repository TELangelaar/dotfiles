function o --description "Pick a file and open it by type"
    argparse popup -- $argv
    or return

    set -l target $argv[1]
    if set -q _flag_popup
        cd ~
        set target (begin
            fd --type f
            fd --type f . .config
        end | fzf --scheme=path --layout=reverse --preview 'file --brief --dereference -- {}; bat --color=always --style=numbers --line-range=:200 -- {}')
        or return
    else if test -z "$target"
        set target (fd --type f | fzf)
        or return
    end

    switch (file --brief --dereference --mime-type -- $target)
        case 'image/*'
            setsid --fork swayimg $target &>/dev/null
        case 'text/*' application/json inode/x-empty
            if set -q _flag_popup
                setsid --fork foot nvim $target &>/dev/null
            else
                nvim $target
            end
        case '*'
            setsid --fork xdg-open $target &>/dev/null
    end
end
