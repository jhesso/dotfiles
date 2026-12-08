# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/jhesso/.docker/bin"
# End of Docker Desktop section.

switch (uname)
    case Darwin
        # Homebrew (puts /opt/homebrew/bin first in PATH, e.g. so tmux plugins get Bash 5)
        if test -x /opt/homebrew/bin/brew
            /opt/homebrew/bin/brew shellenv | source
        end

        # Random wallpaper from ~/Pictures/wallpapers (symlinks allowed) on every screen
        function wallpaper
            # resolve symlinks: macOS can ignore a wallpaper given as a link
            set -l imgs (path resolve ~/Pictures/wallpapers/*)
            set -l current (osascript -e 'tell application "System Events" to get picture of desktop 1')
            # don't pick the one that's already showing
            if test (count $imgs) -gt 1
                set imgs (string match -v -- "$current" $imgs)
            end
            set -l img (random choice $imgs)
            echo "wallpaper: $img"
            osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$img\""
        end

        # Run apila_asset backend tests
        function run-tests --description 'Run apila_asset backend tests'
            pushd ~/dev/apila_asset/backend/apilahub
            ~/dev/apila_asset/backend/venv/bin/python manage.py test --keepdb --parallel auto $argv
            set -l result $status
            popd
            return $result
        end

        # Run apila_asset backend tests on a fresh database (takes a lot longer so only run when needed)
        function run-tests-fresh --description 'apila_asset backend tests on a newly built test DB'
            pushd ~/dev/apila_asset/backend/apilahub
            ~/dev/apila_asset/backend/venv/bin/python manage.py test --noinput --parallel auto $argv
            set -l result $status
            popd
            return $result
        end

    case Linux
        set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent.socket
end

# Default editor (git commits, crontab, yazi "open with", etc.)
set -gx EDITOR nvim
set -gx VISUAL nvim

if status is-interactive
    # Commands to run in interactive sessions can go here
    alias vim nvim
    alias vi nvim

    if command -q starship
        starship init fish | source
    end

    # Modern replacements, aliased to the commands they replace.
    # `command ls` / `command cat` still reach the originals.
    if command -q eza
        alias ls 'eza --group-directories-first --icons=auto'
        alias ll 'eza -l --git --group-directories-first --icons=auto'
        alias la 'eza -la --git --group-directories-first --icons=auto'
        alias lt 'eza --tree --level=2 --group-directories-first --icons=auto'
    end

    if command -q bat
        # bat drops line numbers/colors when piped, so `cat x | ...` still works
        alias cat 'bat --paging=never'
    end

    # zoxide takes over `cd` (plus `cdi` for interactive fzf picking)
    if command -q zoxide
        zoxide init fish --cmd cd | source
    end

    # thefuck is slow to init (Python), so only load it on first use
    if command -q thefuck
        function fuck --description 'Correct the previous command'
            functions -e fuck
            thefuck --alias | source
            fuck $argv
        end
    end

    function mcc --description 'Attach to the Minecraft server console'
        ssh -t games tmux new -As mc
    end
end

function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"
    if read -z cwd <"$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
        builtin cd -- "$cwd"
    end
    command rm -f -- "$tmp"
end
