---
name: codex-vpn-proxy-recovery
title: Codex VPN Proxy Recovery Without Tun
description: Diagnose Windows Codex Desktop reconnect loops and HTTP or WebSocket timeouts with a local v2rayN or sing-box proxy and Tun disabled. Start with read-only checks.
category: engineering
audience: codex-core
tags: [codex, windows, v2rayn, sing-box, vpn, proxy, tun, websocket, troubleshooting]
status: active
score: 10.0
---

# Codex VPN proxy recovery without Tun

## Read-only diagnosis

1. Confirm the intended provider, HTTP/mixed listener address, port and owning process. `127.0.0.1:10808` is an example. A listening port alone does not identify a trusted proxy.
2. Compare the system proxy and the application's inherited HTTP_PROXY, HTTPS_PROXY, WS_PROXY, WSS_PROXY, ALL_PROXY and NO_PROXY settings. Report presence and whether values match the intended endpoint. Never print raw proxy settings, PAC URLs, tokens, request bodies or conversation logs.
3. Check HTTP and WebSocket separately. An unauthenticated HTTP 401 after a successful CONNECT can establish reachability, not application authentication. A working HTTP route can coexist with a failed WebSocket handshake. Check both HTTP(S) and WS(S) inheritance even when only WebSocket fails.
4. Use available redacted diagnostics and timestamps. Distinguish connection timeouts, direct SYN_SENT connections, routing or DNS issues from application authentication errors and upstream 5xx responses. Do not change the proxy to treat an isolated service error.

## Scoped repair

Prefer a temporary process-level comparison first. For a verified IPv4 loopback listener, preview in PowerShell from the skill directory:

```powershell
.\scripts\repair_codex_proxy.ps1 -ProxyPort 10808
```

The preview checks the listener and writes nothing. Only with authorization for persistent user-wide changes, preserve prior values and unset states in a secure location outside logs and chat, confirm listener identity and HTTP CONNECT behavior, then add `-Apply -ExpectedListenerPid <verified PID>`. If the listener changes, repeat the preview. A machine-only bypass list requires separate review. This sets HTTP_PROXY, HTTPS_PROXY, WS_PROXY and WSS_PROXY and adds local bypass entries to NO_PROXY. Use `-SetAllProxy` only for an explicitly requested fallback. Do not enable Tun, expose a listener, switch nodes or force-terminate applications.

## Verify

Running processes may retain old values. Arrange a normal restart only when work is saved and authorized. Compare fresh application diagnostics for HTTP and WebSocket (such as HTTP 101), new timeout events and an actual request when available. Report any untested step. A quiet log alone cannot establish that a new request succeeded.
