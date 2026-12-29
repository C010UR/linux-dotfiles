function update
    set -l py_ver (pacman -Q python 2>/dev/null)
    set -l py_dir /usr/lib/python(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')

    command -v yay &> /dev/null; or begin
        echo "update: yay is not installed" >&2
        return 1
    end

    yay -Syu

    set -l to_rebuild

    if test "$py_ver" != (pacman -Q python 2>/dev/null)
        echo "Python updated — queuing all Python package rebuilds…"
        for pkg in (yay -Qoq $py_dir 2>/dev/null)
            test -n "$pkg"; and set -a to_rebuild $pkg
        end
    end

    set to_rebuild (printf '%s\n' $to_rebuild | string match -rv '^\s*$' | sort -u)

    if test (count $to_rebuild) -gt 0
        yay -S --rebuild $to_rebuild
    end
end
