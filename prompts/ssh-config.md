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
