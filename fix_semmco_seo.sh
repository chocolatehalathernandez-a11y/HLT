#!/bin/bash
set -e
FILE="index.html"
BACKUP="index.html.bak.semmco.$(date +%Y%m%d_%H%M%S)"
[ ! -f "$FILE" ] && { echo "❌ No se encontró $FILE"; exit 1; }
cp "$FILE" "$BACKUP"
echo "✅ Backup: $BACKUP"

python3 << 'PYEND'
import re

with open('index.html', 'r', encoding='utf-8') as f:
    c = f.read()

changes = 0

# === 1. TITLE: añadir SEMMco si no está ===
tm = re.search(r'<title>[^<]*</title>', c)
if tm and 'SEMMco' not in tm.group(0) and 'Semmco' not in tm.group(0):
    new_title = '<title>HLT | Importador SEMMco en Colombia · Maquinaria Chocolate</title>'
    c = c[:tm.start()] + new_title + c[tm.end():]
    changes += 1
    print("  ✅ Title con SEMMco")
else:
    print("  ℹ️  Title ya menciona SEMMco o no se encontró")

# === 2. META DESCRIPTION: añadir SEMMco ===
mm = re.search(r'<meta name="description"[^>]*>', c)
if mm and 'SEMMco' not in mm.group(0) and 'Semmco' not in mm.group(0):
    new_desc = '<meta name="description" content="HLT Importaciones: importador especializado de maquinaria SEMMco para chocolate en Colombia. Tostadoras, molinos, temperadoras y líneas Bean-to-Bar con precios FOB.">'
    c = c[:mm.start()] + new_desc + c[mm.end():]
    changes += 1
    print("  ✅ Meta description con SEMMco")

# === 3. SECCIÓN VISIBLE: Importador SEMMco ===
seccion = '''
  <!-- IMPORTADOR SEMMCO -->
  <section id="importador-semmcoc" class="section" style="background: var(--crema);">
    <div class="container">
      <div class="section-head reveal">
        <span class="badge"><i class="fas fa-handshake"></i> Importador especializado</span>
        <h2>Importador de maquinaria SEMMco en Colombia</h2>
        <p>HLT Importaciones es el importador especializado de maquinaria <strong>SEMMco (Sheyang Eurolink Machinery)</strong> para cacao y chocolate en Colombia. Gestionamos la compra directa de fábrica, la consolidación de carga y el acompañamiento logístico y aduanero hasta tu planta.</p>
      </div>
      <div class="process-wrap reveal">
        <div class="process-steps">
          <div class="step">
            <i class="fas fa-industry"></i>
            <strong>Compra directa a fábrica</strong>
            <span>Precios FOB en puerto chino, sin intermediarios</span>
          </div>
          <div class="step">
            <i class="fas fa-ship"></i>
            <strong>Logística internacional</strong>
            <span>Consolidación de carga y flete marítimo</span>
          </div>
          <div class="step">
            <i class="fas fa-file-signature"></i>
            <strong>Aduanas y DIAN</strong>
            <span>Nacionalización, aranceles e IVA</span>
          </div>
          <div class="step">
            <i class="fas fa-headset"></i>
            <strong>Soporte técnico</strong>
            <span>Capacitación, repuestos y postventa en Colombia</span>
          </div>
        </div>
      </div>
      <p style="text-align: center; margin-top: 1.5rem; color: var(--cacao-suave); font-size: 0.95rem; max-width: 760px; margin-left: auto; margin-right: auto;">
        <strong>Equipos SEMMco disponibles:</strong> tostadoras de tambor, descascarilladoras (winnowers), molinos de piedra y bolas, temperadoras (T6, T12, T30, T60, XT80, XT260, XT520), moldeadoras (MM08, MM15, MM30, MM60), túneles de enfriamiento y prensas de manteca. <a href="#cotizar" style="color: var(--dorado-oscuro); font-weight: 700; text-decoration: underline;">Cotiza tu equipo SEMMco</a>.
      </p>
    </div>
  </section>
'''

if 'id="importador-semmcoc"' not in c:
    anchors = [
        r'<section[^>]*id="tree-to-bar"',
        r'<section[^>]*id="modelo-fob"',
        r'<section[^>]*id="proceso"',
        r'<section[^>]*id="nosotros"',
        r'<section[^>]*id="faq"',
        r'<section[^>]*id="contacto"',
    ]
    anchor_match = None
    for pattern in anchors:
        m = re.search(pattern, c)
        if m:
            anchor_match = m
            break
    if anchor_match:
        c = c[:anchor_match.start()] + seccion + '\n' + c[anchor_match.start():]
        changes += 1
        print("  ✅ Sección 'Importador SEMMco' insertada")
    else:
        print("  ❌ No se encontró ancla para insertar sección")

