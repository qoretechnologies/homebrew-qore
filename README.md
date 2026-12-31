# Homebrew tap for Qore

[Qore](https://qore.org) is a multithreaded, sandboxable programming language with LLVM-backed JIT and AOT
compilation.

## Install

```sh
brew tap qoretechnologies/qore
brew install --HEAD qoretechnologies/qore/qore
```

Install binary modules (35 available in this tap, e.g. XML, PostgreSQL, MySQL, gRPC, NATS, Python, JNI; YAML and JSON are built into `qore`):

```sh
brew install --HEAD qoretechnologies/qore/qore-xml-module
```

Until Qore 3.0.0 is released, the formulas build the `develop` branch (`--HEAD`); from 3.0.0 on, a plain
`brew install qoretechnologies/qore/qore` (and `brew install qoretechnologies/qore/qore-<name>-module`) installs the release.

Qore is also packaged in [MacPorts](https://ports.macports.org/port/qore/) (`sudo port install qore`).

## Documentation

https://docs.qore.org/3.0/
