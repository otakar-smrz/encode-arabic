# Encode Arabic: Haskell executables + Perl library + web interface.
# Every dependency comes from the Ubuntu LTS archive; nothing is fetched from Hackage or CPAN.

FROM ubuntu:24.04 AS build
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ghc cabal-install libghc-mtl-dev libghc-optparse-applicative-dev \
        libghc-aeson-dev libghc-servant-server-dev libghc-scotty-dev
WORKDIR /src
COPY Haskell/Encode Haskell/Encode
ENV CABAL_CONFIG=/etc/cabal-none
RUN cd Haskell/Encode \
 && mkdir -p /out && touch /etc/cabal-none \
 && cabal build --offline --flags=server exes \
 && for x in encode-arabic encode decode encode-arabic-server; do cp "$(cabal list-bin --offline --flags=server exe:$x)" /out/; done \
 && strip /out/*

FROM ubuntu:24.04 AS runtime
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        apache2 libapache2-mod-fcgid curl libgmp10 \
        libcgi-pm-perl libcgi-fast-perl libcgi-application-perl \
 && rm -rf /var/lib/apt/lists/*
COPY --from=build /out/ /usr/local/bin/
COPY Perl/Encode/lib/ /usr/local/share/perl/site/
ENV PERL5LIB=/usr/local/share/perl/site LANG=C.UTF-8
COPY Perl/Encode/cgi/encode/index.fcgi /srv/cgi-bin/encode/
COPY Perl/Encode/cgi/encode/index.html Perl/Encode/css/ encode-arabic.png /srv/www/encode/
RUN mv /srv/www/encode/encode-arabic.png /srv/www/encode/encode.png \
 && chmod 755 /srv/cgi-bin/encode/index.fcgi
COPY deploy/apache.conf /etc/apache2/encode.conf

# The build fails here if any output differs from the recorded behaviour
FROM runtime AS test
RUN apt-get update && apt-get install -y --no-install-recommends python3-minimal libpython3-stdlib
COPY Python/Encode /t/Python
COPY Perl/Encode/t /t/t
COPY tests /t/tests
RUN cd /t && prove -r t && sh tests/golden.sh && prove tests/api.t && python3 tests/python.py Python && touch /passed

FROM runtime
COPY --from=test /passed /etc/encode-tests-passed
USER www-data
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=10s --start-period=10s \
    CMD curl -fsS -o /dev/null http://127.0.0.1:8080/cgi-bin/encode/index.fcgi || exit 1
STOPSIGNAL SIGWINCH
CMD ["apache2", "-f", "/etc/apache2/encode.conf", "-DFOREGROUND"]
