#!/usr/bin/env node
'use strict';
// Claude Session Picker by vairag-dev — installs a session picker + desktop shortcut for Claude Code.
// Usage:
//   npx claude-session-picker            install (same as "install")
//   npx claude-session-picker install
//   npx claude-session-picker uninstall
//   npx claude-session-picker pick       open the picker right now

const { spawnSync } = require('child_process');
const path = require('path');

const root = path.join(__dirname, '..');
const isWin = process.platform === 'win32';
const cmd = (process.argv[2] || 'install').toLowerCase();

function exec(bin, args) {
  const r = spawnSync(bin, args, { stdio: 'inherit', cwd: root });
  if (r.error) {
    console.error(`Failed to run ${bin}: ${r.error.message}`);
    return 1;
  }
  return r.status === null ? 1 : r.status;
}

function run(bin, args) {
  process.exit(exec(bin, args));
}

function scriptArgs(name) {
  return isWin
    ? ['powershell.exe', ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', path.join(root, `${name}-windows.ps1`)]]
    : ['bash', [path.join(root, `${name}.sh`)]];
}

function script(name) {
  const [bin, args] = scriptArgs(name);
  run(bin, args);
}

// Runs automatically after `npm i claude-session-picker` / `npm i -g ...`.
// Never fails the npm install; set CLAUDE_SESSION_PICKER_SKIP=1 to skip.
function postinstall() {
  const hint = 'Run "npx claude-session-picker" to set up the Claude Code session picker.';
  const initCwd = process.env.INIT_CWD && path.resolve(process.env.INIT_CWD);
  if (process.env.CI || process.env.CLAUDE_SESSION_PICKER_SKIP || initCwd === path.resolve(root)) {
    console.log(hint);
    return;
  }
  const [bin, args] = scriptArgs('install');
  if (exec(bin, args) !== 0) console.log(`Setup did not finish. ${hint}`);
}

switch (cmd) {
  case 'install':
    script('install');
    break;
  case 'postinstall':
    postinstall();
    process.exit(0);
  case 'uninstall':
  case 'remove':
    script('uninstall');
    break;
  case 'pick': {
    const py = isWin ? 'python' : 'python3';
    run(py, [path.join(root, 'files', 'claude-pick')]);
    break;
  }
  case '-v':
  case '--version':
    console.log(require('../package.json').version);
    break;
  default:
    console.log(`Claude Session Picker by vairag-dev — startup menu + desktop shortcut for Claude Code

Usage:
  npx claude-session-picker [install]   set up the picker and shortcut for this user
  npx claude-session-picker uninstall   remove it (your sessions are kept)
  npx claude-session-picker pick        open the picker now`);
    process.exit(cmd === 'help' || cmd === '--help' || cmd === '-h' ? 0 : 1);
}
