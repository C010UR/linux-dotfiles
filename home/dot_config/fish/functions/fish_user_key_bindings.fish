function fish_user_key_bindings
    for mode in insert default
        bind -M $mode \e\x7f backward-kill-word
        bind -M $mode \e\b backward-kill-word
    end

    bind -M default k _atuin_search
    bind -M default j _atuin_search
end
