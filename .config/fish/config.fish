. ~/.config/fish/aliases.fish

# Fish prompt/color config {{{

set -gx fish_greeting ''

# Colors: fish's default theme, with these overrides
set -g fish_color_command 2677dd # fish 3.0 blue (005fd7), 15% lighter
set -g fish_color_comment 888 --italics
set -g fish_color_error red
set -g fish_color_operator 769ecd --bold # ~, *, $ etc.: param color, bold
set -g fish_color_param 769ecd # Ghostty blue (5486c0), 20% lighter
set -g fish_color_quote green
set -g fish_color_redirection magenta

# Re-render the prompt in a compact form once a command is submitted, so
# scrollback doesn't repeat the full header for every command
set -g fish_transient_prompt 1

function fish_prompt
    set last_status $status

    echo ' '

    if contains -- --final-rendering $argv
        set_color brblack
        printf '(%s) ' (date +%H:%M)
        set_color normal
        if test $last_status -ne 0
            set_color white -o
            printf '[%d] ' $last_status
            set_color normal
        end
        printf '$ '
        return
    end

    set user (whoami)

    set_color magenta
    printf '%s' $user
    set_color normal

    # printf ' at '
    # set_color yellow
    # printf '%s' (hostname -s)
    # set_color normal

    if set -q WORKTREE_GROUP; and test "$PWD" != "$WORKTREE_ROOT"
        # Inside a worktree group. Path resolution:
        #   - at a worktree repo root → "<repo>"
        #   - deeper inside a repo    → "<rest-after-repo>"
        # At the group root itself we fall through to the regular prompt: the
        # worktree root is not a worktree, just a directory inside the home repo.
        set -l display ""
        set -l rel (string replace -- "$WORKTREE_ROOT" '' "$PWD")
        if test -n "$rel"
            set rel (string sub -s 2 -- "$rel") # strip leading "/"
            if string match -q '*/*' "$rel"
                set display (string replace -r '^[^/]+/' '' "$rel")
            else
                set display "$rel"
            end
        end

        set -l branch (git_current_branch 2>/dev/null)

        if test -n "$display"
            printf ' in '
            set_color $fish_color_cwd
            printf '%s' "$display"
            set_color normal
        end

        if test -n "$branch"; and test "$branch" != "$WORKTREE_GROUP"
            printf ' in '
            set_color yellow
            printf '%s [worktree]' "$WORKTREE_GROUP"
            set_color normal
            printf ' '
            set_color brred
            printf '(⚠️ but on branch '
            set_color yellow
            printf '%s' "$branch"
            set_color brred
            printf '!)'
            set_color normal
        else if test -n "$branch"
            printf ' on '
            set_color yellow
            printf '%s [worktree]' "$branch"
            set_color normal
        else
            printf ' '
            set_color yellow
            printf '[worktree: %s]' "$WORKTREE_GROUP"
            set_color normal
        end
    else
        printf ' in '
        set_color $fish_color_cwd
        set -l dir (string replace -r -- '^'(string escape --style=regex -- $HOME) '~' $PWD)
        set dir (string replace -r -- '^/private' '' $dir)
        printf '%s' (string replace -- '~/Projects/liveblocks/' '' $dir)
        set_color normal

        git_prompt
    end

    set_color normal
    printf ' (%s)' (date +%H:%M)
    # printf ' @ node '
    # set_color blue
    # printf '%s' (node --version | cut -d. -f1 | cut -dv -f2)
    # set_color normal
    echo

    #if test $last_status -eq 0
    #    set_color white -o
    #    printf '><((°> '
    #else
    #    set_color red -o
    #    printf '><((ˣ> '
    #    set_color white -o
    #    printf '[%d] ' $last_status
    #end

    if test $last_status -ne 0
        set_color white -o
        printf '[%d] ' $last_status
        set_color normal
    end
    printf '$ '

    set_color normal
end

function demo-mode
    function fish_prompt
        set last_status $status
        printf '$ '
    end
end

function git_current_branch -d 'Prints a human-readable representation of the current branch'
    set -l ref (git symbolic-ref HEAD 2>/dev/null; or git rev-parse --short HEAD 2>/dev/null)
    if test -n "$ref"
        string replace -- refs/heads/ '' $ref
        return 0
    end
end

