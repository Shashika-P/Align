#!/usr/bin/env python3
"""A cheap structural check for Dart sources.

There is no Dart toolchain in the environment this app is written in, so this
stands in for the first half of `flutter analyze`: it strips strings and
comments, then checks that every bracket closes, and flags a few mistakes that
are easy to make in a text editor and expensive to find on a device.

It is not a parser and it does not pretend to be one. It catches the class of
error that comes from hand-editing nested widget trees, which is the class of
error that actually happens here.
"""
import re, sys, pathlib

def strip(src):
    out, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c == '/' and i + 1 < n and src[i+1] == '/':
            while i < n and src[i] != '\n':
                i += 1
        elif c == '/' and i + 1 < n and src[i+1] == '*':
            i += 2
            while i + 1 < n and not (src[i] == '*' and src[i+1] == '/'):
                i += 1
            i += 2
        elif c in '"\'':
            # r'...' and '''...''' both reduce to: skip to the matching quote,
            # honouring backslash escapes unless the literal is raw.
            raw = i > 0 and src[i-1] == 'r'
            triple = src[i:i+3] in ('"""', "'''")
            q = src[i:i+3] if triple else c
            i += len(q)
            while i < n:
                if not raw and src[i] == '\\':
                    i += 2
                    continue
                if src[i:i+len(q)] == q:
                    i += len(q)
                    break
                i += 1
            out.append('""')
        else:
            out.append(c)
            i += 1
    return ''.join(out)

PAIRS = {')': '(', ']': '[', '}': '{'}

def check(path):
    src = path.read_text()
    code = strip(src)
    stack, problems = [], []
    line = 1
    for ch in code:
        if ch == '\n':
            line += 1
        elif ch in '([{':
            stack.append((ch, line))
        elif ch in ')]}':
            if not stack:
                problems.append(f'line {line}: stray {ch}')
                break
            open_ch, open_line = stack.pop()
            if open_ch != PAIRS[ch]:
                problems.append(
                    f'line {line}: {ch} closes {open_ch} opened on line {open_line}')
                break
    if stack and not problems:
        ch, ln = stack[-1]
        problems.append(f'unclosed {ch} from line {ln}')

    # Duplicate named arguments in one call. Easy to introduce by patching a
    # widget twice, invisible on inspection, and a hard compile error.
    depth_stack = []
    seen = []
    line = 1
    i = 0
    while i < len(code):
        ch = code[i]
        if ch == '\n':
            line += 1
        elif ch in '([{':
            depth_stack.append(ch)
            seen.append({})
        elif ch in ')]}':
            if depth_stack:
                depth_stack.pop()
                seen.pop()
        elif ch.isalpha() or ch == '_':
            j = i
            while j < len(code) and (code[j].isalnum() or code[j] == '_'):
                j += 1
            word = code[i:j]
            k = j
            while k < len(code) and code[k] in ' \t':
                k += 1
            # `name:` at the top level of a call, not `case x:` or a ternary.
            # Exclude ternaries (`x == null ? null : y`) and keywords, both of
            # which put a bare word immediately before a colon.
            prev = code[:i].rstrip()
            ternary = prev.endswith('?')
            reserved = word in (
                'case', 'default', 'assert', 'null', 'true', 'false',
                'this', 'super', 'return', 'else',
            )
            if (k < len(code) and code[k] == ':' and code[k:k+2] != '::'
                    and not ternary and not reserved
                    and seen and depth_stack and depth_stack[-1] == '('):
                if word in seen[-1]:
                    problems.append(
                        f'line {line}: named argument "{word}" given twice '
                        f'(also line {seen[-1][word]})')
                else:
                    seen[-1][word] = line
            i = j
            continue
        i += 1

    # Cheap correctness smells worth failing on.
    if re.search(r'\bwithOpacity\(', code):
        problems.append('withOpacity is deprecated; use withValues(alpha:)')
    for m in re.finditer(r'\.\.shader\s*=[^;]*?\.\.color\s*=', code, re.S):
        problems.append('a Paint colour after a shader is ignored')
    return problems

def main():
    root = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'lib')
    bad = 0
    files = sorted(root.rglob('*.dart'))
    for f in files:
        problems = check(f)
        for p in problems:
            print(f'FAIL {f}: {p}')
            bad += 1
    print(f'\n{len(files)} files checked, {bad} problems')
    return 1 if bad else 0

if __name__ == '__main__':
    sys.exit(main())
