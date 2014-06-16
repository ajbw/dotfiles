alias git-cleanup='if git branch -l --merged | grep -qv "^*"; then git branch -d $(git branch -l --merged | grep -v "^*"); fi; git remote prune origin'
