#!/usr/bin/env python3
"""
Simple variable substitution script for contract templates.
Reads YAML file and replaces $variable.path$ in markdown with actual values.
"""

import sys
import re
import yaml

def get_nested_value(data, path):
    """Get value from nested dictionary using dot notation."""
    keys = path.split('.')
    value = data
    for key in keys:
        if isinstance(value, dict) and key in value:
            value = value[key]
        else:
            return f"$${path}$$"  # Return unchanged if not found
    return str(value)

def substitute_variables(markdown_content, yaml_data):
    """Replace all $variable.path$ with values from YAML, including default filters."""
    # Pattern to match $variable.path$ or $variable.path | default: "value"$
    pattern = r'\$([a-zA-Z_][a-zA-Z0-9_]*(?:\.[a-zA-Z_][a-zA-Z0-9_]*)*)(?:\s*\|\s*default:\s*"([^"]*)")?\$'

    def replacer(match):
        var_path = match.group(1)
        default_value = match.group(2) if match.group(2) else None

        value = get_nested_value(yaml_data, var_path)

        # If value not found and default provided, use default
        if value.startswith('$$') and value.endswith('$$') and default_value:
            return default_value

        return value

    return re.sub(pattern, replacer, markdown_content)

def main():
    if len(sys.argv) != 3:
        print("Usage: substitute_vars.py <yaml_file> <markdown_file>", file=sys.stderr)
        sys.exit(1)

    yaml_file = sys.argv[1]
    markdown_file = sys.argv[2]

    # Load YAML data
    with open(yaml_file, 'r', encoding='utf-8') as f:
        yaml_data = yaml.safe_load(f)

    # Load markdown content
    with open(markdown_file, 'r', encoding='utf-8') as f:
        markdown_content = f.read()

    # Substitute variables
    result = substitute_variables(markdown_content, yaml_data)

    # Output to stdout
    print(result)

if __name__ == '__main__':
    main()
