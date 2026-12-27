Installing Encode Arabic
========================

You need [GHC](https://www.haskell.org/ghc/) and [Cabal](https://www.haskell.org/cabal/) (tested with GHC 9.4.7 and Cabal 3.8, as in Ubuntu 24.04). In this directory, run:

    cabal update
    cabal install exe:encode-arabic

The library uses only what is shipped with GHC. The executable also needs [optparse-applicative](https://hackage.haskell.org/package/optparse-applicative).

If `cabal update` reports that `root.json does not have enough signatures`, your Cabal is too old for the current Hackage keys. On Ubuntu, you can do without Hackage:

    sudo apt install ghc cabal-install libghc-mtl-dev libghc-optparse-applicative-dev
    touch /tmp/no-hackage
    CABAL_CONFIG=/tmp/no-hackage cabal install exe:encode-arabic

## Commands and aliases

There is one executable, `encode-arabic`, with sub-commands:

    encode-arabic decode tex                < notation.txt      # to UTF-8
    encode-arabic encode buckwalter         < utf8.txt          # from UTF-8
    encode-arabic convert tex buckwalter    < notation.txt
    encode-arabic encodings
    encode-arabic encode --help

Short names are a convenience, not part of the program. An alias is a script that fills in the sub-command, or other arguments, like [aliases/encode](aliases/encode):

    #!/bin/sh
    exec encode-arabic encode "$@"

The aliases `encode` and `decode` are used in the notebooks and by the Python interface. Install them next to the executable:

    install -m 755 aliases/* ~/.cabal/bin/

If a name is taken on your system, call the file differently. You can make your own aliases the same way, for instance `tex2tim` with `exec encode-arabic convert tex tim "$@"`.

## Using the library

Other Haskell projects should depend on this repository, not on the older version on Hackage. In their `cabal.project`:

    source-repository-package
        type:     git
        location: https://github.com/otakar-smrz/encode-arabic
        tag:      <commit>
        subdir:   Haskell/Encode

Cabal then also asks for `optparse-applicative`, although only the executable is built with it.

Enjoy! ^^
