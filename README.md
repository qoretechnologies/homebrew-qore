# Homebrew tap for Qore

[Qore](https://qore.org) is a multithreaded, sandboxable programming language with LLVM-backed JIT and AOT
compilation.

## Install

```sh
brew tap qoretechnologies/qore
brew install --HEAD qoretechnologies/qore/qore
```

Until Qore 3.0.0 is released, the formula builds the `develop` branch (`--HEAD`); from 3.0.0 on, a plain
`brew install qoretechnologies/qore/qore` installs the release.

Qore is also packaged in [MacPorts](https://ports.macports.org/port/qore/) (`sudo port install qore`).

## Documentation

https://docs.qore.org/current
