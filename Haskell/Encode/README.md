Installing Encode Arabic
========================

You need [GHC](https://www.haskell.org/ghc/) and [Cabal](https://www.haskell.org/cabal/) (tested with GHC 9.4.7 and Cabal 3.8, as in Ubuntu 24.04). The package uses only libraries shipped with GHC. In this directory, run:

    cabal install exe:encode exe:decode

If Cabal reports that `root.json does not have enough signatures`, it is too old for the current Hackage keys. This package does not need Hackage, so tell Cabal to do without it:

    touch /tmp/no-hackage
    CABAL_CONFIG=/tmp/no-hackage cabal install exe:encode exe:decode

Other Haskell projects should depend on this repository, not on the older version on Hackage. In their `cabal.project`:

    source-repository-package
        type:     git
        location: https://github.com/otakar-smrz/encode-arabic
        tag:      <commit>
        subdir:   Haskell/Encode

You should then have this package installed, including the library and the binaries:

    encode --help
    decode --help

Enjoy! ^^
