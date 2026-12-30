// Unit tests for scripts/validate-integration.js's own validation rules
// (schema checks, product/category vocab enforcement).
//
// The script is a standalone CLI (no exports, calls process.exit(1) on error), so these
// run it as a black-box subprocess against throwaway fixture directories built under
// os.tmpdir() — this exercises real behavior without touching the script itself.
//
// NOTE: PascalCase directory naming is enforced by .github/workflows/pr-checks.yml
// (a shell step), not by this script — it has no test coverage here.
//
// Run with: node --test scripts/validate-integration.test.js

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawnSync } = require('child_process');

const ROOT = path.resolve(__dirname, '..');
const SCRIPT = path.join(ROOT, 'scripts', 'validate-integration.js');

const APPROVED_CATEGORY = JSON.parse(
  fs.readFileSync(path.join(ROOT, 'Config', 'approved_categories.json'), 'utf8')
).approved_list[0];
const APPROVED_PRODUCT = JSON.parse(
  fs.readFileSync(path.join(ROOT, 'Config', 'approved_products.json'), 'utf8')
).approved_list[0];

function makeFixture(metaOverrides, { releaseNotes } = {}) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'pdmm-validate-test-'));
  const meta = {
    name: 'Test Integration',
    description: 'A fixture integration for validator unit tests.',
    products: [APPROVED_PRODUCT],
    price: 'Free',
    categories: [APPROVED_CATEGORY],
    ...metaOverrides,
  };
  fs.writeFileSync(path.join(dir, 'integration_metadata.json'), JSON.stringify(meta, null, 2));
  if (releaseNotes) {
    const rnDir = path.join(dir, 'ReleaseNotes');
    fs.mkdirSync(rnDir);
    for (const [filename, content] of Object.entries(releaseNotes)) {
      fs.writeFileSync(path.join(rnDir, filename), content);
    }
  }
  return dir;
}

function runValidator(dir) {
  const result = spawnSync('node', [SCRIPT, dir], { encoding: 'utf8' });
  return { status: result.status, stdout: result.stdout };
}

function cleanup(dir) {
  fs.rmSync(dir, { recursive: true, force: true });
}

test('a minimal valid integration passes with 0 errors', () => {
  const dir = makeFixture({});
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /All validations passed/);
  } finally {
    cleanup(dir);
  }
});

test('missing a required field errors', () => {
  const dir = makeFixture({ name: undefined });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /Missing required field: "name"/);
  } finally {
    cleanup(dir);
  }
});

test('integration_metadata.json missing entirely errors', () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'pdmm-validate-test-'));
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /integration_metadata\.json is missing/);
  } finally {
    cleanup(dir);
  }
});

test('invalid JSON in integration_metadata.json errors', () => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'pdmm-validate-test-'));
  try {
    fs.writeFileSync(path.join(dir, 'integration_metadata.json'), '{ not valid json');
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /not valid JSON/);
  } finally {
    cleanup(dir);
  }
});

test('a category outside approved_categories.json errors', () => {
  const dir = makeFixture({ categories: ['Not A Real Category'] });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /Category "Not A Real Category" is not in approved_categories\.json/);
  } finally {
    cleanup(dir);
  }
});

test('more than one category errors', () => {
  const dir = makeFixture({ categories: [APPROVED_CATEGORY, APPROVED_CATEGORY] });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /Expected exactly one category, found 2/);
  } finally {
    cleanup(dir);
  }
});

test('a product outside approved_products.json errors', () => {
  const dir = makeFixture({ products: ['Not A Real Product'] });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /Product "Not A Real Product" is not in approved_products\.json/);
  } finally {
    cleanup(dir);
  }
});

test('a tag outside approved_tags.json only warns, does not error', () => {
  const dir = makeFixture({ tags: ['Definitely Not A Real Tag'] });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /Tag "Definitely Not A Real Tag" is not in approved_tags\.json/);
  } finally {
    cleanup(dir);
  }
});

test('legacy "platforms" field is accepted with a warning, not an error', () => {
  const dir = makeFixture({ products: undefined, platforms: [APPROVED_PRODUCT] });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /"platforms" has been renamed to "products"/);
  } finally {
    cleanup(dir);
  }
});

test('both supportUrl and supportEmail set at top level only warns', () => {
  const dir = makeFixture({ supportUrl: 'https://example.com/support', supportEmail: 'support@example.com' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /Both "supportUrl" and "supportEmail" are set at the top level/);
  } finally {
    cleanup(dir);
  }
});

