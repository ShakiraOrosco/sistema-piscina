import os
import sys
import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

# Colores institucionales (sobrío, técnico y legible)
COLOR_PRIMARY = RGBColor(26, 54, 93)     # #1A365D Azul marino
COLOR_SECONDARY = RGBColor(43, 108, 176) # #2B6CB0 Azul medio
COLOR_ACCENT = RGBColor(15, 118, 110)    # #0F766E Verde petróleo
COLOR_TEXT = RGBColor(38, 48, 63)        # #26303F Gris oscuro
COLOR_MUTED = RGBColor(100, 116, 139)    # #64748B Gris medio
COLOR_CODE = RGBColor(30, 41, 59)        # #1E293B Pizarra oscuro


def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)


def set_cell_margins(cell, top=90, bottom=90, left=140, right=140):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = parse_xml(
        f'<w:tcMar {nsdecls("w")}>'
        f'<w:top w:w="{top}" w:type="dxa"/>'
        f'<w:bottom w:w="{bottom}" w:type="dxa"/>'
        f'<w:left w:w="{left}" w:type="dxa"/>'
        f'<w:right w:w="{right}" w:type="dxa"/>'
        f'</w:tcMar>'
    )
    tcPr.append(tcMar)


def set_table_borders(table, border_color="CBD5E1"):
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        f'<w:top w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:left w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:bottom w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:right w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:insideH w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'<w:insideV w:val="single" w:sz="4" w:space="0" w:color="{border_color}"/>'
        f'</w:tblBorders>'
    )
    tblPr.append(borders)


def add_page_number_field(paragraph):
    run_pre = paragraph.add_run("Página ")
    run_pre.font.name = "Calibri"
    run_pre.font.size = Pt(9)
    run_pre.font.color.rgb = COLOR_MUTED

    fld_begin = OxmlElement("w:fldChar")
    fld_begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = "PAGE"
    fld_sep = OxmlElement("w:fldChar")
    fld_sep.set(qn("w:fldCharType"), "separate")
    fld_end = OxmlElement("w:fldChar")
    fld_end.set(qn("w:fldCharType"), "end")

    r_pg = paragraph.add_run()
    r_pg.font.name = "Calibri"
    r_pg.font.size = Pt(9)
    r_pg.font.color.rgb = COLOR_MUTED
    r_pg._r.append(fld_begin)
    r_pg._r.append(instr)
    r_pg._r.append(fld_sep)
    r_pg._r.append(fld_end)


def add_heading_1(doc, text):
    p = doc.add_heading(text, level=1)
    p.paragraph_format.space_before = Pt(14)
    p.paragraph_format.space_after = Pt(6)
    p.paragraph_format.keep_with_next = True
    for r in p.runs:
        r.font.name = "Calibri"
        r.font.size = Pt(15)
        r.font.bold = True
        r.font.color.rgb = COLOR_PRIMARY
    # Borde inferior sutil en títulos principales
    pPr = p._p.get_or_add_pPr()
    pBdr = parse_xml(
        f'<w:pBdr {nsdecls("w")}>'
        f'<w:bottom w:val="single" w:sz="8" w:space="3" w:color="2B6CB0"/>'
        f'</w:pBdr>'
    )
    pPr.append(pBdr)
    return p


def add_heading_2(doc, text):
    p = doc.add_heading(text, level=2)
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.keep_with_next = True
    for r in p.runs:
        r.font.name = "Calibri"
        r.font.size = Pt(12.5)
        r.font.bold = True
        r.font.color.rgb = COLOR_SECONDARY
    return p


def add_heading_3(doc, text):
    p = doc.add_heading(text, level=3)
    p.paragraph_format.space_before = Pt(8)
    p.paragraph_format.space_after = Pt(3)
    p.paragraph_format.keep_with_next = True
    for r in p.runs:
        r.font.name = "Calibri"
        r.font.size = Pt(11)
        r.font.bold = True
        r.font.color.rgb = COLOR_PRIMARY
    return p


def add_body(doc, text, bold_prefix=None, space_after=5):
    p = doc.add_paragraph()
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(space_after)
    if bold_prefix:
        rb = p.add_run(bold_prefix)
        rb.bold = True
        rb.font.color.rgb = COLOR_PRIMARY
    r = p.add_run(text)
    r.font.color.rgb = COLOR_TEXT
    return p


def add_bullet(doc, text, bold_prefix=None):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(3)
    if bold_prefix:
        rb = p.add_run(bold_prefix)
        rb.bold = True
        rb.font.color.rgb = COLOR_PRIMARY
    r = p.add_run(text)
    r.font.color.rgb = COLOR_TEXT
    return p


def add_numbered(doc, text, bold_prefix=None):
    p = doc.add_paragraph(style="List Number")
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(3)
    if bold_prefix:
        rb = p.add_run(bold_prefix)
        rb.bold = True
        rb.font.color.rgb = COLOR_PRIMARY
    r = p.add_run(text)
    r.font.color.rgb = COLOR_TEXT
    return p


def add_code_block(doc, code_text, font_size=9.0):
    """Renderiza un bloque de código dentro de una caja gris clara con borde izquierdo azul."""
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl.autofit = False
    cell = tbl.rows[0].cells[0]
    cell.width = Inches(6.5)
    set_cell_background(cell, "F1F5F9")
    set_cell_margins(cell, top=110, bottom=110, left=160, right=140)
    tcPr = cell._tc.get_or_add_tcPr()
    tcBorders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'<w:top w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
        f'<w:left w:val="single" w:sz="18" w:space="0" w:color="2B6CB0"/>'
        f'<w:bottom w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
        f'<w:right w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
        f'</w:tcBorders>'
    )
    tcPr.append(tcBorders)
    p = cell.paragraphs[0]
    p.paragraph_format.line_spacing = 1.12
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(0)
    r = p.add_run(code_text)
    r.font.name = "Consolas"
    r.font.size = Pt(font_size)
    r.font.color.rgb = COLOR_CODE

    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_before = Pt(0)
    spacer.paragraph_format.space_after = Pt(4)


def add_callout(doc, title, text, bg_hex="EFF6FF", border_hex="2B6CB0"):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl.autofit = False
    cell = tbl.rows[0].cells[0]
    cell.width = Inches(6.5)
    set_cell_background(cell, bg_hex)
    set_cell_margins(cell, top=100, bottom=100, left=160, right=140)
    tcPr = cell._tc.get_or_add_tcPr()
    tcBorders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'<w:top w:val="single" w:sz="4" w:space="0" w:color="{border_hex}"/>'
        f'<w:left w:val="single" w:sz="20" w:space="0" w:color="{border_hex}"/>'
        f'<w:bottom w:val="single" w:sz="4" w:space="0" w:color="{border_hex}"/>'
        f'<w:right w:val="single" w:sz="4" w:space="0" w:color="{border_hex}"/>'
        f'</w:tcBorders>'
    )
    tcPr.append(tcBorders)
    p = cell.paragraphs[0]
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(0)
    rt = p.add_run(title + " ")
    rt.bold = True
    rt.font.size = Pt(10.5)
    rt.font.color.rgb = COLOR_PRIMARY
    rb = p.add_run(text)
    rb.font.size = Pt(10)
    rb.font.color.rgb = COLOR_TEXT

    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_before = Pt(0)
    spacer.paragraph_format.space_after = Pt(4)


