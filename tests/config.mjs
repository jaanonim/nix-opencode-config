import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";

const [bundle, vendoredSkills, policyFile, sandboxFile] = process.argv.slice(2);
assert.ok(bundle && vendoredSkills && policyFile && sandboxFile,
  "usage: bun tests/config.mjs <bundle> <prepared-vendor-skills> <fork-permission-policy.ts> <sandbox-configs.json>");
const { evaluate, evaluateAll, fromRules, isActionDenied } = await import(policyFile);
const { scan } = await import(resolve(dirname(policyFile), "../shell/scan.ts"));

const config = JSON.parse(readFileSync(join(bundle, "opencode.jsonc"), "utf8"));
const instructions = readFileSync(join(bundle, "AGENTS.md"), "utf8");
const { agents } = config;
const sandboxes = JSON.parse(readFileSync(sandboxFile, "utf8"));

// The fork appends global rules after defaults, then appends agent rules.
// Include conflicting defaults to check that each environment overrides them.
const defaults = [
  { action: "*", resource: "*", effect: "allow" },
  { action: "read", resource: "*.env", effect: "ask" },
  { action: "subagent", resource: "*", effect: "deny" },
];
const policy = (settings, name) =>
  fromRules(defaults, settings.permissions ?? [], settings.agents?.[name]?.permissions ?? []);
const expect = (settings, name, action, resource, expected) =>
  assert.equal(evaluate(policy(settings, name), action, resource).effect,
    expected, `${name}: ${action} ${resource}`);

assert.equal(config.default_agent, "agent-build");
assert.equal(agents["cheap-worker"], undefined, "cheap-worker must not be installed locally");
for (const name of ["review", "explore", "implement", "mcp-worker"]) {
  assert.equal(agents[name].mode, "subagent");
}
const localCases = [
  ["skill", "typescript", "allow"],
  ["read", "src/main.js", "allow"],
  ["read", ".env", "deny"],
  ["read", ".env.local", "deny"],
  ["read", ".envrc", "deny"],
  ["read", "config/production.env", "deny"],
  ["read", "config/.env.example", "allow"],
  ["read", "config/.env.example.local", "deny"],
  ["read", "/home/user/.ssh/id_ed25519", "ask"],
  ["read", "private.key", "ask"],
  ["glob", "*", "allow"],
  ["grep", "function", "allow"],
  ["execute", "*", "allow"],
  ["opencode_models", "*", "allow"],
  ["subagent", "review", "allow"],
  ["context7_query-docs", "*", "allow"],
  ["edit", "src/main.js", "ask"],
  ["edit", "/tmp/opencode/task/file.txt", "allow"],
  ["external_directory", "/outside/skills/typescript/*", "ask"],
  ["external_directory", "/tmp/opencode", "allow"],
  ["external_directory", "/tmp/opencode/task/*", "allow"],
  ["external_directory", "/tmp/opencode-private/*", "ask"],
  ["shell", "git status", "allow"],
  ["shell", "git status --short", "allow"],
  ["shell", "git diff", "allow"],
  ["shell", "git log -5", "allow"],
  ["shell", "git branch", "allow"],
  ["shell", "git branch --show-current", "allow"],
  ["shell", "cat README.md", "allow"],
  ["shell", "ls", "allow"],
  ["shell", "rg TODO src", "allow"],
  ["shell", "git branch -D task", "ask"],
  ["shell", "git branch task", "ask"],
  ["shell", "git diff --output=changes.patch", "ask"],
  ["shell", "git log --output=history.txt", "ask"],
  ["shell", "git diff --ext-diff", "ask"],
  ["shell", "rg --pre helper pattern src", "ask"],
  ["shell", "rg --hostname-bin helper pattern src", "ask"],
  ["shell", "find . -delete", "ask"],
  ["shell", "find . -exec helper {} +", "ask"],
  ["shell", "fd --exec helper", "ask"],
  ["shell", "echo text > output.txt", "ask"],
  ["shell", "cat < input.txt", "ask"],
  ["shell", 'cat "$FILE"', "ask"],
  ["shell", "cat .env", "ask"],
  ["shell", "cat /home/user/.ssh/id_ed25519", "ask"],
  ["shell", "npm test", "ask"],
  ["shell", "nix build", "ask"],
  ["shell", "git push", "ask"],
  ["shell", "git reset --hard HEAD", "ask"],
  ["shell", "git clean -fd", "ask"],
  ["shell", "rm -rf build", "ask"],
  ["shell", "nix-env -iA nixpkgs.example", "deny"],
  ["shell", "npm install -g example", "deny"],
  ["alergeek_example", "*", "ask"],
  ["new_server_example", "*", "ask"],
  ["generate_video", "*", "ask"],
  ["session_send", "*", "ask"],
  ["unknown_tool", "*", "ask"],
];
for (const name of Object.keys(agents)) {
  assert.equal(agents[name].permissions, undefined, `${name}: must inherit the environment policy`);
  assert.equal(isActionDenied(policy(config, name), "skill"), false, `${name}: skills visible`);
  for (const [action, resource, expected] of localCases) {
    expect(config, name, action, resource, expected);
  }
}
for (const [profile, settings] of Object.entries(sandboxes)) {
  assert.equal(settings.default_agent, "av", `${profile}: preserve the sandbox default`);
  assert.equal(settings.model, undefined, `${profile}: preserve the main model`);
  assert.equal(settings.agents["cheap-worker"].mode, "subagent");
  assert.equal(settings.agents["cheap-worker"].model, "cliproxy/morph/dsv41flash-1017");
  assert.equal(settings.agents["cheap-worker"].steps, 25);
  assert.ok(settings.agents["cheap-worker"].system.length > 0);
  assert.deepEqual(settings.permissions, [{ action: "*", resource: "*", effect: "allow" }]);
  // Include built-ins and panel-provided agents not declared by this repository.
  for (const name of new Set([...Object.keys(settings.agents), "build", "general", "explore", "panel-agent"])) {
    assert.equal(settings.agents[name]?.permissions, undefined, `${profile}/${name}: no role-specific overrides`);
    for (const [action, resource] of localCases) expect(settings, name, action, resource, "allow");
  }
}
// No commands are executed: check compound commands and redirects with the
// fork's portable scanner, then evaluate every emitted shell resource.
for (const dialect of ["posix", "bash", "zsh"]) {
  for (const [command, expected] of [
    ["git status && git diff", "allow"],
    ["rg TODO src | head -n 10", "allow"],
    ["git status && rm -rf build", "ask"],
    ["cat README.md > output.txt", "ask"],
    ["git diff --output=changes.patch", "ask"],
    ["git branch -D task", "ask"],
    ["cat .env", "ask"],
  ]) {
    const parsed = scan(command, dialect);
    assert.equal(parsed.kind, "scanned", `${dialect}: ${command}`);
    const resources = parsed.commands.map((item) => item.resource);
    assert.ok(resources.length > 0, `${dialect}: missing shell permission resources`);
    assert.equal(evaluateAll(policy(config, "implement"), "shell", resources), expected,
      `${dialect}: ${command}`);
    for (const settings of Object.values(sandboxes)) {
      assert.equal(evaluateAll(policy(settings, "av"), "shell", resources), "allow",
        `sandbox/${dialect}: ${command}`);
    }
  }
}

