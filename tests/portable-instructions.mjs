import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";

const [bundle, vendoredSkills] = process.argv.slice(2);
assert.ok(bundle && vendoredSkills,
  "usage: bun tests/portable-instructions.mjs <bundle> <prepared-vendor-skills>");

const forbidden = /wave-os|wave\.exposed/i;
assert.doesNotMatch(readFileSync(join(bundle, "AGENTS.md"), "utf8"), forbidden);
assert.match(readFileSync(join(bundle, "AGENTS.md"), "utf8"),
  /Load `cost-aware-delegation` before substantial execution/);

function checkDocuments(directory) {
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const path = join(directory, entry.name);
    if (entry.isDirectory()) checkDocuments(path);
    else if (entry.name.endsWith(".md") && !/^(?:NOTICE|LICENSE)/i.test(entry.name)) {
      // Keep attribution in notices, not in behavioral instructions.
      assert.doesNotMatch(readFileSync(path, "utf8"), forbidden,
        `${path}: upstream host assumptions in agent-facing instructions`);
    }
  }
}

for (const root of [join(bundle, "skills"), vendoredSkills]) {
  assert.equal(readdirSync(root).length, 20, `${root}: packaged skill count`);
  checkDocuments(root);
  const browser = readFileSync(join(root, "agent-browser/SKILL.md"), "utf8");
  const retro = readFileSync(join(root, "agentic-coding-retro/SKILL.md"), "utf8");
  const delegation = readFileSync(join(root, "cost-aware-delegation/SKILL.md"), "utf8");
  assert.match(delegation, /^---\nname: cost-aware-delegation\n/);
  const frontmatter = Bun.YAML.parse(delegation.match(/^---\n([\s\S]*?)\n---/)[1]);
  assert.equal(frontmatter.name, "cost-aware-delegation");
  assert.equal(typeof frontmatter.description, "string");
  assert.ok(frontmatter.description.length > 0);
  assert.ok(delegation.includes("Choose the cheapest suitable worker"));
  assert.ok(delegation.includes("prefer multiple subagents running concurrently"));
  assert.ok(delegation.includes("role that\nforbids launching subagents"));
  assert.ok(delegation.includes("Run heavy builds sequentially"));
  assert.ok(browser.includes("Do not infer tool availability"));
  assert.ok(!browser.includes("which is installed"));
  assert.ok(retro.includes("only when the user explicitly agrees to that scope"));
}
console.log("PASS: environment-neutral instructions in both skill bundles");
