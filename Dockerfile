# GnuCash 5.16 built from the upstream release archive for Ubuntu 22.04 (amd64),
# packed as the files it installs under /usr/local.
#
#   docker build --progress=plain --target out --output type=local,dest=out .
#
# Unpack with:  tar -xf gnucash-5.16-ubuntu22.04-amd64.tar.gz -C /usr/local
# then run:     ldconfig && glib-compile-schemas /usr/local/share/glib-2.0/schemas
FROM ubuntu:22.04 AS runtime
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      adwaita-icon-theme ca-certificates dconf-gsettings-backend desktop-file-utils \
      gsettings-desktop-schemas guile-3.0 guile-3.0-libs libboost-filesystem1.74.0 \
      libboost-locale1.74.0 libboost-program-options1.74.0 libboost-regex1.74.0 \
      libdbd-sqlite3 libdbi1 libglib2.0-bin libgtk-3-0 libicu70 librsvg2-common \
      libsecret-1-0 libwebkit2gtk-4.1-0 libxml2 libxslt1.1 shared-mime-info tzdata \
    && rm -rf /var/lib/apt/lists/*

FROM runtime AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      build-essential bzip2 cmake curl gettext guile-3.0-dev libboost-date-time-dev \
      libboost-dev libboost-filesystem-dev libboost-locale-dev \
      libboost-program-options-dev libboost-regex-dev libboost-system-dev libdbi-dev \
      libglib2.0-dev libgmock-dev libgtest-dev libgtk-3-dev libicu-dev libsecret-1-dev \
      libwebkit2gtk-4.1-dev libxml2-dev libxml2-utils libxslt1-dev ninja-build \
      pkg-config swig xsltproc zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL --retry 3 -o /tmp/gnucash.tar.bz2 \
      https://github.com/gnucash/gnucash/releases/download/5.16/gnucash-5.16.tar.bz2 \
    && echo "bb9b6c67ebb6a3e06d9ff4f4e0417a97bef0159d26912be9b0e75a32901fd493  /tmp/gnucash.tar.bz2" | sha256sum -c - \
    && mkdir /tmp/gnucash-src && tar -xf /tmp/gnucash.tar.bz2 -C /tmp/gnucash-src --strip-components=1
RUN find /usr/local \( -type f -o -type l \) | sort > /tmp/before.txt \
    && cmake -S /tmp/gnucash-src -B /tmp/gnucash-build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
      -DWITH_AQBANKING=OFF -DWITH_OFX=OFF -DWITH_PYTHON=OFF -DWITH_SQL=ON -DWITH_GNUCASH=ON \
    && cmake --build /tmp/gnucash-build --parallel "$(nproc)" \
    && cmake --install /tmp/gnucash-build \
    && find /usr/local \( -type f -o -type l \) | sort > /tmp/after.txt \
    && comm -13 /tmp/before.txt /tmp/after.txt | sed 's#^/usr/local/##' > /tmp/installed.txt \
    && wc -l /tmp/installed.txt \
    && tar -C /usr/local --owner=0 --group=0 --numeric-owner -czf /gnucash-5.16-ubuntu22.04-amd64.tar.gz -T /tmp/installed.txt

# The archive must run on a system that has only the runtime packages.
FROM runtime AS check
COPY --from=build /gnucash-5.16-ubuntu22.04-amd64.tar.gz /
RUN tar -xf /gnucash-5.16-ubuntu22.04-amd64.tar.gz -C /usr/local \
    && ldconfig \
    && glib-compile-schemas /usr/local/share/glib-2.0/schemas \
    && gnucash-cli --version | grep '^GnuCash 5\.16' \
    && { find /usr/local/bin /usr/local/lib -type f \( -name 'gnucash*' -o -name '*.so*' \) -exec ldd {} + 2>/dev/null | grep 'not found' && exit 1 || true; } \
    && sha256sum /gnucash-5.16-ubuntu22.04-amd64.tar.gz > /gnucash-5.16-ubuntu22.04-amd64.tar.gz.sha256 \
    && cat /gnucash-5.16-ubuntu22.04-amd64.tar.gz.sha256 && ls -la /gnucash-5.16-ubuntu22.04-amd64.tar.gz

FROM scratch AS out
COPY --from=check /gnucash-5.16-ubuntu22.04-amd64.tar.gz /gnucash-5.16-ubuntu22.04-amd64.tar.gz.sha256 /