assert.match(instructions, /Load `cost-aware-delegation` before substantial execution/);
assert.match(instructions, /Delegation is authorized within the current task when the active role permits it/);
assert.match(instructions, /Imported skills do not grant standing authorization/);
assert.match(instructions, /If a skill's preferred model or provider is unavailable, choose an available suitable model/);

function validateSkills(root, expectedCount) {
  const names = readdirSync(root).filter((name) => existsSync(join(root, name, "SKILL.md")));
  assert.equal(names.length, expectedCount, `${root}: skill count`);
  for (const name of names) {
    const text = readFileSync(join(root, name, "SKILL.md"), "utf8");
    const frontmatter = text.match(/^---\n([\s\S]*?)\n---/);
    assert.ok(frontmatter, `${name}: missing frontmatter`);
    const data = Bun.YAML.parse(frontmatter[1]);
    assert.equal(data.name, name, `${name}: name`);
    assert.equal(typeof data.description, "string", `${name}: description`);
    assert.ok(data.description.length > 0, `${name}: empty description`);
  }
  let documents = 0;
  function checkLinks(directory) {
    for (const entry of readdirSync(directory, { withFileTypes: true })) {
      const path = join(directory, entry.name);
      if (entry.isDirectory()) checkLinks(path);
      else if (entry.name.endsWith(".md")) {
        documents++;
        const text = readFileSync(path, "utf8");
        for (const match of text.matchAll(/\[[^\]]*\]\(([^\s)]+)(?:\s+[^)]*)?\)/g)) {
          const url = match[1];
          if (url.includes(":") || url.startsWith("#")) continue;
          const target = resolve(dirname(path), decodeURIComponent(url.split("#")[0]));
          assert.ok(existsSync(target), `${path}: missing link target ${url}`);
        }
      }
    }
  }
  checkLinks(root);
  console.log(`${names.length} skills validated; ${documents} Markdown files checked for broken links`);
}

for (const root of [join(bundle, "skills"), vendoredSkills]) {
  for (const name of ["project-memory", "camofox-browser", "delegation"]) {
    assert.ok(!existsSync(join(root, name)), `${root}: removed skill ${name}`);
  }
  validateSkills(root, 20);
  const fullSend = readFileSync(join(root, "full-send/SKILL.md"), "utf8");
  const fullStop = readFileSync(join(root, "full-stop/SKILL.md"), "utf8");
  const babysit = readFileSync(join(root, "babysit-pr/SKILL.md"), "utf8");
  assert.ok(fullSend.includes("The PR watch plugin is optional."));
  assert.ok(!fullSend.includes("## Requires a PR watch"));
  assert.ok(fullStop.includes("A missing or broken `pr_watch` is not"));
  assert.ok(!fullStop.includes("including the PR watch\nrequirement"));
  assert.ok(fullStop.includes("Never merge, enable auto-merge, enter a merge queue"));
  assert.ok(fullSend.includes("No human review requests changes, and no required review is missing."));
  assert.ok(babysit.includes("gh pr checks <url> --watch --interval 30"));
  assert.ok(babysit.includes("default 30 minutes"));
  assert.ok(babysit.includes("The CI watch does not watch reviews"));
}
console.log("PASS: local/sandbox permissions, shell guards, workflow agreements and both skill bundles");
