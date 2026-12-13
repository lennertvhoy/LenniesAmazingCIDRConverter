# Lennie's Amazing CIDR Converter

Een PowerShell-script dat **subnetten stap voor stap uitrekent**, zoals je het op papier
zou doen: hoeveel bits leen je, wat wordt je CIDR en subnetmask, wat is de blokgrootte,
en welke subnetten krijg je (met bruikbaar bereik en broadcast). Geschreven voor het
labo "Subnetten", maar je kan er ook **je eigen opgaven** mee laten uitwerken.

Het script rekent alles zelf uit (geen hardcoded antwoorden) en bevat een zelftest.
Bedoeld om je eigen werk na te kijken: probeer eerst zelf.

## Starten

Vereist PowerShell 7 (`pwsh`). Getest met PowerShell 7 op Linux; Windows PowerShell 5.1
is niet getest.

```bash
pwsh ./labs/Lab-Subnetten.ps1
```

Je krijgt een menu. Kies **8** om zelf een opgave in te typen.

## Je eigen opdracht ingeven

Via het menu (optie 8) of rechtstreeks met parameters:

| Soort | Voorbeeld |
|---|---|
| Gelijk verdelen: in N subnetten | `pwsh ./labs/Lab-Subnetten.ps1 -Network 192.168.10.0/24 -Subnets 5` |
| Host based: N hosts per subnet | `pwsh ./labs/Lab-Subnetten.ps1 -Network 172.16.0.0/16 -Hosts 500` |
| VLSM: lijst van hosts per subnet | `pwsh ./labs/Lab-Subnetten.ps1 -Network 10.1.0.0/24 -Vlsm 100,50,30,10,10` |

- Het netwerk mag ook met masker: `-Network "192.168.10.0 255.255.255.0"`.
- `-Show 1,2,9` kiest welke subnetnummers in het invulblad komen (anders eerste, tweede en laatste).
- Lange tabellen worden ingekort; met `-Full` zie je alle rijen.
- Een adres dat geen netwerkadres is (`192.168.10.77/24`) wordt gecorrigeerd, met een melding.

### Voorbeelduitvoer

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

## Opties

| Commando | Wat het doet |
|---|---|
| `-Exercise A2` | Een oefening van het lab (A1-A6, B1-B4, C1-C2, D1-D4) |
| `-Exercise A1 -Step` | Pauzeert na elke stap |
| `-Theory` | De methode in 6 stappen, machtentabel en maskertabel |
| `-All -NoPause` | Alles na elkaar (antwoordsleutel), zonder pauzes |
| `-SaveTo bestand.txt` | Bewaart de uitwerking ook als tekstbestand |
| `-Check` | Zelftest: rekenkern tegen de antwoorden van het lab, exitcode 0 = alles klopt |

Zonder terminal-invoer (pipe of omleiding) slaat het script het menu over en toont het
de volledige antwoordsleutel.

## Zelftest

Controleer de rekenkern tegen alle 12 lab-oefeningen:

```bash
pwsh -NoProfile -File ./labs/Lab-Subnetten.ps1 -Check
```

Verwachte uitkomst: `12/12 oefeningen kloppen.` (exitcode `0`).

## Licentie

Uitgebracht onder de MIT-licentie — zie [LICENSE](LICENSE).

## Kennisbank & vervolg

Onderdeel van de [Open Engineering Workshop](https://lennertvhoy.github.io/) — een open verzameling praktijktools, veldgidsen en interactieve labs:

- [Bouwtijdlijn 2022–2026 (Lenny Guides)](https://lennertvhoy.github.io/Lenny_Guides/interactive/timeline/) — van dit subnet-labscript uit 2023 tot de rest van de Linux-, AI- en onderwijswerkplaats
- [Lenny Guides — Praktijkhandboek](https://lennertvhoy.github.io/Lenny_Guides/) — handleidingen rond netwerken, Linux en AI-workflows
