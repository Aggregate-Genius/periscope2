// Runs the @screenshot tests and writes a page for comparing the new screenshots
// with the reference images: `npm run screenshots`. Arguments are passed on to Playwright.
//
// For each test app with a screenshots/ folder, it empties screenshots/current/ first,
// so no screenshot from an earlier run is left there, and afterwards writes
// screenshots/current/compare.html, which shows each reference and current image side by side
// and opens each on its own, labelled, in a new tab.

import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const e2eDir = import.meta.dirname;
const packageRoot = path.join(e2eDir, '..', '..');

const screenshotApps = fs.readdirSync(e2eDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && fs.existsSync(path.join(e2eDir, entry.name, 'screenshots')))
    .map((entry) => entry.name);

const pngFiles = (dir) => (fs.existsSync(dir) ? fs.readdirSync(dir).filter((file) => file.endsWith('.png')) : []);

const escapeHtml = (text) => text.replace(/[&<>"]/g, (char) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[char]);

// The two kinds of image, the folder each is in (relative to current/) and its label.
const kinds = {
    reference: { dir: '../reference/', label: 'Reference' },
    current:   { dir: '',              label: 'Current' },
};

// Links in the overview open the same page with #<kind>/<file> in a new tab. With a hash,
// the page shows only that image, as wide as the window, labelled with its kind and name in the page
// and the tab title, and T or the button switches between the reference and current image.
const pageScript = `
const files = JSON.parse(document.getElementById('files').textContent);
const kinds = ${JSON.stringify(kinds)};
const other = { reference: 'current', current: 'reference' };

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
    view.className = kind;
    document.getElementById('view-label').textContent = label;
    const img = document.getElementById('view-img');
    img.src = kinds[kind].dir + encodeURIComponent(file);
    img.alt = label;
    const toggle = document.getElementById('view-toggle');
    const otherKind = other[kind];
    toggle.hidden = !files[otherKind].includes(file);
    toggle.textContent = \`Show \${kinds[otherKind].label.toLowerCase()} (T)\`;
    toggle.onclick = () => { location.replace(\`#\${otherKind}/\${encodeURIComponent(file)}\`); };
}

document.addEventListener('keydown', (event) => {
    const toggle = document.getElementById('view-toggle');
    if (event.key.toLowerCase() === 't' && !document.getElementById('view').hidden && !toggle.hidden) {
        toggle.click();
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
    const rows = names.map((file) => `
<section>
  <h2>${escapeHtml(file)}</h2>
  <div class="pair">
    <figure class="reference"><figcaption>Reference</figcaption>${imageCell('reference', file, referenceFiles.includes(file))}</figure>
    <figure class="current"><figcaption>Current</figcaption>${imageCell('current', file, currentFiles.includes(file))}</figure>
  </div>
</section>`).join('\n');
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
  p.note { margin: 0 0 1.5rem; color: #555; }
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
  #view header { position: sticky; top: 0; display: flex; align-items: center; gap: 1rem; padding: 0.6rem 1rem; background: var(--kind-color); color: #fff; }
  #view-label { font-size: 1.2rem; font-weight: 600; margin: 0; font-family: ui-monospace, monospace; }
  #view header a { color: #fff; margin-left: auto; }
  #view button { font: inherit; padding: 0.2rem 0.8rem; cursor: pointer; }
  #view-img { display: block; width: 100%; height: auto; }
</style>
</head>
<body data-title="${title}">
<main id="overview">
<h1>${title}</h1>
<p class="note">Reference images from <code>screenshots/reference/</code> on the left, this run's screenshots from <code>screenshots/current/</code> on the right.
Click an image to open it on its own in a new tab, labelled with its name. There, press T to switch between the reference and current image.</p>
${rows}
</main>
<div id="view" hidden>
  <header>
    <h1 id="view-label"></h1>
    <button id="view-toggle" type="button"></button>
    <a href="#">All screenshots</a>
  </header>
  <img id="view-img" alt="">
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
    cwd:   packageRoot,
    stdio: 'inherit',
    shell: process.platform === 'win32',
});

for (const app of screenshotApps) {
    const screenshotsDir = path.join(e2eDir, app, 'screenshots');
    const currentDir     = path.join(screenshotsDir, 'current');
    const page           = path.join(currentDir, 'compare.html');
    fs.writeFileSync(page, comparePage(app, pngFiles(path.join(screenshotsDir, 'reference')), pngFiles(currentDir)));
    console.log(`\nCompare the screenshots: ${path.relative(packageRoot, page)}`);
}

process.exit(result.status ?? 1);