test('a declared currentVersion with no matching release note errors', () => {
  const dir = makeFixture({ currentVersion: '1.0.0' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /No release note for version 1\.0\.0/);
  } finally {
    cleanup(dir);
  }
});

test('a currentVersion with a matching per-version release note file passes', () => {
  const dir = makeFixture({ currentVersion: '1.0.0' }, { releaseNotes: { '1_0_0.md': '### Version 1.0.0\n\nInitial release.\n' } });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(dir);
  }
});

test('a currentVersion satisfied by a CHANGELOG.md section passes', () => {
  const dir = makeFixture(
    { currentVersion: '2.0.0' },
    { releaseNotes: { 'CHANGELOG.md': '## Version 2.0.0\n\nSecond release.\n' } }
  );
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(dir);
  }
});

test('mixing CHANGELOG.md and per-version files for the same suffix errors', () => {
  const dir = makeFixture(
    { currentVersion: '1.0.0' },
    { releaseNotes: { 'CHANGELOG.md': '## Version 1.0.0\n', '1_0_0.md': '### Version 1.0.0\n' } }
  );
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /Both a CHANGELOG\.md and individual release-note files exist/);
  } finally {
    cleanup(dir);
  }
});

test('root-level downloadFiles alongside productVariants errors', () => {
  const dir = makeFixture({
    productVariants: [{ product: APPROVED_PRODUCT }],
    downloadFiles: ['script.ps1'],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /root-level "downloadFiles" is not allowed alongside "productVariants"/);
  } finally {
    cleanup(dir);
  }
});

test('a downloadFiles entry that does not exist on disk errors', () => {
  const dir = makeFixture({ downloadFiles: ['does-not-exist.ps1'] });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /downloadFiles lists "does-not-exist\.ps1", which does not exist/);
  } finally {
    cleanup(dir);
  }
});

// A signed PowerShell script: a few lines of code and an Authenticode signature block, joined
// with the given line ending.
function signedScript(eol) {
  return ['Write-Host "hello"', '', '# SIG # Begin signature block', '# SIG # MIIFAbCdEf', '# SIG # End signature block', '']
    .join(eol);
}

const SIGNATURE_WARNING = /has an Authenticode signature block but LF line endings/;

test('a signed .ps1 in downloadFiles with LF line endings warns, does not error', () => {
  const dir = makeFixture({ downloadFiles: ['signed.ps1'], license: 'MIT' });
  fs.writeFileSync(path.join(dir, 'signed.ps1'), signedScript('\n'));
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /\[WARN\].*signed\.ps1 has an Authenticode signature block but LF line endings/);
  } finally {
    cleanup(dir);
  }
});

test('a signed .psm1 with mixed line endings warns', () => {
  const dir = makeFixture({ downloadFiles: ['signed.psm1'], license: 'MIT' });
  fs.writeFileSync(path.join(dir, 'signed.psm1'), 'Write-Host "hello"\r\n' + signedScript('\n'));
  try {
    const { stdout } = runValidator(dir);
    assert.match(stdout, /signed\.psm1 has an Authenticode signature block/);
  } finally {
    cleanup(dir);
  }
});

test('a signed .ps1 with CRLF line endings does not warn', () => {
  const dir = makeFixture({ downloadFiles: ['signed.ps1'], license: 'MIT' });
  fs.writeFileSync(path.join(dir, 'signed.ps1'), signedScript('\r\n'));
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.doesNotMatch(stdout, SIGNATURE_WARNING);
  } finally {
    cleanup(dir);
  }
});

test('an unsigned .ps1 with LF line endings does not warn', () => {
  const dir = makeFixture({ downloadFiles: ['unsigned.ps1'], license: 'MIT' });
  fs.writeFileSync(path.join(dir, 'unsigned.ps1'), 'Write-Host "hello"\n');
  try {
    const { stdout } = runValidator(dir);
    assert.doesNotMatch(stdout, SIGNATURE_WARNING);
  } finally {
    cleanup(dir);
  }
});

test('a signed LF .ps1 that is not in downloadFiles does not warn', () => {
  const dir = makeFixture({});
  fs.writeFileSync(path.join(dir, 'signed.ps1'), signedScript('\n'));
  try {
    const { stdout } = runValidator(dir);
    assert.doesNotMatch(stdout, SIGNATURE_WARNING);
  } finally {
    cleanup(dir);
  }
});

