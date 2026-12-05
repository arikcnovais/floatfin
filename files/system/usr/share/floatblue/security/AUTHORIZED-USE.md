# This is not a toy

Floatblue's security toolset is a working set of offensive and defensive tools.
It is not a game, a demo or a "hacker" theme. The same binaries that let you
learn how an attack works can be pointed at someone else's network, and that is
a crime in most of the world even when nothing is damaged.

## The one rule

Use these tools only on systems you own or for which you hold written
authorisation from the person responsible for them. That includes your own lab
machines, deliberately vulnerable practice targets (Metasploitable, DVWA,
HackTheBox, TryHackMe), a client engagement with a signed scope, or a capture
the flag event on the organisers' infrastructure.

Reading a scope document is part of the job: if you cannot say who authorised
the test, in writing, and which hosts and hours it covers, stop.

## What that means in practice

- Scanning a network you do not administer is not "just looking". Port scans,
  service probes, credential tests and packet capture are all detectable and
  may be illegal where you are.
- Capturing traffic on a network you do not own can expose other people's
  credentials. Even with authorisation, keep captures minimal and destroy them
  when the engagement ends.
- A C2 framework (Sliver), an adversary emulator (Caldera) or an atomic test
  can persist, delete or exfiltrate. Run them against isolated guests, never
  against a production host, and never with real data.
- Cloud tools (Stratus Red Team) bill the account they run in and can trigger
  the provider's abuse team. Use a dedicated sandbox account, read the cost
  warnings, and clean up every resource the tool creates.
- LLM red-teaming (Garak) is still testing: report what you find privately to
  the model's owner, not as a public demo.

## Defensive work has the same rule

Capturing packets, reading logs and imaging disks on a system that is not
yours requires the same authorisation. Forensic images contain personal data;
handle them as evidence and delete them according to the engagement's terms.

## Where the tools run

The lab helper (`yogurt lab`) refuses to start a tool until you confirm that
you have authorisation, keeps downloaded tools and images under your home
directory, and runs containers without extra privileges. That is a speed bump,
not a licence: the responsibility stays with you.

If you are learning, start with a local virtual machine and no network access.
`yogurt lab rules` prints this page at any time.

---

This notice is part of the Floatblue image. It is not legal advice. Local law
differs; when a test matters, get the scope reviewed by the people who own the
systems and, where needed, by a lawyer.
