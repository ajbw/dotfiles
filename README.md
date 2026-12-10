# dotfiles

## loading dotfiles

```
./install.sh
```

## leaving a machine

```
brew leaves > brew-leaves.txt
```

## fresh installation of a machine

```
xargs brew install < brew-leaves.txt
```

## private values

Files in `templates/` are rendered into the home directory by `install.sh`, with each `___<NAME>___`
replaced by this repo's GitHub Actions variable `NAME` (needs `gh` logged in). To change a value, or
add one used by a new placeholder:

```
gh variable set NAME -R ajbw/dotfiles --body 'value'
./install.sh
```
