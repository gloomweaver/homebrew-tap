# homebrew-tap

Homebrew formulae by gloomweaver.

| Formula | |
| --- | --- |
| `shsc` | [Slop Haskell Compiler](https://github.com/gloomweaver/shsc): the compiler, its prompt `shsci`, packages, formatter, linter and language server |
| `shsc@0.3.7` and so on | that version of it, from 0.3.7 on |

## Install

Homebrew only loads formulae you trust, so tell it once:

```bash
brew tap gloomweaver/tap && brew trust --formula gloomweaver/tap/shsc
```

```bash
brew install gloomweaver/tap/shsc
```

This downloads a ready-made program, for:

- **macOS** on Apple silicon, version 15 or later. shsc uses the C compiler and headers
  of the Command Line Tools: `xcode-select --install`. Not for Macs with Intel processors.
- **Linux** on ARM64 or x86-64. shsc needs a C compiler (`cc`) and the C headers of the
  system. Homebrew also installs LLVM, whose clang makes the optimized builds
  (`shsc build -O`).

To use another clang, 20 or later, set `SHSC_CC` to its path.

Update with:

```bash
brew update && brew upgrade shsc
```

## A certain version

`shsc` is always the newest version. From 0.3.7 on, each version also has a formula of its
own that stays, such as `shsc@0.3.7`:

```bash
brew trust --formula gloomweaver/tap/shsc@0.3.7 && brew install gloomweaver/tap/shsc@0.3.7
```

It can be installed together with `shsc`, so it is not in your `PATH` at first. Start it as
`$(brew --prefix)/opt/shsc@0.3.7/bin/shsc`, or make it the one that `shsc` starts:

```bash
brew unlink shsc; brew link shsc@0.3.7
```

Back to the newest one:

```bash
brew unlink shsc@0.3.7 && brew link shsc
```

## VS Code

Download `shsc.vsix` from the [latest release](https://github.com/gloomweaver/shsc/releases/latest), then:

```bash
code --install-extension shsc.vsix
```

It starts the language server of the installed `shsc`.

## New versions

For now by hand, once a release of shsc is out. This takes the checksums from the release
and writes them into `Formula/shsc.rb`, and adds `Formula/shsc@VERSION.rb`. Formulae of
earlier versions stay as they are:

```bash
./update.sh 0.3.8 && git add Formula && git commit -m "shsc 0.3.8" && git push
```

How a release is made is in
[docs/release.md](https://github.com/gloomweaver/shsc/blob/main/docs/release.md).
