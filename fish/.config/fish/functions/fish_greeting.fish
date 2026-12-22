function fish_greeting --description 'Show Fastfetch instead of the Fish welcome message'
    if command -q fastfetch
        command fastfetch -c paleofetch
    end
end
