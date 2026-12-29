{# ******************************************************************************

          .::::                ':::'        
           ....                 ....        
    ,Oddk: ....    .OkddxOl     .....kddko  
   :...........  .;.........;   ...........'
  '...     ....  ....    ....   ....    ....
  .....   .....   ...'kk        ....    ....
  .....    ....     .....':d.   ....    ....
   ....   .....          .....  ....   .....
   ....   '....  .....   ....   ....   '... 
    ....:, ....   ....ll,...    ... .:;.... 
                                          
                                          
  '''''''''''''  ''''''''''''. .''''''''''''
  ,,,,,,,,,,,,,  ,,,,,,,,,,,,. .,,,,,,,,,,,,
  ,,,,,,,,,,,,,  ,,,,,,,,,,,,. .,,,,,,,,,,,,
  ,,,,,,,,,,,,,  ,,,,,,,,,,,,. .,,,,,,,,,,,,
  ,,,,,,,,,,,,,  ,,,,,,,,,,,,. .,,,,,,,,,,,,
  ,,,,,,,,,,,,,  ,,,,,,,,,,,,. .,,,,,,,,,,,,
      _    _        _ _                 _   
   __| |__| |__ ___(_) |_ ___  _ _  ___| |_ 
  / _` (_-< '_ \___| |  _(_-<_| ' \/ -_)  _|
  \__,_/__/_.__/   |_|\__/__(_)_||_\___|\__|
 
********************************************************************************

   dsb IT-Services GmbH
   
****************************************************************************** #}
{#
 # Copyright (C) 2026 dsb IT-Services GmbH
 # All rights reserved.
 #
 # Redistribution and use in source and binary forms, with or without
 # modification, are permitted provided that the following conditions are met:
 #
 # 1. Redistributions of source code must retain the above copyright notice,
 #    this list of conditions and the following disclaimer.
 #
 # 2. Redistributions in binary form must reproduce the above copyright
 #    notice, this list of conditions and the following disclaimer in the
 #    documentation and/or other materials provided with the distribution.
 #
 # THIS SOFTWARE IS PROVIDED ``AS IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES,
 # INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 # AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
 # AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY,
 # OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 # SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
 # INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
 # CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
 # ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
 # POSSIBILITY OF SUCH DAMAGE.
 #}

<script type="text/javascript">


    // Puffer, für HTML-Daten
    let html = '';



    // ************* XML nach HTML *********************************************


    // Wandelt einen XML-String in eine HTML-Darstellung um. Alles in einer 
    // Funktion gekapselt um Wechselwirkungen auf OPNsense und seine Themes zu
    // vermeiden.
    function renderXmlToHtml(xmlString, title) {
        const doc = new DOMParser().parseFromString(xmlString, 'text/xml');
    
        if (typeof doc.querySelector === "function") {
            const parseError = doc.querySelector("parsererror");
            if (parseError) {
                throw new Error("renderXmlToHtml: Ungültiges XML (Parser-Fehler).");
            }
        }
        if (!doc.documentElement) {
            throw new Error("renderXmlToHtml: Kein gültiges XML-Document.");
        }
    
        const docTitle = title || doc.documentElement.tagName;
    
        // HTML Escape
        function escapeHtml(str) {  
            return str
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;");
        }
    
        // Labels "schöner" darstellen
        function label(tag) {
            const spaced = tag.replace(/_/g, " ").replace(/-/g, " ");
            return spaced.charAt(0).toUpperCase() + spaced.slice(1);
        }
    
        // Erkennt Tags, die typischerweise sensible Zugangsdaten enthalten
        function isSensitiveField(tagName) {
            if(tagName == 'pwd_changed_at') return false;
            return /pass(word|phrase|wd)?|pwd|secret|bindpw/i.test(tagName);
        }
    
        // Kindelemente ermitteln
        function elementChildren(node) {
            const result = [];
            for (const child of Array.from(node.childNodes)) {
                if (child.nodeType === 1) result.push(child);
            }
            return result;
        }
    
        // HTML render
        function render(elem, level) {
            const children = elementChildren(elem);
            if (children.length === 0) return "";
    
            const tagCounts = {};
            for (const child of children) {
                tagCounts[child.tagName] = (tagCounts[child.tagName] || 0) + 1;
            }
            const tagSeen = {};
            const leafLines = [];
            const nested = [];
    
            for (const child of children) {
                const grandChildren = elementChildren(child);
                if (grandChildren.length === 0) {
                    const value = (child.textContent || "").trim();
                    const tagLabel = escapeHtml(label(child.tagName));
                    if (isSensitiveField(child.tagName)) {
                        leafLines.push(`<strong>${tagLabel}:</strong> ***`);
                    } else if (value !== "") {
                        leafLines.push(`<strong>${tagLabel}:</strong> ${escapeHtml(value)}`);
                    } else {
                        leafLines.push(`<strong>${tagLabel}:</strong> <em>(undefined)</em>`);
                    }
                } else {
                    nested.push(child);
                }
            }
        
            let out = "";
            if (leafLines.length > 0) {
                out += `<p>${leafLines.join("<br>")}</p>`;
            }
        
            for (const child of nested) {
                tagSeen[child.tagName] = (tagSeen[child.tagName] || 0) + 1;
                let heading = label(child.tagName);
                if (tagCounts[child.tagName] > 1) {
                    heading += ` ${tagSeen[child.tagName]}`;
                }
                const hLevel = Math.min(level, 6);
                const inner = render(child, level + 1);
                out += `<section class="node"><h${hLevel}>${escapeHtml(heading)}</h${hLevel}>${inner}</section>`;
            }
        
            return out;
        }

        
        // Main    
        const bodyHtml = render(doc.documentElement, 2);
    
        // Alle Selektoren sind mit "#xml2html" prefixt -> wirken nur innerhalb
        // des Divs und werden nicht von generischen Seiten-Styles (z. B. für
        // "p", "h2", ".node") überschrieben oder überschreiben diese selbst.
        const scopedStyle = `
    <style>
      #xml2html {
    all: initial;
    display: block;
    font-family: -apple-system, "Segoe UI", Arial, sans-serif;
    line-height: 1.6;
    color: #22252c;
    background: #ffffff;
    max-width: 800px;
      }
      #xml2html * { box-sizing: border-box; }
      #xml2html h1 {
    font-family: inherit;
    border-bottom: 2px solid #22252c;
    padding-bottom: 10px;
    font-size: 26px;
    margin: 0 0 20px;
      }
      #xml2html h2, #xml2html h3, #xml2html h4, #xml2html h5, #xml2html h6 {
    font-family: inherit;
    margin: 0 0 10px;
    overflow-wrap: anywhere;
    word-break: break-word;
      }
      #xml2html h2 { font-size: 18px; color: #1a4d7a; }
      #xml2html h3 { font-size: 15.5px; color: #2f7d6c; }
      #xml2html h4, #xml2html h5, #xml2html h6 { font-size: 14px; color: #a1712f; }
      #xml2html p {
    background: #f1efe9;
    padding: 10px 14px;
    border-radius: 6px;
    margin: 0 0 10px;
    font-size: 14px;
    overflow-wrap: anywhere;
    word-break: break-word;
      }
      #xml2html p:last-child { margin-bottom: 0; }
      #xml2html strong { color: #22252c; font-weight: 700; }
      #xml2html em { color: #8a8f99; font-style: normal; }
    
      #xml2html section.node {
    display: block;
    border: 1px solid #ded9cc;
    border-left: 4px solid #1a4d7a;
    border-radius: 10px;
    background: #f7f6f1;
    padding: 18px 22px;
    margin: 18px 0;
    box-shadow: 0 1px 2px rgba(20, 20, 20, 0.04);
      }
      #xml2html section.node section.node {
    border-left-color: #2f7d6c;
    background: #f0f0ec;
    padding: 15px 18px;
    margin: 14px 0;
      }
      #xml2html section.node section.node section.node {
    border-left-color: #a1712f;
    background: #ece8de;
      }
      #xml2html section.node > h2:first-child,
      #xml2html section.node > h3:first-child,
      #xml2html section.node > h4:first-child,
      #xml2html section.node > h5:first-child,
      #xml2html section.node > h6:first-child {
    margin-top: 0;
      }
    </style>`;
    
        return `${scopedStyle}\n<div id="xml2html">\n<h1>${escapeHtml(docTitle)}</h1>\n${bodyHtml}\n</div>`;
    }
    



// *************** XML Parser **************************************************


    // Listet alle Pfade in einer xml auf bis max Tiefe 
    function getElementPaths(node, parentPath = "", depth = 0, maxDepth = 3) {
        const paths = [];

        // Keine weitere Iteration beim erreichen von maxDepth
        if (depth >= maxDepth) return paths;
        
        // Zählen, wie oft ein Tag-Name unter denselben Eltern vorkommt
        const children = Array.from(node.children);
        const totalByTag = {};
        children.forEach(c => totalByTag[c.tagName] = (totalByTag[c.tagName] || 0) + 1);
        const seenByTag = {};

        // Rekursiv über Child Einträge laufen        
        for (const child of children) {
            seenByTag[child.tagName] = (seenByTag[child.tagName] || 0) + 1;
            const index = totalByTag[child.tagName] > 1 ? `[${seenByTag[child.tagName]}]` : "";
            const path = `${parentPath}/${child.tagName}${index}`;
            paths.push(path);
            paths.push(...getElementPaths(child, path, depth + 1, maxDepth));
        }

        // Fertig
        return paths;
    }



    // Entfernt aus dem XML-Dokument alles, was nicht in keepPaths steht
    // (oder ein Vorfahre eines dort stehenden Pfads ist).
    function extractPathsAsXml(xmlString, paths) {
        const parser = new DOMParser();
        const xmlDoc = parser.parseFromString(xmlString, "application/xml");
        const parserError = xmlDoc.getElementsByTagName("parsererror");
        if (parserError.length > 0) {
            throw new Error("Fehler beim Parsen des XML: " + parserError[0].textContent);
        }
        // Neues, leeres Ziel-Dokument erstellen
        const resultDoc = parser.parseFromString("<root/>", "application/xml");
        resultDoc.removeChild(resultDoc.documentElement); // leeres Doc, wir bauen komplett neu
        for (const path of paths) {
            const nodeResult = xmlDoc.evaluate(
                path,
                xmlDoc,
                null,
                XPathResult.ORDERED_NODE_SNAPSHOT_TYPE,
                null
            );
            for (let i = 0; i < nodeResult.snapshotLength; i++) {
                const matchedNode = nodeResult.snapshotItem(i);
                insertNodeAtPath(resultDoc, matchedNode, path);
            }
        }
        const serializer = new XMLSerializer();
        return serializer.serializeToString(resultDoc);
    }
    // fügt im xml-Baum an der richtigen Stelle den aktuellen Node ein
    function insertNodeAtPath(resultDoc, matchedNode, path) {
        const segments = path.split("/").filter(s => s.length > 0);
        let parent = resultDoc;
        let currentElement = null;
        for (let i = 0; i < segments.length; i++) {
            const tagName = segments[i];
            const isLast = i === segments.length - 1;
            if (parent === resultDoc) {
                // Root-Element behandeln
                if (!resultDoc.documentElement) {
                    currentElement = resultDoc.createElement(tagName);
                    resultDoc.appendChild(currentElement);
                } else {
                    currentElement = resultDoc.documentElement;
                }
                parent = currentElement;
                continue;
            }
            if (isLast) {
                // Letztes Segment: IMMER anhängen, nie ersetzen -> erlaubt Mehrfach-Elemente
                const importedNode = resultDoc.importNode(matchedNode, true);
                parent.appendChild(importedNode);
                return;
            } else {
                // Zwischensegment: bestehenden Container wiederverwenden, falls vorhanden
                let existingChild = Array.from(parent.children).find(c => c.tagName === tagName);
                if (existingChild) {
                    currentElement = existingChild;
                } else {
                    currentElement = resultDoc.createElement(tagName);
                    parent.appendChild(currentElement);
                }
                parent = currentElement;
            }
        }
    }


    // ************ PDF Generator


    // jsPdf: Logo von svg nach png umwandeln
    async function svgToPngScaled(svgElement, targetHeight) {
        return new Promise((resolve, reject) => {
            const svgUrl = svgElement.src;
    
            fetch(svgUrl)
                .then(r => r.text())
                .then(svgText => {
                    const svgBlob = new Blob([svgText], { type: 'image/svg+xml' });
                    const url = URL.createObjectURL(svgBlob);
    
                    const img = new Image();
                    img.onload = () => {
    
                        // Verhältnis berechnen
                        const ratio =  img.naturalWidth / img.naturalHeight;
    
                        // HOHE AUFLÖSUNG + 2px Rand
                        const highResHeight = 400;
                        const highResWidth = highResHeight * ratio;
    
                        const canvas = document.createElement('canvas');
                        canvas.width = highResWidth + 2;   // +2 Pixel gegen Cropping
                        canvas.height = highResHeight + 2;
    
                        const ctx = canvas.getContext('2d');
    
                        // Bild zentriert rendern
                        ctx.drawImage(img, 1, 1, highResWidth, highResHeight);
    
                        const base64 = canvas.toDataURL('image/png');
    
                        // Zielgröße berechnen
                        const targetWidth = targetHeight * ratio;
    
                        resolve({
                            base64,
                            width: targetWidth,
                            height: targetHeight
                        });
    
                        URL.revokeObjectURL(url);
                    };
                    img.onerror = reject;
                    img.src = url;
                });
        });
    }




// PDF Export (grafisch = langsam)
async function exportXml2HtmlAsPdf(event) {
  const source = document.getElementById("xml2html");
  if (!source) {
    alert("Kein Element mit der ID \"xml2html\" gefunden.");
    return;
  }
  if (!window.jspdf || !window.html2canvas) {
    alert("jsPDF/html2canvas sind nicht geladen. Bitte die entsprechenden <script>-Tags einbinden."); // "
    return;
  }


// Logo für Kopfzeile puffern
const svgElement = $('img.brand-logo')[0];
const logo = await svgToPngScaled(svgElement, 9);


  // Dateiname aus der Überschrift innerhalb von #xml2html ableiten, falls vorhanden
//  const heading = source.querySelector("h1");
//  const baseName = heading && heading.textContent.trim()
//    ? heading.textContent.trim().replace(/[^\w\-]+/g, "_")
//    : "config";
  const baseName = '{{ myHostname }}';
  

  // Falls das Element per CSS in der Höhe begrenzt ist (max-height/overflow),
  // kurz aufheben, damit der komplette Inhalt erfasst wird.
  const originalMaxHeight = source.style.maxHeight;
  const originalOverflow = source.style.overflow;
  source.style.maxHeight = "none";
  source.style.overflow = "visible";
  void source.offsetHeight; // Reflow erzwingen

  try {
    const { jsPDF } = window.jspdf;
    const doc = new jsPDF({ unit: "mm", format: "a4" });

                doc.setProperties({
                    title: 'OPNsense.Tools Config Export',
                    subject: 'Config Export ' . baseName,
                    author: 'OPNsense.Tools Config Export',
                    keywords: 'Config, OPNsense',
                    creator: 'OPNsense.Tools'
                });

    const layout = { marginLeft: 15, marginRight: 15, marginTop: 25, marginBottom: 20 };
    const pageWidthMM = doc.internal.pageSize.getWidth();
    const pageHeightMM = doc.internal.pageSize.getHeight();
    const contentWidthMM = pageWidthMM - layout.marginLeft - layout.marginRight;
    const contentHeightMM = pageHeightMM - layout.marginTop - layout.marginBottom;

    // Erlaubte Schnittstellen ermitteln: Unterkante jeder Karte (section.node)
    // und jedes Absatzes. Der Seitenumbruch darf später nur an einer dieser
    // Stellen liegen, nie mitten durch ein Element.
    const paneRect = source.getBoundingClientRect();
    const fullHeightCss = source.scrollHeight;
    const fullWidthCss = source.scrollWidth;

    const candidates = Array.from(source.querySelectorAll("section.node, p"));
    const breakPointsCss = candidates
      .map((el) => el.getBoundingClientRect().bottom - paneRect.top)
      .filter((v) => v > 0 && v < fullHeightCss);
    breakPointsCss.push(fullHeightCss);
    const uniqueBreaksCss = Array.from(new Set(breakPointsCss.map((v) => Math.round(v)))).sort((a, b) => a - b);

    // CSS-Pixel -> Millimeter, abgeleitet aus der Zielbreite auf der Seite
    const mmPerCssPx = contentWidthMM / fullWidthCss;
    const maxPageHeightCss = contentHeightMM / mmPerCssPx;

    const RENDER_SCALE = 2;
    // Sichere Obergrenze für die Canvas-Höhe pro html2canvas-Aufruf (in
    // Canvas-Pixeln, also nach Anwendung von RENDER_SCALE). Deutlich unter
    // dem Browser-Limit (Chrome/Firefox: ~32767px bzw. ~268 Mio. Pixel
    // Gesamtfläche; ältere mobile Safari-Versionen: ~16 Mio. Pixel Fläche),
    // aber groß genug, um mehrere Seiten pro Aufruf zu bündeln.
    const MAX_CHUNK_CANVAS_HEIGHT = 10000;
    const maxChunkHeightCss = MAX_CHUNK_CANVAS_HEIGHT / RENDER_SCALE;

    // 1) Alle Seitengrenzen im Voraus berechnen (reine Zahlenlogik, kein
    // Rendering) -> ergibt die Liste [ {start, end}, ... ] je Druckseite.
    const pageRanges = [];
    {
      let cursor = 0;
      while (cursor < fullHeightCss - 0.5) {
        const limit = cursor + maxPageHeightCss;
        let pageEnd = null;
        for (const bp of uniqueBreaksCss) {
          if (bp > cursor && bp <= limit) pageEnd = bp;
          if (bp > limit) break;
        }
        if (pageEnd === null) pageEnd = Math.min(limit, fullHeightCss);
        pageRanges.push({ start: cursor, end: pageEnd });
        cursor = pageEnd;
      }
    }

    // 2) Aufeinanderfolgende Seiten zu Chunks bündeln, solange die
    // Gesamthöhe des Chunks unter dem sicheren Limit bleibt. Jeder Chunk
    // wird dann in EINEM html2canvas-Aufruf gerendert statt einem pro Seite
    // -> deutlich weniger teure Rendering-Durchläufe.
    const chunks = [];
    {
      let chunkStart = 0;
      let chunkPages = [];
      for (const range of pageRanges) {
        const wouldBeHeight = range.end - chunkStart;
        if (chunkPages.length > 0 && wouldBeHeight > maxChunkHeightCss) {
          chunks.push({ start: chunkStart, end: chunkPages[chunkPages.length - 1].end, pages: chunkPages });
          chunkStart = range.start;
          chunkPages = [];
        }
        chunkPages.push(range);
      }
      if (chunkPages.length > 0) {
        chunks.push({ start: chunkStart, end: chunkPages[chunkPages.length - 1].end, pages: chunkPages });
      }
    }

    // 3) Pro Chunk einmal rendern, danach lokal (ohne erneutes Rendering)
    // in die einzelnen Druckseiten zerschneiden.
    let pageIndex = 0;
    for (const chunk of chunks) {
      const chunkHeightCss = chunk.end - chunk.start;

      const chunkCanvas = await window.html2canvas(source, {
        scale: RENDER_SCALE,
        useCORS: true,
        backgroundColor: "#ffffff",
        y: chunk.start,
        height: chunkHeightCss,
        windowHeight: fullHeightCss
      });

      const canvasScale = chunkCanvas.height / chunkHeightCss;

      for (const range of chunk.pages) {
        const sliceStartPx = (range.start - chunk.start) * canvasScale;
        const sliceHeightPx = (range.end - range.start) * canvasScale;

        if (pageIndex > 0) doc.addPage();

        let imgData;
        if (chunk.pages.length === 1) {
          // Chunk enthält nur eine Seite -> Canvas kann direkt verwendet werden
          imgData = chunkCanvas.toDataURL("image/jpeg", 0.9);
        } else {
          const pageCanvas = document.createElement("canvas");
          pageCanvas.width = chunkCanvas.width;
          pageCanvas.height = Math.round(sliceHeightPx);
          const ctx = pageCanvas.getContext("2d");
          ctx.drawImage(
            chunkCanvas,
            0, sliceStartPx, chunkCanvas.width, sliceHeightPx,
            0, 0, chunkCanvas.width, sliceHeightPx
          );
          imgData = pageCanvas.toDataURL("image/jpeg", 0.9);
        }

        const sliceHeightMM = (range.end - range.start) * mmPerCssPx;
        doc.addImage(imgData, "JPEG", layout.marginLeft, layout.marginTop, contentWidthMM, sliceHeightMM);

        pageIndex++;
      }
    }

    // Kopf- und Fußzeile auf jede Seite zeichnen
    const pageCount = doc.internal.getNumberOfPages();
    const today = new Date().toLocaleDateString("de-DE");

    for (let i = 1; i <= pageCount; i++) {
      doc.setPage(i);

      doc.setFont("helvetica", "normal");
      doc.setFontSize(9);
      doc.setTextColor(90, 90, 90);

        // Logo links
        doc.addImage(logo.base64, 'PNG', layout.marginLeft, 3, logo.width, logo.height);
        doc.text(baseName, pageWidthMM - layout.marginRight, 12, { align: "right" });


//      doc.text(baseName, layout.marginLeft, 12);
//      doc.text("Konvertiert am " + today, pageWidthMM - layout.marginRight, 12, { align: "right" });
      doc.setDrawColor(205, 205, 205);
      doc.setLineWidth(0.2);
      doc.line(layout.marginLeft, 16, pageWidthMM - layout.marginRight, 16);

      const footerLineY = pageHeightMM - layout.marginBottom + 6;
      doc.line(layout.marginLeft, footerLineY, pageWidthMM - layout.marginRight, footerLineY);
      doc.setFontSize(8.5);
      doc.setTextColor(120, 120, 120);
//      doc.text("Erstellt mit XML-zu-HTML Konverter", layout.marginLeft, footerLineY + 5);
//      doc.text(`Seite ${i} von ${pageCount}`, pageWidthMM - layout.marginRight, footerLineY + 5, { align: "right" });
      doc.text('OPNsense.Tools Export Config', layout.marginLeft, footerLineY + 5);
      doc.text(`${i} / ${pageCount}`, pageWidthMM - layout.marginRight, footerLineY + 5, { align: "right" });
    }

    doc.save(baseName + ".pdf");
  } catch (err) {
    alert("Fehler bei der PDF-Erzeugung: " + err.message);
  } finally {
    source.style.maxHeight = originalMaxHeight;
    source.style.overflow = originalOverflow;
  }
$('#progressPdf').removeClass('fa fa-spinner fa-pulse');
}




// PDF Export als Textdatei (durchsuchbar, schnell)
async function exportXml2HtmlAsTextPdf(event) {
  const rawSource = document.getElementById("xml2html");
  if (!rawSource) {
    alert("Kein Element mit der ID \"xml2html\" gefunden.");
    return;
  }

  // Falls renderXmlToHtml()-Output in einen Container mit derselben ID
  // "xml2html" eingefügt wurde, existiert die ID zweimal im DOM (einmal
  // der äußere Container, einmal das von renderXmlToHtml() selbst erzeugte
  // Div). getElementById liefert dann den äußeren, leeren Wrapper. Wir
  // suchen deshalb manuell nach einem Nachfahren mit derselben ID (bewusst
  // ohne CSS-ID-Selektor wie "#xml2html" — bei doppelten IDs verhalten sich
  // manche Browser-Engines dabei inkonsistent und finden den Nachfahren
  // nicht zuverlässig).
  const innerMatch = Array.from(rawSource.querySelectorAll("*")).find(
    (el) => el.id === "xml2html" && el !== rawSource
  );
  const source = innerMatch || rawSource;
  if (!window.jspdf) {
    alert("jsPDF ist nicht geladen. Bitte das entsprechende <script>-Tag einbinden.");
    return;
  }


// Logo für Kopfzeile puffern
const svgElement = $('img.brand-logo')[0];
const logo = await svgToPngScaled(svgElement, 9);

  try {
    const { jsPDF } = window.jspdf;
    const doc = new jsPDF({ unit: "mm", format: "a4" });

                doc.setProperties({
                    title: 'OPNsense.Tools Config Export',
                    subject: 'Config Export {{ myHostname }}',
                    author: 'OPNsense.Tools Config Export',
                    keywords: 'Config, OPNsense',
                    creator: 'OPNsense.Tools'
                });


    const layout = { marginLeft: 15, marginRight: 15, marginTop: 25, marginBottom: 20 };
    const pageWidthMM = doc.internal.pageSize.getWidth();
    const pageHeightMM = doc.internal.pageSize.getHeight();
    const contentWidthMM = pageWidthMM - layout.marginLeft - layout.marginRight;
    const bottomLimitMM = pageHeightMM - layout.marginBottom;

    const COLORS = {
      depth0: [26, 77, 122],   // Blau
      depth1: [47, 125, 108],  // Grün
      depth2: [161, 113, 47],  // Amber (ab Tiefe 2 wiederverwendet)
      label: [34, 37, 44],
      value: [50, 53, 60],
      muted: [138, 143, 153]
    };
    const colorForDepth = (d) => (d === 0 ? COLORS.depth0 : d === 1 ? COLORS.depth1 : COLORS.depth2);

    const INDENT_STEP = 4.5; // mm Einrückung je Verschachtelungstiefe
    const LINE_HEIGHT = 4.6; // mm pro Textzeile bei ~9.5pt
    const SECTION_GAP = 2.5; // mm Abstand vor/nach Abschnitten

    let cursorY = layout.marginTop;
    let pageCount = 1;

    function ensureSpace(neededMM) {
      if (cursorY + neededMM > bottomLimitMM) {
        doc.addPage();
        pageCount++;
        cursorY = layout.marginTop;
      }
    }

    // Trennt den Inhalt eines <p>-Absatzes an <br>-Elementen in einzelne
    // "Label: Wert"-Zeilen (unabhängig davon, ob der Wert in <em> steht).
    function getLines(pElement) {
      const lines = [];
      let current = [];
      for (const node of Array.from(pElement.childNodes)) {
        if (node.nodeName && node.nodeName.toLowerCase() === "br") {
          lines.push(current);
          current = [];
        } else {
          current.push(node);
        }
      }
      if (current.length) lines.push(current);
      return lines;
    }

    function parseLine(lineNodes) {
      let label = "";
      let value = "";
      for (const n of lineNodes) {
        if (n.nodeType === 1 && n.tagName.toLowerCase() === "strong") {
          label = n.textContent.replace(/:\s*$/, "").trim();
        } else {
          value += n.textContent;
        }
      }
      return { label, value: value.trim() };
    }

    function drawParagraph(pElement, depth) {
      const indent = layout.marginLeft + depth * INDENT_STEP;
      const maxWidth = contentWidthMM - depth * INDENT_STEP;

      for (const lineNodes of getLines(pElement)) {
        const { label, value } = parseLine(lineNodes);
        if (!label) continue;

        doc.setFont("helvetica", "bold");
        doc.setFontSize(9.5);
        doc.setTextColor(...COLORS.label);
        const labelText = label + ":";
        const labelWidth = doc.getTextWidth(labelText);

        doc.setFont("helvetica", "normal");
        doc.setTextColor(...COLORS.value);
        const valueMaxWidth = Math.max(maxWidth - labelWidth - 2, 20);
        const valueLines = doc.splitTextToSize(value || "", valueMaxWidth);

        ensureSpace(LINE_HEIGHT * valueLines.length);

        doc.setFont("helvetica", "bold");
        doc.setTextColor(...COLORS.label);
        doc.text(labelText, indent, cursorY);

        doc.setFont("helvetica", "normal");
        doc.setTextColor(...COLORS.value);
        valueLines.forEach((line, i) => {
          const x = i === 0 ? indent + labelWidth + 1.5 : indent + 3;
          doc.text(line, x, cursorY + i * LINE_HEIGHT);
        });

        cursorY += LINE_HEIGHT * valueLines.length;
      }
    }

    function drawHeading(headingEl, depth) {
      const indent = layout.marginLeft + depth * INDENT_STEP;
      const color = colorForDepth(depth);
      const fontSize = depth === 0 ? 13 : depth === 1 ? 11.5 : 10;
      const text = headingEl.textContent.trim();

      ensureSpace(LINE_HEIGHT + SECTION_GAP);
      cursorY += SECTION_GAP;

      // kleiner farbiger Marker als Rest der ursprünglichen Kartenoptik
      doc.setFillColor(...color);
      doc.rect(indent, cursorY - 3, 1.2, 4, "F");

      doc.setFont("helvetica", "bold");
      doc.setFontSize(fontSize);
      doc.setTextColor(...color);
      doc.text(text, indent + 3, cursorY);

      cursorY += LINE_HEIGHT * 0.9;
    }

    function processChildren(container, depth) {
      for (const child of Array.from(container.children)) {
        const tag = child.tagName.toLowerCase();
        if (tag === "p") {
          drawParagraph(child, depth);
        } else if (tag === "section" && child.classList.contains("node")) {
          const heading = child.querySelector(":scope > h1, :scope > h2, :scope > h3, :scope > h4, :scope > h5, :scope > h6");
          if (heading) drawHeading(heading, depth);

          const rest = Array.from(child.children).filter((c) => c !== heading);
          const wrapper = document.createElement("div");
          rest.forEach((c) => wrapper.appendChild(c.cloneNode(true)));
          processChildren(wrapper, depth + 1);
        }
      }
    }

  const baseName = '{{ myHostname }}';
    const heading1 = source.querySelector(":scope > h1");

    if (heading1) {
      doc.setFont("helvetica", "bold");
      doc.setFontSize(18);
      doc.setTextColor(...COLORS.label);
      doc.text(heading1.textContent.trim(), layout.marginLeft, cursorY);
      cursorY += 8;
      doc.setDrawColor(...COLORS.label);
      doc.setLineWidth(0.4);
      doc.line(layout.marginLeft, cursorY, pageWidthMM - layout.marginRight, cursorY);
      cursorY += 6;
    }

    processChildren(source, 0);

    // Kopf- und Fußzeile auf jeder Seite
    const totalPages = doc.internal.getNumberOfPages();
    const today = new Date().toLocaleDateString("de-DE");

    for (let i = 1; i <= totalPages; i++) {
      doc.setPage(i);

      doc.setFont("helvetica", "normal");
      doc.setFontSize(9);
      doc.setTextColor(...COLORS.muted);
      
        // Logo links
        doc.addImage(logo.base64, 'PNG', layout.marginLeft, 3, logo.width, logo.height);
        doc.text(baseName, pageWidthMM - layout.marginRight, 12, { align: "right" });
      
//      doc.text(baseName, layout.marginLeft, 12);
//      doc.text("Konvertiert am " + today, pageWidthMM - layout.marginRight, 12, { align: "right" });
      doc.setDrawColor(205, 205, 205);
      doc.setLineWidth(0.2);
      doc.line(layout.marginLeft, 16, pageWidthMM - layout.marginRight, 16);

      const footerLineY = pageHeightMM - layout.marginBottom + 6;
      doc.line(layout.marginLeft, footerLineY, pageWidthMM - layout.marginRight, footerLineY);
      doc.setFontSize(8.5);
      doc.text('OPNsense.Tools Export Config', layout.marginLeft, footerLineY + 5);
      doc.text(`${i} / ${totalPages}`, pageWidthMM - layout.marginRight, footerLineY + 5, { align: "right" });
    }

$('#progressPdfText').removeClass('fa fa-spinner fa-pulse');
    doc.save(baseName + ".pdf");
  } catch (err) {
    alert("Fehler bei der PDF-Erzeugung: " + err.message);
  } finally {
    if (button) {
      button.disabled = false;
      button.textContent = originalLabel;
    }
  }
}






    // ************ Alles andere ***********************************************



    // eine einfache htmlentites Funktion
    function htmlentities(str) {
        return str.replace(/[&<>"']/g, c => ({
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#39;'
        }[c]));
    }



    // onLoad
    $(function() {

        // Init
        $('#loadedConfig').text('-none, please load a config first-');
        const myHostname = '{{ myHostname }}';        
        

        // Puffer für die xml Daten sowie der HTML Darstelleung
        let xml;
        let xmlPaths;
        let xmlResult;

        // Backups laden
        ajaxGet('/api/core/backup/backups/this', {}, function(data, status){
            $('#filterType').html('');
            for(item of data.items) {
                valuestr = '<option data-content="' + item.time_iso + ' ' + item.username + '<br><small>' + htmlentities(item.description) + '</small>" value="' + item.id + '">' + item.id + '</option>';
                $('#filterType').append(valuestr);
            }
            $('.selectpicker').selectpicker('refresh');
            $('#msgBox').hide();
        });

        // XML Konfig laden
        $('#btnLoad').click(function() {
            $('#progressLoad').addClass('fa fa-spinner fa-pulse');
            xml = '';
            configfile = $('#filterType').val();
            
            // Backup xml anfordern
            $.get('/api/core/backup/download/this/' + configfile, function(data, status){
                if(data) {
                    xml = data;

                    // Erste zwei Ebenen als Pfad anfordern
                    doc = new DOMParser().parseFromString(xml, 'text/xml');
                    root = doc.documentElement;
                    xmlPaths = [`/${root.tagName}`, ...getElementPaths(root, `/${root.tagName}`)];
                    
                    // Dropdown mit Pfaden füllen
                    $('#filterPath').html('');
                    for(path of xmlPaths) {
                        // /opnsense selbst ist gleich alles - also weg mit
                        if(path == '/opnsense') continue                                
                                
                        // Einige Pfade überspringen
                        pathParts = path.split('/');            
                                            
                        // /opnsense nur bis Tiefe 4
                        if(pathParts[1] == 'opnsense' && pathParts.length > 5) continue;
                                            
                        // Falls Pfad mit ] endet, dann nur [1] als Text und dabei natürlich ohne [..]
                        // Alle weiteren Listen-Elemente werden bei else übersprungen.
                        if(path.endsWith(']')) {
                            if(!path.endsWith('[1]')) continue;
                            valuestr = '<option>' + path.slice(0, -3) + '</option>';                                                    
                        } else {
                            // Falls ein Element einer Liste: überspringen
                            if(path.match(/\[(\d+)\]/)) continue;                        
                                                  
                            // Normales Element, keine Liste                        
                            valuestr = '<option>' + path + '</option>';
                        }

                        // Bei <select> anfügen
                        $('#filterPath').append(valuestr);
                    }
                    $('.selectpicker').selectpicker('refresh');
                    $('#btnConvert').prop('disabled', false);                      
                }
                $('#progressLoad').removeClass('fa fa-spinner fa-pulse');
                $('#loadedConfig').text(configfile);
            });
        });


        // Konvert-Button gedrückt
        $('#btnConvert').click(function() {
            $('#progressConvert').addClass('fa fa-spinner fa-pulse');
            // Teilbereiche oder alles?
            filterPath = $('#filterPath').val();
            if(filterPath.length) {
                // Teilbereich ausschneiden
                xmlResult = extractPathsAsXml(xml, filterPath); 
            } else {
                // Alles nehmen        
                xmlResult = xml;
            }
            html = renderXmlToHtml(xmlResult, myHostname + ' - ' + (new Date()).toLocaleString());
            $('#xml2html').html(html);
            $('#convertbox').removeClass('hidden');
            $('#progressConvert').removeClass('fa fa-spinner fa-pulse');
        });


        // Save as XML Button
        $('#btnSaveXml').click(function() {
            if(xmlResult) {
                const beautifier = new XmlBeautify();
                const exportname = 'config-' + myHostname + '.xml'
                let output_data = beautifier.beautify(xmlResult);
                let a_tag = $('<a></a>').attr('href','data:text/xml;charset=utf8,' + encodeURIComponent(output_data))
                    .attr('download', exportname).appendTo('body');
                a_tag.ready(function() {
                    if ( window.navigator.msSaveOrOpenBlob && window.Blob ) {
                        var blob = new Blob( [ output_data ], { type: 'text/xml' } );
                        navigator.msSaveOrOpenBlob( blob, exportname );
                    } else {
                        a_tag.get(0).click();
                    }
                });
            }        
        });


        // Save as HTML Button
        $('#btnSaveHtml').click(function() {
            if(html) {
                const exportname = 'config-' + myHostname + '.html'
                let output_data = '<html><head><title>' + myHostname + '</title></head><body>' + html + '</body></html>';
                let a_tag = $('<a></a>').attr('href','data:text/html;charset=utf8,' + encodeURIComponent(output_data))
                    .attr('download', exportname).appendTo('body');
                a_tag.ready(function() {
                    if ( window.navigator.msSaveOrOpenBlob && window.Blob ) {
                        var blob = new Blob( [ output_data ], { type: 'text/html' } );
                        navigator.msSaveOrOpenBlob( blob, exportname );
                    } else {
                        a_tag.get(0).click();
                    }
                });
            }        
        });


        // Save as pdf Button
        $('#btnSavePdf').click(function() {
            if(html) {
                // Bei großen Dateien fragen
                if(html.length > 50000) {
                    dlgMessage = 'The data to be exported is extensive, so generating the PDF may take a very long time. It is recommended to create a text-based PDF instead. Do you still want to generate a graphical PDF?';
                    stdDialogConfirm('Save as PDF', dlgMessage, 'OK, I will wait.', 'No, please cancel.', function() {
                        $('#progressPdf').addClass('fa fa-spinner fa-pulse');
                        exportXml2HtmlAsPdf();                        
                    }, 'warning');
                } else {
                    // Kleine Dokumente 
                    $('#progressPdf').addClass('fa fa-spinner fa-pulse');
                    exportXml2HtmlAsPdf();
                }
            }
        });

        // Save as pdf Button - Test
        $('#btnSavePdfText').click(function() {
            if(html) {
                $('#progressPdfText').addClass('fa fa-spinner fa-pulse');
                exportXml2HtmlAsTextPdf();
            }
        });

        

    });
    
</script>

<div id="msgBox" class="alert alert-info">
    <i class="fa fa-spinner fa-pulse"></i> Init...
</div>

<div class="content-box">

    <!-- Globals Form -->
    {{ partial("layout_partials/base_form",['fields':formExport,'id':'formExport'])}}    

    <div class="alert content-box" style="display: flex; align-items: center; margin-bottom: 0;">
        <button class="btn btn-primary" id="btnLoad" type="button"><i id="progressLoad"></i> <b>{{ lang._('Load Backup') }}</b></button>
        <button class="btn btn-primary" id="btnConvert" type="button" disabled><i id="progressConvert"></i> <b>{{ lang._('Convert') }}</b></button>
    </div>

</div>
<br>
<div class="alert content-box hidden" id="convertbox">

    Please select the format in which you would like to export the configuration. Please note that the PDF text format exports faster than the graphical version.
    <br> <br>

    <button type="button" id="btnSaveXml" class="btn btn-primary"><i class="fa fa-fw fa-file-code"></i> Save as XML</button>
    <button type="button" id="btnSaveHtml" class="btn btn-primary"><i class="fa fa-fw fa-file-text"></i> Save as HTML</button>
    <button type="button" id="btnSavePdf" class="btn btn-primary"><i id="progressPdf"></i><i class="fa fa-fw fa-file-pdf"></i> Save as PDF</button>
    <button type="button" id="btnSavePdfText" class="btn btn-primary"><i id="progressPdfText"></i><i class="fa fa-fw fa-file-pdf"></i> Save as PDF (Text)</button>

    
    <br> <br>
    <div class="content-box" id="xml2html">
        Init...    
    </div>
</div>

