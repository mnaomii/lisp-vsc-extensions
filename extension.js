const path = require('path');
const vscode = require('vscode');

// Terminal started by this extension; disposed before each new run.
let terminal = null;

function activate(context) {
  context.subscriptions.push(
    vscode.window.onDidCloseTerminal((t) => { if (t === terminal) terminal = null; }),
    vscode.commands.registerCommand('lisp-colors.run', async (uri) => {
      const target = uri && uri.scheme ? uri : (vscode.window.activeTextEditor && vscode.window.activeTextEditor.document.uri);
      if (!target || target.scheme !== 'file') {
        vscode.window.showWarningMessage('Save the Lisp file first.');
        return;
      }
      const doc = vscode.workspace.textDocuments.find((d) => d.uri.toString() === target.toString());
      if (doc && doc.isDirty && !(await doc.save())) return;
      if (terminal) terminal.dispose();
      const file = path.basename(target.fsPath);
      const win = process.platform === 'win32';
      terminal = vscode.window.createTerminal({
        name: 'CLISP',
        shellPath: win ? 'wsl.exe' : 'clisp',
        shellArgs: win ? ['-e', 'clisp', '-q', '-i', file] : ['-q', '-i', file],
        cwd: path.dirname(target.fsPath),
      });
      terminal.show();
    }),
  );
}

function deactivate() {}

module.exports = { activate, deactivate };
