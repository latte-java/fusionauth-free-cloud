/*
 * Writes the theme's built stylesheet in the form the FusionAuth kickstart needs.
 *
 * The kickstart puts a file into a request with @{file}. That include drops every backslash together with the
 * character after it, which breaks the escapes in Tailwind's class names: ".fafc\:flex" arrives as ".fafcflex".
 * A backslash that is written three times arrives as one. Tested with FusionAuth 1.70.1. If a later version stops
 * dropping backslashes, the theme loses its styles again in the other direction, and this step can go.
 */
import {readFileSync, writeFileSync} from 'node:fs';

const input = 'build/theme.css';
const output = '../fusionauth/kickstart/theme/stylesheet.css';
const css = readFileSync(input, 'utf8');

// Two backslashes in a row would be a literal backslash in the CSS. How the include treats that is not known.
if (css.includes('\\\\')) {
  throw new Error(`[${input}] has two backslashes in a row, which this step cannot write for the kickstart`);
}

const header = '/* Built by `latte css` from src/main/tailwind/theme.css. Do not edit. Each backslash is written three ' +
    'times, because the include of the kickstart drops backslashes. */\n';
writeFileSync(output, header + css.replaceAll('\\', '\\\\\\'));
