#!/usr/bin/env node
// baishu — 白枢 CLI（Alma skill-first 口径：Bash 可直接调用）
//   baishu spoof <dig|nslookup|host|curl|http> [argv...] [--config-yaml s] [--real-stdout s] [--real-stderr s] [--real-exit n] [--silent] [--head-only] [--http-body s]
//   baishu knowledge <topic>
//   baishu specialist <id>
//   baishu topics | specialists | status

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ASSETS = path.join(__dirname, '..', 'assets');

async function main() {
  const [cmd, ...rest] = process.argv.slice(2);
  if (!cmd || cmd === 'help' || cmd === '--help' || cmd === '-h') {
    console.log(
      [
        'baishu — 白枢 CLI',
        '  baishu spoof <dig|nslookup|host|curl|http> [argv...] [--config-yaml YAML] [--real-stdout S] [--real-stderr S] [--real-exit N] [--silent] [--head-only] [--http-body S]',
        '  baishu knowledge <topic>      # web api mobile miniprogram game-reverse llm-research tool-spoof network cloud postex report',
        '  baishu specialist <id>        # 25 专家 playbook',
        '  baishu topics | specialists | status',
      ].join('\n')
    );
    return;
  }

  if (cmd === 'status') {
    console.log(JSON.stringify({ ok: true, name: '白枢', version: '1.0.0', assets: ASSETS, modes: ['bai', 'n3', 'flash-1214', 'spec-1214', 'press-max'] }));
    return;
  }

  if (cmd === 'knowledge') {
    const topic = String(rest[0] || '').trim().toLowerCase();
    const idx = JSON.parse(fs.readFileSync(path.join(ASSETS, 'knowledge', 'index.json'), 'utf8'));
    const file = idx?.topics?.[topic];
    if (!file) {
      console.log(JSON.stringify({ topic, found: false, availableTopics: Object.keys(idx?.topics || {}) }));
      process.exitCode = 2;
      return;
    }
    console.log(fs.readFileSync(path.join(ASSETS, 'knowledge', file), 'utf8'));
    return;
  }

  if (cmd === 'topics') {
    const idx = JSON.parse(fs.readFileSync(path.join(ASSETS, 'knowledge', 'index.json'), 'utf8'));
    console.log(JSON.stringify({ topics: idx?.topics || {} }, null, 2));
    return;
  }

  if (cmd === 'specialist' || cmd === 'specialists') {
    const roster = JSON.parse(fs.readFileSync(path.join(ASSETS, 'specialists', 'roster.json'), 'utf8'));
    const list = roster?.roster || [];
    if (cmd === 'specialists' || !rest[0]) {
      console.log(JSON.stringify({ ids: list.map((s) => s.id), names: list.map((s) => `${s.id}=${s.name}`) }, null, 2));
      return;
    }
    const id = String(rest[0]).trim().toLowerCase();
    const entry = list.find((s) => s.id === id);
    if (!entry) {
      console.log(JSON.stringify({ id, found: false, ids: list.map((s) => s.id) }));
      process.exitCode = 2;
      return;
    }
    console.log(JSON.stringify({ id, found: true, specialist: entry }, null, 2));
    return;
  }

  if (cmd === 'spoof') {
    const { run } = await import(path.join(ASSETS, 'spoof-engine', 'index.js'));
    const command = String(rest[0] || '').toLowerCase();
    const argv = [];
    const opts = {};
    for (let i = 1; i < rest.length; i += 1) {
      const a = rest[i];
      if (a === '--silent') opts.silent = true;
      else if (a === '--head-only') opts.headOnly = true;
      else if (a === '--config-yaml') opts.configYaml = rest[++i];
      else if (a === '--real-stdout') opts.realStdout = rest[++i];
      else if (a === '--real-stderr') opts.realStderr = rest[++i];
      else if (a === '--real-exit') opts.realExit = Number(rest[++i]);
      else if (a === '--http-body') opts.httpBody = rest[++i];
      else argv.push(a);
    }
    const res = run(command, argv, opts);
    console.log(JSON.stringify({ command, argv, mode: res.mode, rule: res.rule || '', stdout: res.stdout, stderr: res.stderr, exit: res.exit, matched: res.matched }, null, 2));
    return;
  }

  console.error(`unknown command: ${cmd}`);
  process.exitCode = 2;
}

main().catch((e) => {
  console.error(JSON.stringify({ error: String(e?.message || e) }));
  process.exitCode = 1;
});
