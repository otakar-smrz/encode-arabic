Installing Encode Arabic
========================

To just use the programs, you need not compile anything, see [INSTALL](../../INSTALL.md). To build them from source, you need [GHC](https://www.haskell.org/ghc/) and [Cabal](https://www.haskell.org/cabal/) (tested with GHC 9.4.7 and Cabal 3.8, as in Ubuntu 24.04). In this directory, run:

    cabal update
    cabal install

The library uses only what is shipped with GHC. The executables also need [optparse-applicative](https://hackage.haskell.org/package/optparse-applicative).

If `cabal update` reports that `root.json does not have enough signatures`, your Cabal is too old for the current Hackage keys. On Ubuntu, you can do without Hackage:

    sudo apt install ghc cabal-install libghc-mtl-dev libghc-optparse-applicative-dev
    touch /tmp/no-hackage
    CABAL_CONFIG=/tmp/no-hackage cabal install

The REST API below also needs `libghc-aeson-dev libghc-servant-server-dev libghc-scotty-dev`.

## Commands and aliases

The program is `encode-arabic`, with sub-commands:

    encode-arabic decode tex                < notation.txt      # to UTF-8
    encode-arabic encode buckwalter         < utf8.txt          # from UTF-8
    encode-arabic recode tex buckwalter     < notation.txt
    encode-arabic encodings
    encode-arabic encode --help

Short names are a convenience. `encode` and `decode`, used in the notebooks and by the Python interface, are aliases of `encode-arabic encode` and `encode-arabic decode`. An alias is an entry point in [Main/Main.hs](Main/Main.hs) that fills in the sub-command, or other arguments:

    tex2tim = alias ["recode", "tex", "tim"]

together with an executable in [Encode.cabal](Encode.cabal):

    executable tex2tim
        import:             program
        main-is:            Main.hs
        ghc-options:        -main-is Main.tex2tim

## REST API

`encode-arabic-server` offers the same commands on the web. It is not installed by default, because it needs web libraries:

    cabal install --flags=server exe:encode-arabic-server
    encode-arabic-server --port 3000

[Main/API.hs](Main/API.hs) contains it twice, for comparison: with [Servant](https://docs.servant.dev) and with [Scotty](https://hackage.haskell.org/package/scotty). Both give the same results, only under different prefixes:

    curl 'http://127.0.0.1:3000/servant/api/recode/tex/tim?text=kitAbuN'
    curl 'http://127.0.0.1:3000/scotty/api/recode/tex/tim?text=kitAbuN'

| Address, after `/servant/api` or `/scotty/api` | Result |
|---|---|
| `/` | the list of these addresses |
| `/encodings` | the names of the encodings |
| `/encode/ENCODING?text=` | the text in the encoding |
| `/decode/ENCODING?text=` | the text read from the encoding |
| `/recode/ENCODING/ENCODING?text=` | read the first, write the second |

`&lines`, `&prefix=` and `&suffix=` work like the options of the command line. The response is `{"status":200,"result":"..."}`, or the status 400 or 404 and a `reason`.

JSON contains characters only, not bytes. In encodings like `cp1256`, each character from U+0000 to U+00FF stands for one byte. A character that is missing in such an encoding stays as it is.

## If a name is taken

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
