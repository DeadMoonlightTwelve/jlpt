#!/usr/bin/env python3
import json
import sys
import subprocess
import os

# Force UTF-8 encoding for Windows
sys.stdout.reconfigure(encoding='utf-8')

def get_git_branch(project_dir):
    try:
        result = subprocess.run(
            "git -c core.useBuiltinFSMonitor=false rev-parse --abbrev-ref HEAD",
            shell=True,
            capture_output=True,
            text=True,
            timeout=10,
            cwd=project_dir,
            encoding='utf-8',
            errors='replace'
        )
        if result.returncode == 0:
            return result.stdout.strip()
    except:
        pass
    return None

def get_block_usage_percentage():
    """Get usage percentage from active 5-hour block."""
    try:
        result = subprocess.run(
            "ccusage blocks --active --json",
            shell=True,
            capture_output=True,
            text=True,
            timeout=10
        )
        data = json.loads(result.stdout)
        blocks = data.get('blocks', [])

        if not blocks:
            return None

        active_block = blocks[0]

        # Calculate usage percentage based on time elapsed in 5-hour block
        # Total block duration is 5 hours = 300 minutes
        projection = active_block.get('projection', {})
        if projection and 'remainingMinutes' in projection:
            remaining_minutes = projection['remainingMinutes']
            total_minutes = 300  # 5 hours
            elapsed_minutes = total_minutes - remaining_minutes
            used_percentage = (elapsed_minutes / total_minutes) * 100
            return used_percentage
    except:
        pass
    return None

def format_tokens(tokens):
    """Format token count with K/M suffix."""
    if tokens >= 1_000_000:
        return f'{tokens / 1_000_000:.1f}M'
    elif tokens >= 1_000:
        return f'{tokens / 1_000:.1f}K'
    return str(tokens)

def get_block_info():
    """Get active 5-hour block info from ccusage."""
    try:
        result = subprocess.run(
            "ccusage blocks --active --json",
            shell=True,
            capture_output=True,
            text=True,
            timeout=10
        )

        # if result.returncode == 0:
        data = json.loads(result.stdout)
        blocks = data.get('blocks', [])

        # Find the active block
        active_block = blocks[0]
        if not active_block:
            return None

        # Try projection.remainingMinutes first
        projection = active_block.get('projection', {})
        if projection and 'remainingMinutes' in projection:
            minutes = projection['remainingMinutes']
            hours = int(minutes // 60)
            mins = int(minutes % 60)
            if hours > 0:
                return f'{hours}h {mins}m'
            return f'{mins}m'
    except:
        pass
    return None

def get_battery_emoji(remaining):
    """Return battery emoji based on context usage percentage."""
    if remaining > 50:
        return '🔋'  # Full battery
    elif remaining > 10:
        return '🪫'  # Low battery
    else:
        return '⚠️'  # Warning


def main():
    # Read JSON input from stdin
    data = json.load(sys.stdin)

    # Extract information
    model_name = data.get('model', {}).get('display_name', 'Unknown')
    project_dir = data.get('workspace', {}).get('project_dir', data.get('cwd', ''))

    # Get project name
    project_name = os.path.basename(project_dir) if project_dir else 'Unknown'

    # Get git branch
    branch = get_git_branch(project_dir)
    # Debug: print to stderr
    print(f"DEBUG: project_dir={project_dir}, branch={branch}", file=sys.stderr)

    # Get usage percentage from ccusage blocks
    remaining = 100 - get_block_usage_percentage() or 0
    battery_emoji = get_battery_emoji(remaining)

    # Build status line with emojis and colors
    parts = []

    # Model with brain emoji
    parts.append(f'\033[1;36m🤖 {model_name}\033[0m')

    # Project with folder emoji
    parts.append(f'\033[1;36m📁 {project_name}\033[0m')

    # Git branch with branch emoji
    parts.append(f'\033[1;36m🌿 {branch}\033[0m')

    # Block usage with color coding
    parts.append(f'\033[1;36m{battery_emoji} {remaining:.1f}%\033[0m')

    # 5-hour block remaining time from ccusage
    block_time = get_block_info()
    if block_time:
        parts.append(f'\033[1;36m⏱️ {block_time}\033[0m')

    # Join with separator
    status_line = ' \033[1;30m|\033[0m '.join(parts)
    print(status_line)

if __name__ == '__main__':
    main()
