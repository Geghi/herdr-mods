// Re-indents JSON / JSONC by moving whitespace only: numbers, duplicate keys and comments stay as written.
export function formatJson(source, indent = "  ") {
  const text = source.replace(/\r\n/g, "\n");
  const tokens = [];
  let newline = false;
  for (const [t] of text.matchAll(/\s+|\/\/[^\n]*|\/\*[\s\S]*?\*\/|"(?:\\.|[^"\\\n])*"|[{}[\],:]|(?:(?!\/[/*])[^\s{}[\],:"])+|"/g)) {
    if (!t.trim()) { newline ||= t.includes("\n"); continue; }
    tokens.push({ t, newline, comment: t.startsWith("//") || t.startsWith("/*") });
    newline = false;
  }
  // Throws on invalid input, so a broken file is never rewritten. Trailing commas are legal JSONC.
  const code = tokens.filter(x => !x.comment).map(x => x.t);
  JSON.parse(code.filter((t, i) => !(t === "," && /^[}\]]$/.test(code[i + 1]))).join(" "));
  let out = "", depth = 0, brk = false, prev = null;
  for (const { t, newline, comment } of tokens) {
    const close = t === "}" || t === "]";
    if (close) { depth--; brk = prev !== "{" && prev !== "["; }
    if (comment && prev !== null) {
      if (!newline) { out += " " + t; brk ||= t.startsWith("//"); prev = t; continue; }
      brk = true;
    }
    if (prev?.startsWith("//") || (brk && t !== "," && t !== ":")) out += "\n" + indent.repeat(depth);
    else if (prev === ":" || prev?.startsWith("/*")) out += " ";
    out += t;
    brk = t === "{" || t === "[" || t === "," || comment;
    if (t === "{" || t === "[") depth++;
    prev = t;
  }
  return (source.startsWith("﻿") ? "﻿" : "") + out + (text.endsWith("\n") ? "\n" : "");
}

// The offset in `after` that follows the same non-blank characters as `at` does in `before`.
export function sameSpot(before, after, at) {
  let n = before.slice(0, at).replace(/\s+/g, "").length, i = 0;
  while (n > 0 && i < after.length) if (!/\s/.test(after[i++])) n--;
  return i;
}
