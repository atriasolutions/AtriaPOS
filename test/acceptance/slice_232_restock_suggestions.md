# SLICE-232 — Lista de reposición (RF-022 ext., DEC-075)

| ID | Criterio |
|----|----------|
| SC-232-01 | `suggestedQty` = umbral − stock |
| SC-232-02 | Sobre umbral no aparece |
| SC-232-03 | Stock = umbral no pide unidades |
| SC-232-04 | Umbral custom; orden por cantidad a pedir |
| SC-232-05 | Cajero sin `consultarReportes` → prohibido |
| SC-232-API-01/02 | `ProductService.listRestockSuggestions` |
| SC-232-UI-01 | Pantalla “Pedir N” |

## Automatizado

`packages/core/test/application/list_restock_suggestions_test.dart`  
`packages/core/test/api/restock_suggestions_api_test.dart`  
`apps/pos_app/test/restock_suggestions_ui_e2e_test.dart`
