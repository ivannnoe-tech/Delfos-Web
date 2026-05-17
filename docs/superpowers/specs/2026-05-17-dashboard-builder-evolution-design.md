# Dashboard Builder Evolution — Spec

> Status: aprovado · Data: 2026-05-17
> Escopo: data_catalog/dashboard_definitions — UX premium sem execução real

---

## Contexto

O dashboard builder atual usa DelfosModal (840px) com scroll vertical único.
Filtros globais são JSON textarea. Não há click behavior declarativo nem
preview visual do grid layout. Esta spec eleva a experiência para nível
enterprise premium, mantendo tudo declarativo (Fase 1).

---

## 1. Reorganizar form em Drawer com tabs

**Problema:** Modal 840px com 7+ seções em scroll é denso demais.

**Solução:** Trocar DelfosModal por DelfosDrawer (560→720px) com TabBar.

### Tabs

| Tab | Conteúdo |
|---|---|
| Identidade | dashboardKey, name, description, status, visibility, tags |
| Layout + Seções | layout type/columns/gap/density + sections editor |
| Widgets | widget list editor + per-widget inline preview |
| Filtros | visual filter editor (substituir JSON textarea) |
| Config | click behavior + metadata JSON + settings JSON |

### Mudanças técnicas

- `dashboard_definition_form_dialog.dart` → renomear para
  `dashboard_definition_form_drawer.dart`
- Usar `DelfosDrawer` com `width: 720`
- Adicionar `TabBar`/`TabBarView` com 5 tabs
- Form state permanece no StatefulWidget pai; tabs são stateless views
- Submit button no footer do Drawer (persistente, fora das tabs)

---

## 2. Visual filter editor

**Problema:** Filtros globais são JSON textarea — UX pobre.

**Solução:** Editor visual de filtros com add/remove e campos tipados.

### Novo widget: DashboardFilterEditor

```
dashboard_definition_filter_editor.dart (~200 lines)
```

**UI por filtro:**
- Row: field name (text input) + operator (select: eq/ne/gt/lt/gte/lte/in/between)
  + label (text) + required (checkbox) + remove button
- Botão "Adicionar filtro" no topo
- Empty state: "Nenhum filtro declarado"

**Form state:** `DashboardFilterFormState` (similar a SectionFormState)
- Controllers: keyController, labelController, fieldController
- State: operator (String), required (bool)
- Factory: fromMap / empty / toPayload

**Substituição:**
- Remove `_filtersController` (JSON textarea) do form dialog
- Adiciona `List<DashboardFilterFormState> _filters` no state
- Serializa para mesmo payload JSON que a API espera

---

## 3. Click behavior declarativo

**Problema:** Widgets não têm ação de clique declarada.

**Solução:** Novo campo por widget para configurar click behavior.

### Modelo

```dart
// Em dashboard_definition_form_widget_state.dart
String clickMode; // none, cross_filter, drill_down, navigate, url
String? clickTarget; // queryDefinitionId, dashboardKey, URL
```

### UI no widget editor

Novo bloco "Comportamento de clique" com:
- Select: modo (none/cross-filter/drill-down/navigate/url)
- Condicional: campo target aparece só quando modo ≠ none
  - cross_filter: select de field name
  - drill_down: select de dimension
  - navigate: text input de dashboard key
  - url: text input de URL (validada)
- Badge: "Somente contrato — runtime futuro"

### Payload

```json
{
  "clickBehavior": {
    "mode": "cross_filter",
    "emits": ["region"]
  }
}
```

Adicionado dentro de `toPayload()` do widget.

---

## 4. Grid preview visual

**Problema:** Posição (X/Y) e tamanho (Cols/Rows) são campos numéricos sem
feedback visual.

**Solução:** Preview read-only do grid no tab de Widgets.

### Novo widget: DashboardGridPreview

```
dashboard_definition_grid_preview.dart (~200 lines)
```

**Visual:**
- Grid CSS-like (GridView) com colunas configuráveis (do layout.columns)
- Cada widget renderizado como card posicionado por cols/rows
- Widget cards mostram: título + tipo badge + ícone
- Cores por tipo: KPI=primary, Chart=info, Table=secondary, Text=neutral
- Widgets sem posição: empilhados no final como "não posicionados"

**Interação:**
- Read-only (sem drag-and-drop — Fase 1)
- Click em widget card: scroll para o editor correspondente
- Hover: highlight

**Posicionamento no layout:**
- Abaixo da lista de widgets no Tab 3, separado por divider
- Ou: side panel no Drawer (se houver espaço)

---

## Arquivos criados

| Arquivo | Linhas est. | Propósito |
|---|---|---|
| `dashboard_definition_form_drawer.dart` | ~300 | Drawer com TabBar (substitui form_dialog) |
| `dashboard_definition_filter_editor.dart` | ~200 | Visual filter editor |
| `dashboard_definition_filter_state.dart` | ~80 | Form state para filtros |
| `dashboard_definition_click_behavior.dart` | ~150 | Click behavior editor por widget |
| `dashboard_definition_grid_preview.dart` | ~200 | Grid preview visual |

## Arquivos modificados

| Arquivo | Mudança |
|---|---|
| `dashboard_definitions_page.dart` | Trocar FormDialog por FormDrawer |
| `dashboard_definition_form_widget_state.dart` | +clickMode/clickTarget fields |
| `dashboard_definition_form_models.dart` | +click behavior constants/validators |
| `dashboard_definition_form_widgets.dart` | +click behavior block no editor |
| `dashboard_definition_detail_panel.dart` | Exibir click behavior + filters visual |

## Validação

- flutter analyze: 0 issues
- flutter test: todos passando
- Nenhuma execução real
- Nenhuma ADR Fase 2 violada
- Click behavior é somente contrato declarativo
- Filtros são somente modelo declarativo
- Grid preview é read-only
