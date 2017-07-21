alias git-cleanup='if git branch -l --merged | grep -qv "^*"; then git branch -d $(git branch -l --merged | grep -v "^*"); fi; git remote prune origin'
alias gpu='git push -u origin $(current_branch)'
alias gsps='git --no-pager show --pretty=short --show-signature'
