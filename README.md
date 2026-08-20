# dotfiles

## loading base dotfiles

```
./base/stow.sh
```

## loading gui dotfiles

```
./gui/stow.sh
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
gh auth token | docker login ghcr.io -u ajbw --password-stdin
npx @devcontainers/cli features publish --namespace ajbw/dotfiles .
```