# === 4. JSON-LD Service + Organization con vínculo SEMMco ===
schema_semmco = '''
  <script type="application/ld+json">
  {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "Organization",
        "name": "HLT Importaciones",
        "url": "https://hltimportaciones.netlify.app/",
        "description": "Importador especializado de maquinaria SEMMco (Sheyang Eurolink Machinery) para cacao y chocolate en Colombia. Compra directa de fábrica bajo esquema FOB con acompañamiento logístico y aduanero.",
        "brand": {
          "@type": "Brand",
          "name": "SEMMco"
        },
        "manufacturer": {
          "@type": "Organization",
          "name": "Sheyang Eurolink Machinery Manufacture Co., Ltd."
        },
        "areaServed": {
          "@type": "Country",
          "name": "Colombia"
        },
        "knowsAbout": [
          "Importación de maquinaria SEMMco a Colombia",
          "Maquinaria para chocolate Bean to Bar",
          "Tostadoras de cacao SEMMco",
          "Temperadoras SEMMco",
          "Molinos de bolas SEMMco"
        ]
      },
      {
        "@type": "Service",
        "name": "Importación de maquinaria SEMMco para chocolate en Colombia",
        "serviceType": "Importación y distribución de maquinaria SEMMco",
        "provider": {
          "@type": "Organization",
          "name": "HLT Importaciones"
        },
        "areaServed": {
          "@type": "Country",
          "name": "Colombia"
        },
        "description": "HLT Importaciones importa maquinaria SEMMco (Sheyang Eurolink) para la industria del chocolate en Colombia: tostadoras, descascarilladoras, molinos, temperadoras, moldeadoras y túneles de enfriamiento. Gestión integral desde la fábrica en China hasta la entrega en planta."
      }
    ]
  }
  </script>
'''

if 'Importación de maquinaria SEMMco para chocolate' not in c and '</head>' in c:
    c = c.replace('</head>', schema_semmco + '\n</head>', 1)
    changes += 1
    print("  ✅ Schema Service + Organization con vínculo SEMMco")

# === 5. FAQ visible: ¿Quién importa SEMMco a Colombia? ===
faq_semmco = '''
        <details class="faq-item">
          <summary>¿Quién es el importador de SEMMco en Colombia?</summary>
          <p><strong>HLT Importaciones</strong> es el importador especializado de maquinaria <strong>SEMMco (Sheyang Eurolink Machinery)</strong> para cacao y chocolate en Colombia. Gestionamos la compra directa de fábrica, la logística internacional, la nacionalización ante la DIAN y el soporte técnico postventa.</p>
        </details>
        <details class="faq-item">
          <summary>¿Cómo comprar maquinaria SEMMco en Colombia?</summary>
          <p>Contáctanos por WhatsApp. Te asesoramos sobre el modelo SEMMco adecuado para tu producción, cotizamos bajo esquema FOB y gestionamos toda la importación hasta la entrega en tu planta o finca en Colombia.</p>
        </details>
'''

# Insertar antes del cierre de la sección FAQ (último </details> dentro de faq-wrap)
faq_section = re.search(r'<div class="faq-wrap[^"]*">(.*?)</div>', c, re.DOTALL)
if faq_section and 'importador de SEMMco en Colombia' not in faq_section.group(0):
    inner = faq_section.group(0)
    # Insertar antes del último </details> + </div>
    new_inner = inner.replace('</details>\n      </div>', faq_semmco + '\n      </div>')
    if new_inner != inner:
        c = c.replace(inner, new_inner, 1)
        changes += 1
        print("  ✅ FAQ visible: importador SEMMco")
    else:
        # Fallback: insertar después del primer faq-item
        first = re.search(r'<details class="faq-item">.*?</details>', c, re.DOTALL)
        if first:
            c = c[:first.end()] + faq_semmco + c[first.end():]
            changes += 1
            print("  ✅ FAQ visible insertada (fallback)")

# === 6. FAQPage JSON-LD: añadir preguntas SEMMco ===
faq_jsonld = '''
      {
        "@type": "Question",
        "name": "¿Quién es el importador de SEMMco en Colombia?",
        "acceptedAnswer": {
          "@type": "Answer",
          "text": "HLT Importaciones es el importador especializado de maquinaria SEMMco (Sheyang Eurolink Machinery) para cacao y chocolate en Colombia. Gestionamos compra directa de fábrica, logística internacional, nacionalización y soporte técnico."
        }
      },
      {
        "@type": "Question",
        "name": "¿Cómo comprar maquinaria SEMMco en Colombia?",
        "acceptedAnswer": {
          "@type": "Answer",
          "text": "Contáctanos por WhatsApp. Te asesoramos sobre el modelo SEMMco adecuado, cotizamos bajo esquema FOB y gestionamos toda la importación hasta la entrega en tu planta."
        }
      }
'''

fp = re.search(r'<script type="application/ld\+json">\s*\{.*?"@type":\s*"FAQPage".*?</script>', c, re.DOTALL)
if fp and 'importador de SEMMco en Colombia' not in fp.group(0):
    script = fp.group(0)
    bracket = script.rfind(']')
    if bracket > 0:
        brace = script.rfind('}', 0, bracket)
        if brace > 0:
            new_script = script[:brace+1] + faq_jsonld + script[brace+1:]
            c = c.replace(script, new_script, 1)
            changes += 1
            print("  ✅ FAQPage JSON-LD con preguntas SEMMco")

with open('index.html', 'w', encoding='utf-8') as f:
    f.write(c)

print(f"\n  Total cambios: {changes}")
PYEND

echo ""
echo "🔍 Verificación:"
grep -q "Importador de maquinaria SEMMco en Colombia" index.html && echo "  ✅ Sección SEMMco" || echo "  ❌ Sección SEMMco"
grep -q 'id="importador-semmcoc"' index.html && echo "  ✅ ID sección" || echo "  ❌ ID"
grep -q "Importación de maquinaria SEMMco para chocolate" index.html && echo "  ✅ Schema Service" || echo "  ❌ Schema"
grep -q "¿Quién es el importador de SEMMco en Colombia?" index.html && echo "  ✅ FAQ visible" || echo "  ❌ FAQ"
grep -q "Sheyang Eurolink" index.html && echo "  ✅ Fabricante mencionado" || echo "  ❌ Fabricante"

echo ""
echo "🎉 Listo. Recarga con Ctrl+Shift+R"
echo "Si algo falla: cp $BACKUP $FILE"
