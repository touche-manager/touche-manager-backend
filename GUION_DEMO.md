# Guion de la demo — Touché Manager

Duración estimada: **15–18 minutos**. Datos: `seed_demo.sql` (contraseña de todos los usuarios: `password123`).

## Qué hay cargado

| Torneo | Estado | Para qué sirve |
|---|---|---|
| **5200 · Copa Touché Demo** | Inscripción: 10 pagos, 2 pendientes de pago, `arbitro.demo3` con solicitud pendiente | Sortear poules y arbitrar en vivo |
| **5201 · Torneo Apertura** | Poules: la poule 1 terminó; a la poule 2 le falta **un asalto** (Ledesma vs. Molina, Pista 2) | Cerrar la fase, generar el bracket, semis y final en vivo |
| **5202 · Nacional de Otoño** | Finalizado hace 2 semanas | Resultados, bracket completo y rankings |

En el Apertura, **Nicolás Ferreyra (`atleta.demo`) termina 1.º en la siembra** sin importar el resultado del asalto pendiente, así que la semifinal **Ferreyra vs. Paz** está asegurada. Ahí va la notificación push "garantizada" de la demo.

## Dispositivos

| Dispositivo | Cuenta | Uso |
|---|---|---|
| Notebook (proyector) | `organizador.demo@touche.com` en una ventana y **vista pública sin login** en otra | Gestión y pantallas en vivo |
| Celular 1 | `arbitro.demo1@touche.com` | Marcador del árbitro |
| Celular 2 (Android + Chrome) | `atleta.demo@touche.com` | Notificaciones push y marcador del espectador |

> **Push en iPhone:** solo funciona con la app instalada en la pantalla de inicio (iOS 16.4 o superior). Para la demo conviene un Android con Chrome.

## Preparación

**El día anterior**

1. Deploy del backend (Render) y del frontend (Firebase Hosting) con los arreglos.
2. Cargar `seed_demo.sql` en Supabase.
3. En el celular 2, entrar como `atleta.demo` y **aceptar las notificaciones**. Para probar, convocar cualquier asalto desde el árbitro y verificar que llegue la push. Después volver a correr el seed.

**30 minutos antes**

1. **Volver a correr `seed_demo.sql`**: deja los tres torneos como al principio. Conserva las cuentas y los tokens de push.
2. **Despertar el backend:** Render gratis se duerme después de 15 minutos sin uso. Abrir `https://touche-manager-backend.onrender.com/actuator/health` hasta que responda `UP` (tarda hasta 1 minuto) y dejar alguna pestaña de la app abierta.
3. Iniciar sesión en los tres dispositivos. Celular 2: pantalla bloqueada, con sonido.

## Acto 1 · Del torneo inscripto a las poules (≈4 min)

*Organizador, notebook*

1. Mis torneos → **Copa Touché Demo** → pestaña **Inscriptos**: 10 pagos y 2 pendientes. Solo los pagos entran al sorteo.
2. Pestaña Árbitros → **aceptar la solicitud de `arbitro.demo3`**.
3. Pestaña **Poules y Eliminatorias** → **Generar Poules**: 2 poules de 5, con el orden de asaltos de las tablas FIE.
4. Asignar `arbitro.demo1` a la poule 1 y `arbitro.demo3` a la poule 2.
   *Si sobra tiempo:* intentar asignar un árbitro que no se postuló y mostrar que el sistema lo rechaza.
5. En la ventana pública, abrir **`/live/tournament/5200`** (sin login) y dejarla en el proyector.

## Acto 2 · Arbitraje en vivo (≈4 min)

*Celular 1 (árbitro) + proyector*

1. Árbitro → torneo → Poule 1 → **Iniciar poule**. Los tiradores del asalto 1 reciben "¡Es tu turno!".
2. Abrir el **Asalto #1** → **Iniciar**. En el proyector, abrir ese asalto desde "En vivo": el marcador del público.
3. Marcar toques (tap = toque, mantener = corregir) y una tarjeta amarilla. El proyector se actualiza al instante y el reloj se pausa con cada toque.
4. Llegar a 5 → **Finalizar**. La vista del torneo se actualiza sola (asaltos y clasificación).

