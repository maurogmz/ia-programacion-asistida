# Decisiones

Cada decisión de diseño o incorporación al harness se registra con su motivo.
Se revisa en los pull requests como el código.

## D-003 · 2026-11-02

- **Decisión:** el cupo se valida en el dominio.
- **Motivo:** la regla se cumple también fuera de la vista web.
- **Descartada:** validar solo en la vista.

## D-004 · 2026-11-02

- **Decisión:** no se agrega un servidor MCP para la base de datos.
- **Motivo:** `sqlite3` desde la terminal alcanza.
- **Revisar si:** el equipo necesita consultas frecuentes desde el agente.
