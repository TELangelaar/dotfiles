function o --description "Pick a file and open it by type"
    set -l target $argv[1]
    if test -z "$target"
        set target (fd --type f | fzf)
        or return
    end

    switch (file --brief --dereference --mime-type -- $target)
        case 'image/*'
            swayimg $target &>/dev/null &
            disown
        case 'text/*' application/json inode/x-empty
            nvim $target
        case '*'
            xdg-open $target &>/dev/null &
            disown
    end
end
