<img align="right" src="encode-arabic.png">

# Encode Arabic

[http://github.com/otakar-smrz/encode-arabic](http://github.com/otakar-smrz/encode-arabic)

[http://otakar-smrz.github.io/encode-arabic](http://otakar-smrz.github.io/encode-arabic)

## Run it

The web interface and the command-line tools come as one container image, see [INSTALL](INSTALL.md):

    docker compose -f deploy/compose.yaml up -d
    echo "iqra' ad-darsa" | docker run --rm -i ghcr.io/otakar-smrz/encode-arabic encode-arabic recode tex buckwalter

The conversions are also available as a REST API, see [Haskell/Encode](Haskell/Encode#rest-api):

    curl 'http://127.0.0.1:8081/encode/servant/api/v1/recode/tex/buckwalter?text=kitAbuN'

The implementation accompanies published work and is kept stable. Ideas for changing it are collected in [IMPROVEMENTS](IMPROVEMENTS.md).

## New things

- Encode Arabic now uses [Jupyter](http://jupyter.org) to provide example-driven insights and documentation. Check out the [IHaskell](Haskell/Encode/README.ipynb) and [IPython](Python/Encode/README.ipynb) notebooks!

- The project includes the recently updated [LaTeX](LaTeX) packages [acolor](LaTeX/acolor) and [alocal](LaTeX/alocal) for fancy coloring of the Arabic script and extending the virtues of the ArabTeX notation.

- The [Haskell](Haskell/Encode) library has fixed the typesetting of wasla and quoting of vowels in the [phonological transcription](Haskell/Encode/Encode/Arabic/ArabTeX/ZDMG.hs).

- There is support for calling the Haskell executables from within [Python](Python/Encode) as if they were [native functions](Python/Encode/README.ipynb).

- Both Haskell and [Perl](Perl/Encode) libraries now support the [Habash-Soudi-Buckwalter](Haskell/Encode/Encode/Arabic/Habash.hs) transliteration scheme, next to many others. Check out our [web service](http://otakar-smrz.github.io/encode-arabic).

## Join us

Since [Encode Arabic](http://github.com/otakar-smrz/encode-arabic) is now hosted on [GitHub](http://github.com/otakar-smrz), it becomes yet easier to join the project and contribute to it. We do need new features, applications, as well as documentation. Feel free to contact us or clone the project!