test('a signed LF .ps1 listed by several variants warns once', () => {
  const dir = makeFixture({
    products: [APPROVED_PRODUCT],
    productVariants: [
      { product: APPROVED_PRODUCT, downloadFiles: ['signed.ps1'], license: 'MIT' },
      { product: APPROVED_PRODUCT, downloadFiles: ['signed.ps1'], license: 'MIT' },
    ],
  });
  fs.writeFileSync(path.join(dir, 'signed.ps1'), signedScript('\n'));
  try {
    const { stdout } = runValidator(dir);
    assert.equal(stdout.match(new RegExp(SIGNATURE_WARNING.source, 'g')).length, 1, stdout);
  } finally {
    cleanup(dir);
  }
});

test('a forbidden file (e.g. .env) errors', () => {
  const dir = makeFixture({});
  try {
    fs.writeFileSync(path.join(dir, '.env'), 'SECRET=1');
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /Forbidden file found: \.env/);
  } finally {
    cleanup(dir);
  }
});

test('productVariants[] product not in the root products array errors', () => {
  const dir = makeFixture({
    products: [APPROVED_PRODUCT],
    productVariants: [{ product: 'Zero Touch PKI', currentVersion: '1.0.0' }],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /productVariants product "Zero Touch PKI" is not listed in the root "products" array/);
  } finally {
    cleanup(dir);
  }
});

test('an invalid primaryCta.type errors', () => {
  const dir = makeFixture({ primaryCta: { type: 'not-a-real-type' } });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /primaryCta\.type must be one of/);
  } finally {
    cleanup(dir);
  }
});

const STLA_URL = 'https://www.paloaltonetworks.com/content/dam/pan/en_US/assets/pdf/legal/software-tool-license-agreement.pdf';

test('"license": "MIT" without licenseUrl passes', () => {
  const dir = makeFixture({ license: 'MIT' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(dir);
  }
});

test('a non-MIT license with an https licenseUrl passes', () => {
  const dir = makeFixture({ license: 'Software Tool License Agreement', licenseUrl: STLA_URL });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(dir);
  }
});

test('a non-MIT license without licenseUrl errors', () => {
  const dir = makeFixture({ license: 'Software Tool License Agreement' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /needs a "licenseUrl" pointing at its terms/);
  } finally {
    cleanup(dir);
  }
});

test('a non-https licenseUrl errors', () => {
  const dir = makeFixture({ license: 'Software Tool License Agreement', licenseUrl: 'http://example.com/terms.pdf' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /licenseUrl must use https/);
  } finally {
    cleanup(dir);
  }
});

test('licenseUrl without license errors', () => {
  const dir = makeFixture({ licenseUrl: STLA_URL });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /"licenseUrl" is set but "license" is not/);
  } finally {
    cleanup(dir);
  }
});

test('a "defaults" object errors and names its fields', () => {
  const dir = makeFixture({ defaults: { supportUrl: 'https://example.com/support' } });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /"defaults" is not supported.*\(supportUrl\)/);
  } finally {
    cleanup(dir);
  }
});

test('"listingType": "tool" passes', () => {
  const dir = makeFixture({ listingType: 'tool' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(dir);
  }
});

test('an unknown listingType errors', () => {
  const dir = makeFixture({ listingType: 'widget' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /listingType "widget" is not in approved_listing_types\.json/);
  } finally {
    cleanup(dir);
  }
});

// License placement: license/licenseUrl sit next to downloadFiles (root for single-product,
// per variant for productVariants), and the License row only shows on variants with downloads.

function makeFixtureWithFiles(metaOverrides, files) {
  const dir = makeFixture(metaOverrides);
  for (const f of files) fs.writeFileSync(path.join(dir, f), '# fixture');
  return dir;
}

const NATIVE_ONLY_RE = /"license" is set but no variant has downloadFiles/;
const ROOT_WITH_VARIANTS_RE = /root-level "license"\/"licenseUrl" alongside "productVariants"/;

test('a root license with no downloadFiles anywhere warns, does not error', () => {
  const dir = makeFixture({ license: 'MIT' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, NATIVE_ONLY_RE);
  } finally {
    cleanup(dir);
  }
});

test('a root license on a productVariants listing with no downloads warns as native-only', () => {
  const dir = makeFixture({
    license: 'MIT',
    productVariants: [{ product: APPROVED_PRODUCT }],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, NATIVE_ONLY_RE);
    assert.doesNotMatch(stdout, ROOT_WITH_VARIANTS_RE);
  } finally {
    cleanup(dir);
  }
});

test('a single-product root license with root downloadFiles passes without a license warning', () => {
  const dir = makeFixtureWithFiles({ license: 'MIT', downloadFiles: ['script.ps1'] }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.doesNotMatch(stdout, /license/i);
  } finally {
    cleanup(dir);
  }
});

test('root downloadFiles with no license still warns', () => {
  const dir = makeFixtureWithFiles({ downloadFiles: ['script.ps1'] }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /has downloadFiles but no root-level "license" field/);
  } finally {
    cleanup(dir);
  }
});

