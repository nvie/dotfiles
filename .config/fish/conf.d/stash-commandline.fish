# Stashes the command line away (bound to ctrl-s), so another command can be
# typed and run first. The stashed line comes back at the next prompt. On an
# empty command line, ctrl-s brings the stash back right away. While the
# completion pager is open, ctrl-s keeps its default pager-toggle-search.
function stash-commandline
    if commandline --paging-mode
        commandline -f pager-toggle-search
        return
    end

    set -l buf (commandline -b | string collect)
    if test -n "$buf"
        set -g __stashed_commandline $buf
        set -g __stashed_cursor (commandline -C)
        commandline -r ''
    else
        __unstash_commandline
    end
end

function __unstash_commandline --on-event fish_prompt
    set -q __stashed_commandline; or return
    commandline -r -- $__stashed_commandline
    commandline -C $__stashed_cursor
    set -e __stashed_commandline __stashed_cursor
end