function git_prompt
    if git rev-parse --show-toplevel >/dev/null 2>&1
        set_color normal
        printf ' on '
        set_color yellow
        printf '%s' (git_current_branch)
        set_color green
        #git_prompt_status
        set_color normal
    end
end

#function orig_fish_prompt
#    set_color white
#    echo -n (whoami)
#    set_color normal
#    echo -n @
#    set_color $fish_color_hostname
#    echo -n (hostname -s)
#    #set_color normal
#    echo -n ' % '
#end

#function fish_right_prompt
#    set_color $fish_color_cwd
#    echo -n (prompt_pwd)
#end

# }}}

# Globals
set -gx EDITOR nvim
#set -gx PIP_DOWNLOAD_CACHE ...

# Auto push/pop of directories {{{

#
# Unfortunately, fish's pushd/popd behaviour seems a little buggy, and since
# pushd uses "cd" under the covers, I'm unable to alias cd to be pushd under
# the hood, so I've reimplemented this myself, using the $dirprev env variable.
#
function po --description 'Pop back to previous directory on the dir stack'
    set -l last $dirprev[-1]

    # "Pop" the last one off
    set -e dirprev[-1]

    # Switch to the last dir
    cd $last

    # Then discard this switch (which gets recorded in the dir history)
    set -e dirprev[-1]
end

# }}}

# Key bindings {{{
function fish_user_key_bindings
    bind alt-c append-copy
    bind alt-p prepend-paste
    bind alt-v prepend-vim
    bind alt-a search-for-pboard
    bind alt-w 'commandline -i -- "Σ"'
    bind alt-y 'commandline -b | pbcopy'
    bind alt-\> 'commandline -a -- "| shiftr"'
    bind alt-\< 'commandline -a -- "| shiftl"'
    bind alt-t transcript-commandline
    bind alt-T 'transcript-commandline -a'
    bind ctrl-s stash-commandline
end

# Rewrites the command line into a transcript invocation, one arg per
# non-blank line, e.g. `transcript 'ls -la' pwd 'echo hey!'`, and runs it. If
# the command line already is a transcript invocation, only its flags change.
# History gets the original command line, not the transcript invocation.
function transcript-commandline
    set -l line transcript $argv
    set -l buf (commandline -b | string collect)
    set -l rx '^\s*transcript(\s+-[ab])*(\s+|$)'
    if string match -qr -- $rx $buf
        set -l rest (string replace -r -- $rx '' $buf)
        test -n "$rest"; and set -a line $rest
    else
        for cmd in (string split \n -- $buf)
            string match -qr '\S' -- $cmd; and set -a line (string escape -- $cmd)
        end
        string match -qr '\S' -- $buf; and history append -- $buf
    end
    set -g __transcript_skip_history
    commandline -r -- (string join -- ' ' $line)
    commandline -f execute
end

# Same as fish's default (skip commands starting with a space), plus skipping
# the one command line that transcript-commandline just submitted
function fish_should_add_to_history
    if set -q __transcript_skip_history
        set -e __transcript_skip_history
        return 1
    end
    string match -q -- ' *' $argv[1]; and return 1
    return 0
end # }}}

# Interactive/login shells {{{
if status is-login
    . ~/.config/fish/env.fish
end

if status is-interactive
    set -x CDPATH . \
        ~/Projects/liveblocks/liveblocks/packages \
        ~/Projects/liveblocks/liveblocks/tools \
        ~/Projects/liveblocks/liveblocks-backend/apps \
        ~/Projects/liveblocks/liveblocks-backend/shared \
        ~/Projects/liveblocks/liveblocks-backend/tools \
        ~/Projects/tsdiff/apps \
        ~/Projects/tsdiff/packages \
        ~/Projects/liveblocks/liveblocks \
        ~/Projects/liveblocks/liveblocks-backend \
        ~/Projects/liveblocks \
        ~/Projects/tools.nvie.com/apps \
        ~/Projects
end
# }}}

# Direnv {{{
direnv hook fish | source
# }}}

# Local secrets — gitignored, not in the public repo {{{
test -f ~/.config/fish/secrets.fish; and source ~/.config/fish/secrets.fish
# }}}

# Nvm {{{

load_nvm >/dev/stderr

# }}}

# pnpm
set -gx PNPM_HOME /Users/nvie/Library/pnpm
fish_add_path --path "$PNPM_HOME/bin"
# pnpm end
