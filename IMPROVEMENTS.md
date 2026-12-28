# Possible improvements

The implementation corresponds to published work, so none of this has been done. `tests/golden.tsv` records the current
output; a change that affects it should be deliberate and released under a new version.

## Behaviour

1. **Perl and Haskell differ.** For `iqra' ad-darsa al-'awwala` in ArabTeX, Haskell gives `Ald~arsa` and Perl
   `Aald~arsa`. In Buckwalter, Haskell writes the XML-friendly `O`, `W` and Perl `>`, `&` unless loaded with `':xml'`.
   Decide which is the reference and document the rest.
2. The Haskell `encode` cannot write the ArabTeX and ZDMG notations (`arabtex`, `lagally`, `tex`, `zdmg` and their
   variants), only `decode` can read them. It stops with an error, and could report an unsupported direction instead.
3. When an encoding like `cp1256` or `macfarsi` lacks a character, the Haskell library leaves it as it is, and the
   command line then writes only its lowest byte: `١٢٣` becomes `abc`. It could stop with an error instead.
4. In the test suite, 16 Perl tests marked TODO now pass and could become regular tests.

## Web interface

5. Yamli and the fonts are loaded over plain `http://` from other sites. Browsers block these on an HTTPS page, and they
   tell third parties about the visitors. Host the fonts locally, and drop Yamli or check whether it still operates.
6. The W3C validator badges and the SourceForge and search.cpan.org links are dated.
7. `Main/API.hs` contains the REST API in two frameworks, for comparison. Keep one.

## Packaging

8. Hackage has version 1.3.8 and CPAN and Debian also have their own releases, all older than this repository or
   separate from it. Republish from here, or mark them as superseded.
9. Perl warns `Useless use of /d modifier` whenever the modules load. Harmless, but it clutters the logs.
