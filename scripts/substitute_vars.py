#!/usr/bin/env python3
"""
Simple variable substitution script for contract templates.
Reads YAML file and replaces $variable.path$ in markdown with actual values.
Supports Korean particle (조사) filters: $name | obj$, $name | subj$, etc.
"""

import sys
import re
import yaml

# Korean particle pairs: (with jongsung, without jongsung)
PARTICLES = {
    'obj': ('을', '를'),      # 목적격: 을/를
    'subj': ('이', '가'),     # 주격: 이/가
    'topic': ('은', '는'),    # 보조사: 은/는
    'with': ('과', '와'),     # 접속: 과/와
    'dir': ('으로', '로'),    # 방향: 으로/로 (ㄹ받침 특수처리)
    'voc': ('아', '야'),      # 호격: 아/야
    'subj_be': ('이', ''),    # 서술격: 이다/다 (이/빈문자)
}

def _has_jongsung(char):
    code = ord(char) - 0xAC00
    if code < 0 or code > 11171:
        return False
    return code % 28 != 0

def _get_jongsung(char):
    code = ord(char) - 0xAC00
    if code < 0 or code > 11171:
        return -1
    return code % 28

def apply_particle(word, particle_name):
    if not word or particle_name not in PARTICLES:
        return word
    pair = PARTICLES[particle_name]
    last_char = word.rstrip()[-1]
    # 으로/로: ㄹ받침(8)이면 '로', 받침 없으면 '로', 그 외 '으로'
    if particle_name == 'dir':
        jong = _get_jongsung(last_char)
        if jong == 0 or jong == 8:  # 받침 없음 or ㄹ
            return word + pair[1]
        return word + pair[0]
    if _has_jongsung(last_char):
        return word + pair[0]
    return word + pair[1]

def format_scalar(value):
    """Render a resolved YAML value as text. Numbers (int/float, but not
    bool, which is a Python int subclass) get thousands-separator commas
    (1000000 -> "1,000,000"); everything else is just str()'d. This applies
    everywhere a $var.path$ resolves to a number, across every document
    template, since it's the shared substitution engine."""
    if isinstance(value, bool):
        return str(value)
    if isinstance(value, (int, float)):
        return f'{value:,}'
    return str(value)

def get_nested_value(data, path):
    """Get value from nested dictionary using dot notation."""
    keys = path.split('.')
    value = data
    for key in keys:
        if isinstance(value, dict) and key in value:
            value = value[key]
        else:
            return f"$${path}$$"  # Return unchanged if not found
    return format_scalar(value)

def get_raw_value(data, path):
    """Like get_nested_value, but returns the raw object (e.g. a list) instead
    of a string, or None if the path doesn't resolve."""
    keys = path.split('.')
    value = data
    for key in keys:
        if isinstance(value, dict) and key in value:
            value = value[key]
        else:
            return None
    return value

PARTICLE_NAMES = '|'.join(PARTICLES.keys())

# Matches: $var.path$, $var.path | default: "val"$, $var.path | obj$
SCALAR_PATTERN = (
    r'\$([a-zA-Z_][a-zA-Z0-9_]*(?:\.[a-zA-Z_][a-zA-Z0-9_]*)*)'
    r'(?:\s*\|\s*(?:default:\s*"([^"]*)"|(' + PARTICLE_NAMES + r')))?'
    r'\$'
)

# Matches conditional blocks: $if(project.field)$ ... [$else$ ...] $endif$
IF_PATTERN = re.compile(
    r'\$if\(([a-zA-Z_][a-zA-Z0-9_]*(?:\.[a-zA-Z_][a-zA-Z0-9_]*)*)\)\$(.*?)\$endif\$',
    re.DOTALL
)

# Matches repeat blocks: $#shareholders$ ... $/shareholders$
LOOP_PATTERN = re.compile(
    r'\$#([a-zA-Z_][a-zA-Z0-9_]*(?:\.[a-zA-Z_][a-zA-Z0-9_]*)*)\$(.*?)\$/\1\$',
    re.DOTALL
)

def substitute_scalars(markdown_content, yaml_data):
    """Replace all $variable.path$ with values from YAML, including filters.
    Runs multiple passes to resolve nested variables (e.g. YAML values that
    themselves contain $variable$ references). Does not expand loop blocks."""

    def replacer(match):
        var_path = match.group(1)
        default_value = match.group(2) if match.group(2) else None
        particle_name = match.group(3) if match.group(3) else None

        value = get_nested_value(yaml_data, var_path)

        # If value not found and default provided, use default
        if value.startswith('$$') and value.endswith('$$') and default_value:
            return default_value

        if particle_name and not (value.startswith('$$') and value.endswith('$$')):
            value = apply_particle(value, particle_name)

        return value

    # Multi-pass: keep substituting until no more changes (handles nested variables)
    result = markdown_content
    max_passes = 5
    for _ in range(max_passes):
        new_result = re.sub(SCALAR_PATTERN, replacer, result)
        if new_result == result:
            break
        result = new_result
    return result

def expand_loops(content, yaml_data):
    """Expand $#path$...$/path$ blocks by repeating the inner template once
    per item in the list at `path`, with each item's own fields addressable
    as bare $field$ variables (falling back to the outer scope for anything
    not found on the item itself, e.g. $document.date$)."""

    def replacer(match):
        path = match.group(1)
        block = match.group(2)
        items = get_raw_value(yaml_data, path)
        if not isinstance(items, list):
            return ''

        rendered = []
        for item in items:
            scope = dict(yaml_data)
            if isinstance(item, dict):
                scope.update(item)
            rendered.append(substitute_scalars(block, scope))
        return ''.join(rendered)

    return LOOP_PATTERN.sub(replacer, content)

def expand_conditionals(content, yaml_data):
    """Expand conditional blocks with optional $else$ branches.

    A path is considered present when it resolves to a non-None YAML value.
    """

    def replacer(match):
        path = match.group(1)
        value = get_raw_value(yaml_data, path)
        true_branch, separator, false_branch = match.group(2).partition('$else$')
        if value is not None:
            return true_branch
        return false_branch if separator else ''

    return IF_PATTERN.sub(replacer, content)

def substitute_variables(markdown_content, yaml_data):
    """Expand $#list$...$/list$ repeat blocks, then replace all remaining
    $variable.path$ tokens (including filters) with values from YAML."""
    content = expand_loops(markdown_content, yaml_data)
    content = expand_conditionals(content, yaml_data)
    return substitute_scalars(content, yaml_data)

def main():
    if len(sys.argv) < 3:
        print("Usage: substitute_vars.py <yaml_file> <markdown_file> [--document-id ID]", file=sys.stderr)
        sys.exit(1)

    yaml_file = sys.argv[1]
    markdown_file = sys.argv[2]

    # Parse optional --document-id
    document_id = None
    for i, arg in enumerate(sys.argv[3:], 3):
        if arg == '--document-id' and i + 1 < len(sys.argv):
            document_id = sys.argv[i + 1]
            break

    # Load YAML data
    with open(yaml_file, 'r', encoding='utf-8') as f:
        yaml_data = yaml.safe_load(f)

    # Inject document.id from filename if provided
    if document_id:
        if 'document' not in yaml_data:
            yaml_data['document'] = {}
        yaml_data['document']['id'] = document_id

    # Load markdown content
    with open(markdown_file, 'r', encoding='utf-8') as f:
        markdown_content = f.read()

    # Substitute variables
    result = substitute_variables(markdown_content, yaml_data)

    # Output to stdout
    print(result)

if __name__ == '__main__':
    main()
