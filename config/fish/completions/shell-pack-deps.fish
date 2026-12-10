# Completion for the shell-pack-deps function
function __sp_complete_deps_names
    __sp_deps_table | string replace --regex ' .*' ''
end

# true if the command line has exactly <count> tokens (including the command name)
# and the verb in second position is <verb>
function __sp_complete_deps_at -a verb count
    set -l tokens (commandline --current-process --cut-at-cursor --tokenize)
    test "$tokens[2]" = "$verb"; and test (count $tokens) -eq $count
end

complete -c shell-pack-deps -f
complete -c shell-pack-deps -n 'test (count (commandline --current-process --cut-at-cursor --tokenize)) -eq 1' -a 'check install minimum recommended'

complete -c shell-pack-deps -n '__sp_complete_deps_at check 2' -a 'minimum recommended'
complete -c shell-pack-deps -n '__sp_complete_deps_at check 3' -a '(__sp_complete_deps_names)'

complete -c shell-pack-deps -n '__sp_complete_deps_at install 2' -a '(__sp_complete_deps_names)'
complete -c shell-pack-deps -n '__sp_complete_deps_at install 3' -a 'minimum recommended'

complete -c shell-pack-deps -n '__sp_complete_deps_at minimum 2' -a '(__sp_complete_deps_names)'
complete -c shell-pack-deps -n '__sp_complete_deps_at recommended 2' -a '(__sp_complete_deps_names)'
