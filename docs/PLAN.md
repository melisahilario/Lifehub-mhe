# LifeHub - Plan Maestro

## Vision
App personal, offline, sin cuentas ni anuncios, que unifica habitos, ejercicios,
notas, calendario, emociones, pelis/series y mascota en una sola app Flutter.
Uso local. Sin compartir.

## Decisiones tecnicas
- Framework: Flutter (Dart)
- Estado: Riverpod
- Base de datos: Drift (SQLite tipado)
- Filosofia: offline-first, sin permiso de internet
- Plataforma: Android (Termux + Acode para editar)

## Modulos
1. Notas - por disenar - anadir a Streak
2. Calendario - por disenar - Streak (month calendar)
3. Habitos (cuadricula GitHub) - base elegida - Streak
4. Mascota (chat tipo Pou) - por disenar - a medida (ultimo)
5. Emociones - prototipo - integrar
6. Ejercicios (series o tiempo) - base elegida - GymMane
7. Pelis/series + streamers Twitch (manual) - base elegida - Cronicle

## Repos base
- Streak: https://github.com/InlitX/streak (GPL-3.0)
- GymMane: https://github.com/InlitX/GymMane (GPL-3.0)
- Cronicle: https://github.com/Sevaaru/Cronicle (GPL-3.0)

## Fases
1. Esqueleto + plan (este paso)
2. Integrar Streak (habitos)
3. Integrar GymMane (ejercicios + modo por tiempo)
4. Integrar Cronicle (pelis/series + streamers manual)
5. Notas, emociones, calendario
6. Mascota

## Fuera de alcance (de momento)
- Salud digital tipo Samsung (UsageStatsManager, permiso especial)
- Sincronizacion automatica con Twitch (se hace manual)

## Licencia
GPL-3.0 + atribucion 'Based on Streak/GymMane/Cronicle by sus autores'.
Uso local: sin obligacion de publicar.
