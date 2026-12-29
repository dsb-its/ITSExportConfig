# os-itsexportconfig

Plugin for [OPNsense](https://opnsense.org/) that exports a configuration backup of the firewall as XML, HTML or PDF. You can export the whole configuration or only selected sections, for example for documentation.

After installation, the export is available under **System → Configuration → Export**.

*[Deutsche Kurzfassung](#deutsch)*

## Usage

1. Select a configuration backup and click **Load Backup**.
2. Optionally choose the sections to export. Leave the selection empty to export everything.
3. Click **Convert** and save the result as XML, HTML, PDF or PDF (Text). The text PDF is searchable and much faster to generate.

The backup is converted in your browser. The plugin does not send it to external services.

### Exports contain sensitive data

- The **XML export is not masked**. It contains all passwords, keys and certificates of the selected sections.
- HTML and PDF only mask fields whose name contains `pass`, `pwd` or `secret`. Other sensitive values, such as private keys, pre-shared keys, OTP seeds and SNMP communities, **are exported in plain text**.

Check every export before you pass it on. Users with access to this page can download the complete configuration backups of the firewall.

## Installation

Signed, ready-to-install packages are available from our package repository. The setup guide (in German) also covers the OPNsense Business Edition:

**https://freepkg.opnsense.tools/**

Once the repository is set up, install the plugin under **System → Firmware → Plugins** or from the shell:

```sh
pkg install os-itsexportconfig
```

If the menu entry does not appear, click the OPNsense logo in the top left corner to reload the web interface.

## Removal

```sh
pkg delete os-itsexportconfig
```

## About this repository

This repository contains the source code as installed on the firewall. The `usr` folder corresponds to `/usr` on the firewall. The files used to build the package are not included.

## Reporting bugs and security issues

Please report bugs and suggestions as an issue. We handle them on a best-effort basis, without guaranteed response times.

Do not post configuration files, credentials or public IP addresses in issues.

Please do not report security vulnerabilities as an issue. Send them to [support@dsb-its.net](mailto:support@dsb-its.net) instead.

## Professional services

This plugin is developed by dsb IT-Services GmbH, Germany. We offer planning, setup, operation and training for OPNsense.

- [Contact](https://opnsense.tools/kontakt/)
- [Service and support](https://opnsense.tools/service-und-support/)
- [Training](https://opnsense.tools/schulungen/)
- [More plugins](https://opnsense.tools/produkte/)

## License

BSD-2-Clause, see [LICENSE](LICENSE).

The following unmodified libraries in `usr/local/opnsense/www/js/ITS/ITSExportConfig` are covered by the MIT license. Their license texts are stored next to them:

- [xml-beautify](https://github.com/riversun/xml-beautify) 1.2.3
- [html2canvas](https://html2canvas.hertzen.com) 1.4.1
- [jsPDF](https://github.com/parallax/jsPDF) 2.5.1

This is not an official offering of the OPNsense project. OPNsense is a trademark of Deciso B.V.

---

## Deutsch

Das Plugin exportiert eine Konfigurationssicherung der Firewall ganz oder in Teilen als XML, HTML oder PDF, zum Beispiel für die Dokumentation. Zu finden unter **System → Configuration → Export**.

**Achtung:** Der XML-Export enthält alle Zugangsdaten im Klartext. In HTML und PDF werden nur Felder maskiert, deren Name `pass`, `pwd` oder `secret` enthält. Private Schlüssel, Pre-Shared Keys und Ähnliches bleiben lesbar. Exporte vor der Weitergabe bitte prüfen.

Fertige Pakete und eine deutsche Anleitung, auch für die Business Edition, gibt es unter **https://freepkg.opnsense.tools/**.

Fehler bitte als Issue melden, gerne auch auf Deutsch. Sicherheitslücken bitte nur per E-Mail an [support@dsb-its.net](mailto:support@dsb-its.net).

Wir unterstützen bei Planung, Einrichtung, Betrieb und Schulung rund um OPNsense: [Kontakt aufnehmen](https://opnsense.tools/kontakt/).
