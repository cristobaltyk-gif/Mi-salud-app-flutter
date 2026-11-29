/// lib/web/atencion_pagina.dart — GENERADO por herramientas/pagina_atencion/generar.py
///
/// Página de atención que ve el profesional en una consulta sin conexión:
/// la misma pantalla "Atención Clínica" de la Ficha, sin dictado ni Claude.
library;

const String atencionPagina = r'''<!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>HypokratIA · Atención Clínica</title><style>/* ============================================================
   dashboard-atencion.css — ICA Clínica · Diseño médico premium
   ============================================================ */

@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@300;400;500;600&family=DM+Mono:wght@400;500&display=swap');

/* ── TOKENS ── */
:root {
  --da-sidebar-bg:    #0d1b2a;
  --da-sidebar-w:     272px;
  --da-bg:            #f1f4f8;
  --da-accent:        #3b82f6;
  --da-accent-dim:    rgba(59, 130, 246, 0.1);
  --da-accent-hover:  #60a5fa;
  --da-danger:        #ef4444;
  --da-success:       #10b981;
  --da-claude:        #7c3aed;
  --da-claude-dim:    rgba(124, 58, 237, 0.1);
  --da-text-primary:  #0f172a;
  --da-text-muted:    #64748b;
  --da-text-light:    #94a3b8;
  --da-panel-bg:      #ffffff;
  --da-border:        #e2e8f0;
  --da-radius:        12px;
  --da-radius-sm:     8px;
  --da-shadow:        0 1px 3px rgba(0,0,0,0.06), 0 4px 12px rgba(0,0,0,0.04);
  --da-font:          'DM Sans', sans-serif;
  --da-mono:          'DM Mono', monospace;
}

/* ── RESET ── */
.da-root * {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}

/* ── LAYOUT ── */
.da-root {
  display: flex;
  min-height: 100vh;
  background: var(--da-bg);
  font-family: var(--da-font);
  color: var(--da-text-primary);
}

/* ============================================================
   SIDEBAR
   ============================================================ */
.da-sidebar {
  width: var(--da-sidebar-w);
  min-height: 100vh;
  background: var(--da-sidebar-bg);
  display: flex;
  flex-direction: column;
  padding: 24px 18px;
  position: sticky;
  top: 0;
  gap: 24px;
  flex-shrink: 0;
  overflow-y: auto;
}

/* Brand */
.da-brand {
  display: flex;
  align-items: center;
  gap: 10px;
  padding-bottom: 20px;
  border-bottom: 1px solid rgba(255,255,255,0.06);
}

.da-brand-icon {
  width: 34px;
  height: 34px;
  background: var(--da-accent-dim);
  border-radius: 9px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--da-accent);
  flex-shrink: 0;
}

.da-brand-label {
  font-size: 13px;
  font-weight: 600;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  color: #e2e8f0;
}

/* Patient */
.da-patient-card {
  display: flex;
  align-items: center;
  gap: 11px;
  background: rgba(255,255,255,0.05);
  border: 1px solid rgba(255,255,255,0.08);
  border-radius: var(--da-radius-sm);
  padding: 12px;
}

.da-avatar {
  width: 38px;
  height: 38px;
  border-radius: 50%;
  background: var(--da-accent);
  color: #fff;
  font-size: 16px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.da-patient-name {
  font-size: 12.5px;
  font-weight: 600;
  color: #f1f5f9;
  line-height: 1.3;
}

.da-patient-rut {
  font-size: 11px;
  color: var(--da-text-light);
  font-family: var(--da-mono);
  margin-top: 2px;
}

/* Meta */
.da-meta-list {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.da-meta-item {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  gap: 8px;
}

.da-meta-label {
  font-size: 10.5px;
  font-weight: 500;
  text-transform: uppercase;
  letter-spacing: 0.06em;
  color: rgba(255,255,255,0.28);
  flex-shrink: 0;
}

.da-meta-value {
  font-size: 12px;
  color: #cbd5e1;
  text-align: right;
}

/* Tools */
.da-tools {
  display: flex;
  flex-direction: column;
  gap: 8px;
  border-top: 1px solid rgba(255,255,255,0.06);
  padding-top: 20px;
}

.da-tools-label {
  font-size: 10px;
  font-weight: 600;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  color: rgba(255,255,255,0.25);
  margin-bottom: 4px;
}

.da-tool-btn {
  display: flex;
  align-items: center;
  gap: 9px;
  width: 100%;
  padding: 10px 13px;
  border-radius: var(--da-radius-sm);
  font-family: var(--da-font);
  font-size: 13px;
  font-weight: 500;
  cursor: pointer;
  border: 1px solid rgba(255,255,255,0.08);
  background: rgba(255,255,255,0.05);
  color: #94a3b8;
  transition: all 0.16s ease;
  position: relative;
}

.da-tool-btn:hover:not(:disabled) {
  background: rgba(255,255,255,0.09);
  color: #e2e8f0;
  border-color: rgba(255,255,255,0.15);
}

.da-tool-btn:disabled {
  opacity: 0.4;
  cursor: not-allowed;
}

.da-tool-btn--recording {
  background: rgba(239, 68, 68, 0.12) !important;
  border-color: rgba(239, 68, 68, 0.3) !important;
  color: #fca5a5 !important;
}

.da-tool-btn--claude {
  background: var(--da-claude-dim) !important;
  border-color: rgba(124, 58, 237, 0.25) !important;
  color: #c4b5fd !important;
}

.da-tool-btn--claude:hover:not(:disabled) {
  background: rgba(124, 58, 237, 0.18) !important;
  color: #ddd6fe !important;
}

.da-tool-icon {
  display: flex;
  align-items: center;
  flex-shrink: 0;
}

.da-recording-dot {
  width: 7px;
  height: 7px;
  background: #ef4444;
  border-radius: 50%;
  margin-left: auto;
  animation: da-pulse 1.2s ease-in-out infinite;
}

@keyframes da-pulse {
  0%, 100% { opacity: 1; transform: scale(1); }
  50%       { opacity: 0.4; transform: scale(0.7); }
}

/* Sidebar actions */
.da-sidebar-actions {
  display: flex;
  flex-direction: column;
  gap: 8px;
  border-top: 1px solid rgba(255,255,255,0.06);
  padding-top: 20px;
  margin-top: auto;
}

.da-btn-save,
.da-btn-modify,
.da-btn-cancel {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 7px;
  width: 100%;
  padding: 10px 16px;
  border-radius: var(--da-radius-sm);
  font-family: var(--da-font);
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
  border: none;
  transition: all 0.16s ease;
}

.da-btn-save {
  background: var(--da-accent);
  color: #fff;
}

.da-btn-save:hover {
  background: var(--da-accent-hover);
  transform: translateY(-1px);
  box-shadow: 0 4px 14px rgba(59, 130, 246, 0.35);
}

.da-btn-modify {
  background: rgba(255,255,255,0.07);
  color: #94a3b8;
  border: 1px solid rgba(255,255,255,0.1);
}

.da-btn-modify:hover {
  background: rgba(255,255,255,0.11);
  color: #e2e8f0;
}

.da-btn-cancel {
  background: transparent;
  color: rgba(255,255,255,0.25);
  font-weight: 400;
  font-size: 12.5px;
}

.da-btn-cancel:hover {
  color: rgba(255,255,255,0.5);
}

/* ============================================================
   MAIN
   ============================================================ */
.da-main {
  flex: 1;
  padding: 32px 36px;
  overflow-y: auto;
}

.da-main-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 28px;
}

.da-title {
  font-size: 21px;
  font-weight: 600;
  color: var(--da-text-primary);
  letter-spacing: -0.02em;
}

.da-badge {
  font-size: 10.5px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--da-success);
  background: rgba(16, 185, 129, 0.1);
  border: 1px solid rgba(16, 185, 129, 0.22);
  border-radius: 20px;
  padding: 3px 10px;
}

/* Grid */
.da-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}

/* Panel */
.da-panel {
  background: var(--da-panel-bg);
  border-radius: var(--da-radius);
  border: 1px solid var(--da-border);
  box-shadow: var(--da-shadow);
  display: flex;
  flex-direction: column;
  overflow: hidden;
  transition: box-shadow 0.18s ease, border-color 0.18s ease;
}

.da-panel:hover {
  box-shadow: 0 2px 8px rgba(0,0,0,0.07), 0 8px 20px rgba(0,0,0,0.05);
}

.da-panel:focus-within {
  border-color: var(--da-accent);
  box-shadow: 0 0 0 3px var(--da-accent-dim), 0 4px 12px rgba(0,0,0,0.06);
}

.da-panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 16px;
  border-bottom: 1px solid var(--da-border);
  background: #fafbfc;
}

.da-panel-title {
  font-size: 12.5px;
  font-weight: 600;
  color: var(--da-text-muted);
  text-transform: uppercase;
  letter-spacing: 0.06em;
}

.da-print-btn {
  display: flex;
  align-items: center;
  gap: 5px;
  background: none;
  border: 1px solid var(--da-border);
  border-radius: 6px;
  padding: 4px 9px;
  font-family: var(--da-font);
  font-size: 11.5px;
  font-weight: 500;
  color: var(--da-text-muted);
  cursor: pointer;
  transition: all 0.15s ease;
}

.da-print-btn:hover {
  background: var(--da-accent-dim);
  border-color: var(--da-accent);
  color: var(--da-accent);
}

/* Textarea — crece con el contenido, nunca oculta texto */
.da-textarea {
  width: 100%;
  padding: 14px 16px;
  border: none;
  outline: none;
  resize: none;
  font-family: var(--da-font);
  font-size: 13.5px;
  line-height: 1.7;
  color: var(--da-text-primary);
  background: transparent;
  overflow-y: auto;
  min-height: 80px;
}

.da-textarea::placeholder {
  color: #c8cfd8;
  font-size: 13px;
}

/* ============================================================
   RESPONSIVE
   ============================================================ */
@media (max-width: 1100px) {
  .da-grid {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 820px) {
  .da-root {
    flex-direction: column;
  }

  .da-sidebar {
    width: 100%;
    min-height: auto;
    position: static;
    padding: 20px;
  }

  .da-sidebar-actions {
    flex-direction: row;
    margin-top: 0;
  }

  .da-main {
    padding: 24px 16px;
  }
}
/* ── ODONTOGRAMA — agregar a dashboard-atencion.css ── */

.da-odontograma {
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding: 12px 8px;
  background: #fafafa;
  border: 1px solid #e5e5e5;
  border-radius: 8px;
  margin-bottom: 8px;
}

.da-odontograma-mitad {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.da-odontograma-fila {
  display: flex;
  justify-content: center;
  gap: 3px;
}

.da-odontograma-linea-media {
  height: 1px;
  background: #d0d0d0;
  margin: 4px 12px;
}

.da-diente {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
  padding: 4px 2px;
  width: 30px;
  background: transparent;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  color: #9a9a9a;
  transition: background 0.15s, color 0.15s, transform 0.1s;
}

.da-diente:hover {
  background: #eef2ff;
  color: #6366f1;
}

.da-diente:active {
  transform: scale(0.94);
}

.da-diente--activo {
  color: #4f46e5;
  background: #e0e7ff;
}

.da-diente-num {
  font-size: 10px;
  font-weight: 600;
  line-height: 1;
}

.da-diente:focus-visible {
  outline: 2px solid #6366f1;
  outline-offset: 1px;
}

.da-textarea--compacta {
  min-height: 32px;
}
/* ── ODONTOGRAMA — agregar a dashboard-atencion.css ── */

.da-odontograma {
  display: flex;
  flex-direction: column;
  gap: 6px;
  padding: 12px 8px;
  background: #fafafa;
  border: 1px solid #e5e5e5;
  border-radius: 8px;
  margin-bottom: 8px;
}

.da-odontograma-mitad {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.da-odontograma-fila {
  display: flex;
  justify-content: center;
  gap: 3px;
}

.da-odontograma-linea-media {
  height: 1px;
  background: #d0d0d0;
  margin: 4px 12px;
}

.da-diente {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
  padding: 4px 2px;
  width: 30px;
  background: transparent;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  color: #9a9a9a;
  transition: background 0.15s, color 0.15s, transform 0.1s;
}

.da-diente:hover {
  background: #eef2ff;
  color: #6366f1;
}

.da-diente:active {
  transform: scale(0.94);
}

.da-diente--activo {
  color: #4f46e5;
  background: #e0e7ff;
}

.da-diente-num {
  font-size: 10px;
  font-weight: 600;
  line-height: 1;
}

.da-diente:focus-visible {
  outline: 2px solid #6366f1;
  outline-offset: 1px;
}

.da-textarea--compacta {
  min-height: 32px;
}

.da-odontograma-protocolos {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.da-odontograma-protocolo-item {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.da-odontograma-protocolo-label {
  font-size: 11px;
  font-weight: 700;
  color: #4f46e5;
  background: #eef2ff;
  border-radius: 4px;
  padding: 2px 8px;
  width: fit-content;
}
/* ══════════════════════════════════════════════════════════════════════
   EDITOR DE MEDICAMENTOS ESTRUCTURADOS — v2, mayor especificidad
   Reemplaza el bloque anterior por este en dashboard-atencion.css.
   Se usa .da-panel .da-medicamentos-editor como prefijo y box-sizing +
   altura/line-height explícitos para ganarle a cualquier regla global
   de inputs que exista en el resto del sitio.
   ══════════════════════════════════════════════════════════════════════ */

.da-panel .da-medicamentos-editor {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.da-panel .da-medicamentos-vacio {
  font-size: 13px;
  color: #94a3b8;
  font-style: italic;
  margin: 4px 0 8px;
}

.da-panel .da-medicamento-row {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 8px;
  padding: 10px 0;
  border-bottom: 1px solid #f1f5f9;
}

.da-panel .da-medicamento-row input.da-med-input {
  box-sizing: border-box;
  height: 36px;
  min-height: 36px;
  max-height: 36px;
  line-height: 20px;
  border: 1px solid #e2e8f0;
  border-radius: 6px;
  padding: 0 10px;
  font-size: 13px;
  font-family: inherit;
  color: #0f172a;
  outline: none;
  background: #fff;
  transition: border-color 0.15s;
}

.da-panel .da-medicamento-row input.da-med-input:focus {
  border-color: #1B3B8C;
}

.da-panel .da-medicamento-row input.da-med-input--nombre {
  flex: 1.6 1 160px;
  min-width: 150px;
  width: auto;
}

.da-panel .da-medicamento-row input.da-med-input--dosis {
  flex: 1.2 1 120px;
  min-width: 110px;
  width: auto;
}

.da-panel .da-medicamento-row input.da-med-input--numero {
  flex: 0 0 56px;
  width: 56px;
  min-width: 56px;
  text-align: center;
  padding: 0 4px;
}

/* Chrome/Safari: oculta las flechitas del input number */
.da-panel .da-med-input--numero::-webkit-outer-spin-button,
.da-panel .da-med-input--numero::-webkit-inner-spin-button {
  -webkit-appearance: none;
  margin: 0;
}
.da-panel .da-med-input--numero[type="number"] {
  -moz-appearance: textfield;
}

.da-panel .da-med-frecuencia,
.da-panel .da-med-duracion {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12.5px;
  color: #64748b;
  white-space: nowrap;
  flex: 0 0 auto;
}

.da-panel .da-med-eliminar {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 28px;
  height: 28px;
  min-width: 28px;
  border: none;
  background: none;
  color: #94a3b8;
  border-radius: 6px;
  cursor: pointer;
  margin-left: auto;
  flex-shrink: 0;
  transition: background 0.15s, color 0.15s;
}

.da-panel .da-med-eliminar:hover {
  background: #fef2f2;
  color: #dc2626;
}

.da-panel .da-med-agregar {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  margin-top: 4px;
  padding: 9px 14px;
  border: 1px dashed #cbd5e1;
  border-radius: 8px;
  background: none;
  color: #1B3B8C;
  font-size: 13px;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.15s, border-color 0.15s;
}

.da-panel .da-med-agregar:hover {
  background: #f0fdf9;
  border-color: #0f766e;
}

.da-panel .da-med-preview {
  margin-top: 12px;
  padding: 12px 14px;
  background: #f8fafc;
  border: 1px solid #f1f5f9;
  border-radius: 8px;
}

.da-panel .da-med-preview-label {
  margin: 0 0 6px;
  font-size: 10px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.1em;
  color: #94a3b8;
}

.da-panel .da-med-preview-texto {
  margin: 0;
  font-size: 13px;
  color: #0f172a;
  line-height: 1.6;
  white-space: pre-wrap;
}

/* Mobile: apilar nombre/dosis en su propia línea completa */
@media (max-width: 480px) {
  .da-panel .da-medicamento-row {
    flex-direction: column;
    align-items: stretch;
  }
  .da-panel .da-medicamento-row input.da-med-input--nombre,
  .da-panel .da-medicamento-row input.da-med-input--dosis {
    width: 100%;
    min-width: 0;
    flex: none;
  }
  .da-panel .da-med-frecuencia,
  .da-panel .da-med-duracion {
    justify-content: flex-start;
    width: 100%;
  }
  .da-panel .da-med-eliminar {
    align-self: flex-end;
    margin-left: 0;
    margin-top: -4px;
  }
   }
     

/* ============================================================
   Botón único de dictado (PC y móvil) + vista móvil estilo app
   (components/atencion/ControlesAtencion.jsx)
   ============================================================ */
.da-link-reordenar {
  align-self: flex-start;
  background: none;
  border: none;
  color: #a5b4fc;
  font-family: var(--da-font);
  font-size: 12px;
  cursor: pointer;
  padding: 2px 4px;
  opacity: .85;
}
.da-link-reordenar:hover:not(:disabled) { opacity: 1; text-decoration: underline; }
.da-link-reordenar:disabled { opacity: .35; cursor: default; }

/* Solo móvil: ocultos en el PC */
.da-barra-movil, .da-bm-fondo { display: none; }

@media (max-width: 820px) {
  /* Arriba: barra delgada con el paciente; al tocarla se despliegan sus datos */
  .da-sidebar {
    position: sticky;
    top: 0;
    z-index: 30;
    padding: 8px 12px;
    gap: 12px;
    max-height: 75vh;
    box-shadow: 0 2px 10px rgba(0,0,0,.25);
  }
  .da-sidebar > .da-brand,
  .da-sidebar > .da-tools,
  .da-sidebar > .da-sidebar-actions,
  .da-sidebar:not(.da-sidebar--abierta) > :not(.da-patient-card) { display: none; }
  .da-patient-card {
    padding: 8px 10px;
    cursor: pointer;
    position: relative;
    padding-right: 34px;
  }
  .da-patient-card::after {
    content: "▾";
    position: absolute;
    right: 12px;
    top: 50%;
    transform: translateY(-50%);
    color: #94a3b8;
    font-size: 14px;
    transition: transform .2s;
  }
  .da-sidebar--abierta .da-patient-card::after { transform: translateY(-50%) rotate(180deg); }
  .da-avatar { width: 34px !important; height: 34px !important; font-size: 14px !important; }

  /* El registro ocupa la pantalla; espacio para la barra de abajo */
  .da-main { padding: 14px 10px calc(92px + env(safe-area-inset-bottom)) !important; }
  .da-main-header { margin-bottom: 12px; }
  .da-title { font-size: 20px !important; }

  /* Abajo: barra fija estilo app */
  .da-barra-movil {
    display: flex;
    position: fixed;
    left: 0; right: 0; bottom: 0;
    z-index: 40;
    background: #fff;
    border-top: 1px solid var(--da-border);
    box-shadow: 0 -4px 16px rgba(15,23,42,.08);
    padding: 6px 6px calc(6px + env(safe-area-inset-bottom));
    gap: 4px;
  }
  .da-root .da-bm-btn {
    flex: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 3px;
    min-height: 56px;
    padding: 6px 2px;
    border: none;
    border-radius: 12px;
    background: transparent;
    color: var(--da-text-muted);
    font-family: var(--da-font);
    font-size: 11.5px;
    font-weight: 600;
    cursor: pointer;
    -webkit-tap-highlight-color: transparent;
  }
  .da-root .da-bm-btn:disabled { opacity: .45; }
  .da-bm-icono { display: flex; }
  .da-bm-icono svg { width: 20px; height: 20px; }
  .da-root .da-bm-dictar { color: var(--da-accent); }
  .da-root .da-bm-dictar--grabando { background: #fee2e2; color: var(--da-danger); animation: da-bm-pulso 1.4s infinite; }
  .da-root .da-bm-dictar--ordenando { background: #ede9fe; color: var(--da-claude); opacity: 1; }
  .da-root .da-bm-guardar { background: var(--da-accent); color: #fff; }
  @keyframes da-bm-pulso { 50% { background: #fecaca; } }

  /* Menú "Más": hoja desde abajo */
  .da-bm-fondo {
    display: flex;
    position: fixed;
    inset: 0;
    z-index: 50;
    background: rgba(15,23,42,.45);
    align-items: flex-end;
  }
  .da-bm-hoja {
    width: 100%;
    background: #fff;
    border-radius: 18px 18px 0 0;
    padding: 10px 12px calc(12px + env(safe-area-inset-bottom));
    display: flex;
    flex-direction: column;
    gap: 6px;
  }
  .da-root .da-bm-opcion {
    width: 100%;
    text-align: left;
    padding: 15px 14px;
    border: none;
    border-radius: 12px;
    background: #f8fafc;
    color: var(--da-text-primary);
    font-family: var(--da-font);
    font-size: 15px;
    font-weight: 500;
    cursor: pointer;
  }
  .da-root .da-bm-opcion--peligro { color: var(--da-danger); }
  .da-root .da-bm-opcion--cerrar { background: transparent; text-align: center; color: var(--da-text-muted); }
}

/* v2 — arreglos de tarjetas (PC y móvil) */
.da-panel .da-panel-header .da-print-btn {
  width: auto;
  flex: 0 0 auto;
  margin: 0 0 0 auto;
  min-height: 0;
}
.da-panel .da-panel-title { flex: 1 1 auto; min-width: 0; }
.da-panel .da-medicamentos-editor { padding: 12px 16px 14px; }

@media (max-width: 820px) {
  .da-grid { gap: 12px !important; }
  .da-panel-header { padding: 10px 14px; }
  .da-textarea { font-size: 15px; padding: 12px 14px; }
  /* Guardar: botón destacado pero sin bloque pesado */
  .da-root .da-bm-guardar {
    flex: 1.15;
    margin: 4px 2px;
    min-height: 48px;
    border-radius: 14px;
    box-shadow: 0 4px 12px rgba(59,130,246,.3);
  }
  .da-barra-movil { padding-left: 8px; padding-right: 8px; }
}

/* login.css define estilos globales para todo <button> (ancho 100 %, fondo
   azul, sombra al pasar): en la atención cada botón usa los suyos */
.da-root .da-link-reordenar,
.da-root .da-bm-btn,
.da-root .da-print-btn { width: auto; }
.da-root .da-link-reordenar:hover,
.da-root .da-bm-btn:hover,
.da-root .da-bm-opcion:hover,
.da-root .da-print-btn:hover { transform: none; box-shadow: none; }
.da-root .da-bm-guardar:hover { box-shadow: 0 4px 12px rgba(59,130,246,.3); }

/* ── CIE-10 bajo el diagnóstico (components/atencion/Cie10Selector.jsx) ── */
.cie10 { padding: 4px 16px 14px; font-size: 13px; }
.cie10-etiquetas { display: flex; flex-wrap: wrap; align-items: center; gap: 6px; }
.cie10-titulo { font-size: 11px; font-weight: 700; letter-spacing: .04em; color: #64748b; }
.cie10-vacio { color: #94a3b8; font-size: 12px; }
.cie10-etiqueta {
  display: inline-flex; align-items: center; gap: 6px; max-width: 100%;
  background: #eff6ff; border: 1px solid #bfdbfe; color: #1e3a8a;
  border-radius: 999px; padding: 3px 4px 3px 10px; line-height: 1.3;
}
.cie10-etiqueta strong { font-weight: 700; }
.cie10 .cie10-etiqueta button {
  width: 20px !important; height: 20px; min-width: 0; padding: 0 !important; margin: 0 !important;
  border: none !important; border-radius: 50% !important; background: transparent !important;
  color: #64748b !important; font-size: 11px !important; cursor: pointer; box-shadow: none !important;
}
.cie10 .cie10-etiqueta button:hover { background: #dbeafe !important; color: #1e3a8a !important; }
.cie10 .cie10-agregar, .cie10 .cie10-cerrar {
  width: auto !important; padding: 3px 10px !important; margin: 0 !important; font-size: 12px !important;
  border: 1px dashed #93c5fd !important; border-radius: 999px !important; background: #fff !important;
  color: #2563eb !important; cursor: pointer; box-shadow: none !important; font-weight: 600;
}
.cie10-buscador { position: relative; display: flex; gap: 6px; margin-top: 6px; flex-wrap: wrap; }
.cie10-buscador input {
  flex: 1; min-width: 180px; padding: 7px 10px; border: 1px solid #cbd5e1; border-radius: 8px;
  font-size: 13px; background: #fff; color: #0f172a;
}
.cie10-resultados {
  flex-basis: 100%; margin: 2px 0 0; padding: 4px;
  list-style: none; background: #fff; border: 1px solid #e2e8f0; border-radius: 10px;
  box-shadow: 0 10px 25px rgba(15,23,42,.12); max-height: 260px; overflow-y: auto;
}
.cie10 .cie10-resultados button {
  display: block; width: 100% !important; text-align: left; padding: 7px 8px !important; margin: 0 !important;
  border: none !important; border-radius: 6px !important; background: transparent !important;
  color: #0f172a !important; font-size: 13px !important; font-weight: 400; cursor: pointer; box-shadow: none !important;
}
.cie10 .cie10-resultados button:hover { background: #f1f5f9 !important; }
.cie10-info { padding: 7px 8px; color: #94a3b8; }
.hk-capa{position:fixed;inset:0;background:rgba(15,23,42,.55);display:flex;align-items:center;justify-content:center;z-index:50;padding:16px}
.hk-capa[hidden]{display:none}
.hk-caja{width:100%;max-width:420px;display:flex;flex-direction:column;gap:8px}
.hk-ancha{max-width:760px;max-height:85vh}
.hk-scroll{overflow:auto;max-height:70vh}
.hk-in{width:100%;box-sizing:border-box}
.hk-btn{margin-top:8px}
.hk-txt{font-size:13px;opacity:.75;margin:0 0 6px}
.hk-err{color:#b91c1c;font-size:13px;min-height:16px;margin:4px 0 0}
.hk-msg{margin:0 0 12px;font-size:14px;min-height:18px}
.hk-msg.ok{color:#15803d}.hk-msg.err{color:#b91c1c}
.hk-ev{border-top:1px solid rgba(0,0,0,.08);padding:10px 0}
.hk-ev h4{margin:0 0 4px;font-size:14px}
.hk-ev pre{white-space:pre-wrap;font:inherit;margin:2px 0}

.hk-capa,.hk-cajon,.hk-tarjeta{font-family:'DM Sans','Segoe UI',system-ui,-apple-system,sans-serif}
.hk-capa{background:rgba(15,23,42,.45);backdrop-filter:blur(2px)}
.hk-tarjeta{background:#fff;border-radius:16px;box-shadow:0 20px 60px rgba(15,23,42,.25);padding:28px 28px 24px;width:100%;max-width:400px;display:flex;flex-direction:column}
.hk-tarjeta-icono{width:44px;height:44px;border-radius:12px;background:#eff6ff;color:#2563eb;display:flex;align-items:center;justify-content:center;margin-bottom:14px}
.hk-tarjeta-icono.hk-ok{background:#ecfdf5;color:#059669}
.hk-tarjeta-titulo{margin:0 0 6px;font-size:18px;font-weight:700;color:#0f172a}
.hk-tarjeta-sub{margin:0 0 18px;font-size:13px;line-height:1.55;color:#64748b}
.hk-label{font-size:11px;font-weight:700;letter-spacing:.08em;text-transform:uppercase;color:#94a3b8;margin:10px 0 6px}
.hk-input{font:inherit;font-size:14px;color:#0f172a;border:1px solid #e2e8f0;border-radius:10px;padding:11px 12px;outline:none;background:#f8fafc}
.hk-input:focus{border-color:#2563eb;background:#fff;box-shadow:0 0 0 3px rgba(37,99,235,.12)}
.hk-boton{font:inherit;font-size:14px;font-weight:600;color:#fff;background:#0f172a;border:0;border-radius:10px;padding:12px 16px;margin-top:14px;cursor:pointer}
.hk-boton:hover{background:#1e293b}
.hk-boton.hk-sec{background:#f1f5f9;color:#334155}
.hk-velo{position:fixed;inset:0;background:rgba(15,23,42,.45);z-index:1000;backdrop-filter:blur(2px)}
.hk-velo[hidden],.hk-cajon[hidden]{display:none}
.hk-cajon{position:fixed;top:0;right:0;bottom:0;width:min(480px,100vw);background:#fff;z-index:1001;display:flex;flex-direction:column;box-shadow:-8px 0 40px rgba(0,0,0,.15)}
.hk-cajon-cab{padding:20px 20px 16px;border-bottom:1px solid #e2e8f0;display:flex;align-items:center;justify-content:space-between}
.hk-cajon-cuerpo{flex:1;overflow-y:auto;padding:0 0 24px}
.hk-x{background:none;border:0;cursor:pointer;color:#94a3b8;padding:4px}
.hk-t1{margin:0;font-size:16px;font-weight:700;color:#0f172a}.hk-t2{margin:0;font-size:12px;color:#94a3b8}
.hk-vacio{padding:40px;text-align:center;color:#94a3b8;font-size:13px}
.hk-fila-ev{padding:14px 20px;border-bottom:1px solid #f1f5f9;cursor:pointer;display:flex;align-items:center;justify-content:space-between;gap:12px}
.hk-fila-ev:hover{background:#f8fafc}
.hk-chip{font-size:12px;font-weight:600;color:#0f172a;background:#f1f5f9;border-radius:4px;padding:2px 7px}
.hk-chip.hk-osc{font-weight:700;background:#0f172a;color:#fff;padding:3px 8px}
.hk-dx{margin:4px 0 0;font-size:13px;font-weight:600;color:#0f172a;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.hk-prof{margin:2px 0 0;font-size:11px;color:#94a3b8}
.hk-volver{display:flex;align-items:center;gap:6px;background:none;border:0;cursor:pointer;color:#475569;font-size:13px;font-weight:600;padding:0;font-family:inherit}
.hk-nav{display:flex;align-items:center;justify-content:space-between;padding:12px 20px;border-bottom:1px solid #f1f5f9;background:#f8fafc}
.hk-nav button{display:flex;align-items:center;gap:4px;background:none;border:0;font:inherit;font-size:12px;font-weight:600;color:#475569;cursor:pointer;padding:0}
.hk-nav button:disabled{color:#cbd5e1;cursor:not-allowed}
.hk-campo{padding:14px 0;border-bottom:1px solid #f1f5f9}.hk-campo:last-child{border-bottom:0}
.hk-campo-l{margin:0 0 5px;font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.12em;color:#94a3b8}
.hk-campo-v{margin:0;font-size:13px;color:#0f172a;line-height:1.7;white-space:pre-wrap}
.hk-cat{padding:16px 20px 0}.hk-cat-l{margin:0 0 8px;font-size:12px;font-weight:700;color:#475569}
.hk-item{background:#f8fafc;border:1px solid #e2e8f0;border-radius:10px;padding:10px 12px;margin-bottom:8px;font-size:13px;color:#0f172a}
.da-btn-save:disabled{opacity:.5;cursor:not-allowed}

.hk-idiomas{display:flex;gap:4px;justify-content:flex-end;margin-bottom:8px}
.hk-idiomas button{font:inherit;font-size:11px;font-weight:700;letter-spacing:.06em;border:1px solid #e2e8f0;background:#fff;color:#64748b;border-radius:6px;padding:3px 7px;cursor:pointer}
.hk-idiomas button.hk-on{background:#0f172a;border-color:#0f172a;color:#fff}
.hk-idiomas-lat{justify-content:flex-start;margin:4px 0 12px}
.hk-idiomas-lat button{background:transparent;border-color:rgba(255,255,255,.18);color:rgba(255,255,255,.7)}
.hk-idiomas-lat button.hk-on{background:#fff;color:#0f172a;border-color:#fff}
.hk-check{display:flex;align-items:center;gap:8px;margin-top:12px;font-size:13px;color:#475569;cursor:pointer}
.hk-aviso{background:#fffbeb;border:1px solid #fde68a;color:#92400e;border-radius:10px;padding:10px 14px;font-size:13px;margin:0 0 12px;font-family:'DM Sans','Segoe UI',system-ui,sans-serif}
.hk-link{background:none;border:0;color:#2563eb;font:inherit;font-weight:600;cursor:pointer;padding:0;margin-left:6px}

/* Igual que en la Ficha (dashboard-pacientes.css + login.css sobre los botones) */
.da-tool-btn--historial{background:#f0f9ff;color:#0369a1;border:1px solid #bae6fd}
.da-tool-btn--historial:hover{background:#e0f2fe;border-color:#7dd3fc}
.da-tool-btn--historial .da-tool-icon{color:#0369a1}
.da-link-reordenar{font-weight:600;color:#60a5fa;opacity:1}
</style></head><body><div class="da-root">
  <aside class="da-sidebar">
    <div class="da-brand">
      <span class="da-brand-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg></span>
      <span class="da-brand-label" data-i="brand">Atención Clínica</span>
    </div>
    <div class="hk-idiomas hk-idiomas-lat"><button data-l="es" onclick="ponerIdioma('es')">ES</button><button data-l="en" onclick="ponerIdioma('en')">EN</button><button data-l="de" onclick="ponerIdioma('de')">DE</button><button data-l="fr" onclick="ponerIdioma('fr')">FR</button></div>
    <div class="da-patient-card">
      <div class="da-avatar" id="avatar">P</div>
      <div><p class="da-patient-name" id="pNombre"></p><p class="da-patient-rut" id="pRut"></p></div>
    </div>
    <div class="da-meta-list">
      <div class="da-meta-item"><span class="da-meta-label" data-i="edad">Edad</span><span class="da-meta-value" id="pEdad">—</span></div>
      <div class="da-meta-item"><span class="da-meta-label" data-i="sexo">Sexo</span><span class="da-meta-value" id="pSexo">—</span></div>
      <div class="da-meta-item"><span class="da-meta-label" data-i="prevision">Previsión</span><span class="da-meta-value" id="pPrev">—</span></div>
      <div class="da-meta-item"><span class="da-meta-label" data-i="fecha">Fecha</span><span class="da-meta-value" id="pFecha"></span></div>
      <div class="da-meta-item"><span class="da-meta-label" data-i="hora">Hora</span><span class="da-meta-value" id="pHora"></span></div>
      <div class="da-meta-item"><span class="da-meta-label" data-i="profesional">Profesional</span><span class="da-meta-value" id="pProf"></span></div>
    </div>
    <div id="resumenAnt" style="padding:0 0 4px"></div>
    <div class="da-tools">
      <p class="da-tools-label" data-i="herramientas">Herramientas</p>
      <button class="da-tool-btn da-tool-btn--historial" onclick="abrir('historial')"><span class="da-tool-icon"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg></span><span data-i="historial">Ver historial</span></button>
      <button class="da-tool-btn da-tool-btn--historial" onclick="abrir('antecedentes')"><span class="da-tool-icon"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg></span><span data-i="editar_ant">Editar antecedentes</span></button>
    </div>
    <div class="da-sidebar-actions">
      <button class="da-btn-cancel" onclick="limpiar()" data-i="cancelar">Cancelar</button>
      <button class="da-btn-modify" id="btnModificar" onclick="guardar()" data-i="modificar" hidden>Modificar</button>
      <button class="da-btn-save" id="btnGuardar" onclick="guardar()" data-i="guardar">Guardar</button>
    </div>
  </aside>
  <main class="da-main">
    <div class="da-main-header"><h1 class="da-title" data-i="registro">Registro clínico</h1><span class="da-badge" data-i="sesion">Sesión activa</span></div>
    <div class="hk-aviso" id="avisoTrad" hidden><span id="avisoTxt"></span> <button class="hk-link" id="btnOriginal" onclick="alternarOriginal()"></button></div>
    <p id="msg" class="hk-msg"></p>
    <div class="da-grid">
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_atencion">Atención</span></div>
        <textarea class="da-textarea" id="atencion" rows="6" placeholder="Anamnesis, motivo de consulta, evolución…" data-ip="ph_atencion"></textarea></section>
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_diagnostico">Diagnóstico</span></div>
        <textarea class="da-textarea" id="diagnostico" rows="2" placeholder="Diagnóstico médico con lateralidad si corresponde…" data-ip="ph_diagnostico"></textarea>
        <div class="cie10" id="cie10"></div></section>
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_receta">Receta</span></div>
        <div class="da-medicamentos-editor">
          <p class="da-medicamentos-vacio" id="medVacio" data-i="sin_meds">Sin medicamentos agregados. Usa "Ordenar con Claude" o agrega uno manualmente.</p>
          <div id="meds"></div>
          <button type="button" class="da-med-agregar" onclick="agregarMed()"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg><span data-i="agregar_med">Agregar medicamento</span></button>
          <div class="da-med-preview" id="preview" hidden><p class="da-med-preview-label" data-i="vista_receta">Vista previa de la receta</p><p class="da-med-preview-texto" id="previewTxt"></p></div>
        </div></section>
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_examenes">Exámenes</span></div>
        <textarea class="da-textarea" id="examenes" rows="2" placeholder="Imágenes o laboratorio con región y lateralidad…" data-ip="ph_examenes"></textarea></section>
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_indicaciones">Indicaciones</span></div>
        <textarea class="da-textarea" id="indicaciones" rows="3" placeholder="Indicaciones post-consulta…" data-ip="ph_indicaciones"></textarea></section>
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_kine">Orden kinésica</span></div>
        <textarea class="da-textarea" id="orden_kinesiologia" rows="3" placeholder="Objetivos, técnicas, frecuencia…" data-ip="ph_kine"></textarea></section>
      <section class="da-panel"><div class="da-panel-header"><span class="da-panel-title" data-i="p_quirurgica">Indicación quirúrgica</span></div>
        <textarea class="da-textarea" id="indicacion_quirurgica" rows="3" placeholder="Indicación quirúrgica si aplica…" data-ip="ph_quirurgica"></textarea></section>
    </div>
  </main>
</div>
<div class="hk-capa" id="ident">
  <div class="hk-tarjeta">
    <div class="hk-idiomas"><button data-l="es" onclick="ponerIdioma('es')">ES</button><button data-l="en" onclick="ponerIdioma('en')">EN</button><button data-l="de" onclick="ponerIdioma('de')">DE</button><button data-l="fr" onclick="ponerIdioma('fr')">FR</button></div>
    <div class="hk-tarjeta-icono"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg></div>
    <p class="hk-tarjeta-titulo" data-i="ident_t">Identificación del profesional</p>
    <p class="hk-tarjeta-sub" data-i="ident_s">El paciente le comparte su ficha. Su nombre y RUT quedan registrados y se verifican en el RNPI.</p>
    <label class="hk-label" data-i="nombre">Nombre completo</label><input class="hk-input" id="nom" autocomplete="name" placeholder="Dr. Juan Pérez" data-ip="ph_nombre">
    <div id="campoRut"><label class="hk-label" data-i="rut">RUT</label><input class="hk-input" id="rut" placeholder="12.345.678-9" inputmode="text" autocomplete="off" onblur="if(this.value.trim())this.value=rutVer(this.value)" onkeydown="if(event.key==='Enter')entrar()"></div>
    <div id="campoExt" hidden><label class="hk-label" data-i="registro_n">N° de registro profesional</label><input class="hk-input" id="regExt">
    <label class="hk-label" data-i="pais">País</label><input class="hk-input" id="paisExt" placeholder="DE, FR, US…" maxlength="2" style="text-transform:uppercase"></div>
    <label class="hk-check"><input type="checkbox" id="esExt" onchange="$('campoRut').hidden=this.checked;$('campoExt').hidden=!this.checked"><span data-i="extranjero">Profesional extranjero (sin RUT chileno)</span></label>
    <p id="e1" class="hk-err"></p>
    <button class="hk-boton" onclick="entrar()" data-i="ingresar">Ingresar</button>
  </div>
</div>
<div class="hk-capa" id="guardada" hidden>
  <div class="hk-tarjeta">
    <div class="hk-tarjeta-icono hk-ok"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"><polyline points="20 6 9 17 4 12"/></svg></div>
    <p class="hk-tarjeta-titulo" data-i="guardada_t">Atención guardada</p>
    <p class="hk-tarjeta-sub" id="guardadaTxt" data-i="guardada_s">Quedó sellada en el teléfono del paciente y se registrará en su ficha cuando vuelva la conexión.</p>
    <div id="guardadaDocs"></div>
    <button class="hk-boton" id="guardadaBtn" onclick="terminarDesdeGuardada()" data-i="terminar">Terminar consulta</button>
    <button class="hk-boton" id="guardadaMod" onclick="modificarAtencion()" data-i="modificar" style="background:#fff;color:#1e293b;border:1px solid #e2e8f0;margin-top:8px">Modificar</button>
  </div>
</div>
<div class="hk-velo" id="velo" hidden onclick="cerrarCajon()"></div>
<aside class="hk-cajon" id="cajon" hidden>
  <div class="hk-cajon-cab">
    <div id="cajonTitulo"></div>
    <button class="hk-x" onclick="cerrarCajon()" title="Cerrar"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg></button>
  </div>
  <div class="hk-cajon-cuerpo" id="cajonCuerpo"></div>
</aside>
<script>// ── Idiomas de la página del médico (es / en / de / fr) ──────────────────
// La interfaz se traduce aquí (textos fijos). El CONTENIDO de la ficha lo
// traduce el teléfono del paciente al instante, solo al idioma del médico:
// con red, IA; sin red, ML Kit en el teléfono. El resumen (antecedentes) ya
// viene traducido con IA en la copia cifrada.
const I18N={
es:{anios:'años',brand:'Atención Clínica',edad:'Edad',sexo:'Sexo',prevision:'Previsión',fecha:'Fecha',hora:'Hora',profesional:'Profesional',herramientas:'Herramientas',historial:'Ver historial',antecedentes:'Antecedentes',cancelar:'Cancelar',guardar:'Guardar',registro:'Registro clínico',sesion:'Sesión activa',
 p_atencion:'Atención',p_diagnostico:'Diagnóstico',p_receta:'Receta',p_examenes:'Exámenes',p_indicaciones:'Indicaciones',p_kine:'Orden kinésica',p_quirurgica:'Indicación quirúrgica',
 ph_atencion:'Anamnesis, motivo de consulta, evolución…',ph_diagnostico:'Diagnóstico médico con lateralidad si corresponde…',ph_examenes:'Imágenes o laboratorio con región y lateralidad…',ph_indicaciones:'Indicaciones post-consulta…',ph_kine:'Objetivos, técnicas, frecuencia…',ph_quirurgica:'Indicación quirúrgica si aplica…',
 sin_meds:'Sin medicamentos agregados. Usa "Ordenar con Claude" o agrega uno manualmente.',agregar_med:'Agregar medicamento',vista_receta:'Vista previa de la receta',ph_med:'Medicamento (ej. Ibuprofeno 400mg)',ph_dosis:'Dosis (ej. 1 comprimido)',cada:'cada',horas:'horas',por:'por',dias:'días',cronico:'uso crónico',eliminar_med:'Eliminar medicamento',
 ident_t:'Identificación del profesional',ident_s:'El paciente le comparte su ficha. Su identidad queda registrada y se verifica cuando vuelva la conexión.',nombre:'Nombre completo',ph_nombre:'Dr. Juan Pérez',rut:'RUT',extranjero:'Profesional extranjero (sin RUT chileno)',registro_n:'N° de registro profesional',pais:'País',ingresar:'Ingresar',
 guardada_t:'Atención guardada',guardada_s:'Quedó sellada en el teléfono del paciente y se registrará en su ficha cuando vuelva la conexión.',terminar:'Terminar consulta',terminada:'Consulta terminada. Puede cerrar esta ventana.',
 h_atenciones:'atenciones',h_vacio:'Sin atenciones previas registradas',sin_dx:'Sin diagnóstico',anterior:'Anterior',siguiente:'Siguiente',c_motivo:'Motivo de consulta',a_registrados:'registrados',a_vacio:'Sin antecedentes registrados',
 cat_enfermedad_cronica:'Enfermedades crónicas',cat_cirugia:'Cirugías',cat_alergia:'Alergias',cat_medicamento_habitual:'Medicamentos habituales',cat_antecedente_familiar:'Antecedentes familiares',cat_otro:'Otros antecedentes',
 espera_t:'Esperando paciente…',espera_s:'Pida al paciente que toque "Autorizar médico" en su teléfono, cerca de este computador. No se necesita internet.',sol_t:'quiere compartir su ficha',sol_s:'Verifique que el teléfono del paciente muestre este mismo código:',rechazar:'Rechazar',aceptar:'Aceptar',
 traduciendo:'Traduciendo la ficha en el teléfono del paciente…',traducida:'Ficha traducida automáticamente en el teléfono del paciente. Ante dudas, ver el original.',traducida_ia:'Ficha traducida automáticamente con IA. El registro original está en español: ante dudas, ver el original.',ver_original:'Ver original (español)',ver_traduccion:'Ver traducción',err_traducir:'No se pudo traducir:',err_ident:'Ingrese su nombre completo y un RUT válido (o su registro y país).',idioma:'Idioma'},
en:{anios:'years',brand:'Clinical Encounter',edad:'Age',sexo:'Sex',prevision:'Insurance',fecha:'Date',hora:'Time',profesional:'Clinician',herramientas:'Tools',historial:'View history',antecedentes:'Background',cancelar:'Clear',guardar:'Save',registro:'Clinical record',sesion:'Active session',
 p_atencion:'Encounter',p_diagnostico:'Diagnosis',p_receta:'Prescription',p_examenes:'Tests',p_indicaciones:'Instructions',p_kine:'Physiotherapy order',p_quirurgica:'Surgical indication',
 ph_atencion:'History, reason for visit, progress…',ph_diagnostico:'Diagnosis, with laterality if applicable…',ph_examenes:'Imaging or lab tests, with region and laterality…',ph_indicaciones:'Post-visit instructions…',ph_kine:'Goals, techniques, frequency…',ph_quirurgica:'Surgical indication, if any…',
 sin_meds:'No medications added. Add one with the button.',agregar_med:'Add medication',vista_receta:'Prescription preview',ph_med:'Medication (e.g. Ibuprofen 400 mg)',ph_dosis:'Dose (e.g. 1 tablet)',cada:'every',horas:'hours',por:'for',dias:'days',cronico:'long-term use',eliminar_med:'Remove medication',
 ident_t:'Clinician identification',ident_s:'The patient is sharing their record with you. Your identity is logged and verified once the connection is back.',nombre:'Full name',ph_nombre:'Dr. John Smith',rut:'Chilean ID (RUT)',extranjero:'Foreign clinician (no Chilean RUT)',registro_n:'Professional registration no.',pais:'Country',ingresar:'Continue',
 guardada_t:'Encounter saved',guardada_s:'It was sealed on the patient’s phone and will be added to their record once the connection is back.',terminar:'End consultation',terminada:'Consultation ended. You can close this window.',
 h_atenciones:'encounters',h_vacio:'No previous encounters',sin_dx:'No diagnosis',anterior:'Previous',siguiente:'Next',c_motivo:'Reason for visit',a_registrados:'recorded',a_vacio:'No background recorded',
 cat_enfermedad_cronica:'Chronic conditions',cat_cirugia:'Surgeries',cat_alergia:'Allergies',cat_medicamento_habitual:'Regular medications',cat_antecedente_familiar:'Family history',cat_otro:'Other background',
 espera_t:'Waiting for patient…',espera_s:'Ask the patient to tap "Autorizar médico" on their phone, near this computer. No internet needed.',sol_t:'wants to share their record',sol_s:'Check that the patient’s phone shows this same code:',rechazar:'Decline',aceptar:'Accept',
 traduciendo:'Translating the record on the patient’s phone…',traducida:'Record machine-translated on the patient’s phone. If in doubt, check the original.',traducida_ia:'Record translated automatically with AI. The original record is in Spanish: if in doubt, check the original.',ver_original:'View original (Spanish)',ver_traduccion:'View translation',err_traducir:'Could not translate:',err_ident:'Enter your full name and a valid RUT (or your registration number and country).',idioma:'Language'},
de:{anios:'Jahre',brand:'Klinische Behandlung',edad:'Alter',sexo:'Geschlecht',prevision:'Versicherung',fecha:'Datum',hora:'Uhrzeit',profesional:'Behandelnde/r',herramientas:'Werkzeuge',historial:'Verlauf ansehen',antecedentes:'Vorgeschichte',cancelar:'Leeren',guardar:'Speichern',registro:'Behandlungsdokumentation',sesion:'Sitzung aktiv',
 p_atencion:'Behandlung',p_diagnostico:'Diagnose',p_receta:'Rezept',p_examenes:'Untersuchungen',p_indicaciones:'Anweisungen',p_kine:'Physiotherapie-Verordnung',p_quirurgica:'OP-Indikation',
 ph_atencion:'Anamnese, Konsultationsgrund, Verlauf…',ph_diagnostico:'Diagnose, ggf. mit Seitenangabe…',ph_examenes:'Bildgebung oder Labor, mit Region und Seite…',ph_indicaciones:'Anweisungen nach der Konsultation…',ph_kine:'Ziele, Techniken, Häufigkeit…',ph_quirurgica:'OP-Indikation, falls zutreffend…',
 sin_meds:'Keine Medikamente hinzugefügt. Fügen Sie eines mit der Schaltfläche hinzu.',agregar_med:'Medikament hinzufügen',vista_receta:'Rezeptvorschau',ph_med:'Medikament (z. B. Ibuprofen 400 mg)',ph_dosis:'Dosis (z. B. 1 Tablette)',cada:'alle',horas:'Stunden',por:'für',dias:'Tage',cronico:'Dauermedikation',eliminar_med:'Medikament entfernen',
 ident_t:'Identifikation der behandelnden Person',ident_s:'Der Patient teilt seine Akte mit Ihnen. Ihre Identität wird protokolliert und überprüft, sobald wieder eine Verbindung besteht.',nombre:'Vollständiger Name',ph_nombre:'Dr. Max Mustermann',rut:'Chilenische ID (RUT)',extranjero:'Ausländische/r Ärztin/Arzt (ohne chilenische RUT)',registro_n:'Approbations-/Registriernummer',pais:'Land',ingresar:'Weiter',
 guardada_t:'Behandlung gespeichert',guardada_s:'Sie wurde auf dem Telefon des Patienten versiegelt und wird seiner Akte hinzugefügt, sobald wieder eine Verbindung besteht.',terminar:'Konsultation beenden',terminada:'Konsultation beendet. Sie können dieses Fenster schließen.',
 h_atenciones:'Behandlungen',h_vacio:'Keine früheren Behandlungen',sin_dx:'Keine Diagnose',anterior:'Zurück',siguiente:'Weiter',c_motivo:'Konsultationsgrund',a_registrados:'erfasst',a_vacio:'Keine Vorgeschichte erfasst',
 cat_enfermedad_cronica:'Chronische Erkrankungen',cat_cirugia:'Operationen',cat_alergia:'Allergien',cat_medicamento_habitual:'Dauermedikation',cat_antecedente_familiar:'Familienanamnese',cat_otro:'Sonstige Vorgeschichte',
 espera_t:'Warten auf Patient…',espera_s:'Bitten Sie den Patienten, auf seinem Telefon in der Nähe dieses Computers auf "Autorizar médico" zu tippen. Kein Internet nötig.',sol_t:'möchte seine Akte teilen',sol_s:'Prüfen Sie, ob das Telefon des Patienten denselben Code anzeigt:',rechazar:'Ablehnen',aceptar:'Annehmen',
 traduciendo:'Die Akte wird auf dem Telefon des Patienten übersetzt…',traducida:'Akte maschinell auf dem Telefon des Patienten übersetzt. Im Zweifel das Original prüfen.',traducida_ia:'Akte automatisch mit KI übersetzt. Die Originalakte ist auf Spanisch: im Zweifel das Original prüfen.',ver_original:'Original anzeigen (Spanisch)',ver_traduccion:'Übersetzung anzeigen',err_traducir:'Übersetzung nicht möglich:',err_ident:'Geben Sie Ihren vollständigen Namen und eine gültige RUT (oder Registriernummer und Land) ein.',idioma:'Sprache'},
fr:{anios:'ans',brand:'Consultation clinique',edad:'Âge',sexo:'Sexe',prevision:'Assurance',fecha:'Date',hora:'Heure',profesional:'Praticien',herramientas:'Outils',historial:'Voir l’historique',antecedentes:'Antécédents',cancelar:'Effacer',guardar:'Enregistrer',registro:'Dossier clinique',sesion:'Session active',
 p_atencion:'Consultation',p_diagnostico:'Diagnostic',p_receta:'Ordonnance',p_examenes:'Examens',p_indicaciones:'Consignes',p_kine:'Prescription de kinésithérapie',p_quirurgica:'Indication chirurgicale',
 ph_atencion:'Anamnèse, motif de consultation, évolution…',ph_diagnostico:'Diagnostic, avec latéralité le cas échéant…',ph_examenes:'Imagerie ou biologie, avec région et latéralité…',ph_indicaciones:'Consignes après la consultation…',ph_kine:'Objectifs, techniques, fréquence…',ph_quirurgica:'Indication chirurgicale, le cas échéant…',
 sin_meds:'Aucun médicament ajouté. Ajoutez-en un avec le bouton.',agregar_med:'Ajouter un médicament',vista_receta:'Aperçu de l’ordonnance',ph_med:'Médicament (ex. Ibuprofène 400 mg)',ph_dosis:'Dose (ex. 1 comprimé)',cada:'toutes les',horas:'heures',por:'pendant',dias:'jours',cronico:'traitement au long cours',eliminar_med:'Supprimer le médicament',
 ident_t:'Identification du praticien',ident_s:'Le patient partage son dossier avec vous. Votre identité est enregistrée et vérifiée dès le retour de la connexion.',nombre:'Nom complet',ph_nombre:'Dr Jean Dupont',rut:'Identifiant chilien (RUT)',extranjero:'Praticien étranger (sans RUT chilien)',registro_n:'N° d’inscription professionnelle',pais:'Pays',ingresar:'Continuer',
 guardada_t:'Consultation enregistrée',guardada_s:'Elle a été scellée sur le téléphone du patient et sera ajoutée à son dossier dès le retour de la connexion.',terminar:'Terminer la consultation',terminada:'Consultation terminée. Vous pouvez fermer cette fenêtre.',
 h_atenciones:'consultations',h_vacio:'Aucune consultation antérieure',sin_dx:'Sans diagnostic',anterior:'Précédent',siguiente:'Suivant',c_motivo:'Motif de consultation',a_registrados:'enregistrés',a_vacio:'Aucun antécédent enregistré',
 cat_enfermedad_cronica:'Maladies chroniques',cat_cirugia:'Chirurgies',cat_alergia:'Allergies',cat_medicamento_habitual:'Traitements habituels',cat_antecedente_familiar:'Antécédents familiaux',cat_otro:'Autres antécédents',
 espera_t:'En attente du patient…',espera_s:'Demandez au patient d’appuyer sur "Autorizar médico" sur son téléphone, près de cet ordinateur. Internet n’est pas nécessaire.',sol_t:'souhaite partager son dossier',sol_s:'Vérifiez que le téléphone du patient affiche ce même code :',rechazar:'Refuser',aceptar:'Accepter',
 traduciendo:'Traduction du dossier sur le téléphone du patient…',traducida:'Dossier traduit automatiquement sur le téléphone du patient. En cas de doute, consultez l’original.',traducida_ia:'Dossier traduit automatiquement par IA. Le dossier original est en espagnol : en cas de doute, consultez l’original.',ver_original:'Voir l’original (espagnol)',ver_traduccion:'Voir la traduction',err_traducir:'Traduction impossible :',err_ident:'Saisissez votre nom complet et un RUT valide (ou votre n° d’inscription et votre pays).',idioma:'Langue'}
};
let LANG='es';try{LANG=localStorage.getItem('hk_idioma')||(navigator.language||'es').slice(0,2)}catch(e){}
if(!I18N[LANG])LANG='es';
// Mensajes de error que llegan en español desde el teléfono o el Lector del PC
const DETALLES={
'Acceso vencido o inválido':{en:'Access expired or invalid',de:'Zugriff abgelaufen oder ungültig',fr:'Accès expiré ou invalide'},
'Esta consulta ya está abierta en otro equipo':{en:'This consultation is already open on another device',de:'Diese Konsultation ist bereits auf einem anderen Gerät geöffnet',fr:'Cette consultation est déjà ouverte sur un autre appareil'},
'Ingresa tu nombre completo y un RUT válido':{en:'Enter your full name and a valid RUT (or your registration number and country)',de:'Geben Sie Ihren vollständigen Namen und eine gültige RUT (oder Registriernummer und Land) ein',fr:'Saisissez votre nom complet et un RUT valide (ou votre n° d’inscription et votre pays)'},
'La atención de esta consulta ya fue guardada':{en:'The note for this consultation has already been saved',de:'Die Dokumentation dieser Konsultation wurde bereits gespeichert',fr:'La note de cette consultation a déjà été enregistrée'},
'Falta tu nombre o RUT':{en:'Your name or ID is missing',de:'Name oder ID fehlt',fr:'Il manque votre nom ou votre identifiant'},
'La nota está vacía':{en:'The note is empty',de:'Die Notiz ist leer',fr:'La note est vide'},
'No encontrado':{en:'Not found',de:'Nicht gefunden',fr:'Introuvable'},
'Solicitud inválida':{en:'Invalid request',de:'Ungültige Anfrage',fr:'Requête invalide'},
'No se pudo guardar la nota':{en:'The note could not be saved',de:'Die Notiz konnte nicht gespeichert werden',fr:'La note n’a pas pu être enregistrée'},
'Idioma no disponible':{en:'Language not available',de:'Sprache nicht verfügbar',fr:'Langue non disponible'},
'El idioma no está descargado en el teléfono (se baja solo con Wi-Fi)':{en:'This language is not available on the patient’s phone yet (it downloads on Wi-Fi). You can read the original in Spanish.',de:'Diese Sprache ist auf dem Telefon des Patienten noch nicht verfügbar (Download nur über WLAN). Sie können das spanische Original lesen.',fr:'Cette langue n’est pas encore disponible sur le téléphone du patient (téléchargement en Wi-Fi). Vous pouvez lire l’original en espagnol.'},
'No hay una consulta en curso':{en:'No consultation in progress',de:'Keine laufende Konsultation',fr:'Aucune consultation en cours'},
'Esperando la ficha del teléfono, intente en unos segundos':{en:'Waiting for the record from the phone, try again in a few seconds',de:'Warten auf die Akte vom Telefon, bitte in einigen Sekunden erneut versuchen',fr:'En attente du dossier depuis le téléphone, réessayez dans quelques secondes'},
'El teléfono del paciente no respondió':{en:'The patient’s phone did not respond',de:'Das Telefon des Patienten hat nicht geantwortet',fr:'Le téléphone du patient n’a pas répondu'},
'El teléfono del paciente no respondió; la nota NO se guardó':{en:'The patient’s phone did not respond; the note was NOT saved',de:'Das Telefon des Patienten hat nicht geantwortet; die Notiz wurde NICHT gespeichert',fr:'Le téléphone du patient n’a pas répondu ; la note n’a PAS été enregistrée'},
'El teléfono no pudo guardar la nota':{en:'The phone could not save the note',de:'Das Telefon konnte die Notiz nicht speichern',fr:'Le téléphone n’a pas pu enregistrer la note'},
'El teléfono no respondió a tiempo':{en:'The phone did not respond in time',de:'Das Telefon hat nicht rechtzeitig geantwortet',fr:'Le téléphone n’a pas répondu à temps'},
'El teléfono no pudo traducir':{en:'The phone could not translate',de:'Das Telefon konnte nicht übersetzen',fr:'Le téléphone n’a pas pu traduire'},
'Error':{en:'Error',de:'Fehler',fr:'Erreur'}};
function td(s){s=String(s||'Error');const d=DETALLES[s];return (d&&d[LANG])||s}
function t(k){return (I18N[LANG]&&I18N[LANG][k])||I18N.es[k]||k}
function aplicarIdioma(){document.documentElement.lang=LANG;
 document.querySelectorAll('[data-i]').forEach(e=>e.textContent=t(e.dataset.i));
 document.querySelectorAll('[data-ip]').forEach(e=>e.placeholder=t(e.dataset.ip));
 document.querySelectorAll('.hk-idiomas button').forEach(b=>b.classList.toggle('hk-on',b.dataset.l===LANG))}
function ponerIdioma(l){LANG=l;try{localStorage.setItem('hk_idioma',l)}catch(e){}aplicarIdioma();
 if(typeof alCambiarIdioma==='function')alCambiarIdioma()}

const k=new URLSearchParams(location.search).get('k');
let yo=null,ficha={},meds=[];
const $=id=>document.getElementById(id);
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]))}
async function post(ruta,datos){const r=await fetch(ruta+'?k='+encodeURIComponent(k),{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(datos)});
 const j=await r.json().catch(()=>({}));if(!r.ok)throw new Error(td(j.detail||'Error'));return j}
function edad(f){if(!f)return '—';const [a,m,d]=String(f).slice(0,10).split('-').map(Number);const h=new Date();
 return (h.getFullYear()-a-((h.getMonth()+1<m||(h.getMonth()+1===m&&h.getDate()<d))?1:0))+' '+t('anios')}
Object.assign(I18N.es,{editar_ant:'Editar antecedentes',modificar:'Modificar',modificada:'Atención modificada',cie_sin:'Sin código',cie_agregar:'+ Agregar',cie_otro:'+ Otro',cie_ph:'Busca por código (M16) o palabras (coxartrosis)…',cie_buscando:'Buscando…',cie_nada:'Sin resultados',ant_nuevo:'Agregar antecedente',ant_desc:'Descripción',ant_fecha:'Fecha de inicio (opcional)',ant_agregar:'Agregar',ant_archivar:'Archivar',ant_deshacer:'Deshacer',ant_pend:'Se guarda con la atención',ant_nuevo_tag:'Nuevo',ant_falta:'Escriba la descripción'});
Object.assign(I18N.en,{editar_ant:'Edit background',modificar:'Modify',modificada:'Encounter modified',cie_sin:'No code',cie_agregar:'+ Add',cie_otro:'+ Another',cie_ph:'Search by code (M16) or words (coxarthrosis)…',cie_buscando:'Searching…',cie_nada:'No results',ant_nuevo:'Add background item',ant_desc:'Description',ant_fecha:'Start date (optional)',ant_agregar:'Add',ant_archivar:'Archive',ant_deshacer:'Undo',ant_pend:'Saved with the encounter',ant_nuevo_tag:'New',ant_falta:'Enter the description'});
Object.assign(I18N.de,{editar_ant:'Vorgeschichte bearbeiten',modificar:'Ändern',modificada:'Behandlung geändert',cie_sin:'Kein Code',cie_agregar:'+ Hinzufügen',cie_otro:'+ Weiterer',cie_ph:'Suche nach Code (M16) oder Wörtern…',cie_buscando:'Suche…',cie_nada:'Keine Ergebnisse',ant_nuevo:'Eintrag hinzufügen',ant_desc:'Beschreibung',ant_fecha:'Beginn (optional)',ant_agregar:'Hinzufügen',ant_archivar:'Archivieren',ant_deshacer:'Rückgängig',ant_pend:'Wird mit der Behandlung gespeichert',ant_nuevo_tag:'Neu',ant_falta:'Bitte Beschreibung eingeben'});
Object.assign(I18N.fr,{editar_ant:'Modifier les antécédents',modificar:'Modifier',modificada:'Consultation modifiée',cie_sin:'Aucun code',cie_agregar:'+ Ajouter',cie_otro:'+ Autre',cie_ph:'Rechercher par code (M16) ou mots…',cie_buscando:'Recherche…',cie_nada:'Aucun résultat',ant_nuevo:'Ajouter un antécédent',ant_desc:'Description',ant_fecha:'Date de début (optionnelle)',ant_agregar:'Ajouter',ant_archivar:'Archiver',ant_deshacer:'Annuler',ant_pend:'Enregistré avec la consultation',ant_nuevo_tag:'Nouveau',ant_falta:'Saisissez la description'});
// ── CIE-10 del diagnóstico (igual que la Ficha). Buscar necesita internet:
//    el lector define buscarCie10(); sin él solo se ven/quitan los códigos.
let cie10=[],cieAbierto=false,cieRes=[],cieBuscando=false,cieTimer=null;
window.buscarCie10=window.buscarCie10||null;
function pintarCie10(){const caja=$('cie10');if(!caja)return;const puede=typeof window.puedeCie10==='function'&&window.puedeCie10();
 let h='<div class="cie10-etiquetas"><span class="cie10-titulo">CIE-10</span>'+cie10.map((c,i)=>'<span class="cie10-etiqueta" title="'+esc(c.descripcion)+'"><strong>'+esc(c.codigo)+'</strong> '+esc(c.descripcion)+'<button type="button" onclick="quitarCie10('+i+')">✕</button></span>').join('');
 if(!cie10.length&&!cieAbierto)h+='<span class="cie10-vacio">'+t('cie_sin')+'</span>';
 if(!cieAbierto&&puede&&cie10.length<5)h+='<button type="button" class="cie10-agregar" onclick="abrirCie10()">'+t(cie10.length?'cie_otro':'cie_agregar')+'</button>';
 h+='</div>';
 if(cieAbierto){h+='<div class="cie10-buscador"><input id="cieQ" placeholder="'+esc(t('cie_ph'))+'" oninput="tecleaCie10(this.value)" onkeydown="if(event.key===\'Escape\')cerrarCie10();if(event.key===\'Enter\'&&cieRes[0]){event.preventDefault();agregarCie10(0)}"><button type="button" class="cie10-cerrar" onclick="cerrarCie10()">'+t('cancelar')+'</button><ul class="cie10-resultados" id="cieLista"></ul></div>'}
 caja.innerHTML=h;if(cieAbierto){const q=$('cieQ');q.value=window._cieQ||'';q.focus();pintarResCie10()}}
function pintarResCie10(){const l=$('cieLista');if(!l)return;const q=(window._cieQ||'').trim();
 l.innerHTML=(cieBuscando&&!cieRes.length?'<li class="cie10-info">'+t('cie_buscando')+'</li>':'')+(!cieBuscando&&!cieRes.length&&q.length>=2?'<li class="cie10-info">'+t('cie_nada')+'</li>':'')+
  cieRes.map((r,i)=>'<li><button type="button" onclick="agregarCie10('+i+')"><strong>'+esc(r.codigo)+'</strong> '+esc(r.descripcion)+'</button></li>').join('');l.hidden=!l.innerHTML}
function abrirCie10(){cieAbierto=true;window._cieQ='';cieRes=[];pintarCie10()}
function cerrarCie10(){cieAbierto=false;window._cieQ='';cieRes=[];pintarCie10()}
function quitarCie10(i){cie10.splice(i,1);pintarCie10()}
function agregarCie10(i){const r=cieRes[i];if(r&&!cie10.some(c=>c.codigo===r.codigo)&&cie10.length<5)cie10.push({codigo:r.codigo,descripcion:r.descripcion});cerrarCie10()}
function tecleaCie10(v){window._cieQ=v;clearTimeout(cieTimer);if(v.trim().length<2||!window.buscarCie10){cieRes=[];pintarResCie10();return}
 cieTimer=setTimeout(async()=>{cieBuscando=true;pintarResCie10();try{cieRes=await window.buscarCie10(v.trim())}catch(e){cieRes=[]}cieBuscando=false;pintarResCie10()},250)}
// ── Editar antecedentes (igual que la Ficha: agregar y archivar). Los cambios
//    viajan con la atención y entran a la ficha con la misma verificación.
let antCambios={agregar:[],archivar:[]};
function agregarAnt(){const d=$('antDesc').value.trim();if(!d){$('antErr').textContent=t('ant_falta');return}
 antCambios.agregar.push({categoria:$('antCat').value,descripcion:d,fecha_inicio:$('antFecha').value||null});verAntecedentes()}
function quitarAntNuevo(i){antCambios.agregar.splice(i,1);verAntecedentes()}
function archivarAnt(id){const k=antCambios.archivar.indexOf(id);if(k<0)antCambios.archivar.push(id);else antCambios.archivar.splice(k,1);verAntecedentes()}
function cambiosAntTexto(){return antCambios.agregar.length||antCambios.archivar.length?JSON.stringify(antCambios):''}
// Nombre como en la Ficha: "Cristóbal Huerta", no en mayúsculas
function nombrePropio(s){return String(s||'').toLowerCase().replace(/(^|[\s-])(\p{L})/gu,(m,a,b)=>a+b.toUpperCase())}
function reloj(){const h=new Date();$('pFecha').textContent=h.getFullYear()+'-'+String(h.getMonth()+1).padStart(2,'0')+'-'+String(h.getDate()).padStart(2,'0');$('pHora').textContent=h.toTimeString().slice(0,5)}
let fichaOriginal={},fichaTrad={},verOriginal=false;
// RUT: se envía como 12345678-9 (igual que en todo HypokratIA) y se muestra 12.345.678-9
function rutNorm(r){const l=String(r||'').replace(/[^0-9kK]/g,'').toUpperCase();return l.length>1?l.slice(0,-1)+'-'+l.slice(-1):l}
function rutValido(r){const n=rutNorm(r);if(!/^[0-9]{1,8}-[0-9K]$/.test(n))return false;const [c,dv]=n.split('-');let s=0,f=2;
 for(let i=c.length-1;i>=0;i--){s+=parseInt(c[i],10)*f;f=f===7?2:f+1}const e=11-s%11;return dv===(e===11?'0':e===10?'K':String(e))}
function rutVer(r){const n=rutNorm(r);if(!n.includes('-'))return n;const [c,dv]=n.split('-');return c.replace(/(?=(?:[0-9]{3})+$)(?!^)/g,'.')+'-'+dv}
Object.assign(I18N.es,{err_rut:'El RUT no es válido: revisa el dígito verificador'});
Object.assign(I18N.en,{err_rut:'Invalid RUT: check the verification digit'});
Object.assign(I18N.de,{err_rut:'Ungültige RUT: Prüfziffer kontrollieren'});
Object.assign(I18N.fr,{err_rut:'RUT invalide : vérifiez le chiffre de contrôle'});
function idProfesional(){
 if($('esExt').checked){const reg=$('regExt').value.trim().replace(/\s+/g,'');const pais=$('paisExt').value.trim().toUpperCase();
  return (reg.length>=3&&/^[A-Z]{2}$/.test(pais))?'EXT-'+pais+'-'+reg:''}
 const r=$('rut').value;return rutValido(r)?rutNorm(r):''}
function pintarPaciente(){const p=ficha.paciente||{};
 const nombre=[p.nombre,p.apellido_paterno,p.apellido_materno].filter(Boolean).join(' ');
 $('pNombre').textContent=nombre;$('pRut').textContent=rutVer(p.rut||'');$('avatar').textContent=(nombre||'P').charAt(0).toUpperCase();
 $('pEdad').textContent=edad(p.fecha_nacimiento);$('pSexo').textContent=p.sexo||'—';$('pPrev').textContent=p.prevision||'—';pintarResumen();pintarCie10()}
// Resumen de antecedentes siempre visible, igual que en la Ficha (alergias, medicamentos habituales, enfermedades crónicas)
Object.assign(I18N.es,{res_t:'Antecedentes clínicos',r_alergia:'Alergias',r_medicamento_habitual:'Medicamentos habituales',r_enfermedad_cronica:'Enfermedades crónicas',v_alergia:'SIN ALERGIAS CONOCIDAS',v_medicamento_habitual:'Sin medicamentos registrados',v_enfermedad_cronica:'Sin enfermedades crónicas registradas'});
Object.assign(I18N.en,{res_t:'Clinical background',r_alergia:'Allergies',r_medicamento_habitual:'Regular medications',r_enfermedad_cronica:'Chronic conditions',v_alergia:'NO KNOWN ALLERGIES',v_medicamento_habitual:'No medications recorded',v_enfermedad_cronica:'No chronic conditions recorded'});
Object.assign(I18N.de,{res_t:'Klinische Vorgeschichte',r_alergia:'Allergien',r_medicamento_habitual:'Dauermedikation',r_enfermedad_cronica:'Chronische Erkrankungen',v_alergia:'KEINE BEKANNTEN ALLERGIEN',v_medicamento_habitual:'Keine Medikamente erfasst',v_enfermedad_cronica:'Keine chronischen Erkrankungen erfasst'});
Object.assign(I18N.fr,{res_t:'Antécédents cliniques',r_alergia:'Allergies',r_medicamento_habitual:'Traitements habituels',r_enfermedad_cronica:'Maladies chroniques',v_alergia:'AUCUNE ALLERGIE CONNUE',v_medicamento_habitual:'Aucun médicament enregistré',v_enfermedad_cronica:'Aucune maladie chronique enregistrée'});
const BLOQUES_RES=[['alergia','⚠️','#991b1b','#fef2f2','#fecaca','#fee2e2'],['medicamento_habitual','💊','#1e40af','#eff6ff','#bfdbfe','#dbeafe'],['enfermedad_cronica','🩺','#065f46','#f0fdf4','#86efac','#dcfce7']];
function pintarResumen(){const caja=$('resumenAnt');if(!caja)return;if(!ficha.paciente){caja.innerHTML='';return}const a=ficha.antecedentes||{};
 let h='<div style="margin-bottom:16px"><p style="font-size:10px;font-weight:700;text-transform:uppercase;letter-spacing:.12em;color:#64748b;margin:0 0 8px">'+esc(t('res_t'))+'</p><div style="display:flex;flex-direction:column;gap:8px">';
 for(const [k,emo,col,bg,bor,tag] of BLOQUES_RES){const it=(a[k]||[]).filter(x=>x&&x.descripcion);const vac=!it.length;
  h+='<div style="border-radius:10px;border:1.5px solid '+bor+';background:'+bg+';padding:10px 14px"><div style="display:flex;align-items:center;gap:6px;margin-bottom:'+(vac?0:8)+'px"><span style="font-size:14px">'+emo+'</span><span style="font-size:10px;font-weight:800;text-transform:uppercase;letter-spacing:.1em;color:'+col+'">'+esc(t('r_'+k))+'</span></div>';
  h+=vac?'<p style="margin:0;font-size:12px;font-weight:700;color:'+(k==='alergia'?'#991b1b':'#94a3b8')+';font-style:'+(k==='alergia'?'normal':'italic')+'">'+esc(t('v_'+k))+'</p>'
   :'<div style="display:flex;flex-wrap:wrap;gap:5px">'+it.map(x=>'<span style="font-size:12px;font-weight:600;padding:3px 10px;border-radius:20px;background:'+tag+';color:'+col+';border:1px solid '+bor+'">'+esc(x.descripcion)+'</span>').join('')+'</div>';
  h+='</div>'}
 caja.innerHTML=h+'</div></div>'}
async function entrar(){$('e1').textContent='';const id=idProfesional();yo={nombre:$('nom').value.trim(),rut:id};
 if(!$('esExt').checked&&$('rut').value.trim()&&!id){$('e1').textContent=t('err_rut');return}
 if(yo.nombre.length<3||!id){$('e1').textContent=t('err_ident');return}
 try{const j=await post('/api/identificar',yo);fichaOriginal=j.ficha||{};ficha=fichaOriginal;fichaTrad={};verOriginal=false;
  pintarPaciente();$('pProf').textContent=nombrePropio(yo.nombre);reloj();setInterval(reloj,30000);$('ident').hidden=true;
  if(LANG!=='es')traducirFicha()}catch(x){$('e1').textContent=x.message}}
// El teléfono del paciente traduce la ficha, sin internet
async function traducirFicha(){if(!yo)return;
 if(LANG==='es'){ficha=fichaOriginal;$('avisoTrad').hidden=true;pintarPaciente();return}
 if(fichaTrad[LANG]){ficha=verOriginal?fichaOriginal:fichaTrad[LANG];mostrarAviso();pintarPaciente();return}
 $('avisoTrad').hidden=false;$('avisoTxt').textContent=t('traduciendo');$('btnOriginal').hidden=true;
 // El idioma se fija al pedir: si el médico cambia de idioma mientras traduce,
 // la respuesta anterior se guarda con SU idioma y no pisa la pantalla actual.
 const lang=LANG;
 try{const j=await post('/api/idioma',{idioma:lang});const f=j.ficha||{};
  if(f.idioma&&f.idioma!==lang)throw new Error('idioma distinto');
  fichaTrad[lang]=f;if(LANG!==lang)return;verOriginal=false;ficha=f;mostrarAviso();pintarPaciente()}
 catch(x){if(LANG!==lang)return;$('avisoTxt').textContent=t('err_traducir')+' '+x.message;ficha=fichaOriginal;pintarPaciente()}}
function mostrarAviso(){$('avisoTrad').hidden=false;$('avisoTxt').textContent=verOriginal?'':t((fichaTrad[LANG]||{}).traduccion_fuente==='telefono'?'traducida':'traducida_ia');
 $('btnOriginal').hidden=false;$('btnOriginal').textContent=verOriginal?t('ver_traduccion'):t('ver_original')}
function alternarOriginal(){verOriginal=!verOriginal;ficha=verOriginal?fichaOriginal:(fichaTrad[LANG]||fichaOriginal);mostrarAviso();pintarPaciente();
 if(!$('cajon').hidden)cerrarCajon()}
function alCambiarIdioma(){pintarMeds();if(yo)traducirFicha();if(typeof estadoPrevio!=='undefined'&&typeof mostrarEstado==='function'&&window._ultimoEstado)mostrarEstado(window._ultimoEstado)}
const CAMPOS_EV=[['atencion','c_motivo'],['diagnostico','p_diagnostico'],['receta','p_receta'],['examenes','p_examenes'],['indicaciones','p_indicaciones'],['orden_kinesiologia','p_kine'],['indicacion_quirurgica','p_quirurgica']];
const CATEGORIAS={enfermedad_cronica:['Enfermedades crónicas','🩺'],cirugia:['Cirugías','🔬'],alergia:['Alergias','⚠️'],medicamento_habitual:['Medicamentos habituales','💊'],antecedente_familiar:['Antecedentes familiares','👨‍👩‍👧'],otro:['Otros antecedentes','📋']};
const flechaIzq='<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="15 18 9 12 15 6"/></svg>';
const flechaDer='<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="9 18 15 12 9 6"/></svg>';
function valorEv(e,k){if(k==='diagnostico')return e.diagnostico||(e.contenido||{}).diagnostico||'';return (e.contenido||{})[k]||e[k]||''}
function cerrarCajon(){$('cajon').hidden=true;$('velo').hidden=true}
function abrirCajon(){$('cajon').hidden=false;$('velo').hidden=false}
function listaHistorial(){const ev=ficha.eventos||[];
 $('cajonTitulo').innerHTML='<p class="hk-t1">'+t('historial')+'</p><p class="hk-t2">'+ev.length+' '+t('h_atenciones')+'</p>';
 if(!ev.length){$('cajonCuerpo').innerHTML='<div class="hk-vacio">'+t('h_vacio')+'</div>';return}
 $('cajonCuerpo').innerHTML=ev.map((e,i)=>'<div class="hk-fila-ev" onclick="detalleHistorial('+i+')"><div style="flex:1;min-width:0">'+
  '<div style="display:flex;align-items:center;gap:8px"><span class="hk-chip">'+esc(e.fecha)+'</span><span class="hk-t2">'+esc(e.hora||'')+'</span></div>'+
  '<p class="hk-dx">'+esc(valorEv(e,'diagnostico')||t('sin_dx'))+'</p>'+(e.medico?'<p class="hk-prof">'+esc(e.medico)+'</p>':'')+
  '</div><span style="color:#cbd5e1">'+flechaDer+'</span></div>').join('')}
function detalleHistorial(i){const ev=ficha.eventos||[];const e=ev[i];
 $('cajonTitulo').innerHTML='<button class="hk-volver" onclick="listaHistorial()">'+flechaIzq.replace('14','16').replace('14','16')+t('historial')+'</button>';
 let h='<div class="hk-nav"><button '+(i===0?'disabled':'')+' onclick="detalleHistorial('+(i-1)+')">'+flechaIzq+t('anterior')+'</button><span class="hk-t2">'+(i+1)+' / '+ev.length+'</span><button '+(i===ev.length-1?'disabled':'')+' onclick="detalleHistorial('+(i+1)+')">'+t('siguiente')+flechaDer+'</button></div>';
 h+='<div style="padding:16px 20px 12px;border-bottom:1px solid #f1f5f9"><div style="display:flex;gap:8px;margin-bottom:6px"><span class="hk-chip hk-osc">'+esc(e.fecha)+'</span>'+(e.hora?'<span class="hk-chip">'+esc(e.hora)+'</span>':'')+'</div>'+(e.medico?'<p class="hk-prof" style="font-size:12px">'+esc(e.medico)+(e.especialidad?' · '+esc(e.especialidad):'')+'</p>':'')+'</div><div style="padding:0 20px">';
 for(const [k,l] of CAMPOS_EV){const v=String(valorEv(e,k)||'').trim();if(v)h+='<div class="hk-campo"><p class="hk-campo-l">'+t(l)+'</p><p class="hk-campo-v">'+esc(v)+'</p></div>'}
 $('cajonCuerpo').innerHTML=h+'</div>'}
function verAntecedentes(){const a=ficha.antecedentes||{};const ks=Object.keys(a).filter(x=>(a[x]||[]).length);
 const n=ks.reduce((t,x)=>t+a[x].length,0);
 $('cajonTitulo').innerHTML='<p class="hk-t1">'+t('editar_ant')+'</p><p class="hk-t2">'+n+' '+t('a_registrados')+'</p>';
 const bt='style="border:1px solid #e2e8f0;background:#fff;border-radius:8px;padding:3px 9px;font-size:11px;cursor:pointer;margin-left:8px;flex-shrink:0"';
 let h=!ks.length&&!antCambios.agregar.length?'<div class="hk-vacio">'+t('a_vacio')+'</div>':'';
 h+=ks.map(x=>{const em=(CATEGORIAS[x]||['','📋'])[1];const l=CATEGORIAS[x]?t('cat_'+x):x.replace(/_/g,' ');
  return '<div class="hk-cat"><p class="hk-cat-l">'+em+' '+esc(l)+'</p>'+a[x].map(i=>{const arch=i.id!=null&&antCambios.archivar.includes(i.id);
   return '<div class="hk-item" style="display:flex;align-items:center;justify-content:space-between'+(arch?';text-decoration:line-through;opacity:.5':'')+'"><span>'+esc(i.descripcion)+'</span>'+(i.id!=null?'<button '+bt+' onclick="archivarAnt('+Number(i.id)+')">'+t(arch?'ant_deshacer':'ant_archivar')+'</button>':'')+'</div>'}).join('')+'</div>'}).join('');
 if(antCambios.agregar.length)h+='<div class="hk-cat"><p class="hk-cat-l">✚ '+t('ant_nuevo_tag')+' · '+t('ant_pend')+'</p>'+antCambios.agregar.map((x,i)=>'<div class="hk-item" style="display:flex;align-items:center;justify-content:space-between"><span>'+(CATEGORIAS[x.categoria]||['','📋'])[1]+' '+esc(x.descripcion)+'</span><button '+bt+' onclick="quitarAntNuevo('+i+')">✕</button></div>').join('')+'</div>';
 const st='width:100%;box-sizing:border-box;border:1px solid #e2e8f0;border-radius:8px;padding:8px 10px;font:inherit;font-size:13px;margin-bottom:8px';
 h+='<div style="padding:14px 20px 20px;border-top:1px solid #f1f5f9"><p class="hk-cat-l">'+t('ant_nuevo')+'</p>'+
  '<select id="antCat" style="'+st+'">'+Object.keys(CATEGORIAS).map(k=>'<option value="'+k+'">'+CATEGORIAS[k][1]+' '+esc(t('cat_'+k))+'</option>').join('')+'</select>'+
  '<input id="antDesc" style="'+st+'" placeholder="'+esc(t('ant_desc'))+'"><input id="antFecha" type="date" style="'+st+'" title="'+esc(t('ant_fecha'))+'">'+
  '<p id="antErr" style="color:#b91c1c;font-size:12px;margin:0 0 6px"></p><button class="hk-boton" onclick="agregarAnt()">'+t('ant_agregar')+'</button></div>';
 $('cajonCuerpo').innerHTML=h}
function abrir(que){if(que==='historial')listaHistorial();else verAntecedentes();abrirCajon()}
function sanear(){return meds.filter(m=>m.medicamento&&m.medicamento.trim()).map(m=>({medicamento:m.medicamento.trim(),dosis:(m.dosis||'').trim(),
 frecuencia_horas:m.frecuencia_horas===''||m.frecuencia_horas==null?null:parseInt(m.frecuencia_horas,10),
 duracion_dias:m.cronico||m.duracion_dias===''||m.duracion_dias==null?null:parseInt(m.duracion_dias,10),cronico:!!m.cronico}))}
function linea(m){const r=[];if(m.dosis)r.push(m.dosis);if(m.frecuencia_horas!=null)r.push(t('cada')+' '+m.frecuencia_horas+' '+t('horas'));
 if(m.duracion_dias!=null)r.push(t('por')+' '+m.duracion_dias+' '+t('dias'));if(m.cronico)r.push(t('cronico'));const t=r.join(' ');return t?m.medicamento+' — '+t:m.medicamento}
function recetaTxt(){return sanear().map(linea).join('\n')}
function pintarMeds(){$('medVacio').hidden=meds.length>0;let h='';
 meds.forEach((m,i)=>{h+='<div class="da-medicamento-row">'+
  '<input class="da-med-input da-med-input--nombre" placeholder="'+esc(t('ph_med'))+'" value="'+esc(m.medicamento)+'" oninput="setMed('+i+',\'medicamento\',this.value)">'+
  '<input class="da-med-input da-med-input--dosis" placeholder="'+esc(t('ph_dosis'))+'" value="'+esc(m.dosis)+'" oninput="setMed('+i+',\'dosis\',this.value)">'+
  '<div class="da-med-frecuencia"><span>'+t('cada')+'</span><input type="number" min="0" class="da-med-input da-med-input--numero" placeholder="8" value="'+esc(m.frecuencia_horas)+'" oninput="setMed('+i+',\'frecuencia_horas\',this.value)"><span>'+t('horas')+'</span></div>'+
  (m.cronico?'':'<div class="da-med-duracion"><span>'+t('por')+'</span><input type="number" min="0" class="da-med-input da-med-input--numero" placeholder="7" value="'+esc(m.duracion_dias)+'" oninput="setMed('+i+',\'duracion_dias\',this.value)"><span>'+t('dias')+'</span></div>')+
  '<label class="da-med-duracion" style="cursor:pointer;user-select:none"><input type="checkbox" style="width:15px;height:15px;min-height:0;margin:0;padding:0;flex:0 0 auto" '+(m.cronico?'checked':'')+' onchange="setCronico('+i+',this.checked)"><span>'+t('cronico')+'</span></label>'+
  '<button type="button" class="da-med-eliminar" onclick="quitarMed('+i+')" title="'+esc(t('eliminar_med'))+'"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg></button></div>'});
 $('meds').innerHTML=h;vista()}
function vista(){const t=recetaTxt();$('preview').hidden=!t;$('previewTxt').textContent=t}
function setMed(i,c,v){meds[i][c]=v;vista()}
function setCronico(i,v){meds[i].cronico=v;if(v)meds[i].duracion_dias='';pintarMeds()}
function agregarMed(){meds.push({medicamento:'',dosis:'',frecuencia_horas:'',duracion_dias:'',cronico:false});pintarMeds()}
function quitarMed(i){meds.splice(i,1);pintarMeds()}
const CAMPOS=['atencion','diagnostico','indicaciones','examenes','orden_kinesiologia','indicacion_quirurgica'];
function limpiar(){for(const c of CAMPOS)$(c).value='';meds=[];pintarMeds();cie10=[];cieAbierto=false;pintarCie10();if(!guardado){antCambios={agregar:[],archivar:[]}}$('msg').textContent=''}
let guardado=false;
let modificando=false;
async function guardar(){if(guardado&&!modificando)return;const m=$('msg');m.className='hk-msg';m.textContent='';
 const contenido={};for(const c of CAMPOS)contenido[c]=$(c).value;contenido.receta=recetaTxt();contenido.medicamentos=JSON.stringify(sanear());
 contenido.diagnostico_cie10=JSON.stringify(cie10);contenido.antecedentes=cambiosAntTexto();
 const b=modificando?$('btnModificar'):$('btnGuardar');
 try{b.disabled=true;await post('/api/nota',{...yo,contenido,reemplazar:modificando});const era=modificando;guardado=true;modificando=false;
  $('guardadaTxt').textContent=era?t('modificada'):t('guardada_s');$('guardada').hidden=false;b.disabled=false}
 catch(x){b.disabled=false;m.className='hk-msg err';m.textContent=x.message}}
// Modificar (como la Ficha): la atención sigue en el teléfono hasta Terminar
function modificarAtencion(){modificando=true;$('guardada').hidden=true;$('btnGuardar').hidden=true;$('btnModificar').hidden=false}
function terminarDesdeGuardada(){if(typeof terminarConsulta==='function')terminarConsulta();else{$('guardadaTxt').textContent=t('terminada');$('guardadaBtn').hidden=true}}
document.querySelectorAll('textarea').forEach(t=>t.addEventListener('input',()=>{t.style.height='auto';t.style.height=t.scrollHeight+'px'}));
pintarMeds();pintarCie10();
aplicarIdioma();
</script></body></html>''';
