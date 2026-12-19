function fish_title
    set -l ssh
    set -q SSH_TTY
    and set ssh "["(prompt_hostname | string sub -l 10 | string collect)"]"

    set -l command $argv[1]
    if not set -q argv[1]
        set command (status current-command)
        test "$command" = fish; and set command
    end

    echo -- $ssh (string sub -l 20 -- $command) (prompt_pwd -d 0)
end
