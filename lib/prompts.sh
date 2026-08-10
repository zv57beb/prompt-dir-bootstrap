# shellcheck shell=bash

prompts_die() {
  printf 'prompts: %s\n' "$*" >&2
  exit 1
}

prompts_need_value() {
  [ "$#" -ge 2 ] || prompts_die "missing value for $1"
  [ -n "$2" ] || prompts_die "empty value for $1"
}

prompts_write_manifest() {
  dir=$1
  cat > "$dir/manifest.json" <<'JSON'
{
  "version": 1,
  "name": "prompts",
  "prompts": [
    {
      "id": "ssh-config",
      "path": "ssh-config.md",
      "tags": ["ssh", "config"],
      "description": "Draft an SSH config block for a host alias."
    }
  ]
}
JSON
}

prompts_write_ssh_prompt() {
  file=$1
  cat > "$file" <<'MD'
# SSH config prompt

Draft an SSH config block for a host alias.

Include:
- Host alias and full hostname.
- User and port.
- Identity file path.
- Keepalive settings.
- A short comment above the block.

Use this shape:

Host <alias>
  HostName <hostname>
  User <user>
  Port <port>
  IdentityFile <path>
  ServerAliveInterval 60
  ServerAliveCountMax 3

Return only the config block and one sentence explaining any non-default choice.
MD
}
