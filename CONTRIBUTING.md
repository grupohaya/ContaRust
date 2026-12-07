# Cómo contribuir a ContaRust

Gracias por tu interés. ContaRust está en su primera fase, así que conviene coordinar antes de escribir mucho código: abre un issue con lo que quieres hacer y lo conversamos.

## Qué ayuda más ahora

- **Reglas peruanas**: revisión de asientos, IGV, detracciones, retenciones, percepciones, PLE, SIRE, planillas, con la norma citada (nombre, número y fecha).
- **Casos de prueba con números**: un caso real resuelto a mano (sin datos de clientes reales) vale mucho como prueba.
- **Código**: cuando el workspace esté creado, los issues marcados como `good first issue`.

## Reglas del proyecto

1. **Idioma**: documentación, issues, commits y textos al usuario en español; identificadores de código en inglés (`snake_case` en Rust y SQL, `PascalCase` en tipos; comandos en imperativo, como `PostJournalEntry`, y eventos en participio, como `JournalEntryPosted`).
2. **Dinero**: siempre `rust_decimal`, nunca `f64`. Importes `NUMERIC(18,2)`, tipo de cambio `NUMERIC(12,6)`.
3. **Ningún valor legal fijo**: tasas, topes, cuentas por defecto y plazos son parámetros con vigencia y fuente.
4. **Arquitectura**: un crate por contexto con tres capas (`domain` sin IO, `app` con casos de uso y puertos, `infra` con adaptadores). Un contexto no lee las tablas de otro.
5. **Multi-tenant**: toda tabla de negocio lleva `tenant_id` y `company_id` con Row-Level Security.
6. **Pruebas**: cada regla nueva viene con su prueba; los archivos para SUNAT se prueban byte a byte contra un archivo real aceptado.
7. **Errores**: mensajes en español con un código estable.
8. **Nunca** datos reales de clientes, RUC reales de terceros, certificados, contraseñas ni archivos `.env` en el repositorio.
9. **Código de terceros**: no copies código ni texto de manuales de terceros; describe el comportamiento con tus palabras. Si portas código con licencia compatible, indica su origen y su licencia.

## Flujo

1. Haz un fork y crea una rama desde `main` (`feat/<tema>`, `fix/<tema>`).
2. Commits convencionales en español: `feat(ledger): contabilizar asiento bimoneda`, `fix(registers): ...`, `test(...)`, `docs(...)`.
3. Antes de abrir el pull request: `scripts/verify.sh full` en verde.
4. En el pull request explica qué cambia, por qué, y qué norma o caso respalda las reglas contables o tributarias.

## Licencia de las contribuciones

ContaRust se publica bajo la [AGPL-3.0](LICENSE). Al contribuir aceptas que tu aporte se publique bajo esa licencia. Para poder ofrecer también licencias comerciales, más adelante podríamos pedir un acuerdo de contribución (CLA); si llega a pedirse, se anunciará antes de aplicarlo.

## Conducta

Trato respetuoso y profesional. Las discusiones se centran en el código y en la norma, no en las personas.
