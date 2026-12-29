# Changelog

## v10.1.0

## English
- **Per-Profile `GED_KPI_ENABLE` Control**:
  - Added a `GED_KPI_ENABLE` selector (`Auto` / `Off` / `On`) inside `GpuCard` with full `profile_conf_parser` round-trip support, while preserving existing `ged_kpi=` directives in `app_profiles.conf`.
- **Per-Game Resolution Downscaling (Android 12+)**:
  - Added a resolution scale selector (`30%–90%`, step `5%`) in `ProfileSelectionSheet` and a scale badge in `AppProfileItem`.
  - Added a **"Reset scales"** action in `DaemonSettingsCard` (available even before creating a custom config), dispatching `RESET_DOWNSCALE` over IPC and clearing saved `downscale=` directives.
- **Native JNI SHM Seqlock & Lifecycle Hardening**:
  - Replaced raw Dart SHM reads with a 16 KB page-aligned C JNI seqlock reader (`libperfmtk_shm_jni.so`, `__ATOMIC_ACQUIRE`, `arm64-v8a` & `armeabi-v7a`).
  - Synchronized `ShmLease.kt` with `ReentrantReadWriteLock` and ensured clean `TelemetryStreamHandler.close()` in `MainActivity.onDestroy()`.
- **Quick Settings Tiles, Security & Reliability Fixes**:
  - Fixed `ChargeBypassTileService` to recognize the `"armed"` state and moved `getprop` lookups off the UI thread in both `ChargeBypassTileService` and `ProfileTileService`.
  - Hardened `BackupRepository` shell quoting and path allowlisting, clamped `setDebounceMs` to `100–10000 ms`, fixed `_latestDefaultProfile` tracking in `ConfigRepository`, and made release signing conditional in `build.gradle.kts`.
  - Improved `DeviceConfig` parsing (`cluster_name`, `related_cpus`) and scoped `BatteryScreen` rebuilds with Riverpod `.select(...)` selectors (`158` passing tests, `0` analyzer issues).
- **Module Compatibility**: Designed for `PerfMTK v18.3` and `PerfMTK-Hook v6.4`.

## Español
- **Control `GED_KPI_ENABLE` por Perfil**:
  - Nuevo selector `GED_KPI_ENABLE` (`Auto` / `Desactivado` / `Activado`) en `GpuCard` con persistencia completa en `profile_conf_parser`, preservando las directivas `ged_kpi=` existentes en `app_profiles.conf`.
- **Downscaling de Resolución por Juego (Android 12+)**:
  - Selector de escala de resolución (`30%–90%`, paso `5%`) en `ProfileSelectionSheet` e indicador visual en `AppProfileItem`.
  - Nuevo botón **"Restablecer escalas"** en `DaemonSettingsCard` (disponible incluso sin configuración personalizada previa), que envía `RESET_DOWNSCALE` por IPC y limpia las directivas `downscale=` guardadas.
- **Lector SHM Seqlock Nativo JNI y Ciclo de Vida**:
  - Reemplazadas las lecturas directas en Dart por un lector seqlock nativo en C/JNI alineado a páginas de 16 KB (`libperfmtk_shm_jni.so`, `__ATOMIC_ACQUIRE`, `arm64-v8a` y `armeabi-v7a`).
  - Sincronizado `ShmLease.kt` con `ReentrantReadWriteLock` y cierre limpio de `TelemetryStreamHandler.close()` en `MainActivity.onDestroy()`.
- **Tiles de Ajustes Rápidos, Seguridad y Fiabilidad**:
  - `ChargeBypassTileService` ahora reconoce el estado `"armed"` y ambos tiles (`ChargeBypassTileService` y `ProfileTileService`) ejecutan `getprop` fuera del hilo de UI.
  - Endurecido el escape/allowlist en `BackupRepository`, acotado `setDebounceMs` a `100–10000 ms`, corregido `_latestDefaultProfile` en `ConfigRepository` y firma de release condicional en `build.gradle.kts`.
  - Mejorado el parseo de `DeviceConfig` (`cluster_name`, `related_cpus`) y optimizados los rebuilds en `BatteryScreen` con selectores `.select(...)` de Riverpod (`158` pruebas pasando, `0` avisos en `flutter analyze`).
- **Compatibilidad del Módulo**: Diseñado para `PerfMTK v18.3` y `PerfMTK-Hook v6.4`.

## v10.0.1