test('a root license alongside productVariants with downloads warns to move it onto the variant', () => {
  const dir = makeFixtureWithFiles({
    license: 'MIT',
    productVariants: [{ product: APPROVED_PRODUCT, downloadFiles: ['script.ps1'] }],
  }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, ROOT_WITH_VARIANTS_RE);
    assert.doesNotMatch(stdout, NATIVE_ONLY_RE);
  } finally {
    cleanup(dir);
  }
});

test('a license on the variant that has downloadFiles passes without a license warning', () => {
  const dir = makeFixtureWithFiles({
    products: ['Certificate Manager Self-Hosted', 'Certificate Manager SaaS'],
    productVariants: [
      { product: 'Certificate Manager Self-Hosted', downloadFiles: ['script.ps1'], license: 'Software Tool License Agreement', licenseUrl: STLA_URL },
      { product: 'Certificate Manager SaaS' },
    ],
  }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.doesNotMatch(stdout, /license/i);
  } finally {
    cleanup(dir);
  }
});

test('a license on a variant without downloadFiles warns', () => {
  const dir = makeFixture({
    productVariants: [{ product: APPROVED_PRODUCT, license: 'MIT' }],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /productVariants\[".*"\] sets "license" but has no downloadFiles/);
  } finally {
    cleanup(dir);
  }
});

test('a variant with downloadFiles and no license anywhere warns', () => {
  const dir = makeFixtureWithFiles({
    productVariants: [{ product: APPROVED_PRODUCT, downloadFiles: ['script.ps1'] }],
  }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /productVariants\[".*"\] has downloadFiles but no "license"/);
  } finally {
    cleanup(dir);
  }
});

test('a variant non-MIT license without licenseUrl errors', () => {
  const dir = makeFixtureWithFiles({
    productVariants: [{ product: APPROVED_PRODUCT, downloadFiles: ['script.ps1'], license: 'Software Tool License Agreement' }],
  }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /productVariants\[".*"\] license "Software Tool License Agreement" needs a "licenseUrl"/);
  } finally {
    cleanup(dir);
  }
});

test('a variant non-https licenseUrl errors', () => {
  const dir = makeFixtureWithFiles({
    productVariants: [{ product: APPROVED_PRODUCT, downloadFiles: ['script.ps1'], license: 'X', licenseUrl: 'http://example.com/t.pdf' }],
  }, ['script.ps1']);
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0);
    assert.match(stdout, /productVariants\[".*"\] licenseUrl must use https/);
  } finally {
    cleanup(dir);
  }
});

test('issuesUrl on a Community variant passes', () => {
  const dir = makeFixture({
    support: 'Supported',
    productVariants: [{ product: APPROVED_PRODUCT, support: 'Community', issuesUrl: 'https://github.com/example/repo/issues' }],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.doesNotMatch(stdout, /issuesUrl/);
  } finally {
    cleanup(dir);
  }
});

test('an invalid issuesUrl errors, root or variant', () => {
  const dir = makeFixture({
    support: 'Community',
    issuesUrl: 'not a url',
    productVariants: [{ product: APPROVED_PRODUCT, issuesUrl: 'also not a url' }],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.notEqual(status, 0, stdout);
    assert.match(stdout, /issuesUrl is not a valid URL: "not a url"/);
    assert.match(stdout, /productVariants\[".*"\]\.issuesUrl is not a valid URL/);
  } finally {
    cleanup(dir);
  }
});

test('issuesUrl on a variant that resolves to Supported only warns', () => {
  const dir = makeFixture({
    support: 'Supported',
    productVariants: [{ product: APPROVED_PRODUCT, issuesUrl: 'https://github.com/example/repo/issues' }],
  });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /issuesUrl is set but that variant's support is "Supported"/);
  } finally {
    cleanup(dir);
  }
});

test('a root issuesUrl with no Community product only warns', () => {
  const dir = makeFixture({ support: 'Supported', issuesUrl: 'https://github.com/example/repo/issues' });
  try {
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 0, stdout);
    assert.match(stdout, /issuesUrl is set at the root but no product/);
  } finally {
    cleanup(dir);
  }
});

