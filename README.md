# Personal SSH Proxy Launcher (Windows)

A tiny, no-install, **no-admin** launcher that turns any SSH server you control into a
private encrypted **SOCKS5 proxy** on your Windows PC. It's the same userspace approach
Psiphon uses — an SSH tunnel that opens a local proxy — wrapped in a one-click launcher
with automatic reconnect.

Two small files do all the work:

| File | Purpose |
|------|---------|
| `start-proxy.bat` | Opens the SSH tunnel and keeps it alive (auto-reconnects if it drops). |
| `start-proxy-minimized.vbs` | Double-click to launch the `.bat` **minimized** to the taskbar. |

---

## How it works

When you run the launcher, it connects over SSH to your server using
`ssh -D 1080`. The `-D` flag turns that connection into a **SOCKS5 proxy listening at
`127.0.0.1:1080`** on your PC. Any app pointed at that address has its traffic tunnelled,
encrypted, through your server and out to the internet from the server's IP address.

Because it's a userspace proxy (no virtual network adapter / driver), it needs **no admin
rights and nothing to install** — Windows 10/11 already include the SSH client.

---

## Prerequisites

1. **Windows 10 or 11** (the built-in OpenSSH client is included by default).
2. **An SSH server you control** with key-based login — for example a free
   [Oracle Cloud Always Free](https://www.oracle.com/cloud/free/) VM, or any VPS.
3. **An SSH private key** on your PC (default location `%USERPROFILE%\.ssh\id_ed25519`)
   whose **public** key is in the server's `~/.ssh/authorized_keys`.

> New to SSH keys? Generate one with `ssh-keygen -t ed25519`, then add the resulting
> `id_ed25519.pub` to your server's `authorized_keys`.

---

## Configuration

Open **`start-proxy.bat`** in Notepad and edit the connection details on the `ssh` line to
match your server. The values shipped in the file are:

| Setting | Default in the file | Change to |
|---------|--------------------|-----------|
| Server IP / host | `80.225.245.117` | your server's public IP or hostname |
| Login user | `opc` | your server's SSH user (`opc` for Oracle Linux, `ubuntu` for Ubuntu, etc.) |
| Local SOCKS port | `1080` | any free local port you prefer |
| Private key path | `%USERPROFILE%\.ssh\id_ed25519` | your key's path, if different |

The full line looks like this (edit the parts in **bold**):

```bat
ssh -N -D 1080 -i "%USERPROFILE%\.ssh\id_ed25519" -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes -o StrictHostKeyChecking=accept-new opc@80.225.245.117
```

> ⚠️ **Security — never commit your private key.** Only the **public** key belongs on the
> server. Do **not** add `id_ed25519` (the file with no extension) to this repository or
> share it anywhere. If you publish this repo, note that your server IP becomes visible
> (low risk on its own, since access still requires the private key). A suggested
> `.gitignore` is included at the bottom of this README.

---

## Usage

### Start the proxy
Double-click **`start-proxy-minimized.vbs`**. A small window appears minimized in the
taskbar and the tunnel connects. Leave it minimized — that window **is** the proxy.

> If your machine blocks `.vbs` scripts, double-click **`start-proxy.bat`** instead. It
> works identically; the only difference is the window opens at normal size and you
> minimize it yourself.

The window will print `Connecting to <your server> ...` and then go quiet. **That quiet
state means it's connected** — because of the `-N` flag, a successful tunnel prints nothing
further (it does not show a login prompt). If the connection drops, it reconnects on its
own within a few seconds.

### Stop the proxy
Click the launcher window in the taskbar and **close it** (or press **Ctrl + C** inside
it). The tunnel stops immediately.

### Start automatically at login (optional)
1. Press **Win + R**, type `shell:startup`, and press **Enter**. Your personal Startup
   folder opens (no admin needed).
2. Right-click **`start-proxy-minimized.vbs`** → **Copy**.
3. In the Startup folder, right-click → **Paste shortcut** (not plain *Paste*).

To undo, delete that shortcut from the Startup folder.

---

## Routing your apps through the proxy

Starting the tunnel only *creates* the proxy at `127.0.0.1:1080`. You still have to point
your apps at it. Pick one of the two methods below.

### Option A — Windows system proxy (covers Chrome, Edge, and most apps)

This sets a **per-user** proxy (no admin) that browsers like Chrome and Edge follow.

1. Open **Settings** (Win + I) → **Network & internet** → **Proxy**.
2. Under **Manual proxy setup**, next to **Use a proxy server**, click **Set up**.
3. Turn **Use a proxy server** to **On**.
4. In **Address**, type exactly:
   ```
   socks=127.0.0.1
   ```
5. In **Port**, type:
   ```
   1080
   ```
6. Click **Save**.

> 🔑 **The `socks=` prefix is required.** If you enter just `127.0.0.1`, Windows treats it
> as an HTTP proxy and it will not work with the SOCKS tunnel. It must read
> `socks=127.0.0.1`.

> ⚠️ **On/off discipline.** While this proxy is **On**, your browsers depend on the tunnel
> being up. If you stop the tunnel but leave the proxy On, pages will fail to load. Rule of
> thumb: **tunnel on → proxy on; done → turn the proxy Off.**

**Heads-up:** SOCKS via the Windows system proxy can be inconsistent across some app/Chrome
versions and may leak DNS. If you want a rock-solid, leak-free setup, use Option B.

### Option B — Firefox (most reliable, no DNS leaks)

Firefox has its own proxy setting and handles SOCKS5 cleanly.

1. Firefox → **Settings** → search **proxy** → **Network Settings** → **Settings…**
2. Choose **Manual proxy configuration**.
3. **SOCKS Host:** `127.0.0.1`   **Port:** `1080`
4. Select **SOCKS v5**.
5. Tick **Proxy DNS when using SOCKS v5**.
6. Click **OK**.

You can keep Chrome/Edge for normal browsing and use Firefox only when you want the tunnel.

### Verify it's working

With the tunnel running and a proxy method configured, open any **"what's my IP"** page.
It should show **your server's IP and location**, not your real one. If it still shows your
real IP, see Troubleshooting.

---

## Troubleshooting

**The window just says "Connecting…" and nothing else happens.**
That's normal — with `-N`, a successful tunnel prints nothing more. Confirm it's working by
checking your IP on a "what's my IP" page.

**The window keeps looping "Disconnected. Reconnecting…".**
Most often another tunnel is already using port `1080` (e.g. a leftover PowerShell window).
Close the other one. Otherwise the server may be unreachable — check it's running and the
IP is correct.

**"Permission denied (publickey)".**
Your private key doesn't match what's on the server. Confirm the matching **public** key is
in the server's `~/.ssh/authorized_keys` and that `start-proxy.bat` points at the right
private key.

**It asks for a password.**
The key path in `start-proxy.bat` is wrong, or the key isn't being found. Fix the `-i`
path.

**Connection times out.**
Network or firewall issue. SSH (port 22) is usually open by default on cloud VMs; verify
the server is running and reachable.

**My server IP changed.**
If you stopped/recreated the server and its IP changed, edit `start-proxy.bat` and replace
the old IP with the new one. (Tip: on Oracle Cloud you can convert an *ephemeral* IP to a
*reserved* one so it never changes.)

**Browsers can't load anything even though the tunnel is off.**
You left the Windows system proxy On. Turn it Off (Settings → Network & internet → Proxy).

---

## Security notes

- This protects traffic **between your PC and your server**. Your server's provider can see
  traffic leaving their machine, exactly like any VPN — choose a provider you trust.
- It is a **personal** proxy: it does not hide that a proxy is in use and offers no
  resistance to deep-packet inspection or domain/IP blocking.
- **Never publish or commit your private key.** Only the public key goes on the server.
- If this is a **managed work computer**, routing your traffic through a personal proxy may
  violate your employer's acceptable-use policy — check before using it there.

---

## Suggested `.gitignore`

If you keep this in a Git repo, make sure keys can never be committed by accident:

```gitignore
# SSH keys — never commit these
id_ed25519
id_ed25519.*
*.pem
*.key
.ssh/
known_hosts
```

---

## License

Provided as-is, for personal use. No warranty.