## English
- Legacy MediaTek (MT6785 / Kernel 4.14) Telemetry & Slider Fixes:
  - Normalized raw kHz/Hz DRAM and GPU frequency readouts (`4266000MHz` → `4266 MHz`) and fixed `_toDramMhz` thresholds (`>= 50,000,000` Hz / `>= 20,000` kHz) so DRAM ratios compute accurately.
  - Replaced fake `20%` / `25%` fallback gauges on unavailable GPU/DRAM readings (`N/A`) with `--` and an empty gauge track.
  - Replaced misleading `Not supported` in the `SILICON DIE` header on SchedTune kernels lacking `uclamp` with the SoC name fallback.
  - Added unit-aware `FreqSlider` formatting (`hz` / `khz` / `mhz`) for DRAM and GPU cards while keeping low-Hz UFS frequencies accurate (`9` new widget/unit tests, `137` total passing).
- APK Size Optimization & Toolchain Upgrade:
  - Excluded unused `x86_64` native libraries (`ndk.abiFilters` `arm64-v8a` + `armeabi-v7a`) for release builds, cutting APK size by `35.5%` (`55.6 MB` → `35.9 MB`).
  - Upgraded to Flutter `3.50.4` / Dart `3.14.4`, AGP `9.3.1`, Gradle `9.5.0`, and Kotlin `2.4.20` (`compilerOptions` DSL, restored R8 `proguard-rules.pro`).
  - Migrated `75` files from deprecated `package:flutter/material.dart` / `cupertino.dart` to `material_ui` / `cupertino_ui`, cleaned up unused dependencies (`cupertino_icons`, `flutter_staggered_animations`, `animations`), moved `flutter_launcher_icons` to `dev_dependencies`, and resolved all analyzer hints (`0` issues).

## Español
- Correcciones de Telemetría y Deslizadores en MediaTek Legacy (MT6785 / Kernel 4.14):
  - Normalización defensiva de frecuencias DRAM y GPU en kHz/Hz (`4266000MHz` → `4266 MHz`) y corrección de umbrales en `_toDramMhz` (`>= 50,000,000` Hz / `>= 20,000` kHz) para un cálculo preciso del porcentaje DRAM.
  - Reemplazo de los valores ficticios `20%` / `25%` cuando GPU o DRAM reportan `N/A` por `--` y barra/arco vacíos.
  - Sustitución de `Not supported` en la cabecera `SILICON DIE` en kernels SchedTune sin `uclamp` por el nombre del SoC.
  - Formato sensible a unidades (`hz` / `khz` / `mhz`) en `FreqSlider` para tarjetas DRAM y GPU preservando frecuencias UFS en Hz (`9` nuevas pruebas, `137` totales pasando).
- Optimización de Tamaño del APK y Actualización de Toolchain:
  - Eliminación de librerías nativas `x86_64` en compilaciones release (`ndk.abiFilters` `arm64-v8a` + `armeabi-v7a`), reduciendo el tamaño del APK en un `35.5%` (`55.6 MB` → `35.9 MB`).
  - Actualización a Flutter `3.50.4` / Dart `3.14.4`, AGP `9.3.1`, Gradle `9.5.0` y Kotlin `2.4.20` (DSL `compilerOptions`, restauración de `proguard-rules.pro` para R8).
  - Migración de `75` archivos desde `package:flutter/material.dart` / `cupertino.dart` a `material_ui` / `cupertino_ui`, limpieza de dependencias sin uso (`cupertino_icons`, `flutter_staggered_animations`, `animations`), movimiento de `flutter_launcher_icons` a `dev_dependencies` y `0` avisos en `flutter analyze`.

## v10.0.0

## English
- Silicon Cockpit V3 Precision UI Redesign:
  - Complete visual overhaul across all screens with custom Cockpit widgets, recessed telemetry insets, oscilloscope painter extracted from `HardwareTelemetryCard`, anchored V3 governor menu, bundled Inter font (no runtime font fetching), and refined `AppShell` / `FloatingNavBar` with `go_router`.
- Engine Diagnostics & Adaptive Session Profiler:
  - New Engine Diagnostics screen backed by the NextGen `DIAG_JSON` gateway showing Fast-Path and slowest-driver latency, PowerHook/ThermalHook/MCUPM telemetry, and additive `perfmtk --caps` feature flags.
  - Added `SessionProfiler` and `AdaptiveSessionCard` tracking live performance session metrics with health/warning/rescue guidance.
- Zero-Copy SHM (`dart:ffi` Seqlock) & 16 KB Page-Size Bridge:
  - Replaced legacy polling with a zero-copy shared-memory reader via `dart:ffi` Seqlock and dynamic `_SC_PAGESIZE` support in `ShmLease.kt` (Android 16 KB pages).
  - Split the native Android bridge into `DaemonSocket`, `ShmLease`, handlers, `IconStore`, and `InstalledApps` with a bounded thread pool and clean executor shutdown; resolved IPC timeouts, Quick Settings tile sync, reload storms, and SHM lease leaks.
