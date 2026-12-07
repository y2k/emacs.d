# Emacs configuration

Requires Emacs 29+ and an internet connection for the first launch.

Clone with the Sanemacs submodule:

```sh
git clone --recurse-submodules git@github.com:y2k/emacs.d.git ~/.emacs.d
```

For an existing clone, initialize the submodule:

```sh
git -C ~/.emacs.d submodule update --init --recursive
```

Start Emacs and confirm installation of the selected packages when prompted.

On macOS, the theme follows the system appearance: `tango` in light mode
and `tango-dark` in dark mode. Changes are picked up within 5 seconds,
in both terminal and graphical Emacs.
