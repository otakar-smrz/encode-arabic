Installing Encode Arabic
========================

You need [GHC](https://www.haskell.org/ghc/) and [Cabal](https://www.haskell.org/cabal/) (tested with GHC 9.4.7 and Cabal 3.8, as in Ubuntu 24.04). In this directory, run:

    cabal update
    cabal install

The library uses only what is shipped with GHC. The executables also need [optparse-applicative](https://hackage.haskell.org/package/optparse-applicative).

If `cabal update` reports that `root.json does not have enough signatures`, your Cabal is too old for the current Hackage keys. On Ubuntu, you can do without Hackage:

    sudo apt install ghc cabal-install libghc-mtl-dev libghc-optparse-applicative-dev
    touch /tmp/no-hackage
    CABAL_CONFIG=/tmp/no-hackage cabal install

## Commands and aliases

The program is `encode-arabic`, with sub-commands:

    encode-arabic decode tex                < notation.txt      # to UTF-8
    encode-arabic encode buckwalter         < utf8.txt          # from UTF-8
    encode-arabic convert tex buckwalter    < notation.txt
    encode-arabic encodings
    encode-arabic encode --help

Short names are a convenience. `encode` and `decode`, used in the notebooks and by the Python interface, are aliases of `encode-arabic encode` and `encode-arabic decode`. An alias is an entry point in [Main/Main.hs](Main/Main.hs) that fills in the sub-command, or other arguments:

    tex2tim = alias ["convert", "tex", "tim"]

together with an executable in [Encode.cabal](Encode.cabal):

    executable tex2tim
        import:             program
        main-is:            Main.hs
        ghc-options:        -main-is Main.tex2tim

If a name is taken on your system, install only what you need, such as `cabal install exe:encode-arabic`, or change the name in `Encode.cabal`.

## Using the library

Other Haskell projects should depend on this repository, not on the older version on Hackage. In their `cabal.project`:

    source-repository-package
        type:     git
        location: https://github.com/otakar-smrz/encode-arabic
        tag:      <commit>
        subdir:   Haskell/Encode

Cabal then also asks for `optparse-applicative`, although only the executables are built with it.

Enjoy! ^^