- Battery, Hardware Bypass & Turbo Charge Controls:
  - Exposed both Hardware Charge Bypass and Turbo Charge on bypass-capable devices with bidirectional mutual exclusion and adaptive EN/ES hints (`chargeMutualExclusionHint`).
  - Fixed `LiveBatteryHeroCard` to label net discharging while `status == 'charging'` as `Drain` (`'-'` watts) and fixed `ChargeSpeedCard` to handle negative BMS `current_now` polarity.
  - Lowered Battery Care cut-off minimum to `50%` and aligned VM defaults with PerfMTK `v18.0`.
- Profile Config Schema v2, Backups & App Directives Parity:
  - Promoted Schema v2 profile keys to first-class properties, preserved daemon-only keys on round-trip saves, added the `trim_bg` directive, fixed `render_boost=0` opt-out inheritance, hardened all config/device/backup parsers, replaced factory reset with profile regeneration, and redesigned the Backup Manager with delete controls and summary stats.
- Architecture, Localization & Reliability:
  - Migrated to a feature-first layout (`app`/`core`/`features`), single-source-of-truth optimistic `SystemState` with non-flashing refresh and `runUiAction` error reporting, strict lints, and `gen_l10n` ARB localization with EN/ES parity tests (`128` passing tests).

## Español
- Rediseño UI de Precisión Silicon Cockpit V3:
  - Renovación visual completa en todas las pantallas con componentes Cockpit propios, paneles de telemetría rebajados, osciloscopio extraído de `HardwareTelemetryCard`, menú anclado de governor V3, fuente Inter integrada (sin descargas en ejecución) y navegación refinada con `AppShell` / `FloatingNavBar` y `go_router`.
- Diagnóstico del Motor y Perfilador Adaptativo de Sesión:
  - Nueva pantalla de Diagnóstico del Motor sobre `DIAG_JSON` con latencia de Fast-Path y del driver más lento, telemetría de PowerHook/ThermalHook/MCUPM y flags aditivos de `perfmtk --caps`.
  - Nuevos `SessionProfiler` y `AdaptiveSessionCard` con métricas en vivo de sesiones de rendimiento y recomendaciones automáticas.
- Telemetría SHM Zero-Copy (`dart:ffi` Seqlock) y Soporte de Páginas de 16 KB:
  - Lector de memoria compartida zero-copy con Seqlock vía `dart:ffi` y detección dinámica de `_SC_PAGESIZE` en `ShmLease.kt` (páginas de 16 KB).
  - Refactorización del puente nativo Android (`DaemonSocket`, `ShmLease`, handlers, `IconStore`, `InstalledApps`) con pool de hilos acotado y cierre limpio; corregidos timeouts de IPC, tiles de Ajustes Rápidos, tormentas de recarga y fugas de lease SHM.
- Controles de Batería, Bypass Físico y Carga Turbo:
  - Hardware Charge Bypass y Carga Turbo ahora disponibles simultáneamente en equipos con bypass físico, con exclusión mutua bidireccional y pista adaptativa EN/ES (`chargeMutualExclusionHint`).
  - `LiveBatteryHeroCard` ahora etiqueta como `Consumo` (`'-'` W) cuando `status == 'charging'` presenta descarga neta, y `ChargeSpeedCard` soporta polaridad negativa `current_now` del BMS.
  - Límite mínimo de Cuidado de Batería ajustado al `50%` y valores VM alineados con PerfMTK `v18.0`.
- Esquema v2 de Perfiles, Respaldos y Directivas por App:
  - Claves de Schema v2 como propiedades de primera clase, preservación round-trip de claves exclusivas del daemon, directiva `trim_bg`, corrección de opt-out `render_boost=0`, parsers endurecidos, regeneración de perfiles y Gestor de Respaldos rediseñado con eliminación y resumen estadístico.
- Arquitectura, Localización y Pruebas:
  - Estructura feature-first (`app`/`core`/`features`), `SystemState` optimista como única fuente de verdad con refresco sin parpadeo y reporte de errores en `runUiAction`, lints estrictos y migración a `gen_l10n` (ARB) con paridad EN/ES (`128` pruebas pasando).

## v9.0.0

## English
- Dedicated Battery & Charge Screen:
  - Dynamic Hero card with instantaneous power (W), voltage (mV), and discharge current (mA).
  - Accurate battery autonomy estimation (`~X h Y m remaining`) when discharging, decoupling bypass state from disconnected power.
  - Adaptive bypass card: recognizes real hardware PMIC bypass (Infinix, ROG, Sony) vs OEM thermal override / "Smart Fast Charge" (Xiaomi, Oplus, Vivo, Samsung).
  - Universal Battery Care with customizable cut-off threshold slider (75% to 90%, default 80%) preventing cell overcharging.
  - Charging speed regulator with presets (Turbo Max, Fast, Balanced, Gentle 1000-1500mA) and manual amperage slider.
  - Battery Health card with real-time cycle count, state-of-health (SOH %), and nominal vs design capacity comparison.
