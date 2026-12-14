# Lennie's Amazing CIDR Converter

> **Language note:** The PowerShell CLI prompts and built-in classroom exercises (`A1-D4`) are written in Dutch for Belgian IT networking classes.

A PowerShell 7 script that solves **IPv4 subnetting problems step by step**, matching how students work them out on paper: how many bits to borrow, the new CIDR prefix and decimal subnet mask, the block size, and each resulting subnet's network address, usable host range, and broadcast address.

The script covers three core subnetting methods:

- **Equal-split subnetting:** divide a network into `N` equal subnets (`-Subnets`).
- **Host-based subnetting:** size subnets to hold at least `N` usable hosts each (`-Hosts`).
- **VLSM (Variable Length Subnet Masking):** allocate subnets in descending order for a custom list of host counts (`-Vlsm`).

Every answer is calculated live by the script (no hardcoded answer tables) and verified by a built-in self-test. It is meant for students to check their own paper calculations after trying first.

## Requirements and Quick Start

Requires **PowerShell 7 (`pwsh`)** on Windows, Linux, or macOS. Tested on Linux with PowerShell 7; legacy Windows PowerShell 5.1 is untested.

Clone the repository and start the interactive menu (choose option **8 (Eigen opdracht / custom problem)** to enter your own values):

```bash
git clone https://github.com/lennertvhoy/LenniesAmazingCIDRConverter.git
cd LenniesAmazingCIDRConverter
pwsh ./labs/Lab-Subnetten.ps1
```

Or solve your own problem directly from the command line:

| Method | Example command |
| --- | --- |
| Equal split into `N` subnets | `pwsh ./labs/Lab-Subnetten.ps1 -Network 192.168.10.0/24 -Subnets 5` |
| Host-based (`N` hosts per subnet) | `pwsh ./labs/Lab-Subnetten.ps1 -Network 172.16.0.0/16 -Hosts 500` |
| VLSM (host counts per subnet) | `pwsh ./labs/Lab-Subnetten.ps1 -Network 10.1.0.0/24 -Vlsm 100,50,30,10,10` |

Helpful flags:

- `-Network` accepts either CIDR (`192.168.10.0/24`) or dotted-decimal mask syntax (`"192.168.10.0 255.255.255.0"`). Non-network host addresses (such as `192.168.10.77/24`) are automatically normalized to their network boundary with a warning.
- `-Show 1,2,9` chooses which subnet rows appear in the worksheet summary (defaults to first, second, and last).
- `-Full` prints all rows when long tables would otherwise be abbreviated.
- `-Exercise A2` runs a specific built-in lab exercise (`A1-A6` equal-split, `B1-B4` host-based, `C1-C2` VLSM, `D1-D4` review scenarios). Add `-Step` to pause after each step.
- `-Theory` prints the 6-step method, powers-of-two table, and subnet mask reference.
- `-All -NoPause` prints the complete answer key without pauses (also triggered automatically when stdin is redirected or piped).
- `-SaveTo output.txt` writes the worked solution to a text file as well as the terminal.

## Sample Output

```bash
pwsh -NoProfile -File ./labs/Lab-Subnetten.ps1 -Network 192.168.10.0/24 -Subnets 5 -NoPause
```

```text
   EIGEN OPDRACHT   GELIJK VERDELEN
  Verdeel 192.168.10.0/24 in 5 subnetten.
  ----------------------------------------------------------------------------
...
   STAP 3   Wat wordt je CIDR?
     nieuw prefix = oud prefix + geleende bits = 24 + 3 = /27
     CIDR van de subnetten ................... /27

   STAP 4   Nieuw subnetmask in decimalen
     /27: 27 enen en 5 nullen
     binair:   11111111.11111111.11111111.11100000
     decimaal: 255.255.255.224
...
  Alle blokken in deze range
  --------------------------------------------------------------------------------------
  nr     netwerk/CIDR        bruikbaar bereik                   broadcast        hosts
  --------------------------------------------------------------------------------------
  > 1    192.168.10.0/27     192.168.10.1 - 192.168.10.30       192.168.10.31    30
  > 2    192.168.10.32/27    192.168.10.33 - 192.168.10.62      192.168.10.63    30
  > 3    192.168.10.64/27    192.168.10.65 - 192.168.10.94      192.168.10.95    30
  > 4    192.168.10.96/27    192.168.10.97 - 192.168.10.126     192.168.10.127   30
  > 5    192.168.10.128/27   192.168.10.129 - 192.168.10.158    192.168.10.159   30
  6      192.168.10.160/27   192.168.10.161 - 192.168.10.190    192.168.10.191   30
  7      192.168.10.192/27   192.168.10.193 - 192.168.10.222    192.168.10.223   30
  8      192.168.10.224/27   192.168.10.225 - 192.168.10.254    192.168.10.255   30
  --------------------------------------------------------------------------------------
```

## Verification and Tests

Run the built-in self-test against the 12 core calculation exercises (`A1-A6`, `B1-B4`, `C1-C2`):

```bash
pwsh -NoProfile -File ./labs/Lab-Subnetten.ps1 -Check
```

Expected output: `12/12 oefeningen kloppen.` with exit code `0`.

Run the edge-case test suite (checks `/0`, `/24`, `/31` RFC 3021 point-to-point links, `/32` host routes, non-aligned input normalization, and invalid subdivision rejection):

```bash
pwsh -NoProfile -File ./tests/test_cidr_edges.ps1
```

## Related Teaching Material and License

- **[Hands-On Labs and Checklists in Lenny Guides](https://lennertvhoy.github.io/Lenny_Guides/teaching/hands-on-labs-and-checklists/)**: companion networking and Linux teaching checklists.
- **License:** MIT. See [LICENSE](LICENSE).
