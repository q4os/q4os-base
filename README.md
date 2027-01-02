# Q4OS base tools and files

The base package of Q4OS: system scripts, default settings of the desktops, menu entries, icons and themes.

- `src/filesystem/` - files installed as they are
- `src/skelet_home/`, `src/themes_homedir/` - default settings of new accounts and of the looks
- `src/po/` - translations
- `src/build_filesystem.sh` - puts the package content together

## Building

On Q4OS, in this folder:

```
sudo apt install build-essential
sudo apt build-dep ./
dpkg-buildpackage -b -uc -us
```

The package is created in the parent folder.

## License

GNU GPL version 3 with additional terms, see [NOTICE](NOTICE) and [LICENSE](LICENSE). Parts of other authors are listed in [debian/copyright](debian/copyright).
