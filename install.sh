#!/bin/sh
# Installs Lisp Colors into VS Code, then checks for CLISP (needed by the Run button).
cd "$(dirname "$0")" || exit 1
VSIX="$(pwd)/lisp-colors.vsix"

fail() {
  echo "ERROR: $*"
  exit 1
}

[ -f "$VSIX" ] || fail "lisp-colors.vsix is missing from this folder. Download the whole folder again."

CODE=""
if command -v code >/dev/null 2>&1; then
  CODE="code"
elif [ -x "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]; then
  CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
fi
[ -n "$CODE" ] || fail "VS Code was not found. Install VS Code first, then run this installer again."

echo "Installing the extension into VS Code..."
"$CODE" --install-extension "$VSIX" --force || fail "VS Code could not install the extension."
echo "Extension installed. Reload VS Code to see the colors."

# Prints the right install command for this system, or returns 1 if there is none we know.
clisp_command() {
  case "$(uname -s)" in
    Darwin) echo "brew install clisp" ;;
    Linux)
      if command -v apt-get >/dev/null 2>&1; then
        echo "sudo apt-get install -y clisp"
      else
        return 1
      fi ;;
    *) return 1 ;;
  esac
}

if command -v clisp >/dev/null 2>&1; then
  echo "CLISP found. The Run button is ready."
  exit 0
fi

echo "CLISP is not installed. The Run button needs it."
if ! CMD=$(clisp_command); then
  echo "Install the clisp package with your system's package manager, then run this installer again."
  exit 0
fi

printf "Install CLISP now with '%s'? (y/N): " "$CMD"
read -r ANSWER || ANSWER=""
case "$ANSWER" in
  [Yy]*)
    echo "Installing CLISP (this can take a few minutes)..."
    if [ "$(uname -s)" = "Darwin" ]; then
      command -v brew >/dev/null 2>&1 || fail "Homebrew was not found. Install it from https://brew.sh, then run this installer again."
      brew install clisp || fail "CLISP install failed."
    else
      sudo apt-get update && sudo apt-get install -y clisp || fail "CLISP install failed."
    fi
    command -v clisp >/dev/null 2>&1 || fail "CLISP is still not found after the install."
    echo "CLISP installed. The Run button is ready." ;;
  *)
    echo "Skipped. To install it later, run:  $CMD" ;;
esac
