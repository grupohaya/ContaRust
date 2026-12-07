# ContaRust

Sistema contable y de recursos humanos para el Perú, escrito en Rust. Multiempresa, bimoneda (PEN y USD) y pensado para el trabajo diario de un estudio contable: asientos, registros de compras y ventas, tesorería, libros electrónicos para SUNAT, estados financieros y planillas.

> **Estado: en preparación.** El diseño funcional y técnico está terminado y el proyecto entra en su primera fase (fundaciones). Todavía no hay una versión usable. Si quieres colaborar desde el inicio, lee [CONTRIBUTING.md](CONTRIBUTING.md).

## Qué va a hacer

- **Núcleo contable**: plan de cuentas (PCGE), anexos, centros de costo, subdiarios, asientos bimoneda con diferencia de cambio, destinos, saldos, periodos con bloqueo por módulo, cierre y apertura.
- **Registros**: compras, ventas y honorarios, notas de crédito y débito, detracciones, percepciones y retenciones.
- **Tesorería**: cajas, bancos, cuentas corrientes, aplicaciones y conciliación bancaria.
- **SUNAT**: libros electrónicos PLE, SIRE, liquidación mensual y declaraciones.
- **Estados financieros**: balances y estados configurables, costos, presupuestos y activo fijo.
- **Planillas**: trabajadores, contratos, conceptos configurables, beneficios sociales, PLAME y T-Registro.
- **Centro de importación**: traer datos de hojas de cálculo, extractos bancarios, comprobantes electrónicos y sistemas anteriores con un asistente que simula antes de importar y permite deshacer.

Ningún valor legal va fijo en el código: tasas, topes, cuentas por defecto y plazos son parámetros con vigencia y fuente.

## Cómo se usa

- **Una PC sola** o **una oficina**: una PC hace de servidor (PostgreSQL incluido) y las demás se conectan por la red local, sin necesidad de internet.
- **Escritorio** en Windows, macOS y Linux, y la **misma interfaz en el navegador**.
- Más adelante: **SaaS** en la nube con el mismo código, y una app móvil para el portal del trabajador y las aprobaciones.

## Stack

| Parte | Tecnología |
|---|---|
| Servidor y dominio | Rust (edition 2024), Axum, Tokio, SQLx; monolito modular con arquitectura hexagonal |
| Base de datos | PostgreSQL 17 con Row-Level Security por tenant |
| API | REST con OpenAPI 3.1 (`utoipa`) y cliente TypeScript generado |
| Interfaz | React 19, TypeScript, Vite, Fluent UI v9, AG Grid; reglas del dominio en WebAssembly |
| Escritorio | Tauri 2 |
| Dinero | `rust_decimal` (nunca punto flotante) |
| Pruebas | cargo-nextest, proptest, insta, testcontainers, Vitest, Playwright |

## Estructura

```
crates/      un crate por contexto: kernel, identity, catalogs, ledger, registers, arap,
             treasury, reporting, ebooks, tax_pe, fixed_assets, payroll, integration,
             formula, wasm_rules
apps/        server (API), worker (procesos largos), cli, desktop (Tauri)
web/         interfaz única para escritorio y navegador
prototype/   prototipo navegable con datos simulados
contracts/   contrato OpenAPI
migrations/  migraciones de PostgreSQL
tests/       pruebas de integración y archivos de referencia
scripts/     verificación (scripts/verify.sh)
```

Cada carpeta tiene un README con lo que contendrá.

## Desarrollo

Requisitos: Rust estable, Node 22 con pnpm, Docker (para PostgreSQL en desarrollo y las pruebas de integración).

```bash
scripts/verify.sh static   # formato, estática y secretos
scripts/verify.sh full     # además pruebas, auditoría de dependencias y compilación
```

Los comandos para levantar el servidor y la interfaz se agregarán aquí cuando exista el código.

## Contribuir

Las contribuciones son bienvenidas: código, pruebas, revisión de reglas contables y tributarias peruanas, y casos de prueba con números. Lee [CONTRIBUTING.md](CONTRIBUTING.md) antes de abrir un pull request. Para reportar una vulnerabilidad, sigue [SECURITY.md](SECURITY.md).

## Licencia

[GNU Affero General Public License v3.0](LICENSE). Puedes usar, estudiar, modificar y redistribuir ContaRust; si lo modificas y lo ofreces como servicio en red o lo distribuyes, debes publicar tu código bajo la misma licencia.

## Agradecimientos

ContaRust se diseña y se construye con el apoyo de [Claude](https://www.anthropic.com/claude), de Anthropic, usado como asistente de desarrollo mediante Claude Code: redacción del diseño funcional y técnico, revisión y escritura de código. Las decisiones del producto y la responsabilidad sobre el proyecto son de sus mantenedores.

## Aviso

ContaRust es un proyecto independiente, sin relación con SUNAT ni con otras entidades o productos. No reemplaza el criterio de un contador colegiado: verifica siempre la normativa vigente.