- Stock Profile Backup Manager:
  - Safety backup creation before restoring stock profiles.
  - Visual backup list with date, profile count, and one-tap restore and rollback.
- Adaptive Profile Directives:
  - Polished ProfileSelectionSheet and ProfileTabBody with smooth fade-through animations.
  - Adaptive naming and conditional visibility for charge thermal controls based on device hardware capabilities.
- Bilingual Localization Parity:
  - 100% updated Spanish and English localization for all battery metrics, charging modes, backup dialogs, and adaptive hints.

## Español
- Nueva Pantalla Dedicada de Batería y Carga:
  - Tarjeta Hero dinámica con potencia instantánea (W), voltaje (mV) y corriente de descarga en tiempo real (mA).
  - Estimación precisa de autonomía restante (`~X h Y m de batería restante`) durante la descarga, desvinculando el estado de bypass si el cargador está desconectado.
  - Tarjeta de bypass adaptativa: reconoce el bypass físico por PMIC (Infinix, ROG, Sony) frente a la anulación de límite térmico / "Carga Rápida en Juegos" (Xiaomi, Oplus, Vivo, Samsung).
  - Cuidado de Batería Universal con control deslizante de corte configurable (75% al 90%, predeterminado 80%) para evitar degradación química.
  - Regulador de velocidad de carga con presets (Turbo Máx, Rápida, Equilibrada, Carga Suave 1000-1500mA) y ajuste manual de amperaje.
  - Tarjeta de Salud de Batería con conteo de ciclos en tiempo real, estado de salud (SOH %) y comparativa de capacidad nominal vs diseño.
- Gestor de Copias de Seguridad de Perfiles:
  - Creación automática de copias de seguridad de seguridad antes de restablecer valores de fábrica.
  - Pantalla visual de respaldos con fecha, recuento de perfiles y restauración o eliminación con un toque.
- Directivas de Perfil y Animaciones Adaptativas:
  - Selector de perfiles y navegación con transiciones fluidas estilo Material 3 (`FadeThroughTabBody`).
  - Nomenclatura adaptativa y visibilidad condicional en controles de carga y térmicos según el soporte de hardware del dispositivo.
- Paridad Bilingüe Total:
  - Traducciones completas en español e inglés para todas las métricas de batería, modos de carga, diálogos de respaldo y avisos de compatibilidad.

## v8.9.0

## English
- DVFSRC Interconnect & FSTB Quantile Frame Pacing:
  - Dedicated configuration controls for MediaTek DVFSRC Turbo QoS mode and direct DDR hardware OPP locks.
  - FSTB Tune Quantile slider (P95/P99 predictive CPU budgeting) with automatic BLC Boost and non-SurfaceFlinger bypass orchestration.
- Complete Purge of Thermal Guardian:
  - Fully removed obsolete Thermal Guardian UI cards, models, and INI serialization in alignment with native kernel DVFS and hardware cooling devices.
- Fine-Tuned Profile & App Directives Configuration:
  - Lowered minimum `watermark_scale_factor` slider threshold to 10 in `VmCard` for precision memory tuning.
  - Automatically sorted frequency lists for GPU and Devfreq sliders to ensure smooth and monotonic slider ranges.
  - Refined progressive disclosure in `ProfileSelectionSheet` with instant directive toggling and inheritance badges.
- Bilingual Localization Parity:
  - 100% updated Spanish and English localization for all new telemetry monitors, DVFSRC controls, and FSTB options.

## Español
- Controles de Interconexión DVFSRC y Frame Pacing por Cuantiles FSTB:
  - Controles dedicados para el modo Turbo QoS de MediaTek DVFSRC y bloqueo de OPP hardware de memoria DRAM.
  - Control deslizante para FSTB Tune Quantile (presupuesto predictivo de CPU P95/P99) con orquestación automática de BLC Boost y bypass no-SF.
- Purga Completa de Thermal Guardian:
  - Eliminación total de tarjetas de interfaz, modelos y serialización de Thermal Guardian en alineación con el control térmico nativo por kernel y cooling devices.
- Configuración Avanzada de Perfiles y Directivas:
  - Ajuste del umbral mínimo del deslizador `watermark_scale_factor` a 10 en `VmCard` para calibración fina de memoria.
  - Ordenación ascendente automática de frecuencias de GPU y Devfreq para deslizadores suaves y consistentes.
  - Refinamiento de la hoja de selección de perfiles con acordeón de excepciones y badges dinámicos de herencia.
- Paridad Bilingüe Total:
  - Localización completa en español e inglés para todos los nuevos monitores de telemetría, controles DVFSRC y opciones FSTB.