## Acto 3 · Del cierre de poules a la final (≈6 min)

*Organizador + árbitro + celular del atleta*

1. Organizador → **Torneo Apertura** → **Poules y Eliminatorias**: la poule 1 terminó; a la poule 2 le falta un asalto.
   Mostrar que **Generar Bracket de Eliminatorias está bloqueado** mientras haya una poule abierta.
2. Organizador → asignar también `arbitro.demo1` a la **poule 2** (una poule puede tener más de un árbitro).
3. Árbitro → poule 2 → **Ledesma vs. Molina** → jugarlo rápido hasta 5 → Finalizar. La poule se cierra sola.
4. Organizador → sub-pestaña **Clasificación**: ranking general por **índice V/M**, indicador y toques dados.
   Molina, con 1 victoria en 4 asaltos, puede quedar sobre alguien con 1 en 5: así se comparan poules de distinto tamaño.
5. **Generar Bracket de Eliminatorias**: clasifica el 33 % (4 tiradores) a semifinales: **Ferreyra vs. Paz** y **Correa vs. Villalba**.
6. Asignar `arbitro.demo1` a la semi de Ferreyra (y la pista).
7. Árbitro → abrir la semi → **📣 Convocar atletas**. **El celular 2 recibe la push con la pantalla bloqueada.**
   Tocarla abre el marcador en vivo de ese asalto.
8. Jugar la semi a 15. El bracket del proyector (`/live/tournament/5201`, pestaña bracket) muestra al ganador avanzando.
9. Jugar la otra semi (asignar `arbitro.demo1`) y la **final**. Al terminar la final, el torneo pasa a **Finalizado**.

> Para ahorrar tiempo: tocar rápido el lado ganador hasta 15. Cada toque es un evento real que se ve en el proyector.

## Acto 4 · Resultados y rankings (≈2 min)

*Vista pública*

1. **`/results/5201`**: podio del Apertura recién terminado.
2. **`/results/5202`**: Nacional de Otoño, con hojas de poule y bracket completos.
3. **`/rankings`** → Florete · Senior · Masculino: suma los dos torneos; el Nacional pondera ×1,2.

## Plan B

| Si pasa esto | Hacer esto |
|---|---|
| La push no llega | La notificación igual aparece en la **campanita** del atleta (tiempo real por SSE). Mostrarla ahí. |
| El backend tarda en responder | Está despertando: esperar unos segundos. Por eso se lo despierta 30 minutos antes. |
| Algo quedó a mitad de camino | Volver a correr `seed_demo.sql` (unos segundos) y retomar el acto. |
| Se corta el wifi de un celular | Al volver la conexión, las pantallas en vivo se reconectan y recargan solas. |
| Se aprieta "Finalizar" por error | Es irreversible: seguir con el siguiente asalto, o resetear con el seed si hace falta. |

## Pagos

`MERCADOPAGO_ENABLED` define qué ve el atleta al pagar:

- **Desactivado:** simulador de pago de la app.
- **Activado:** checkout de prueba de Mercado Pago.

La demo no depende del pago. Si se quiere mostrar, entrar como `pablo.herrera@touche.com`, que tiene la inscripción a la Copa Touché Demo **pendiente de pago**, y hacerlo **antes de generar las poules**.

## Regenerar o ensayar

- `scripts/demo/play_demo.mjs`: juega los torneos 5201 y 5202 con la API real. Así se generaron los asaltos del seed.
- `scripts/demo/rehearse_demo.mjs`: recorre este guion por API y verifica cada paso, incluidos los rechazos esperados.
  **Modifica los datos:** correrlo solo contra un entorno local, o contra producción si después se vuelve a correr el seed.

```bash
node scripts/demo/rehearse_demo.mjs http://localhost:8080
```
