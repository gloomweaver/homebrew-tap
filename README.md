# homebrew-tap

Homebrew formulae by gloomweaver.

| Formula | |
| --- | --- |
| `shsc` | [Slop Haskell Compiler](https://github.com/gloomweaver/shsc): the compiler, its prompt `shsci`, packages, formatter, linter and language server |

## Install

Homebrew only loads formulae of taps you trust, so tell it once:

```bash
brew tap gloomweaver/tap && brew trust gloomweaver/tap
```

```bash
brew install shsc
```

This downloads a ready-made program for Linux on ARM64 or x86-64. **macOS is not
supported yet**: Homebrew says so and stops. It comes with the next version, for Macs
with Apple silicon only.

shsc needs a C compiler (`cc`) and the C headers of the system when it runs. Homebrew also
installs LLVM, whose clang makes the optimized builds (`shsc build -O`). To use another
clang, 20 or later, set `SHSC_CC` to its path.

Update with:

```bash
brew update && brew upgrade shsc
```

## VS Code

Download `shsc.vsix` from the [latest release](https://github.com/gloomweaver/shsc/releases/latest), then:

```bash
code --install-extension shsc.vsix
```

It starts the language server of the installed `shsc`.

## New versions

For now by hand, once a release of shsc is out. This takes the checksums from the release
and writes them into `Formula/shsc.rb`:

```bash
./update.sh 0.2.0 && git commit -am "shsc 0.2.0" && git push
```

How a release is made is in
[docs/release.md](https://github.com/gloomweaver/shsc/blob/main/docs/release.md).