test('--github emits ::error annotations pointing at integration_metadata.json and writes a job summary', () => {
  const dir = makeFixture({ categories: ['Not A Real Category'] });
  const summary = path.join(dir, 'summary.md');
  try {
    const result = spawnSync('node', [SCRIPT, '--github', dir], {
      encoding: 'utf8',
      env: { ...process.env, GITHUB_STEP_SUMMARY: summary },
    });
    assert.notEqual(result.status, 0);
    assert.match(result.stdout, /^::error file=[^,]*integration_metadata\.json,title=[^:]+::Category "Not A Real Category"/m);
    assert.match(fs.readFileSync(summary, 'utf8'), /1 error\(s\)/);
  } finally {
    cleanup(dir);
  }
});

// .route-aliases.json is checked only on a full run, against the route IDs the site generates
// from listing names (non-alphanumerics stripped), so these build a whole fixture Integrations/.
function makeIntegrationsFixture(aliases) {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'pdmm-aliases-test-'));
  const listing = makeFixture({ name: 'cert-manager' });
  fs.cpSync(listing, path.join(root, 'CertManager'), { recursive: true });
  cleanup(listing);
  fs.writeFileSync(path.join(root, '.route-aliases.json'), JSON.stringify(aliases, null, 2));
  return root;
}

function runFullValidator(root) {
  const result = spawnSync('node', [SCRIPT, `--integrations-dir=${root}`], { encoding: 'utf8' });
  return { status: result.status, stdout: result.stdout };
}

test('route aliases to a live route ID or the catalog index pass', () => {
  const root = makeIntegrationsFixture([
    { from: '/marketplace/OldListing', to: '/marketplace/certmanager' },
    { from: '/marketplace/RetiredListing', to: '/marketplace' },
  ]);
  try {
    const { status, stdout } = runFullValidator(root);
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(root);
  }
});

test('a route alias whose target is the directory name, not the route ID, errors with a hint', () => {
  const root = makeIntegrationsFixture([{ from: '/marketplace/OldListing', to: '/marketplace/CertManager' }]);
  try {
    const { status, stdout } = runFullValidator(root);
    assert.notEqual(status, 0);
    assert.match(stdout, /redirects "\/marketplace\/OldListing" to "\/marketplace\/CertManager", which is not a live listing route/);
    assert.match(stdout, /did you mean "\/marketplace\/certmanager"/);
  } finally {
    cleanup(root);
  }
});

test('a route alias from a live listing errors', () => {
  const root = makeIntegrationsFixture([{ from: '/marketplace/certmanager', to: '/marketplace' }]);
  try {
    const { status, stdout } = runFullValidator(root);
    assert.notEqual(status, 0);
    assert.match(stdout, /redirects "\/marketplace\/certmanager", which is still a live listing/);
  } finally {
    cleanup(root);
  }
});

test('route aliases are not checked when validating a single listing', () => {
  const root = makeIntegrationsFixture([{ from: '/marketplace/OldListing', to: '/marketplace/Missing' }]);
  try {
    const { status, stdout } = runValidator(path.join(root, 'CertManager'));
    assert.equal(status, 0, stdout);
  } finally {
    cleanup(root);
  }
});

// --- Community listings follow the MIT process -----------------------------------------------

const MIT_HEADER = '<#\n// SPDX-License-Identifier: MIT\n// License: https://github.com/PaloAltoNetworks/pan-dev-mim-marketplace/blob/main/LICENSE\n#>\n';

test('a Community script without the MIT header errors and names the file', () => {
  const dir = makeFixture({ support: 'Community', license: 'MIT', downloadFiles: ['Driver.ps1'] });
  try {
    fs.writeFileSync(path.join(dir, 'Driver.ps1'), '<#\n// Copyright (c) 2026 Example. All rights reserved.\n#>\nWrite-Output 1\n');
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 1);
    assert.match(stdout, /Driver\.ps1 has no MIT license header/);
  } finally {
    cleanup(dir);
  }
});

test('a Community script in a subfolder is checked too', () => {
  const dir = makeFixture({ support: 'Community', license: 'MIT' });
  try {
    fs.mkdirSync(path.join(dir, 'tools'));
    fs.writeFileSync(path.join(dir, 'tools', 'helper.sh'), '#!/bin/sh\necho hi\n');
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 1);
    assert.match(stdout, /tools\/helper\.sh has no MIT license header/);
  } finally {
    cleanup(dir);
  }
});

