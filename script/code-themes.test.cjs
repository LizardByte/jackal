const assert = require('node:assert/strict');
const { readdirSync, readFileSync } = require('node:fs');
const { join } = require('node:path');
const test = require('node:test');

const css = readFileSync(require.resolve('../assets/jackal/jackal.css'), 'utf8');
const directory = join(__dirname, '../_includes/jackal/code-themes');

test('later .highlight token rules can override Jackal at equal specificity', () => {
  const selectors = css.split('}').filter(rule => rule.includes('.highlight :is('))
    .map(rule => rule.split('{')[0].trim());
  for (const token of ['.kt', '.mf', '.cm']) {
    const selector = selectors.find(rule => rule.includes(token));
    assert.ok(selector?.startsWith(':where(.jackal-prose) .highlight :is('), token);
  }
});

function luminance(hex) {
  const expanded = hex.length === 3 ? Array.from(hex, digit => digit + digit).join('') : hex;
  const [red, green, blue] = expanded.match(/../gu).map(pair => {
    const value = Number.parseInt(pair, 16) / 255;
    return value <= 0.04045 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * red + 0.7152 * green + 0.0722 * blue;
}

function contrast(first, second) {
  return (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05);
}

test('Pygments rules with explicit text and background colors have readable contrast', () => {
  for (const file of readdirSync(directory, { recursive: true }).filter(name => name.endsWith('.css'))) {
    const styles = readFileSync(join(directory, file), 'utf8');
    for (const line of styles.split('\n')) {
      const text = line.match(/ color: #([\da-f]+)\b/iu);
      const background = line.match(/ background(?:-color)?: #([\da-f]+)\b/iu);
      if (text && background) {
        const ratio = contrast(luminance(text[1]), luminance(background[1]));
        assert.ok(ratio >= 4.5, `${file} has ${ratio}:1 contrast in ${line}`);
      }
    }
  }
});

test('Everforest Light line numbers inherit the code foreground', () => {
  const rules = readFileSync(join(directory, 'pygments-styles/everforest-light.css'), 'utf8').split('\n');
  for (const selector of ['td.linenos .normal', 'span.linenos']) {
    const rule = rules.find(line => line.startsWith(selector + ' {'));
    assert.ok(rule?.includes(' color: inherit;'), selector);
  }
});

test('Vim comments, headings and prompts contrast with the code block background', () => {
  const rules = readFileSync(join(directory, 'pygments/vim.css'), 'utf8').split('\n');
  const background = rules.find(line => line.startsWith('.highlight {'))?.match(/ background: #([\da-f]+)/iu);
  assert.ok(background);
  for (const token of ['c', 'ch', 'cm', 'cp', 'cpf', 'c1', 'gh', 'gp']) {
    const rule = rules.find(line => line.startsWith(`.highlight .${token} {`));
    const text = rule?.match(/ color: #([\da-f]+)/iu);
    assert.ok(text, token);
    const ratio = contrast(luminance(text[1]), luminance(background[1]));
    assert.ok(ratio >= 4.5, `${token} contrast ${ratio}`);
  }
});

for (const name of ['ayu', 'slate', 'paper', 'midnight', 'contrast-light', 'contrast-dark']) {
  test(name + ' is selectable in both modes with readable syntax colors', () => {
    const block = css.split('}').find(rule => rule.includes(`[data-code-light="${name}"]`));
    assert.ok(block?.includes(`[data-code-dark="${name}"]`));
    const colors = Object.fromEntries([...block.matchAll(/--jackal-code-(\w+): #([\da-f]{6})/gu)]
      .map(([, key, value]) => [key, luminance(value)]));
    for (const key of ['text', 'keyword', 'literal', 'comment']) {
      const ratio = contrast(colors.background, colors[key]);
      assert.ok(ratio >= (name.startsWith('contrast-') ? 7 : 4.5), key + ' contrast ' + ratio);
    }
  });
}