def add_styled_table(doc, headers, rows, col_widths):
    tbl = doc.add_table(rows=len(rows) + 1, cols=len(headers))
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl.autofit = False
    set_table_borders(tbl, "CBD5E1")

    # Encabezado
    hdr_row = tbl.rows[0]
    trPr = hdr_row._tr.get_or_add_trPr()
    trPr.append(parse_xml(f'<w:tblHeader {nsdecls("w")}/>'))
    for j, h in enumerate(headers):
        cell = hdr_row.cells[j]
        cell.width = Inches(col_widths[j])
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        set_cell_background(cell, "1A365D")
        set_cell_margins(cell, top=95, bottom=95, left=120, right=120)
        p = cell.paragraphs[0]
        p.paragraph_format.space_after = Pt(0)
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(10)
        r.font.color.rgb = RGBColor(255, 255, 255)

    # Filas de datos
    for i, fila in enumerate(rows):
        row_cells = tbl.rows[i + 1].cells
        bg = "F8FAFC" if (i % 2) == 1 else "FFFFFF"
        for j, val in enumerate(fila):
            cell = row_cells[j]
            cell.width = Inches(col_widths[j])
            cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
            set_cell_background(cell, bg)
            set_cell_margins(cell, top=80, bottom=80, left=120, right=120)
            p = cell.paragraphs[0]
            p.paragraph_format.line_spacing = 1.12
            p.paragraph_format.space_after = Pt(0)
            r = p.add_run(val)
            r.font.size = Pt(9.8)
            r.font.color.rgb = COLOR_PRIMARY if j == 0 else COLOR_TEXT
            if j == 0:
                r.bold = True

    spacer = doc.add_paragraph()
    spacer.paragraph_format.space_before = Pt(0)
    spacer.paragraph_format.space_after = Pt(5)
    return tbl


