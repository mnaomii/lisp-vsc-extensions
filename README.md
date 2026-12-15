<h1 align="center">Lisp Colors</h1>

<p align="center">
  A small VS Code extension for Common Lisp. It colors <code>.lsp</code>, <code>.lisp</code> and <code>.cl</code> files<br>
  and adds a Run button that opens the current file in <a href="https://clisp.sourceforge.io/">CLISP</a>.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/VS_Code-1.75%2B-007ACC?style=flat-square" alt="VS Code 1.75 or newer">
  <img src="https://img.shields.io/badge/platform-Windows_%7C_macOS_%7C_Linux-555?style=flat-square" alt="Windows, macOS and Linux">
</p>

<p align="center">
  <img src="images/colors.png" width="482" alt="A Lisp file with syntax colors in VS Code">
</p>

## Install

You need [VS Code](https://code.visualstudio.com/) 1.75 or newer.

1. Download this repository (Code > Download ZIP) and unzip it, or clone it.
2. Run the installer from that folder:
   - Windows: double-click `install.bat`
   - macOS and Linux: run `sh install.sh` in a terminal
3. Reload VS Code.

The installer also checks for CLISP, which the Run button needs, and asks before installing it. On Windows, CLISP runs inside [WSL](https://learn.microsoft.com/windows/wsl/install). If WSL is missing, the installer prints the steps to set it up. The colors work without CLISP or WSL.

To install only the extension, run this in the same folder:

```sh
code --install-extension lisp-colors.vsix
```

## Run a file

Open a Lisp file and click the play button at the top right of the editor, or run `Lisp: Run Lisp File` from the Command Palette.

<p align="center">
  <img src="images/run.png" width="482" alt="A Lisp file and its output in the CLISP terminal">
</p>

The extension saves the file, then loads it in a terminal named CLISP. The prompt stays open afterwards, so you can call your functions by hand. Type `(exit)` to close it. Each new run replaces the previous CLISP terminal.

The Run button is hidden in folders you haven't marked as trusted in VS Code.

## Editor defaults

For Lisp files, the extension sets two-space indentation and turns on bracket pair colors. It also closes parentheses and double quotes as you type. The token colors come from your VS Code theme.

## Change the extension

| File | Contents |
|---|---|
| `lisp.tmLanguage.json` | Rules for the syntax colors |
| `language-configuration.json` | Comments, brackets and auto-closing |
| `extension.js` | The Run button |
| `package.json` | Name, version, commands and editor defaults |

After an edit, rebuild the package with Python 3 and run the installer again:

```sh
python build.py
```

## Uninstall

```sh
code --uninstall-extension local.lisp-colors
```
