// Runs the @screenshot tests and writes a page for comparing the new screenshots
// with the reference images: `npm run screenshots`. Arguments are passed on to Playwright.
//
// For each test app with a screenshots/ folder, it empties screenshots/current/ first,
// so no screenshot from an earlier run is left there, and afterwards writes
// screenshots/current/compare.html, which shows each current and reference image side by side
// and opens each on its own in a new tab, under Current and Reference tabs,
// with Previous and Next links to step through the screenshots.

import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const e2eDir = import.meta.dirname;
const packageRoot = path.join(e2eDir, '..', '..');

const screenshotApps = fs
    .readdirSync(e2eDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && fs.existsSync(path.join(e2eDir, entry.name, 'screenshots')))
    .map((entry) => entry.name);

const pngFiles = (dir) => (fs.existsSync(dir) ? fs.readdirSync(dir).filter((file) => file.endsWith('.png')) : []);

const escapeHtml = (text) =>
    text.replace(/[&<>"]/g, (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[char]);

// The two kinds of image, the folder each is in (relative to current/) and its label.
const kinds = {
    current: { dir: '', label: 'Current' },
    reference: { dir: '../reference/', label: 'Reference' },
};

// Links in the overview open the same page with #<kind>/<file> in a new tab. With a hash,
// the page shows only that image, as wide as the window, under Current and Reference tabs,
// with the kind and file name in the tab title. T switches to the other tab.
// Previous and Next, or the left and right arrow keys, go to the neighbouring screenshot
// in the overview's order, keeping the same tab when that image exists.
const pageScript = `
const files = JSON.parse(document.getElementById('files').textContent);
const kinds = ${JSON.stringify(kinds)};
const other = { reference: 'current', current: 'reference' };
const names = [...new Set([...files.current, ...files.reference])].sort();

function imageHash(kind, file) {
    const shownKind = files[kind].includes(file) ? kind : other[kind];
    return \`#\${shownKind}/\${encodeURIComponent(file)}\`;
}

function setStep(id, kind, file) {
    const link = document.getElementById(id);
    link.classList.toggle('disabled', !file);
    if (file) {
        link.href = imageHash(kind, file);
        link.title = file;
    } else {
        link.removeAttribute('href');
        link.removeAttribute('title');
    }
}

function showImage() {
    const [kind, ...rest] = location.hash.slice(1).split('/');
    const file = decodeURIComponent(rest.join('/'));
    const overview = document.getElementById('overview');
    const view = document.getElementById('view');
    if (!kinds[kind] || !files[kind].includes(file)) {
        overview.hidden = false;
        view.hidden = true;
        document.title = document.body.dataset.title;
        return;
    }
    const label = \`\${kinds[kind].label}: \${file}\`;
    document.title = label;
    overview.hidden = true;
    view.hidden = false;
    document.getElementById('view-name').textContent = file;
    const index = names.indexOf(file);
    document.getElementById('view-position').textContent = \`\${index + 1} of \${names.length}\`;
    setStep('view-prev', kind, names[index - 1]);
    setStep('view-next', kind, names[index + 1]);
    for (const tab of document.querySelectorAll('#view-tabs .tab')) {
        const tabKind = tab.dataset.kind;
        const present = files[tabKind].includes(file);
        const active = tabKind === kind;
        tab.classList.toggle('active', active);
        tab.classList.toggle('disabled', !present);
        tab.setAttribute('aria-selected', String(active));
        tab.textContent = present ? kinds[tabKind].label : \`\${kinds[tabKind].label} (missing)\`;
        if (present) {
            tab.href = \`#\${tabKind}/\${encodeURIComponent(file)}\`;
        } else {
            tab.removeAttribute('href');
        }
    }
    const panel = document.getElementById('view-panel');
    panel.className = kind;
    const img = document.getElementById('view-img');
    img.src = kinds[kind].dir + encodeURIComponent(file);
    img.alt = label;
}

// Switching tabs and stepping to another screenshot replace the history entry,
// so Back leaves the image rather than going through every switch.
for (const id of ['view-tabs', 'view-steps']) {
    document.getElementById(id).addEventListener('click', (event) => {
        const link = event.target.closest('a');
        if (!link) {
            return;
        }
        event.preventDefault();
        if (link.hasAttribute('href')) {
            location.replace(link.getAttribute('href'));
        }
    });
}
const keyLinks = { arrowleft: '#view-prev', arrowright: '#view-next' };
document.addEventListener('keydown', (event) => {
    if (document.getElementById('view').hidden || event.altKey || event.ctrlKey || event.metaKey) {
        return;
    }
    const key = event.key.toLowerCase();
    if (key === 't') {
        const kind = location.hash.slice(1).split('/')[0];
        document.querySelector(\`#view-tabs .tab[data-kind="\${other[kind]}"]\`)?.click();
    } else if (keyLinks[key]) {
        event.preventDefault();
        document.querySelector(keyLinks[key]).click();
    }
});
window.addEventListener('hashchange', showImage);
showImage();
`;

function imageCell(kind, file, present) {
    const { dir, label } = kinds[kind];
    if (!present) {
        return `<div class="missing">No ${label.toLowerCase()} image</div>`;
    }
    const name = escapeHtml(file);
    return `<a href="#${kind}/${encodeURIComponent(file)}" target="_blank" title="Open ${label.toLowerCase()} image on its own"><img src="${dir}${encodeURIComponent(file)}" alt="${label}: ${name}"></a>`;
}

function comparePage(app, referenceFiles, currentFiles) {
    const names = [...new Set([...referenceFiles, ...currentFiles])].sort();
    const rows = names
        .map(
            (file) => `
<section>
  <h2>${escapeHtml(file)}</h2>
  <div class="pair">
    <figure class="current"><figcaption>Current</figcaption>${imageCell('current', file, currentFiles.includes(file))}</figure>
    <figure class="reference"><figcaption>Reference</figcaption>${imageCell('reference', file, referenceFiles.includes(file))}</figure>
  </div>
</section>`,
        )
        .join('\n');
    const title = `Screenshot review: ${escapeHtml(app)}`;
    // < is escaped so a file name can't end the script element.
    const files = JSON.stringify({ reference: referenceFiles, current: currentFiles }).replace(/</g, '\\u003c');

    return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>${title}</title>
<style>
  body { font-family: system-ui, sans-serif; margin: 0; color: #222; }
  #overview { margin: 1.5rem; }
  h1 { font-size: 1.4rem; margin: 0 0 0.25rem; }
  p.note { margin: 0 0 0.5rem; color: #555; }
  p.note:last-of-type { margin-bottom: 1.5rem; }
  p.note strong { color: #222; }
  section { margin-bottom: 2.5rem; }
  h2 { font-size: 1.1rem; font-family: ui-monospace, monospace; }
  .pair { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; }
  figure { margin: 0; }
  figcaption { font-weight: 600; margin-bottom: 0.25rem; }
  .reference { --kind-color: #1f5fa8; }
  .current { --kind-color: #b35900; }
  figcaption { color: var(--kind-color); }
  #overview img { width: 100%; border: 2px solid var(--kind-color); display: block; box-sizing: border-box; }
  .missing { border: 2px dashed #c33; color: #c33; padding: 2rem; text-align: center; }
  #view header { position: sticky; top: 0; z-index: 1; background: #fff; padding: 0.6rem 1rem 0; border-bottom: 1px solid #bbb; }
  #view .title-row { display: flex; align-items: baseline; gap: 1rem; margin-bottom: 0.5rem; }
  #view-name { font-size: 1.2rem; font-weight: 600; margin: 0; font-family: ui-monospace, monospace; }
  #view-steps { margin-left: auto; display: flex; align-items: baseline; gap: 0.75rem; }
  #view-steps a { color: #1f5fa8; text-decoration: none; cursor: pointer; }
  #view-steps a:hover:not(.disabled) { text-decoration: underline; }
  #view-steps a.disabled { color: #999; cursor: default; }
  #view-position { color: #555; font-variant-numeric: tabular-nums; }
  #view .title-row > a { margin-left: 1.5rem; }
  #view-tabs { display: flex; gap: 0.25rem; margin-bottom: -1px; }
  #view-tabs .tab { padding: 0.4rem 1.2rem; border: 1px solid transparent; border-bottom: none; border-radius: 0.3rem 0.3rem 0 0; color: #1f5fa8; text-decoration: none; cursor: pointer; }
  #view-tabs .tab:hover:not(.active, .disabled) { border-color: #ddd; background: #f4f4f4; }
  #view-tabs .tab.active { color: #222; font-weight: 600; background: #fff; border-color: #bbb; border-top: 3px solid var(--kind-color); cursor: default; }
  #view-tabs .tab.disabled { color: #999; cursor: default; }
  #view-img { display: block; width: 100%; height: auto; }
</style>
</head>
<body data-title="${title}">
<main id="overview">
<h1>${title}</h1>
<p class="note">This run's screenshots from <code>screenshots/current/</code> on the left, reference images from <code>screenshots/reference/</code> on the right.</p>
<p class="note"><strong>Click an image</strong> to open it on its own in a new tab, with Current and Reference tabs to switch between the two. T also switches. Previous and Next, or the left and right arrow keys, go to the other screenshots.</p>
${rows}
</main>
<div id="view" hidden>
  <header>
    <div class="title-row">
      <h1 id="view-name"></h1>
      <nav id="view-steps" aria-label="Other screenshots">
        <a id="view-prev">&lsaquo; Previous</a>
        <span id="view-position"></span>
        <a id="view-next">Next &rsaquo;</a>
      </nav>
      <a href="#">All screenshots</a>
    </div>
    <nav id="view-tabs" role="tablist">
      <a class="tab current" role="tab" data-kind="current">Current</a>
      <a class="tab reference" role="tab" data-kind="reference">Reference</a>
    </nav>
  </header>
  <div id="view-panel" role="tabpanel"><img id="view-img" alt=""></div>
</div>
<script type="application/json" id="files">${files}</script>
<script>${pageScript}</script>
</body>
</html>
`;
}

for (const app of screenshotApps) {
    const currentDir = path.join(e2eDir, app, 'screenshots', 'current');
    fs.rmSync(currentDir, { recursive: true, force: true });
    fs.mkdirSync(currentDir, { recursive: true });
}

const result = spawnSync('npx', ['playwright', 'test', '--grep', '@screenshot', ...process.argv.slice(2)], {
    cwd: packageRoot,
    stdio: 'inherit',
    shell: process.platform === 'win32',
});

for (const app of screenshotApps) {
    const screenshotsDir = path.join(e2eDir, app, 'screenshots');
    const currentDir = path.join(screenshotsDir, 'current');
    const page = path.join(currentDir, 'compare.html');
    fs.writeFileSync(page, comparePage(app, pngFiles(path.join(screenshotsDir, 'reference')), pngFiles(currentDir)));
    console.log(`\nCompare the screenshots: ${path.relative(packageRoot, page)}`);
}

process.exit(result.status ?? 1);
