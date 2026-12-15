function git-stale-prune --description 'Delete local branches with no commits in N days (default 30)'
    # Clear out worktrees whose folders are gone, then keep branches still checked out in one
    git worktree prune
    set -l keep main master (git worktree list --porcelain | string replace -rf '^branch refs/heads/' '')
    
    set -l branches
    for b in (git-stale $argv | awk '{print $2}')
        contains -- $b $keep; or set -a branches $b
    end
    
    if test (count $branches) -eq 0
        echo "No stale branches"
        return
    end
    
    git-stale --no-pager $argv
    echo
    read -l -P "Delete these "(count $branches)" branches? [y/N] " confirm
    string match -qi y -- $confirm; or return
    git branch -D $branches
end
