# GnuCash 5.16 for Ubuntu 22.04 (amd64)

GnuCash 5.16 built unmodified from the upstream release archive
(https://github.com/gnucash/gnucash/releases/download/5.16/gnucash-5.16.tar.bz2)
on Ubuntu 22.04, without AqBanking, OFX or the Python bindings. Ubuntu 22.04
ships GnuCash 4.8 and upstream publishes no Linux binary of 5.16.

The release asset holds the files `cmake --install` writes under `/usr/local`.
`Dockerfile` is the complete build recipe.

```bash
sudo apt-get install -y --no-install-recommends adwaita-icon-theme dconf-gsettings-backend \
  desktop-file-utils gsettings-desktop-schemas guile-3.0 guile-3.0-libs \
  libboost-filesystem1.74.0 libboost-locale1.74.0 libboost-program-options1.74.0 \
  libboost-regex1.74.0 libdbd-sqlite3 libdbi1 libglib2.0-bin libgtk-3-0 libicu70 \
  librsvg2-common libsecret-1-0 libwebkit2gtk-4.1-0 libxml2 libxslt1.1 shared-mime-info tzdata
sudo tar -xf gnucash-5.16-ubuntu22.04-amd64.tar.gz -C /usr/local
sudo ldconfig && sudo glib-compile-schemas /usr/local/share/glib-2.0/schemas
gnucash-cli --version
```

GnuCash is licensed under the GNU GPL, version 2 or later; see https://gnucash.org.
