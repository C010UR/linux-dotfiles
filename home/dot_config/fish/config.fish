if status is-interactive
    fish_vi_key_bindings

    starship init fish | source

    command -v zoxide &> /dev/null && zoxide init fish --cmd cd | source
    command -v rbenv &> /dev/null && rbenv init - fish | source

    command -v atuin &> /dev/null && atuin init fish | source

    fish_user_key_bindings
end
# pnpm
set -gx PNPM_HOME "/home/colour/.local/share/pnpm"
if not string match -q -- $PNPM_HOME $PATH
  set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end

fish_add_path /home/colour/.opencode/bin

# flyctl
set -gx FLYCTL_INSTALL "/home/colour/.fly"
fish_add_path --global "$FLYCTL_INSTALL/bin"
# flyctl end
