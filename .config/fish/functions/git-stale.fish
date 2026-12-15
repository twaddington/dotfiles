function git-stale --description 'List local branches with no commits in N days (default 30)'
    if test "$argv[1]" = prune
        git-stale-prune $argv[2..]
        return
    end
    
    argparse no-pager -- $argv; or return
    set -l days 30
    set -q argv[1]; and set days $argv[1]
    set -l cutoff (math (date +%s) - $days x 86400)
    
    # Page relative times in a terminal, plain dates when piped so git-stale-prune can parse it
    set -l pager cat
    set -l relative
    if isatty stdout
        set relative 1
        set -q _flag_no_pager; or set pager less -FRX
    end
    
    git for-each-ref --sort=-committerdate --format="%(committerdate:unix)%09%(committerdate:relative)%09%(committerdate:short)%09%(refname:short)" refs/heads/ | while read -l -d \t ts rel date branch
        test $ts -lt $cutoff; or continue
        if set -q relative[1]
            printf "%-14s  %s\n" $rel $branch
        else
            printf "%s  %s\n" $date $branch
        end
    end | $pager
end