def create_manual_docx(output_paths):
    doc = docx.Document()

    # Márgenes y encabezado/pie (diferente en primera página para mantener limpia la carátula)
    section = doc.sections[0]
    section.top_margin = Inches(0.9)
    section.bottom_margin = Inches(0.9)
    section.left_margin = Inches(1.0)
    section.right_margin = Inches(1.0)
    section.different_first_page_header_footer = True

    header_p = section.header.paragraphs[0]
    header_p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    r_hdr = header_p.add_run("Manual de Instalación y Configuración — Sistema IoT Piscina Playa Azul (LSTM)")
    r_hdr.font.name = "Calibri"
    r_hdr.font.size = Pt(9)
    r_hdr.font.color.rgb = COLOR_MUTED

    footer_p = section.footer.paragraphs[0]
    footer_p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    r_ftr = footer_p.add_run("Proyecto de Grado · Ayana Shakira Orosco Gutierrez   |   ")
    r_ftr.font.name = "Calibri"
    r_ftr.font.size = Pt(9)
    r_ftr.font.color.rgb = COLOR_MUTED
    add_page_number_field(footer_p)

    # Estilo base
    style_normal = doc.styles["Normal"]
    style_normal.font.name = "Calibri"
    style_normal.font.size = Pt(10.5)
    style_normal.font.color.rgb = COLOR_TEXT

    # =========================================================================
    # CARÁTULA OFICIAL
    # =========================================================================
    p_inst = doc.add_paragraph()
    p_inst.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_inst.paragraph_format.space_before = Pt(6)
    p_inst.paragraph_format.line_spacing = 1.25
    r_u = p_inst.add_run("UNIVERSIDAD PRIVADA DEL VALLE\n")
    r_u.bold = True
    r_u.font.size = Pt(15)
    r_u.font.color.rgb = COLOR_PRIMARY
    r_f = p_inst.add_run("FACULTAD DE INFORMÁTICA Y ELECTRÓNICA\n")
    r_f.bold = True
    r_f.font.size = Pt(12.5)
    r_f.font.color.rgb = COLOR_SECONDARY
    r_c = p_inst.add_run("CARRERA DE LICENCIATURA EN INGENIERÍA DE SISTEMAS INFORMÁTICOS")
    r_c.bold = True
    r_c.font.size = Pt(11.5)
    r_c.font.color.rgb = COLOR_TEXT

    doc.add_paragraph("\n")

    p_doc_type = doc.add_paragraph()
    p_doc_type.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_dt = p_doc_type.add_run("MANUAL DE INSTALACIÓN DE SOFTWARE\nY GUÍA DE ENTREGA DIGITAL")
    r_dt.bold = True
    r_dt.font.size = Pt(15)
    r_dt.font.color.rgb = COLOR_SECONDARY

    doc.add_paragraph()

    # Caja del título oficial del proyecto
    tbl_title = doc.add_table(rows=1, cols=1)
    tbl_title.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl_title.autofit = False
    c_title = tbl_title.rows[0].cells[0]
    c_title.width = Inches(6.3)
    set_cell_background(c_title, "F8FAFC")
    set_cell_margins(c_title, top=160, bottom=160, left=180, right=180)
    tcPr = c_title._tc.get_or_add_tcPr()
    tcPr.append(
        parse_xml(
            f'<w:tcBorders {nsdecls("w")}>'
            f'<w:top w:val="single" w:sz="12" w:space="0" w:color="1A365D"/>'
            f'<w:bottom w:val="single" w:sz="12" w:space="0" w:color="1A365D"/>'
            f'<w:left w:val="none"/><w:right w:val="none"/>'
            f'</w:tcBorders>'
        )
    )
    pt = c_title.paragraphs[0]
    pt.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pt.paragraph_format.line_spacing = 1.25
    rt1 = pt.add_run(
        "“SISTEMA IoT DE MONITOREO Y DOSIFICACIÓN AUTOMÁTICA DE QUÍMICOS APLICANDO "
        "REDES NEURONALES LONG SHORT-TERM MEMORY (LSTM) PARA LA MEJORA DE LA CONTINUIDAD "
        "Y PRECISIÓN DEL CONTROL DE LOS PARÁMETROS FISICOQUÍMICOS DE LA CALIDAD DEL AGUA”\n"
    )
    rt1.bold = True
    rt1.font.size = Pt(13)
    rt1.font.color.rgb = COLOR_PRIMARY
    rt2 = pt.add_run("\nCASO: PISCINA PLAYA AZUL")
    rt2.bold = True
    rt2.font.size = Pt(11.5)
    rt2.font.color.rgb = COLOR_ACCENT

    doc.add_paragraph("\n")

    # Tabla de metadatos de carátula
    datos_meta = [
        ("Postulante:", "Ayana Shakira Orosco Gutierrez"),
        ("Tutor:", "Ing. Gonzalo Alarcón Roldan"),
        ("Asignatura / Modalidad:", "Taller de Graduación II / Proyecto de Grado"),
        ("Versión del Software:", "1.0.0 (Release Estable)"),
        ("Arquitectura:", "Cliente-Servidor (FastAPI + React 19 + PostgreSQL/Supabase + PyTorch LSTM + ESP32)"),
        ("Entrega del Manual:", "Miércoles 02 de Diciembre de 2026 - 18:30"),
        ("Entrega Física Digital:", "Miércoles 02 de Diciembre de 2026 - 17:00 · Aula A-303"),
    ]
    tbl_meta = doc.add_table(rows=len(datos_meta), cols=2)
    tbl_meta.alignment = WD_TABLE_ALIGNMENT.CENTER
    tbl_meta.autofit = False
    set_table_borders(tbl_meta, "CBD5E1")
    for i, (campo, valor) in enumerate(datos_meta):
        bg = "F8FAFC" if (i % 2) == 0 else "FFFFFF"
        c0 = tbl_meta.rows[i].cells[0]
        c1 = tbl_meta.rows[i].cells[1]
        c0.width = Inches(2.1)
        c1.width = Inches(4.2)
        set_cell_background(c0, bg)
        set_cell_background(c1, bg)
        set_cell_margins(c0, top=75, bottom=75, left=120, right=120)
        set_cell_margins(c1, top=75, bottom=75, left=120, right=120)
        p0 = c0.paragraphs[0]
        p0.paragraph_format.space_after = Pt(0)
        r0 = p0.add_run(campo)
        r0.bold = True
        r0.font.size = Pt(10)
        r0.font.color.rgb = COLOR_PRIMARY
        p1 = c1.paragraphs[0]
        p1.paragraph_format.space_after = Pt(0)
        r1 = p1.add_run(valor)
        r1.font.size = Pt(10)
        r1.font.color.rgb = COLOR_TEXT

    doc.add_paragraph("\n")
    p_loc = doc.add_paragraph()
    p_loc.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r_loc = p_loc.add_run("La Paz - Bolivia\n2026")
    r_loc.bold = True
    r_loc.font.size = Pt(11.5)
    r_loc.font.color.rgb = COLOR_PRIMARY

    doc.add_page_break()

    # =========================================================================
    # ÍNDICE DE CONTENIDO
    # =========================================================================
    add_heading_1(doc, "Índice de Contenido")
    indice = [
        ("1.", "Introducción y Arquitectura del Sistema"),
        ("2.", "Requisitos Previos (Hardware y Dependencias de Software)"),
        ("3.", "Procedimiento de Instalación por Plataforma"),
        ("   3.1", "Despliegue Automatizado con Docker Compose (Recomendado)"),
        ("   3.2", "Instalación Nativa en Windows (Incluye Lanzador de Un Clic y PATH)"),
        ("   3.3", "Instalación Nativa en Linux (Ubuntu/Debian y Fedora/RedHat)"),
        ("   3.4", "Instalación y Operación en Dispositivos Móviles (Android / iOS)"),
        ("4.", "Base de Datos (Estructura, Respaldos, Nube Supabase y PostgreSQL Local)"),
        ("   4.1", "Motor, Esquema (piscina_lstm3) y Diccionario de Tablas"),
        ("   4.2", "Archivos de Respaldo y Scripts SQL (Carpeta Backups BD)"),
        ("   4.3", "Conexión a la Base de Datos en la Nube (Supabase Cloud)"),
        ("   4.4", "Exportación de Respaldo desde Supabase (pg_dump)"),
        ("   4.5", "Creación y Restauración en Base de Datos Local (Docker y PostgreSQL Nativo)"),
        ("   4.6", "Cambio entre Base de Datos Cloud y Local + Verificación de Tablas"),
        ("5.", "Configuración Adicional: Variables de Entorno, Red, API y Servicios"),
        ("   5.1", "Archivo Completo de Variables de Entorno (.env) y Auto-Registro Horario"),
        ("   5.2", "Configuración de Red, API, Puertos, Firewall y Hardware IoT (ESP32)"),
        ("   5.3", "Verificación de la Instalación, Credenciales Iniciales y Simulador IoT"),
        ("6.", "Solución de Problemas Comunes (Troubleshooting)"),
        ("7.", "Guía para la Entrega en Digital del Proyecto de Grado (USB / DVD)"),
    ]
    for num, titulo in indice:
        p = doc.add_paragraph()
        p.paragraph_format.space_after = Pt(3)
        p.paragraph_format.left_indent = Inches(0.25 if not num.startswith(" ") else 0.5)
        rn = p.add_run(f"{num.strip()}  ")
        rn.bold = True
        rn.font.color.rgb = COLOR_SECONDARY if num.startswith(" ") else COLOR_PRIMARY
        rt = p.add_run(titulo)
        rt.bold = not num.startswith(" ")
        rt.font.color.rgb = COLOR_TEXT

    doc.add_page_break()

    # =========================================================================
    # SECCIÓN 1: INTRODUCCIÓN Y ARQUITECTURA
    # =========================================================================
    add_heading_1(doc, "1. Introducción y Arquitectura del Sistema")
    add_body(
        doc,
        "El presente manual proporciona instrucciones técnicas detalladas, paso a paso, para la instalación, "
        "configuración local, conexión a servicios en la nube y puesta en marcha del Sistema IoT de Monitoreo "
        "y Dosificación Automática de Químicos para la Piscina Playa Azul. El software ha sido desarrollado "
        "bajo una Arquitectura Cliente-Servidor desacoplada que garantiza continuidad operativa, seguridad y "
        "acceso multiplataforma:"
    )

    add_bullet(
        doc,
        "Desarrollado en Python con FastAPI. Expone una API RESTful segura con autenticación JWT (HS256) y "
        "doble factor opcional (2FA por correo). Integra el modelo de red neuronal recurrente LSTM sobre PyTorch "
        "para predecir dosis de cloro, sulfato de aluminio y sulfato de cobre; un módulo de pronóstico horario y "
        "auto-registro automático cuando los sensores no reportan; visión artificial con YOLOv8 para aforo por cámara "
        "y control de actuadores dosificadores.",
        bold_prefix="Servidor (Backend, IA y Telemetría): "
    )
    add_bullet(
        doc,
        "Aplicación web de página única (SPA) desarrollada en React 19, Vite y TailwindCSS. Proporciona dashboard "
        "en tiempo real con gráficos interactivos (Recharts), gestión de caja/aforo manual, inventario de químicos, "
        "dosificación parcial/final, reportes exportables, auditoría y diseño responsivo adaptado a móviles.",
        bold_prefix="Cliente (Frontend Web Responsivo): "
    )
    add_bullet(
        doc,
        "Base de datos relacional PostgreSQL bajo el esquema piscina_lstm3, operable tanto en la nube mediante "
        "Supabase Cloud (AWS us-east-2) como en una instancia local de PostgreSQL (nativa o contenedor Docker) "
        "utilizando el respaldo backup_piscina.sql.",
        bold_prefix="Base de Datos (Nube Supabase Cloud / PostgreSQL Local): "
    )
    add_bullet(
        doc,
        "Firmware para microcontroladores ESP32 (sensores de pH, turbidez y temperatura; actuadores de bomba y "
        "electroválvula en pines 26 y 25; soporte de cámara ESP32-CAM) acompañado de un simulador de telemetría "
        "para pruebas de laboratorio.",
        bold_prefix="Módulo IoT y Hardware: "
    )
    add_bullet(
        doc,
        "Notificaciones automáticas por correo electrónico (SMTP TLS con Gmail) ante desconexión de sensores, "
        "fallas de lectura, auto-registro de horas predichas y verificación 2FA.",
        bold_prefix="Servicios Complementarios en la Nube: "
    )

    # =========================================================================
    # SECCIÓN 2: REQUISITOS PREVIOS
    # =========================================================================
    add_heading_1(doc, "2. Requisitos Previos")

    add_heading_2(doc, "2.1 Requisitos del Sistema (Hardware y Sistema Operativo)")
    add_body(
        doc,
        "Asegúrese de que el equipo servidor o estación de evaluación cumpla al menos con los requisitos mínimos "
        "detallados en la siguiente tabla para evitar inconvenientes durante la compilación y ejecución del modelo LSTM:"
    )

    add_styled_table(
        doc,
        ["Componente", "Requisito Mínimo", "Requisito Recomendado"],
        [
            ("Sistema Operativo", "Windows 10/11 (64-bit), Ubuntu 20.04+, Fedora 38+ o macOS 12+", "Windows 11 Pro (64-bit) o Ubuntu 22.04/24.04 LTS"),
            ("Procesador (CPU)", "Intel Core i3 / AMD Ryzen 3 (2.0 GHz, 2 núcleos)", "Intel Core i5/i7 o AMD Ryzen 5/7 (4+ núcleos; inferencia LSTM en CPU sin requerir GPU dedicada)"),
            ("Memoria RAM", "4 GB (ejecución nativa)", "8 GB o 16 GB (recomendado para Docker Desktop + PyTorch/YOLOv8)"),
            ("Espacio en Disco", "5 GB libres (código, venv, node_modules y modelos)", "15 GB libres en SSD (imágenes Docker y respaldos)"),
            ("Conectividad", "Acceso a Internet para Supabase Cloud y envío SMTP", "Red LAN / Wi-Fi local compartida para ESP32 y celulares"),
        ],
        [1.55, 2.45, 2.5],
    )

    add_heading_2(doc, "2.2 Dependencias Necesarias de Software")
    add_body(
        doc,
        "Dependiendo del método de instalación elegido (contenedores Docker o instalación nativa), instale previamente "
        "las siguientes dependencias:"
    )
    add_styled_table(
        doc,
        ["Herramienta / Runtime", "Versión Requerida", "Propósito / Descarga Oficial"],
        [
            ("Docker Desktop + Compose v2", "Docker 24+ / Compose v2", "Despliegue unificado recomendado (Frontend + Backend + PostgreSQL). https://www.docker.com/products/docker-desktop"),
            ("Python (64-bit) + pip + venv", "Python 3.10, 3.11 o 3.12", "Ejecución del Backend FastAPI, PyTorch (LSTM), Scikit-Learn y OpenCV/YOLOv8. https://www.python.org/downloads/"),
            ("Node.js LTS + npm", "Node.js 20.x o 22.x LTS (npm 10+)", "Compilación y servidor de desarrollo del Frontend React 19 + Vite. https://nodejs.org/"),
            ("PostgreSQL / psql (Opcional)", "PostgreSQL 15 o 17", "Solo necesario para base de datos local nativa o importación/exportación de respaldos .sql. https://www.postgresql.org/download/"),
            ("Git (Opcional)", "Git 2.40+", "Clonado y control de versiones del repositorio. https://git-scm.com/"),
            ("Navegador Web Moderno", "Chrome 110+, Edge, Firefox o Safari", "Acceso a la interfaz web de escritorio y modo PWA en dispositivos móviles."),
        ],
        [1.75, 1.5, 3.25],
    )

    add_body(
        doc,
        "Librerías principales instaladas automáticamente mediante requirements.txt y package.json:",
        bold_prefix="Frameworks y paquetes clave: "
    )
    add_bullet(doc, "FastAPI, Uvicorn, psycopg2-binary, PyJWT, python-dotenv, PyTorch (LSTM), NumPy, Pandas, Scikit-Learn, XGBoost, Ultralytics YOLOv8, OpenCV y ReportLab/OpenPyXL.", bold_prefix="Backend: ")
    add_bullet(doc, "React 19, Vite, TailwindCSS, Axios, React Router y Recharts.", bold_prefix="Frontend: ")

    # =========================================================================
    # SECCIÓN 3: PROCEDIMIENTO DE INSTALACIÓN
    # =========================================================================
    add_heading_1(doc, "3. Procedimiento de Instalación")
    add_body(
        doc,
        "El software se entrega listo para desplegarse mediante Docker (método más rápido y multiplataforma) o "
        "mediante instalación nativa paso a paso en Windows y Linux. Antes de iniciar cualquier método, copie el "
        "archivo de plantilla .env.example como .env en la raíz de la carpeta sistema-piscina y verifique sus credenciales "
        "(detalladas en la Sección 4)."
    )

    # 3.1 Docker
    add_heading_2(doc, "3.1 Método 1: Despliegue Automatizado con Docker Compose (Recomendado)")
    add_body(
        doc,
        "El archivo docker-compose.yml orquesta automáticamente tres contenedores en una red interna (piscina-net): "
        "piscina-db (PostgreSQL 17 local opcional), piscina-backend (FastAPI + PyTorch LSTM en el puerto 8000) y "
        "piscina-frontend (React compilado sobre Nginx en el puerto 3000)."
    )
    add_numbered(doc, "Abra Docker Desktop y espere a que el motor muestre estado 'Running'.")
    add_numbered(doc, "Abra una terminal (PowerShell, CMD o Bash) dentro de la carpeta raíz del proyecto y verifique Docker:")
    add_code_block(
        doc,
        "docker --version\n"
        "docker compose version\n\n"
        "# Construir e iniciar todos los servicios en segundo plano\n"
        "cd sistema-piscina\n"
        "docker compose up -d --build\n\n"
        "# Verificar que los contenedores estén activos\n"
        "docker compose ps"
    )
    add_body(doc, "Una vez finalizada la compilación, los servicios quedarán disponibles en:")
    add_bullet(doc, "http://localhost:3000", bold_prefix="Aplicación Web (Frontend): ")
    add_bullet(doc, "http://localhost:8000/docs  (y estado de salud en http://localhost:8000/health)", bold_prefix="API REST y Swagger (Backend): ")
    add_bullet(doc, "http://<IP_LOCAL_DEL_SERVIDOR>:3000", bold_prefix="Acceso desde otros equipos o celulares en la red local: ")
    add_body(doc, "Para detener los contenedores sin perder datos ejecute: docker compose down")

    # 3.2 Windows
    add_heading_2(doc, "3.2 Método 2: Instalación Nativa en Windows (Paso a Paso)")

    add_heading_3(doc, "Paso 1: Obtener el código fuente y verificar dependencias en PATH")
    add_numbered(doc, "Copie la carpeta sistema-piscina desde el USB/DVD de entrega a una ruta sin caracteres especiales (por ejemplo: C:\\sistema-piscina).")
    add_numbered(doc, "Al instalar Python en Windows, marque la casilla 'Add python.exe to PATH'. Si ya lo tenía instalado, agregue al PATH del sistema las rutas correspondientes (por ejemplo: C:\\Users\\<Usuario>\\AppData\\Local\\Programs\\Python\\Python312\\ y ...\\Scripts\\, además de C:\\Program Files\\nodejs\\).")
    add_numbered(doc, "Abra PowerShell o Símbolo del sistema (CMD) y verifique que las herramientas respondan:")
    add_code_block(
        doc,
        "python --version\n"
        "pip --version\n"
        "node --version\n"
        "npm --version"
    )

    add_heading_3(doc, "Paso 2: Configurar variables de entorno (.env)")
    add_body(doc, "En la raíz del proyecto, cree el archivo .env a partir de la plantilla y complete los parámetros de Supabase o PostgreSQL local (ver Sección 5.1):")
    add_code_block(doc, "cd C:\\sistema-piscina\ncopy .env.example .env")

    add_heading_3(doc, "Paso 3: Instalar e iniciar el Backend (FastAPI + Modelo LSTM)")
    add_code_block(
        doc,
        "cd C:\\sistema-piscina\\backend\n"
        "python -m venv .venv\n"
        ".\\.venv\\Scripts\\activate\n"
        "python -m pip install --upgrade pip\n"
        "pip install -r requirements.txt\n\n"
        "# Regresar a la raíz del proyecto e iniciar el servidor API\n"
        "cd ..\n"
        "python -m uvicorn backend.app.main:app --host 0.0.0.0 --port 8000 --reload"
    )

    add_heading_3(doc, "Paso 4: Instalar e iniciar el Frontend (React 19 + Vite)")
    add_body(doc, "En una segunda ventana de PowerShell o CMD:")
    add_code_block(
        doc,
        "cd C:\\sistema-piscina\\frontend\n"
        "npm install\n"
        "npm run dev -- --host 0.0.0.0 --port 3000"
    )

    add_heading_3(doc, "Opción Rápida: Lanzador de Un Clic en Windows")
    add_callout(
        doc,
        "Ejecutable incluido (INICIAR_SISTEMA_WINDOWS.bat):",
        "Al hacer doble clic en INICIAR_SISTEMA_WINDOWS.bat en la raíz del proyecto, el script detecta automáticamente "
        "si Docker está disponible para lanzar 'docker compose up -d --build'; si no hay Docker, activa el entorno virtual "
        "y abre automáticamente las consolas del Backend (puerto 8000) y del Frontend (puerto 3000)."
    )

    # 3.3 Linux
    add_heading_2(doc, "3.3 Método 3: Instalación Nativa en Linux (Ubuntu / Debian y Fedora / RedHat)")
    add_body(doc, "1. Instale las dependencias del sistema operativo según su distribución:")
    add_code_block(
        doc,
        "# En Ubuntu / Debian / Mint:\n"
        "sudo apt update && sudo apt install -y python3 python3-pip python3-venv git curl nodejs npm postgresql-client\n\n"
        "# En Fedora / RedHat / CentOS:\n"
        "sudo dnf install -y python3 python3-pip git curl nodejs npm postgresql"
    )
    add_body(doc, "2. Verifique las versiones instaladas, configure el entorno virtual e inicie Backend y Frontend:")
    add_code_block(
        doc,
        "python3 --version && node --version && npm --version\n\n"
        "# Configurar e iniciar Backend\n"
        "cd sistema-piscina\n"
        "cp -n .env.example .env\n"
        "cd backend\n"
        "python3 -m venv .venv && source .venv/bin/activate\n"
        "pip install --upgrade pip && pip install -r requirements.txt\n"
        "cd .. && python3 -m uvicorn backend.app.main:app --host 0.0.0.0 --port 8000 &\n\n"
        "# Compilar e iniciar Frontend\n"
        "cd frontend\n"
        "npm install && npm run build\n"
        "npm run preview -- --host 0.0.0.0 --port 3000"
    )
    add_body(
        doc,
        "También se incluye el lanzador automatizado INICIAR_SISTEMA_LINUX.sh (otorgue permisos con 'chmod +x INICIAR_SISTEMA_LINUX.sh' y ejecute './INICIAR_SISTEMA_LINUX.sh')."
    )

    # 3.4 Móviles
    add_heading_2(doc, "3.4 Método 4: Acceso e Instalación en Dispositivos Móviles (Android / iOS)")
    add_body(
        doc,
        "La interfaz cliente fue construida con enfoque Mobile-First (responsive), permitiendo monitorear sensores, "
        "revisar alertas y activar dosificaciones desde cualquier teléfono Android o iOS sin necesidad de instalar "
        "un archivo APK externo ni habilitar fuentes desconocidas:"
    )
    add_numbered(doc, "Conecte el dispositivo móvil a la misma red Wi-Fi del equipo donde corre el servidor.")
    add_numbered(doc, "Consulte la dirección IP local del servidor: en Windows ejecute 'ipconfig' (busque Dirección IPv4, ej. 192.168.1.50) y en Linux ejecute 'hostname -I'.")
    add_numbered(doc, "En el navegador del celular (Google Chrome en Android o Safari en iOS), ingrese la dirección: http://192.168.1.50:3000")
    add_numbered(doc, "Para instalarlo como acceso directo de aplicación en la pantalla de inicio: en Android (Chrome) toque Menú (⋮) → 'Agregar a la pantalla principal'; en iOS (Safari) toque Compartir → 'Agregar a inicio'.")

    # =========================================================================
    # SECCIÓN 4: BASE DE DATOS (ESTRUCTURA, RESPALDOS, NUBE Y LOCAL)
    # =========================================================================
    doc.add_page_break()
    add_heading_1(doc, "4. Base de Datos (Estructura, Respaldos, Nube y Local)")
    add_body(
        doc,
        "El sistema persiste toda la información operativa, histórica, de inventario, dosificación, predicciones LSTM "
        "y auditoría en una base de datos relacional PostgreSQL (versión 15/17) bajo el esquema dedicado piscina_lstm3. "
        "La arquitectura permite operar indistintamente contra la instancia en la nube (Supabase Cloud) o contra una "
        "instancia local de PostgreSQL restaurada desde los archivos de respaldo incluidos en la entrega."
    )

    # 4.1 Esquema y Tablas
    add_heading_2(doc, "4.1 Motor, Esquema (piscina_lstm3) y Diccionario de Tablas")
    add_body(
        doc,
        "Todas las tablas y vistas residen dentro del esquema piscina_lstm3 (configurado automáticamente en la conexión "
        "mediante search_path=piscina_lstm3,public en backend/app/db.py). La base de datos comprende 19 tablas base "
        "y 1 vista agrupadas en cuatro módulos funcionales:"
    )
    add_styled_table(
        doc,
        ["Módulo", "Tablas / Vistas en piscina_lstm3", "Descripción Funcional"],
        [
            (
                "Monitoreo y Aforo",
                "jornada, medicion, aforo_camara, aforo_manual, resumen_diario, vista lecturas",
                "Registra cada jornada diaria, lecturas horarias de pH, turbidez y temperatura (con columna origen: 'sensor' o 'predicha'), conteo de bañistas por cámara YOLOv8, ventas/ingresos de taquilla y promedios diarios consolidados."
            ),
            (
                "Predicción IA y Dosificación",
                "prediccion, dosificacion, dosificacion_parcial, estado_dosificacion, metodo_dosificacion, senal_dosificacion, tipo_senal",
                "Almacena las dosis diarias predichas por el modelo LSTM (cloro, sulfato de aluminio y cobre), micro-dosis parciales aplicadas durante el día, dosificaciones finales al cierre, métodos (AUT/MAN), estados y señales hacia el ESP32."
            ),
            (
                "Inventario de Químicos",
                "quimico, movimiento_inventario, tipo_movimiento_inventario, origen_movimiento",
                "Controla el catálogo de insumos químicos, stock actual, umbrales mínimos de reposición y kardex completo de entradas (compras) y salidas (dosificaciones automáticas o manuales)."
            ),
            (
                "Seguridad y Auditoría",
                "usuario, rol_usuario, log_auditoria",
                "Gestiona cuentas de usuario con contraseñas cifradas, roles de acceso (ADM, OPE, CAJ), estado 2FA y bitácora de auditoría de inicios de sesión, acciones críticas y alertas con dirección IP."
            ),
        ],
        [1.35, 2.15, 3.0],
    )

    # 4.2 Archivos de Respaldo
    add_heading_2(doc, "4.2 Archivos de Respaldo y Scripts SQL (Carpeta 2_Backups_BD)")
    add_body(
        doc,
        "En el repositorio y en la carpeta 2_Backups_BD del medio de entrega digital se incluyen todos los archivos SQL "
        "necesarios para reconstruir íntegramente la base de datos y sus datos históricos:"
    )
    add_styled_table(
        doc,
        ["Archivo SQL", "Ubicación en Proyecto", "Propósito"],
        [
            (
                "backup_piscina.sql",
                "Raíz del proyecto / 2_Backups_BD/",
                "Respaldo completo (estructura DDL + datos históricos de mediciones, aforos, inventario, usuarios y predicciones) exportado con pg_dump --no-owner --no-privileges."
            ),
            (
                "auth_migration.sql",
                "backend/sql/ / 2_Backups_BD/",
                "Script de migración de seguridad que habilita campos de autenticación JWT, doble factor (2FA), control de intentos fallidos y tabla log_auditoria."
            ),
            (
                "auto_registro_predicha.sql",
                "backend/sql/ / 2_Backups_BD/",
                "Script idempotente que garantiza la columna origen ('sensor' | 'predicha') en la tabla medicion para el auto-registro horario ante desconexión de sensores."
            ),
        ],
        [1.75, 1.55, 3.2],
    )

    # 4.3 Supabase Cloud
    add_heading_2(doc, "4.3 Conexión a la Base de Datos en la Nube (Supabase Cloud)")
    add_body(
        doc,
        "Por defecto, el entorno productivo se conecta a PostgreSQL gestionado en Supabase Cloud (región AWS us-east-2). "
        "El archivo backend/app/db.py administra un pool LIFO de conexiones y realiza respaldo automático entre los "
        "puertos 5432 (conexión directa) y 6543 (Session/Transaction Pooler)."
    )
    add_numbered(doc, "Inicie sesión en https://supabase.com y seleccione el proyecto del sistema de la piscina.")
    add_numbered(doc, "Ingrese a Project Settings → Database → Connection string (Pooler) para consultar Host, Port, Database y User.")
    add_numbered(doc, "Configure dichas credenciales en las variables SUPABASE_DB_* dentro del archivo .env en la raíz del proyecto (Sección 5.1).")
    add_numbered(doc, "Asegúrese de contar con salida TCP hacia aws-0-us-east-2.pooler.supabase.com por el puerto 5432 (o cambie a 6543 si la red local bloquea el 5432).")
    add_numbered(doc, "Compruebe la conexión desde consola:")
    add_code_block(
        doc,
        "python -c \"import sys; sys.path.insert(0, 'backend'); from app.db import get_connection; "
        "c = get_connection(); print('Conexión exitosa a Supabase' if c else 'Error de conexión')\""
    )

    # 4.4 Exportación desde Supabase
    add_heading_2(doc, "4.4 Exportación de Respaldo desde Supabase (pg_dump)")
    add_body(
        doc,
        "Para generar un respaldo actualizado directamente desde Supabase Cloud en formato SQL portable, ejecute el "
        "siguiente comando (las banderas --no-owner y --no-privileges evitan conflictos de roles internos de Supabase al restaurar en local):"
    )
    add_code_block(
        doc,
        "pg_dump -h aws-0-us-east-2.pooler.supabase.com -p 5432 \\\n"
        "  -U \"postgres.ofewfcnitgzipdrvrpxx\" -d postgres \\\n"
        "  -F p -b -v --no-owner --no-privileges -f \"backup_piscina.sql\""
    )

    # 4.5 BD Local
    add_heading_2(doc, "4.5 Creación y Restauración en Base de Datos Local (PostgreSQL)")
    add_body(
        doc,
        "Si se requiere ejecutar el sistema sin acceso a Internet (entorno 100% local), utilice cualquiera de las dos "
        "opciones siguientes con el archivo backup_piscina.sql:"
    )

    add_heading_3(doc, "Opción A: PostgreSQL Local con Docker (contenedor piscina-db - Recomendado)")
    add_code_block(
        doc,
        "# 1. Iniciar únicamente el servicio PostgreSQL 17 definido en docker-compose.yml\n"
        "docker compose up -d db\n\n"
        "# 2. Copiar y restaurar el respaldo completo dentro del contenedor\n"
        "docker cp backup_piscina.sql piscina-db:/backup_piscina.sql\n"
        "docker exec -i piscina-db psql -U postgres -d postgres -f /backup_piscina.sql\n\n"
        "# 3. Aplicar migraciones complementarias (idempotentes)\n"
        "docker cp backend/sql/auth_migration.sql piscina-db:/auth_migration.sql\n"
        "docker cp backend/sql/auto_registro_predicha.sql piscina-db:/auto_registro_predicha.sql\n"
        "docker exec -i piscina-db psql -U postgres -d postgres -c \"SET search_path TO piscina_lstm3,public;\" -f /auth_migration.sql\n"
        "docker exec -i piscina-db psql -U postgres -d postgres -c \"SET search_path TO piscina_lstm3,public;\" -f /auto_registro_predicha.sql"
    )

    add_heading_3(doc, "Opción B: PostgreSQL Nativo en Windows o Linux (psql / pgAdmin 4)")
    add_code_block(
        doc,
        "# 1. Crear la base de datos (o crearla visualmente desde pgAdmin 4)\n"
        "createdb -h 127.0.0.1 -p 5432 -U postgres postgres\n\n"
        "# 2. Importar esquema piscina_lstm3 y datos históricos\n"
        "psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -f backup_piscina.sql\n\n"
        "# 3. Aplicar migración de columna origen (si no existiera en el dump)\n"
        "psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -c \"SET search_path TO piscina_lstm3,public;\" -f backend/sql/auto_registro_predicha.sql"
    )
    add_callout(
        doc,
        "Nota al restaurar en local:",
        "Es normal que psql muestre advertencias sobre esquemas propios de Supabase (auth, storage o realtime) que no "
        "existen en PostgreSQL estándar; todas las tablas del esquema del proyecto (piscina_lstm3) se restauran íntegramente."
    )

    # 4.6 Cambio Cloud <-> Local y verificación
    add_heading_2(doc, "4.6 Cambio entre Base de Datos Cloud y Local + Verificación")
    add_body(
        doc,
        "Para alternar entre Supabase Cloud y PostgreSQL Local basta con modificar las 5 variables SUPABASE_DB_* en el "
        "archivo .env sin tocar una sola línea de código:"
    )
    add_styled_table(
        doc,
        ["Escenario de Ejecución", "SUPABASE_DB_HOST", "SUPABASE_DB_PORT", "SUPABASE_DB_USER"],
        [
            ("Nube (Supabase Cloud)", "aws-0-us-east-2.pooler.supabase.com", "5432 (o 6543)", "postgres.ofewfcnitgzipdrvrpxx"),
            ("Local Nativo (Windows / Linux)", "127.0.0.1", "5432", "postgres"),
            ("Local en Contenedores (Docker)", "db", "5432", "postgres"),
        ],
        [2.0, 2.15, 0.95, 1.4],
    )
    add_body(doc, "Verifique que las tablas y datos se restauraron correctamente consultando el esquema piscina_lstm3:")
    add_code_block(
        doc,
        "psql -h 127.0.0.1 -p 5432 -U postgres -d postgres -c \\\n"
        "  \"SELECT table_name FROM information_schema.tables WHERE table_schema = 'piscina_lstm3' ORDER BY table_name;\""
    )

    # =========================================================================
    # SECCIÓN 5: CONFIGURACIÓN ADICIONAL (VARIABLES, RED, API, IOT)
    # =========================================================================
    add_heading_1(doc, "5. Configuración Adicional: Variables de Entorno, Red, API y Servicios")

    # 5.1 Variables .env
    add_heading_2(doc, "5.1 Archivo Completo de Variables de Entorno (.env)")
    add_body(
        doc,
        "El archivo .env ubicado en la raíz (sistema-piscina/.env) centraliza la conexión a base de datos, seguridad JWT, "
        "servicio de correos SMTP en la nube (Gmail), hardware ESP32 y vigilancia de auto-registro horario de lecturas predichas:"
    )
    add_code_block(
        doc,
        "# --- 1. Base de Datos (Supabase Cloud por defecto) ---\n"
        "SUPABASE_DB_HOST=aws-0-us-east-2.pooler.supabase.com\n"
        "SUPABASE_DB_PORT=5432\n"
        "SUPABASE_DB_NAME=postgres\n"
        "SUPABASE_DB_USER=postgres.ofewfcnitgzipdrvrpxx\n"
        "SUPABASE_DB_PASSWORD=LSTM_piscinaIOT\n\n"
        "# --- 2. Seguridad JWT y CORS ---\n"
        "JWT_SECRET=cambia-esta-clave-en-produccion-usa-una-clave-propia\n"
        "JWT_EXPIRES_MINUTES=60\n"
        "CORS_ORIGINS=*\n\n"
        "# --- 3. Servicio de Correo SMTP en la Nube (Alertas y 2FA) ---\n"
        "SMTP_HOST=smtp.gmail.com\n"
        "SMTP_PORT=587\n"
        "SMTP_USER=tu_correo@gmail.com\n"
        "SMTP_PASSWORD=tu_clave_de_aplicacion_google\n"
        "SMTP_FROM=tu_correo@gmail.com\n"
        "SMTP_USE_TLS=true\n"
        "ALERT_EMAIL_TO=shakiraog2005@gmail.com\n"
        "ALERT_COOLDOWN_MINUTES=15\n\n"
        "# --- 4. Hardware IoT (ESP32 Dosificador y Cámara) ---\n"
        "ESP32_DOSIFICADOR_URL=http://10.0.0.119\n"
        "AUTO_START_CAMERA=false\n"
        "ESP32_CAM_URL=http://10.0.1.242:8080/video\n\n"
        "# --- 5. Auto-registro Horario de Lecturas Predichas (si no hay señal) ---\n"
        "AUTO_REGISTRO_PREDICHA_ENABLED=true\n"
        "AUTO_REGISTRO_HORA_INICIO=8\n"
        "AUTO_REGISTRO_HORA_FIN=20\n"
        "AUTO_REGISTRO_GRACIA_MINUTOS=5\n"
        "AUTO_REGISTRO_INTERVALO_SEG=60",
        font_size=8.6,
    )
    add_callout(
        doc,
        "Nota sobre correo SMTP (Gmail):",
        "Para utilizar Gmail como servidor SMTP en la nube, active la Verificación en 2 Pasos en su cuenta de Google "
        "y genere una 'Contraseña de aplicación' de 16 caracteres para asignarla a SMTP_PASSWORD."
    )

    # 5.2 Red, API, Firewall, Hardware
    add_heading_2(doc, "5.2 Configuración de Red, API, Puertos, Firewall y Hardware IoT")
    add_body(
        doc,
        "Para garantizar la comunicación entre el servidor FastAPI, los clientes web/móviles, los microcontroladores "
        "ESP32 y los servicios en la nube, verifique que los siguientes puertos estén habilitados en el firewall:"
    )
    add_styled_table(
        doc,
        ["Puerto / Protocolo", "Dirección", "Servicio", "Observaciones"],
        [
            ("3000 / TCP", "Entrada (LAN)", "Frontend Web (React / Nginx)", "Acceso de escritorio y móviles en red local."),
            ("8000 / TCP", "Entrada (LAN)", "Backend API (FastAPI + Swagger)", "Recepción de lecturas ESP32 (/lecturas) y API del Dashboard."),
            ("5432 o 6543 / TCP", "Salida / Local", "PostgreSQL / Supabase Cloud", "5432 conexión directa; 6543 Pooler alternativo ante bloqueos."),
            ("587 / TCP", "Salida (Cloud)", "Servidor SMTP (STARTTLS)", "Envío de alertas de desconexión de sensores y códigos 2FA."),
            ("80 y 8080 / TCP", "Salida (LAN)", "ESP32 Dosificador y ESP32-CAM", "Control de bomba/electroválvula y stream de video YOLOv8."),
        ],
        [1.3, 1.1, 1.75, 2.35],
    )
    add_body(doc, "Reglas rápidas de firewall (ejecutar como Administrador si otros equipos de la red no pueden conectarse):")
    add_code_block(
        doc,
        "# Windows (PowerShell como Administrador):\n"
        "New-NetFirewallRule -DisplayName \"Piscina Frontend 3000\" -Direction Inbound -Protocol TCP -LocalPort 3000 -Action Allow\n"
        "New-NetFirewallRule -DisplayName \"Piscina Backend 8000\"  -Direction Inbound -Protocol TCP -LocalPort 8000 -Action Allow\n\n"
        "# Linux (Ubuntu con UFW):\n"
        "sudo ufw allow 3000/tcp && sudo ufw allow 8000/tcp"
    )
    add_body(
        doc,
        "En el firmware del ESP32 (backend/iot/esp32/main.py y backend/iot/esp32/firmware_dosificador/firmware_dosificador.ino), "
        "actualice las constantes SSID, PASSWORD y API_URL con las credenciales Wi-Fi y la IP local del equipo servidor "
        "(ejemplo: http://192.168.1.50:8000/lecturas).",
        bold_prefix="Configuración del nodo ESP32: "
    )

    # 5.3 Verificación, Credenciales y Simulador
    add_heading_2(doc, "5.3 Verificación de la Instalación, Credenciales Iniciales y Simulador IoT")
    add_body(doc, "Una vez iniciados los servicios, realice las siguientes comprobaciones:")
    add_numbered(doc, "Verifique la salud del Backend abriendo http://localhost:8000/health (debe responder {\"status\": \"ok\"}) y la documentación interactiva en http://localhost:8000/docs.")
    add_numbered(doc, "Verifique el estado del auto-registro horario en http://localhost:8000/api/auto-registro/estado.")
    add_numbered(doc, "Acceda a la aplicación web en http://localhost:3000 e inicie sesión con las credenciales administrativas:")

    add_styled_table(
        doc,
        ["Parámetro de Acceso", "Valor Configurado"],
        [
            ("URL de la Aplicación Web", "http://localhost:3000"),
            ("Documentación API (Swagger)", "http://localhost:8000/docs"),
            ("Correo Administrador", "shakiraog2005@gmail.com"),
            ("Contraseña Inicial", "admin1234"),
            ("Rol Asignado", "Administrador (ADM) — acceso total a monitoreo, dosificación, usuarios y auditoría"),
        ],
        [2.2, 4.3],
    )

    add_body(doc, "Para demostraciones en laboratorio sin sumergir las sondas físicas, ejecute el simulador de telemetría IoT:")
    add_code_block(
        doc,
        "# Enviar secuencia de lecturas simuladas hacia el servidor local\n"
        "python backend/iot/simulador_api.py --escenario normal --pausa 3"
    )

    # =========================================================================
    # SECCIÓN 6: SOLUCIÓN DE PROBLEMAS COMUNES
    # =========================================================================
    add_heading_1(doc, "6. Solución de Problemas Comunes (Troubleshooting)")
    add_styled_table(
        doc,
        ["Problema", "Causa Probable", "Solución Recomendada"],
        [
            (
                "El software no inicia o falla importación de módulos",
                "Entorno virtual no activado, dependencias faltantes o versión incompatible de Python/Node.",
                "Active .venv, ejecute 'pip install -r backend/requirements.txt' y 'npm install' en frontend. Revise los logs de consola o 'docker compose logs -f'."
            ),
            (
                "Fallo de conexión a Supabase Cloud",
                "Puerto 5432 bloqueado por firewall/red o credenciales incorrectas en .env.",
                "Cambie en .env SUPABASE_DB_PORT=6543 (Session Pooler), verifique salida a Internet o cambie a PostgreSQL local siguiendo la Sección 4.5."
            ),
            (
                "Puerto 8000 o 3000 ocupado",
                "Una instancia previa de Uvicorn, Node o Docker sigue ejecutándose.",
                "En Windows ejecute: taskkill /F /IM python.exe /IM node.exe (o 'docker compose down'). En Linux: fuser -k 8000/tcp 3000/tcp."
            ),
            (
                "Error de red o bloqueo CORS desde otro dispositivo",
                "Firewall bloqueando puertos 3000/8000 o CORS restringido.",
                "Verifique que CORS_ORIGINS=* esté activo en .env y habilite los puertos 3000 y 8000 en el firewall del sistema (Sección 5.2)."
            ),
            (
                "Sensores sin señal durante la jornada",
                "Pérdida de Wi-Fi o desconexión física del ESP32.",
                "El servicio de auto-registro horario registrará automáticamente la hora predicha tras el margen de gracia (5 min) con etiqueta 'Predicha' y notificará por correo."
            ),
            (
                "Cuenta bloqueada temporalmente",
                "Se superó el límite de intentos fallidos de inicio de sesión.",
                "Espere 5 minutos para el desbloqueo automático de seguridad o solicite restablecimiento a un usuario Administrador."
            ),
            (
                "No llegan los correos de alerta / 2FA",
                "Contraseña normal de Gmail usada en lugar de Contraseña de Aplicación o puerto 587 bloqueado.",
                "Genere una App Password de 16 caracteres en la cuenta de Google y verifique SMTP_USE_TLS=true y SMTP_PORT=587 en .env."
            ),
        ],
        [1.65, 1.9, 2.95],
    )

    # =========================================================================
    # SECCIÓN 7: ENTREGA EN DIGITAL DEL PROYECTO DE GRADO
    # =========================================================================
    doc.add_page_break()
    add_heading_1(doc, "7. Guía para la Entrega en Digital del Proyecto de Grado")
    add_body(
        doc,
        "En cumplimiento de las disposiciones oficiales de Taller de Graduación II, el proyecto completo deberá "
        "entregarse en formato físico digital (memoria Flash USB o disco DVD), debidamente organizado, libre de "
        "virus y listo para su verificación en cualquier equipo estándar."
    )

    add_heading_2(doc, "7.1 Datos Oficiales y Consideraciones de Entrega")
    add_styled_table(
        doc,
        ["Concepto", "Detalle Oficial"],
        [
            ("Fecha de Entrega Física (USB / DVD)", "Miércoles 2 de diciembre de 2026"),
            ("Hora y Lugar", "17:00 · Aula A-303"),
            ("Entrega del Manual de Instalación", "Plataforma académica (vence miércoles 2 de diciembre de 2026 a las 18:30)"),
            ("Medio de Almacenamiento", "Memoria Flash USB o DVD (el medio físico NO será devuelto al estudiante)"),
            ("Restricción de Envío", "No se aceptan entregas del proyecto digital por correo electrónico ni por Teams"),
            ("Integridad del Dispositivo", "Debe estar completamente libre de virus, legible en Windows/Linux estándar y claramente rotulado"),
        ],
        [2.2, 4.3],
    )

    add_heading_2(doc, "7.2 Rótulo Oficial del Dispositivo Físico (USB / DVD)")
    add_code_block(
        doc,
        "========================================================================\n"
        "              PROYECTO DE GRADO - ENTREGA DIGITAL FINAL                 \n"
        "========================================================================\n"
        "Estudiante:   Ayana Shakira Orosco Gutierrez\n"
        "Carrera:      Ingeniería de Sistemas Informáticos\n"
        "Proyecto:     Sistema IoT de Monitoreo y Dosificación Automática de\n"
        "              Químicos para Piscinas mediante Redes Neuronales LSTM\n"
        "              (Caso: Piscina Playa Azul)\n"
        "Fecha:        Miércoles 02 de Diciembre de 2026\n"
        "Lugar / Hora: Aula A-303 · 17:00\n"
        "========================================================================",
        font_size=8.8,
    )

    add_heading_2(doc, "7.3 Estructura Recomendada de Carpetas en la Memoria USB / DVD")
    add_body(doc, "La raíz del dispositivo de entrega debe organizarse con la siguiente estructura de carpetas:")
    add_code_block(
        doc,
        "SISTEMA_PISCINA_IOT_LSTM/\n"
        "├── 1_Codigo_Fuente/\n"
        "│   ├── backend/                        (API FastAPI, servicios, modelos LSTM, YOLOv8 e IoT)\n"
        "│   ├── frontend/                       (Aplicación Web React 19 + Vite + TailwindCSS)\n"
        "│   ├── tests/                          (Pruebas automatizadas unitarias e integración)\n"
        "│   ├── docker-compose.yml              (Orquestación completa con contenedores Docker)\n"
        "│   ├── .env.example                    (Plantilla de variables de entorno Cloud y Local)\n"
        "│   └── README.md                       (Documentación técnica rápida del repositorio)\n"
        "├── 2_Backups_BD/\n"
        "│   ├── backup_piscina.sql              (Respaldo completo PostgreSQL esquema piscina_lstm3)\n"
        "│   ├── auth_migration.sql              (Script de autenticación, roles y auditoría)\n"
        "│   └── auto_registro_predicha.sql      (Script columna origen para lecturas predichas)\n"
        "├── 3_Datasets/\n"
        "│   ├── dataset_piscina.csv             (Dataset histórico diario fisicoquímico y dosis)\n"
        "│   ├── dataset_piscina_por_horas.csv   (Dataset consolidado por franjas horarias)\n"
        "│   ├── dataset_mediciones_horas.csv    (Registros horarios de sensores)\n"
        "│   └── dataset_dosificacion_diaria.csv (Historial de dosificación de químicos)\n"
        "├── 4_Ejecutables_Demo/\n"
        "│   ├── INICIAR_SISTEMA_WINDOWS.bat     (Lanzador automatizado de un clic para Windows)\n"
        "│   ├── INICIAR_SISTEMA_LINUX.sh        (Lanzador automatizado para Linux)\n"
        "│   └── Modelos_Entrenados/             (lstm_piscina_model.pth, scaler_x/y.joblib, XGBoost)\n"
        "└── 5_Manual_de_Instalacion/\n"
        "    ├── MANUAL_DE_INSTALACION.docx      (Manual técnico editable en Word)\n"
        "    ├── MANUAL_DE_INSTALACION.pdf       (Manual técnico en formato PDF)\n"
        "    ├── GUIA_MIGRACION_BD_LOCAL.md      (Guía detallada de migración Supabase -> Local)\n"
        "    └── Pruebas_Iteracion_1_a_5.xlsx    (Matrices de validación y pruebas de calidad)",
        font_size=8.3,
    )

    add_heading_2(doc, "7.4 Lista de Verificación Previa a la Entrega")
    add_bullet(doc, "Se excluyeron carpetas pesadas regenerables (node_modules, .venv, __pycache__) si el espacio en DVD es limitado, conservando requirements.txt y package.json.", bold_prefix="[  ] Limpieza del paquete: ")
    add_bullet(doc, "El archivo backup_piscina.sql se restauró con éxito en una prueba limpia y los modelos .pth / .joblib están incluidos.", bold_prefix="[  ] Integridad de BD y modelos: ")
    add_bullet(doc, "El USB o DVD fue escaneado con antivirus y verificado en una segunda computadora.", bold_prefix="[  ] Verificación de lectura y antivirus: ")
    add_bullet(doc, "El dispositivo físico cuenta con el rótulo visible con nombre completo, nombre del proyecto y fecha de entrega (02/12/2026).", bold_prefix="[  ] Rotulado físico completo: ")

    for out_path in output_paths:
        os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
        doc.save(out_path)
        print(f"[OK] Generado: {out_path}")


if __name__ == "__main__":
    script_dir = os.path.dirname(os.path.abspath(__file__))
    destinos = [
        os.path.join(script_dir, "MANUAL_DE_INSTALACION.docx"),
        r"C:\DiscoD\Ayana\UNIVERSIDAD\8voSemestre\TALLER II\MANUAL\MANUAL_DE_INSTALACION_OROSCO_GUTIERREZ_AYANA_SHAKIRA.docx",
    ]
    create_manual_docx(destinos)
