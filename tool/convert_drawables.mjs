// Converts the ANITEC Android vector drawables into SVG files for flutter_svg.
// Usage: node tool/convert_drawables.mjs <srcDrawableDir> <outDir>
import { readdirSync, readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join, basename } from 'node:path';

const [, , srcDir, outDir] = process.argv;
if (!srcDir || !outDir) {
  console.error('usage: node convert_drawables.mjs <src> <out>');
  process.exit(1);
}
mkdirSync(outDir, { recursive: true });

function attr(attrs, name) {
  const m = attrs.match(new RegExp(`android:${name}="([^"]*)"`));
  return m ? m[1] : null;
}

function escapeXml(value) {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function convert(xml) {
  const vectorAttrs = xml.match(/<vector([\s\S]*?)>/)?.[1] ?? '';
  const vw = attr(vectorAttrs, 'viewportWidth') ?? '24';
  const vh = attr(vectorAttrs, 'viewportHeight') ?? '24';
  const parts = [];
  // Preserve document order of groups and paths.
  const tokenRe = /<group([\s\S]*?)(\/>|>)|<\/group>|<path([\s\S]*?)\/>/g;
  let m;
  let depth = 0;
  while ((m = tokenRe.exec(xml)) !== null) {
    if (m[0].startsWith('<group')) {
      const a = m[1];
      const tx = attr(a, 'translateX') ?? '0';
      const ty = attr(a, 'translateY') ?? '0';
      const sx = attr(a, 'scaleX') ?? '1';
      const sy = attr(a, 'scaleY') ?? '1';
      parts.push(`<g transform="translate(${tx} ${ty}) scale(${sx} ${sy})">`);
      depth++;
    } else if (m[0] === '</group>') {
      parts.push('</g>');
      depth--;
    } else {
      const a = m[3] ?? m[1] ?? '';
      const d = attr(a, 'pathData');
      if (!d) continue;
      const fill = attr(a, 'fillColor') ?? '#00000000';
      const stroke = attr(a, 'strokeColor');
      const strokeWidth = attr(a, 'strokeWidth');
      const cap = attr(a, 'strokeLineCap');
      const join = attr(a, 'strokeLineJoin');
      const fillType = attr(a, 'fillType');
      const attrs = [`d="${escapeXml(d.replace(/,/g, ' '))}"`];
      const fillVisible = !/^#(00000000|00ffffff)$/i.test(fill);
      attrs.push(`fill="${fillVisible ? fill : 'none'}"`);
      if (fillType === 'evenOdd') attrs.push('fill-rule="evenodd"');
      if (stroke && strokeWidth) {
        attrs.push(`stroke="${stroke}"`, `stroke-width="${strokeWidth}"`);
        if (cap) attrs.push(`stroke-linecap="${cap}"`);
        if (join) attrs.push(`stroke-linejoin="${join}"`);
      }
      parts.push(`  <path ${attrs.join(' ')}/>`);
    }
  }
  while (depth-- > 0) parts.push('</g>');
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${vw} ${vh}" width="${vw}" height="${vh}">\n${parts.join('\n')}\n</svg>\n`;
}

let count = 0;
for (const file of readdirSync(srcDir)) {
  if (!file.endsWith('.xml')) continue;
  const svg = convert(readFileSync(join(srcDir, file), 'utf8'));
  writeFileSync(join(outDir, basename(file, '.xml') + '.svg'), svg);
  count++;
}
console.log(`converted ${count} drawables to ${outDir}`);
