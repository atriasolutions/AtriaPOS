# SLICE-189 — Tema oscuro y preferencia local (pos_app)

RF-075 [S]. Sin cambios en `packages/core`.

## SC-189-UI-01 — Arranque sin preferencia

```gherkin
Dado que no hay preferencia guardada en el dispositivo
Cuando se inicia la app con tema Atria
Entonces ThemeMode es claro y ColorScheme.brightness es light
```

## SC-189-UI-02 — Cambiar a oscuro desde Opciones

```gherkin
Dado cajero en Vender con tema claro
Cuando abre Opciones y elige apariencia Oscuro
Entonces MaterialApp usa esquema oscuro en la UI visible
```

## SC-189-UI-03 — Persistencia en dispositivo

```gherkin
Dado preferencia Oscuro guardada en el dispositivo
Cuando se inicia la app de nuevo
Entonces arranca en tema oscuro
```

Tests: `atria_theme_test.dart`, `appearance_preference_store_test.dart`, `appearance_options_ui_e2e_test.dart`.