test('a Community listing with scripts needs "license": "MIT"', () => {
  const dir = makeFixture({ support: 'Community', license: 'Marketplace Terms of Use', licenseUrl: 'https://example.com/terms', downloadFiles: ['Driver.ps1'] });
  try {
    fs.writeFileSync(path.join(dir, 'Driver.ps1'), MIT_HEADER + 'Write-Output 1\n');
    const { status, stdout } = runValidator(dir);
    assert.equal(status, 1);
    assert.match(stdout, /is Community supported, so "license" must be "MIT" \(found "Marketplace Terms of Use"\)/);
  } finally {
    cleanup(dir);
  }
});

test('a Community listing with MIT headers (BOM and CRLF included) and "license": "MIT" passes', () => {
  const dir = makeFixture({ support: 'Community', license: 'MIT', downloadFiles: ['Driver.ps1', 'Mod.psm1'] });
  try {
    fs.writeFileSync(path.join(dir, 'Driver.ps1'), MIT_HEADER + 'Write-Output 1\n');
    fs.writeFileSync(path.join(dir, 'Mod.psm1'), '\uFEFF' + MIT_HEADER.replace(/\n/g, '\r\n') + 'function X {}\r\n');
    const { stdout } = runValidator(dir);
    assert.doesNotMatch(stdout, /MIT/);
  } finally {
    cleanup(dir);
  }
});

test('a Supported listing is not held to the MIT header rule', () => {
  const dir = makeFixture({ support: 'Supported', downloadFiles: ['Driver.ps1'], license: 'MIT' });
  try {
    fs.writeFileSync(path.join(dir, 'Driver.ps1'), 'Write-Output 1\n');
    const { stdout } = runValidator(dir);
    assert.doesNotMatch(stdout, /MIT license header/);
  } finally {
    cleanup(dir);
  }
});

test('a Community productVariants entry is checked even when the root is Supported', () => {
  const dir = makeFixture({
    support: 'Supported',
    productVariants: [{ product: APPROVED_PRODUCT, support: 'Community', downloadFiles: ['Driver.ps1'] }],
  });
  try {
    fs.writeFileSync(path.join(dir, 'Driver.ps1'), 'Write-Output 1\n');
    const { stdout } = runValidator(dir);
    assert.match(stdout, /Driver\.ps1 has no MIT license header/);
    assert.match(stdout, /productVariants\[".*"\] is Community supported, so "license" must be "MIT" \(found none\)/);
  } finally {
    cleanup(dir);
  }
});

test('listings named in Config/community_mit_exceptions.json are skipped', () => {
  const exceptions = JSON.parse(fs.readFileSync(path.join(ROOT, 'Config', 'community_mit_exceptions.json'), 'utf8')).exceptions;
  const folder = Object.keys(exceptions).find(k => '*' in exceptions[k]);
  const parent = fs.mkdtempSync(path.join(os.tmpdir(), 'pdmm-validate-test-'));
  const dir = path.join(parent, folder);
  fs.mkdirSync(dir);
  try {
    fs.writeFileSync(path.join(dir, 'integration_metadata.json'), JSON.stringify({
      name: 'Test Integration', description: 'A fixture integration for validator unit tests.',
      products: [APPROVED_PRODUCT], price: 'Free', categories: [APPROVED_CATEGORY],
      support: 'Community', downloadFiles: ['Driver.ps1'],
    }, null, 2));
    fs.writeFileSync(path.join(dir, 'Driver.ps1'), 'Write-Output 1\n');
    const { stdout } = runValidator(dir);
    assert.doesNotMatch(stdout, /MIT license header|must be "MIT"/);
  } finally {
    cleanup(parent);
  }
});

test('every Config/community_mit_exceptions.json entry names a real listing and file, with a reason', () => {
  const exceptions = JSON.parse(fs.readFileSync(path.join(ROOT, 'Config', 'community_mit_exceptions.json'), 'utf8')).exceptions;
  for (const [folder, entries] of Object.entries(exceptions)) {
    const dir = path.join(ROOT, 'Integrations', folder);
    assert.ok(fs.existsSync(dir), `${folder} is not an Integrations/ folder`);
    assert.equal(typeof entries, 'object', `${folder} must map "*" or file paths to reasons`);
    for (const [target, reason] of Object.entries(entries)) {
      assert.ok(typeof reason === 'string' && reason.trim(), `${folder} → ${target} needs a reason`);
      if (target !== '*') assert.ok(fs.existsSync(path.join(dir, target)), `${folder}/${target} does not exist`);
    }
  }
});
