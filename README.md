# dotfiles

## loading base dotfiles

```
./base/install.sh
```

## loading gui dotfiles

```
./gui/install.sh
```

## leaving a machine

```
brew leaves > brew-leaves.txt
```

## fresh installation of a machine

```
xargs brew install < brew-leaves.txt
```

## updating devcontainers feature

```
npx @devcontainers/cli features package --force-clean-output-folder .
gh release create
gh release upload
```
