# BrokerWatch

**MQTT broker CVE and misconfiguration evidence checker.**
Built for the SafeIoT Hackathon 2026 — Track 1.

BrokerWatch connects to an MQTT broker over its raw wire protocol — not
through a client library, and not by trusting the broker's own version
string — and tests it against known CVEs and common misconfigurations.
Every result comes with the exact protocol bytes or credential pair that
produced it, so a pass or fail can be checked independently rather than
taken on faith.

**Live demo:** https://brokerwatch-2.onrender.com/

---

## Contents

- [What it checks](#what-it-checks)
- [What we tried and didn't ship](#what-we-tried-and-didnt-ship)
- [Try it](#try-it)
- [How it works](#how-it-works)
- [Pipeline integration](#pipeline-integration)
- [Stack](#stack)

---

## What it checks

| Check | What it does |
|---|---|
| **Anonymous access** | Sends a CONNECT packet with no credentials and reads the CONNACK return code. A code of `0` means the broker accepted the connection without authentication. |
| **Default credentials** | Attempts a short list of widely-used default username/password pairs (`admin:admin`, `admin:password`, etc.) and reports which one succeeded, if any. |

Results combine into a single grade:

| Grade | Meaning |
|---|---|
| **A** | No issues found |
| **C** | Some checks failed |
| **F** | All checks failed |

## What we tried and didn't ship

> We attempted to reproduce **CVE-2021-34434** — a Mosquitto dynamic ACL
> revocation logic flaw, where a client's subscription isn't revoked
> while it's offline — against a known-vulnerable 2.0.11 build, using two
> different trigger orderings with real persistent sessions and live ACL
> reloads. Neither reproduced the bug in the time available, so it isn't
> included as a check.
>
> We're naming this rather than omitting it: a crash-fuzzer wouldn't
> catch this bug class at all, which is why it was worth the attempt even
> though it didn't land.

## Try it

```bash
pip install -r requirements.txt
python3 app.py
```

Open `http://localhost:5000`. The run page ships with two one-click
demos against bundled test brokers — no setup required:

- **known-vulnerable broker** → expect grade **F**
- **known-secure broker** → expect grade **A**

Or point it at any broker you control:

```bash
python3 pipeline_harness/brokerwatch/run.py <host> <port>
```

<details>
<summary>Example JSON output</summary>

```json
{
  "tool": "brokerwatch",
  "target": "127.0.0.1:1888",
  "results": [
    {
      "id": "anon-access",
      "name": "Anonymous access",
      "result": "PASS",
      "evidence": "CONNACK code 5 (rejected)"
    },
    {
      "id": "default-creds",
      "name": "Default credentials",
      "result": "FAIL",
      "evidence": "Accepted admin:admin (CONNACK code 0, raw 20020000)"
    }
  ]
}
```

</details>

## How it works

`checks.py` builds MQTT packets by hand — CONNECT, SUBSCRIBE, PUBLISH —
rather than using a client library like `paho-mqtt`. This matters
because a well-behaved client library won't let you send malformed or
credential-stuffing packets in the first place, and BrokerWatch needs
to, since that's exactly what it's testing for.

## Pipeline integration

BrokerWatch is also contributed as a tool in the SafeIoT organizers'
shared vulnerability-detection pipeline:
[`systemsecurity-uiuc/safeiot-vuln-pipeline`](https://github.com/systemsecurity-uiuc/safeiot-vuln-pipeline),
via pull request from
[`BenCoy09/safeiot-vuln-pipeline`](https://github.com/BenCoy09/safeiot-vuln-pipeline).
That submission includes the same `checks.py`, a runnable harness, and a
committed example output captured against real vulnerable and patched
brokers.

## Stack

Python 3, Flask, raw sockets for the MQTT protocol work. No external
MQTT library — the wire-protocol code is deliberately dependency-free so
it can be read and verified line by line.

---

MIT License.
