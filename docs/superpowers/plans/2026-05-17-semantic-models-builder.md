# Semantic Models Builder — Measures / Dimensions / Glossary Editor — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the read-only `SemanticModel` shell into a fully editable, purely declarative nested editor — measures, dimensions, glossary terms — plus a demo seed and an enriched detail panel.

**Architecture:** Two repos, no contract change. `delfos-api` already accepts full nested arrays on create/update DTOs — the only API work is an idempotent demo seed. `delfos-web` evolves the single-column shell form drawer into a 5-tab drawer (Identidade / Métricas / Dimensões / Glossário / Qualidade) with stateless tab subwidgets, per-item `FormState` classes owning their own controllers, pure validation helpers, and a detail panel that renders `MeasureCard`/`DimensionCard`/`GlossaryChip`. Everything stays metadata-only: no engine, no execution, no SQL, no AI, no runtime.

**Tech Stack:** delfos-api — NestJS 11, TypeScript, Mongoose, Jest. delfos-web — Flutter Web, Dart 3.5+, Riverpod, `flutter_test`.

**Phase-safety contract (every task must hold):** declarative, metadata-only, tenant-scoped, Phase 1 safe, faithful to ADR-0034, no violation of ADR-0021/0022. No formula evaluation, no cardinality computation, no query, no RAG/embedding.

---

## Reference Facts (verified against live code)

### API — nested DTOs already complete
`CreateSemanticModelDto` / `UpdateSemanticModelDto` accept `measures[]`, `dimensions[]`, `glossaryTerms[]`, `quality` with full validation. **No API DTO/service/controller change is required.** Service `assertUniqueNestedKeys` already rejects duplicate keys. Only the seed is new.

### API enums (`src/modules/semantic-models/schemas/semantic-model.schema.ts`)
- `SemanticModelStatus`: `draft, review, verified, certified, deprecated, archived`
- `SemanticType`: `currency, percentage, date, datetime, customer, product, category, city, region, status, identifier, email, phone, quantity, score, boolean, url, document, unknown`
- `SemanticMeasureAggregation`: `sum, avg, count, min, max, calculated_future`
- `SemanticDimensionDomain`: `time, geography, customer, product, financial, operational, system, custom`
- `SemanticCardinalityHint`: `low, medium, high, unknown`
- `SemanticQualityLevel`: `weak, fair, good, strong`

### Stable key regex (all `key` fields, `datasetKey`, `tags`, related keys)
`/^[a-z0-9]+(?:[-_][a-z0-9]+)*$/`

### Web feature files (current)
- `lib/features/semantic_models/domain/semantic_model.dart` (98 lines) — `SemanticModel`, `SemanticModelDraft`, `SemanticModelUpdate`
- `lib/features/semantic_models/data/dto/semantic_model_dto.dart` (117) — nested stored as `List<Map<String,Object?>>`
- `lib/features/semantic_models/data/repositories/semantic_models_repository.dart` (134) — `_draftPayload`/`_updatePayload` (shell only)
- `lib/features/semantic_models/presentation/widgets/semantic_model_form_drawer.dart` (355) — single-column shell form
- `lib/features/semantic_models/presentation/widgets/semantic_model_detail_panel.dart` (275) — read-only tables
- `lib/features/semantic_models/presentation/semantic_models_page.dart` (388) — create/edit wiring
- `test/features/semantic_models/semantic_models_page_test.dart` — 4 widget tests

### Web shared widgets (reuse — do NOT recreate)
- `MeasureCard({required name, required fieldKey, aggregation?, semanticType?, datasetName?, status?, description?, onTap?})`
- `DimensionCard({required name, required fieldKey, domainGroup?, cardinality?, semanticType?, datasetName?, status?, description?, onTap?})`
- `GlossaryChip({required term, description?, onTap?, compact})`
- `SemanticTypeBadge({required semanticType, compact, showTooltip})`
- `GovernanceStatusBadge({required status, compact, showTooltip})`
- `SemanticWarningCard({required message, required severity, action?, compact})` — `SemanticWarningSeverity{info,warning,critical}`
- `SemanticQualityIndicator({required criteria, compact, showChecklist})` — `QualityCriterion({label, met})`
- `DelfosInput({required label, controller?, helperText?, errorText?, maxLines?, onChanged?, ...})`
- `DelfosSelect<T>({required label, required options, required onChanged, value?, helperText?, errorText?})` — `DelfosSelectOption<T>({value, label})`
- `DelfosButton({required label, required onPressed, icon?, variant})` — `DelfosButtonVariant{primary,secondary,ghost,destructive}`
- `PhaseSafeNotice({kind, message})` — `PhaseNoticeKind.metadataOnly`
- No tag/chip multi-value INPUT widget exists — this plan adds a small `SemanticTagInput` local to the feature (tag editing is feature-specific here, not a shared design-system widget).

### Reference pattern — tabbed drawer
`lib/features/data_catalog/presentation/widgets/dashboard_definition_form_drawer.dart` — `TabController`, stateless per-tab subwidgets receiving controllers + callbacks, `List<FormState>` with `.empty()`/`.fromMap()`/`.toPayload()`/`.dispose()`, `_submit()` walks all state and calls `.toPayload()`.

### API seed (`delfos-api/scripts/`)
- `seed-dev-data.ts` — `demoSeedKeys` constant; `buildDatasetInputs()` etc. return hardcoded arrays; helpers `field()`, `metric()`, `dimension()`. Demo dataset keys: `sales_orders_demo`, `customers_demo`, `payments_demo`.
- `seed-dev-upserts.ts` — one `upsertX()` per entity, `findOneAndUpdate({tenantId, <key>}, {$set, $setOnInsert}, upsertOptions())` terminated by the Mongoose query terminator.
- `seed-dev.ts` — DI models in `SeedModels`, upsert chain.
- `seed-dev-data.spec.ts` — `buildSeedIdentityKeys()` uniqueness, catalog-keys, no-secret tests.

---

## File Structure

### delfos-api (Phase 1 — seed only)

| File | Action | Responsibility |
|---|---|---|
| `scripts/seed-dev-data.ts` | Modify | Add `demoSeedKeys.semanticModelKeys`; add `buildSemanticModelInputs()` |
| `scripts/seed-dev-upserts.ts` | Modify | Add `upsertSemanticModels()` |
| `scripts/seed-dev.ts` | Modify | Inject `SemanticModel` model; call `upsertSemanticModels` in chain |
| `scripts/seed-dev-data.spec.ts` | Modify | Cover semantic-model seed keys + no-secret + nested-key uniqueness |

### delfos-web (Phases 2–6)

| File | Action | Responsibility |
|---|---|---|
| `lib/features/semantic_models/domain/semantic_model.dart` | Modify | `SemanticModelDraft`/`SemanticModelUpdate` gain `measures`/`dimensions`/`glossaryTerms`/`quality` |
| `.../presentation/widgets/semantic_model_enums.dart` | Create | Enum string lists shared by editors |
| `.../presentation/widgets/semantic_nested_key_validator.dart` | Create | Pure validators + per-item warnings |
| `.../presentation/widgets/semantic_measure_form_state.dart` | Create | `MeasureFormState` |
| `.../presentation/widgets/semantic_dimension_form_state.dart` | Create | `DimensionFormState` |
| `.../presentation/widgets/semantic_glossary_term_form_state.dart` | Create | `GlossaryTermFormState` |
| `.../presentation/widgets/semantic_tag_input.dart` | Create | Small CSV-backed tag input |
| `.../presentation/widgets/semantic_measure_editor.dart` | Create | One-measure editor card |
| `.../presentation/widgets/semantic_dimension_editor.dart` | Create | One-dimension editor card |
| `.../presentation/widgets/semantic_glossary_term_editor.dart` | Create | One-term editor card |
| `.../presentation/widgets/semantic_model_identity_tab.dart` | Create | Identity tab |
| `.../presentation/widgets/semantic_model_measures_tab.dart` | Create | Measures tab |
| `.../presentation/widgets/semantic_model_dimensions_tab.dart` | Create | Dimensions tab |
| `.../presentation/widgets/semantic_model_glossary_tab.dart` | Create | Glossary tab |
| `.../presentation/widgets/semantic_model_quality_tab.dart` | Create | Quality / preview tab |
| `.../presentation/widgets/semantic_model_form_drawer.dart` | Modify | Becomes 5-tab drawer; `SemanticModelFormResult` gains nested lists |
| `.../data/repositories/semantic_models_repository.dart` | Modify | Payload builders include nested arrays |
| `.../presentation/widgets/semantic_model_detail_panel.dart` | Modify | Render `MeasureCard`/`DimensionCard`/`GlossaryChip` + per-section empty states |
| `test/features/semantic_models/*` | Create/Modify | Validator, form-state, editor, drawer, detail-panel tests |

(`.../` = `lib/features/semantic_models`.)

---

## PHASE 1 — delfos-api demo seed

Run all Phase 1 commands from `D:\Delfos_Analytics_Project\delfos-api`.

### Task 1: Semantic-model seed keys

**Files:**
- Modify: `scripts/seed-dev-data.ts` (the `demoSeedKeys` object)
- Test: `scripts/seed-dev-data.spec.ts`

- [ ] **Step 1: Write the failing test**

Add inside the existing `describe` block in `scripts/seed-dev-data.spec.ts`:

```typescript
it('declares a unique semantic model demo key', () => {
  expect(demoSeedKeys.semanticModelKeys).toEqual(['commercial_demo']);
  const keys = buildSeedIdentityKeys();
  expect(new Set(keys).size).toBe(keys.length);
  expect(keys).toEqual(
    expect.arrayContaining([...demoSeedKeys.semanticModelKeys]),
  );
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `npm test -- scripts/seed-dev-data.spec.ts`
Expected: FAIL — `semanticModelKeys` undefined.

- [ ] **Step 3: Add the key**

In `scripts/seed-dev-data.ts`, add to the `demoSeedKeys` object (after `reportKeys`):

```typescript
  semanticModelKeys: ['commercial_demo'],
```

Then ensure `buildSeedIdentityKeys()` includes them — find that function and add `...demoSeedKeys.semanticModelKeys` to the returned array.

- [ ] **Step 4: Run test to verify it passes**

Run: `npm test -- scripts/seed-dev-data.spec.ts`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add scripts/seed-dev-data.ts scripts/seed-dev-data.spec.ts
git commit -m "feat(seed): declare commercial_demo semantic model key"
```

### Task 2: `buildSemanticModelInputs()`

**Files:**
- Modify: `scripts/seed-dev-data.ts`
- Test: `scripts/seed-dev-data.spec.ts`

- [ ] **Step 1: Write the failing test**

Add to `scripts/seed-dev-data.spec.ts` (add `buildSemanticModelInputs` to the import from `./seed-dev-data`):

```typescript
it('builds a declarative commercial demo semantic model', () => {
  const models = buildSemanticModelInputs();
  expect(models).toHaveLength(1);
  const model = models[0];
  expect(model.modelKey).toBe('commercial_demo');
  expect(model.measures.map((m) => m.key)).toEqual([
    'faturamento',
    'ticket_medio',
    'pedidos',
  ]);
  expect(model.dimensions.map((d) => d.key)).toEqual([
    'cidade',
    'categoria',
    'periodo',
  ]);
  expect(model.glossaryTerms.map((g) => g.key)).toEqual([
    'faturamento',
    'ticket_medio',
    'cliente_ativo',
    'pedido_cancelado',
  ]);
  for (const coll of [model.measures, model.dimensions, model.glossaryTerms]) {
    const keys = coll.map((i: { key: string }) => i.key);
    expect(new Set(keys).size).toBe(keys.length);
  }
  expect(JSON.stringify(model)).not.toMatch(/token|secret|password|bearer/i);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `npm test -- scripts/seed-dev-data.spec.ts`
Expected: FAIL — `buildSemanticModelInputs` not exported.

- [ ] **Step 3: Implement `buildSemanticModelInputs()`**

Add to `scripts/seed-dev-data.ts`. Import the enums at the top:

```typescript
import {
  SemanticMeasureAggregation,
  SemanticDimensionDomain,
  SemanticCardinalityHint,
  SemanticType,
  SemanticModelStatus,
  SemanticQualityLevel,
} from '../src/modules/semantic-models/schemas/semantic-model.schema';
```

Then append:

```typescript
export interface SemanticModelSeedInput {
  modelKey: string;
  name: string;
  description: string;
  status: SemanticModelStatus;
  datasetKeys: string[];
  tags: string[];
  quality: { score: number; level: SemanticQualityLevel; warnings: string[] };
  measures: Array<Record<string, unknown>>;
  dimensions: Array<Record<string, unknown>>;
  glossaryTerms: Array<Record<string, unknown>>;
}

/**
 * Declarative demo semantic model. Metadata-only: no measure is evaluated,
 * no dimension is queried, no glossary term activates AI. Mirrors ADR-0034.
 */
export function buildSemanticModelInputs(): SemanticModelSeedInput[] {
  return [
    {
      modelKey: 'commercial_demo',
      name: 'Comercial Demo',
      description:
        'Modelo semantico declarativo para analises comerciais demonstrativas.',
      status: SemanticModelStatus.Review,
      datasetKeys: ['sales_orders_demo', 'customers_demo', 'payments_demo'],
      tags: ['demo', 'comercial'],
      quality: {
        score: 72,
        level: SemanticQualityLevel.Good,
        warnings: ['Modelo demonstrativo — revisar antes de uso real.'],
      },
      measures: [
        {
          key: 'faturamento',
          name: 'Faturamento',
          description: 'Soma declarativa do valor faturado. Nada e calculado.',
          aggregation: SemanticMeasureAggregation.Sum,
          semanticType: SemanticType.Currency,
          datasetKey: 'sales_orders_demo',
          fieldKey: 'totalAmount',
          unit: 'BRL',
          formatHint: 'currency',
          status: SemanticModelStatus.Review,
          tags: ['comercial'],
          isReusable: true,
          warnings: [],
          metadata: { domain: 'sales-demo', devSeed: true },
        },
        {
          key: 'ticket_medio',
          name: 'Ticket medio',
          description: 'Media declarativa do valor por pedido. Nada e calculado.',
          aggregation: SemanticMeasureAggregation.Avg,
          semanticType: SemanticType.Currency,
          datasetKey: 'sales_orders_demo',
          fieldKey: 'totalAmount',
          unit: 'BRL',
          formatHint: 'currency',
          status: SemanticModelStatus.Review,
          tags: ['comercial'],
          isReusable: true,
          warnings: [],
          metadata: { domain: 'sales-demo', devSeed: true },
        },
        {
          key: 'pedidos',
          name: 'Pedidos',
          description: 'Contagem declarativa de pedidos. Nada e calculado.',
          aggregation: SemanticMeasureAggregation.Count,
          semanticType: SemanticType.Quantity,
          datasetKey: 'sales_orders_demo',
          fieldKey: 'orderId',
          status: SemanticModelStatus.Review,
          tags: ['comercial'],
          isReusable: true,
          warnings: [],
          metadata: { domain: 'sales-demo', devSeed: true },
        },
      ],
      dimensions: [
        {
          key: 'cidade',
          name: 'Cidade',
          description: 'Recorte declarativo por cidade.',
          semanticType: SemanticType.City,
          domain: SemanticDimensionDomain.Geography,
          datasetKey: 'customers_demo',
          cardinalityHint: SemanticCardinalityHint.Medium,
          status: SemanticModelStatus.Review,
          tags: ['geografia'],
          warnings: [],
          metadata: { domain: 'geography-demo', devSeed: true },
        },
        {
          key: 'categoria',
          name: 'Categoria',
          description: 'Recorte declarativo por categoria de produto.',
          semanticType: SemanticType.Category,
          domain: SemanticDimensionDomain.Product,
          datasetKey: 'sales_orders_demo',
          cardinalityHint: SemanticCardinalityHint.Medium,
          status: SemanticModelStatus.Review,
          tags: ['produto'],
          warnings: [],
          metadata: { domain: 'product-demo', devSeed: true },
        },
        {
          key: 'periodo',
          name: 'Periodo',
          description: 'Recorte declarativo temporal.',
          semanticType: SemanticType.Date,
          domain: SemanticDimensionDomain.Time,
          datasetKey: 'sales_orders_demo',
          cardinalityHint: SemanticCardinalityHint.High,
          status: SemanticModelStatus.Review,
          tags: ['tempo'],
          warnings: [],
          metadata: { domain: 'time-demo', devSeed: true },
        },
      ],
      glossaryTerms: [
        {
          key: 'faturamento',
          name: 'Faturamento',
          description:
            'Termo de negocio declarativo. Sem regra executavel ou IA.',
          aliases: ['receita'],
          domain: SemanticDimensionDomain.Financial,
          relatedMeasureKeys: ['faturamento'],
          relatedDimensionKeys: [],
          status: SemanticModelStatus.Review,
          tags: ['glossario'],
          metadata: { domain: 'sales-demo', devSeed: true },
        },
        {
          key: 'ticket_medio',
          name: 'Ticket medio',
          description: 'Termo de negocio declarativo. Sem calculo real.',
          aliases: ['valor medio do pedido'],
          domain: SemanticDimensionDomain.Financial,
          relatedMeasureKeys: ['ticket_medio'],
          relatedDimensionKeys: [],
          status: SemanticModelStatus.Review,
          tags: ['glossario'],
          metadata: { domain: 'sales-demo', devSeed: true },
        },
        {
          key: 'cliente_ativo',
          name: 'Cliente ativo',
          description: 'Termo de negocio declarativo. Sem regra executavel.',
          aliases: ['conta ativa'],
          domain: SemanticDimensionDomain.Customer,
          relatedMeasureKeys: [],
          relatedDimensionKeys: ['cidade'],
          status: SemanticModelStatus.Review,
          tags: ['glossario'],
          metadata: { domain: 'customer-demo', devSeed: true },
        },
        {
          key: 'pedido_cancelado',
          name: 'Pedido cancelado',
          description: 'Termo de negocio declarativo. Sem regra executavel.',
          aliases: [],
          domain: SemanticDimensionDomain.Operational,
          relatedMeasureKeys: ['pedidos'],
          relatedDimensionKeys: [],
          status: SemanticModelStatus.Review,
          tags: ['glossario'],
          metadata: { domain: 'sales-demo', devSeed: true },
        },
      ],
    },
  ];
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `npm test -- scripts/seed-dev-data.spec.ts`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add scripts/seed-dev-data.ts scripts/seed-dev-data.spec.ts
git commit -m "feat(seed): build commercial_demo semantic model inputs"
```

### Task 3: `upsertSemanticModels()` + seed wiring

**Files:**
- Modify: `scripts/seed-dev-upserts.ts`
- Modify: `scripts/seed-dev.ts`

- [ ] **Step 1: Add the upsert function**

In `scripts/seed-dev-upserts.ts`, add imports for `SemanticModelDocument` (from the schema) and `buildSemanticModelInputs` (from `./seed-dev-data`), then append:

```typescript
export async function upsertSemanticModels(
  model: Model<SemanticModelDocument>,
  tenantId: Types.ObjectId,
): Promise<SemanticModelDocument[]> {
  const models: SemanticModelDocument[] = [];

  for (const input of buildSemanticModelInputs()) {
    const semanticModel = await model.findOneAndUpdate(
      { tenantId, modelKey: input.modelKey },
      {
        $set: {
          ...input,
          tenantId,
          metadata: { domain: 'demo', devSeed: true },
          settings: { visibleInBuilder: true, devSeed: true },
          updatedBy: demoActorId,
        },
        $setOnInsert: { createdBy: demoActorId },
      },
      upsertOptions(),
    );
    models.push(semanticModel);
  }

  return models;
}
```

Keep this consistent with the sibling `upsertX` functions: if they append the Mongoose query terminator after `findOneAndUpdate(...)`, append the same here.

- [ ] **Step 2: Wire into the seed run**

In `scripts/seed-dev.ts`:
1. Add `semanticModels: Model<SemanticModelDocument>;` to the `SeedModels` interface.
2. Resolve the model from DI alongside the others, using the `SemanticModel.name` Mongoose token, matching how the other models are resolved.
3. After `upsertReportDefinitions(...)` in the chain, add:

```typescript
  const semanticModels = await upsertSemanticModels(
    models.semanticModels,
    tenant._id,
  );
```

4. Include a `semanticModels` count in the printed `SeedResult` summary (mirror how datasets/queries are reported).

- [ ] **Step 3: Verify build + run seed**

Run: `npm run build`
Expected: PASS, no TS errors.

Run (only if a local MongoDB is reachable — otherwise document as skipped): `npm run seed:dev`
Expected: completes, prints `semanticModels: 1`. Re-run once more — counts identical (idempotent).

- [ ] **Step 4: Commit**

```bash
git add scripts/seed-dev-upserts.ts scripts/seed-dev.ts
git commit -m "feat(seed): upsert commercial_demo semantic model in seed run"
```

### Task 4: Phase 1 API gate

- [ ] **Step 1: Run the full API suite**

Run: `npm run lint`
Run: `npm test`
Run: `npm run build`
Expected: lint clean; all tests pass (count rises by the 2 added seed tests → 425); build OK.

- [ ] **Step 2: Run E2E (if local Mongo memory server works in this env)**

Run: `npm run test:e2e`
Expected: PASS. If the environment cannot run it, record "E2E skipped — environment" in the final report.

- [ ] **Step 3: Commit if any lint/format fixups were needed** (otherwise skip).

---

## PHASE 2 — Web foundation: enums, validators, form-state

Run all Phase 2+ commands from `D:\Delfos_Analytics_Project\delfos-web`. All web paths below are under `lib/features/semantic_models/`.

### Task 5: Enum string lists

**Files:**
- Create: `presentation/widgets/semantic_model_enums.dart`

- [ ] **Step 1: Create the file**

```dart
/// Declarative enum value lists for the semantic model editor. These mirror
/// the delfos-api enums exactly (semantic-model.schema.ts). Metadata-only —
/// no value here triggers computation, query or AI.
library;

const List<String> semanticModelStatuses = [
  'draft',
  'review',
  'verified',
  'certified',
  'deprecated',
  'archived',
];

const List<String> semanticMeasureAggregations = [
  'sum',
  'avg',
  'count',
  'min',
  'max',
  'calculated_future',
];

const List<String> semanticTypes = [
  'currency',
  'percentage',
  'date',
  'datetime',
  'customer',
  'product',
  'category',
  'city',
  'region',
  'status',
  'identifier',
  'email',
  'phone',
  'quantity',
  'score',
  'boolean',
  'url',
  'document',
  'unknown',
];

const List<String> semanticDimensionDomains = [
  'time',
  'geography',
  'customer',
  'product',
  'financial',
  'operational',
  'system',
  'custom',
];

const List<String> semanticCardinalityHints = [
  'low',
  'medium',
  'high',
  'unknown',
];

const List<String> semanticQualityLevels = ['weak', 'fair', 'good', 'strong'];
```

- [ ] **Step 2: Verify it compiles**

Run: `flutter analyze lib/features/semantic_models/presentation/widgets/semantic_model_enums.dart`
Expected: No issues.

- [ ] **Step 3: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_model_enums.dart
git commit -m "feat(semantic-models): add editor enum value lists"
```

### Task 6: Nested-key validator

**Files:**
- Create: `presentation/widgets/semantic_nested_key_validator.dart`
- Test: `test/features/semantic_models/semantic_nested_key_validator_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_nested_key_validator.dart';

void main() {
  group('stableKeyError', () {
    test('accepts a valid lower snake key', () {
      expect(stableKeyError('faturamento'), isNull);
      expect(stableKeyError('ticket_medio'), isNull);
      expect(stableKeyError('cidade-1'), isNull);
    });

    test('rejects empty, uppercase and bad chars', () {
      expect(stableKeyError(''), isNotNull);
      expect(stableKeyError('Faturamento'), isNotNull);
      expect(stableKeyError('faturamento '), isNotNull);
      expect(stableKeyError('_x'), isNotNull);
    });
  });

  group('duplicateKeys', () {
    test('returns the set of duplicated keys', () {
      expect(duplicateKeys(['a', 'b', 'a', 'c', 'c']), {'a', 'c'});
      expect(duplicateKeys(['a', 'b']), isEmpty);
    });
  });

  group('measureWarnings', () {
    test('flags missing key, name and aggregation', () {
      final w = measureWarnings(
        key: '',
        name: '',
        aggregation: '',
        semanticType: 'unknown',
        datasetKey: '',
      );
      expect(w, contains('Key obrigatória.'));
      expect(w, contains('Nome obrigatório.'));
      expect(w, contains('Agregação obrigatória.'));
      expect(w, contains('Semantic type "unknown" — refine se possível.'));
      expect(w, contains('Dataset não associado.'));
    });

    test('clean measure has no warnings', () {
      final w = measureWarnings(
        key: 'faturamento',
        name: 'Faturamento',
        aggregation: 'sum',
        semanticType: 'currency',
        datasetKey: 'sales_orders_demo',
      );
      expect(w, isEmpty);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_nested_key_validator_test.dart`
Expected: FAIL — file not found / symbols undefined.

- [ ] **Step 3: Implement the validator**

```dart
/// Pure declarative validation helpers for nested semantic items. No engine,
/// no query — these only check shape and surface human-readable warnings.
library;

final RegExp _stableKeyPattern = RegExp(r'^[a-z0-9]+(?:[-_][a-z0-9]+)*$');

/// Returns an error message when [value] is not a valid stable key, else null.
String? stableKeyError(String value) {
  if (value.isEmpty) {
    return 'Informe a key.';
  }
  if (!_stableKeyPattern.hasMatch(value)) {
    return 'Use apenas minúsculas, números, "-" ou "_".';
  }
  return null;
}

/// Keys that appear more than once in [keys].
Set<String> duplicateKeys(Iterable<String> keys) {
  final seen = <String>{};
  final dups = <String>{};
  for (final key in keys) {
    if (!seen.add(key)) {
      dups.add(key);
    }
  }
  return dups;
}

/// Declarative warnings for a measure. Never computes anything.
List<String> measureWarnings({
  required String key,
  required String name,
  required String aggregation,
  required String semanticType,
  required String datasetKey,
}) {
  return [
    if (key.isEmpty) 'Key obrigatória.',
    if (name.isEmpty) 'Nome obrigatório.',
    if (aggregation.isEmpty) 'Agregação obrigatória.',
    if (semanticType == 'unknown')
      'Semantic type "unknown" — refine se possível.',
    if (datasetKey.isEmpty) 'Dataset não associado.',
  ];
}

/// Declarative warnings for a dimension.
List<String> dimensionWarnings({
  required String key,
  required String name,
  required String semanticType,
  required String domain,
  required String cardinalityHint,
}) {
  return [
    if (key.isEmpty) 'Key obrigatória.',
    if (name.isEmpty) 'Nome obrigatório.',
    if (domain.isEmpty) 'Domínio obrigatório.',
    if (semanticType == 'unknown')
      'Semantic type "unknown" — refine se possível.',
    if (cardinalityHint == 'unknown')
      'Cardinalidade "unknown" — hint declarativo, não cálculo real.',
  ];
}

/// Declarative warnings for a glossary term. [knownMeasureKeys] /
/// [knownDimensionKeys] are the keys currently declared in the model.
List<String> glossaryTermWarnings({
  required String key,
  required String name,
  required String description,
  required List<String> aliases,
  required List<String> relatedMeasureKeys,
  required List<String> relatedDimensionKeys,
  required Set<String> knownMeasureKeys,
  required Set<String> knownDimensionKeys,
}) {
  final aliasDups = duplicateKeys(aliases);
  final danglingMeasures =
      relatedMeasureKeys.where((k) => !knownMeasureKeys.contains(k));
  final danglingDimensions =
      relatedDimensionKeys.where((k) => !knownDimensionKeys.contains(k));
  return [
    if (key.isEmpty) 'Key obrigatória.',
    if (name.isEmpty) 'Nome obrigatório.',
    if (description.isEmpty) 'Descrição ausente.',
    if (aliasDups.isNotEmpty) 'Alias duplicado: ${aliasDups.join(", ")}.',
    for (final k in danglingMeasures) 'Measure relacionada inexistente: $k.',
    for (final k in danglingDimensions)
      'Dimension relacionada inexistente: $k.',
  ];
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_nested_key_validator_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_nested_key_validator.dart test/features/semantic_models/semantic_nested_key_validator_test.dart
git commit -m "feat(semantic-models): add nested key validator and warnings"
```

### Task 7: `MeasureFormState`

**Files:**
- Create: `presentation/widgets/semantic_measure_form_state.dart`
- Test: `test/features/semantic_models/semantic_measure_form_state_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart';

void main() {
  test('round-trips through fromMap / toPayload', () {
    final state = MeasureFormState.fromMap(const {
      'key': 'faturamento',
      'name': 'Faturamento',
      'description': 'Soma declarativa.',
      'aggregation': 'sum',
      'semanticType': 'currency',
      'datasetKey': 'sales_orders_demo',
      'fieldKey': 'totalAmount',
      'unit': 'BRL',
      'formatHint': 'currency',
      'status': 'review',
      'owner': 'dev-actor',
      'tags': ['comercial'],
      'isReusable': true,
    });
    final payload = state.toPayload();
    expect(payload['key'], 'faturamento');
    expect(payload['aggregation'], 'sum');
    expect(payload['isReusable'], true);
    expect(payload['tags'], ['comercial']);
    state.dispose();
  });

  test('empty() seeds sane declarative defaults', () {
    final state = MeasureFormState.empty();
    final payload = state.toPayload();
    expect(payload['aggregation'], 'sum');
    expect(payload['status'], 'draft');
    expect(payload['isReusable'], false);
    state.dispose();
  });

  test('toPayload omits blank optional fields', () {
    final state = MeasureFormState.empty();
    state.keyController.text = 'pedidos';
    state.nameController.text = 'Pedidos';
    final payload = state.toPayload();
    expect(payload.containsKey('description'), isFalse);
    expect(payload.containsKey('unit'), isFalse);
    state.dispose();
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_measure_form_state_test.dart`
Expected: FAIL — file not found.

- [ ] **Step 3: Implement `MeasureFormState`**

```dart
import 'package:flutter/widgets.dart';

import 'semantic_model_enums.dart';

/// Mutable editor state for a single declarative measure. Owns its own text
/// controllers; the parent drawer creates, holds and disposes instances.
class MeasureFormState {
  MeasureFormState._({
    required this.keyController,
    required this.nameController,
    required this.descriptionController,
    required this.datasetKeyController,
    required this.fieldKeyController,
    required this.unitController,
    required this.formatHintController,
    required this.ownerController,
    required this.aggregation,
    required this.semanticType,
    required this.status,
    required this.tags,
    required this.isReusable,
  });

  factory MeasureFormState.empty() {
    return MeasureFormState._(
      keyController: TextEditingController(),
      nameController: TextEditingController(),
      descriptionController: TextEditingController(),
      datasetKeyController: TextEditingController(),
      fieldKeyController: TextEditingController(),
      unitController: TextEditingController(),
      formatHintController: TextEditingController(),
      ownerController: TextEditingController(),
      aggregation: semanticMeasureAggregations.first,
      semanticType: 'unknown',
      status: semanticModelStatuses.first,
      tags: <String>[],
      isReusable: false,
    );
  }

  factory MeasureFormState.fromMap(Map<String, Object?> map) {
    String text(String k) => (map[k] as String?)?.trim() ?? '';
    List<String> list(String k) =>
        (map[k] as List?)?.whereType<String>().toList() ?? <String>[];
    String oneOf(String k, List<String> allowed, String fallback) {
      final v = text(k);
      return allowed.contains(v) ? v : fallback;
    }

    final state = MeasureFormState.empty();
    state.keyController.text = text('key');
    state.nameController.text = text('name');
    state.descriptionController.text = text('description');
    state.datasetKeyController.text = text('datasetKey');
    state.fieldKeyController.text = text('fieldKey');
    state.unitController.text = text('unit');
    state.formatHintController.text = text('formatHint');
    state.ownerController.text = text('owner');
    state.aggregation = oneOf('aggregation', semanticMeasureAggregations,
        semanticMeasureAggregations.first);
    state.semanticType = oneOf('semanticType', semanticTypes, 'unknown');
    state.status =
        oneOf('status', semanticModelStatuses, semanticModelStatuses.first);
    state.tags
      ..clear()
      ..addAll(list('tags'));
    state.isReusable = map['isReusable'] == true;
    return state;
  }

  final TextEditingController keyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController datasetKeyController;
  final TextEditingController fieldKeyController;
  final TextEditingController unitController;
  final TextEditingController formatHintController;
  final TextEditingController ownerController;
  String aggregation;
  String semanticType;
  String status;
  final List<String> tags;
  bool isReusable;

  /// Builds the API payload. Blank optional fields are omitted so the
  /// declarative request stays minimal.
  Map<String, Object?> toPayload() {
    String t(TextEditingController c) => c.text.trim();
    final payload = <String, Object?>{
      'key': t(keyController),
      'name': t(nameController),
      'aggregation': aggregation,
      'semanticType': semanticType,
      'status': status,
      'isReusable': isReusable,
    };
    if (t(descriptionController).isNotEmpty) {
      payload['description'] = t(descriptionController);
    }
    if (t(datasetKeyController).isNotEmpty) {
      payload['datasetKey'] = t(datasetKeyController);
    }
    if (t(fieldKeyController).isNotEmpty) {
      payload['fieldKey'] = t(fieldKeyController);
    }
    if (t(unitController).isNotEmpty) payload['unit'] = t(unitController);
    if (t(formatHintController).isNotEmpty) {
      payload['formatHint'] = t(formatHintController);
    }
    if (t(ownerController).isNotEmpty) payload['owner'] = t(ownerController);
    if (tags.isNotEmpty) payload['tags'] = List<String>.from(tags);
    return payload;
  }

  void dispose() {
    keyController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    datasetKeyController.dispose();
    fieldKeyController.dispose();
    unitController.dispose();
    formatHintController.dispose();
    ownerController.dispose();
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_measure_form_state_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart test/features/semantic_models/semantic_measure_form_state_test.dart
git commit -m "feat(semantic-models): add MeasureFormState"
```

### Task 8: `DimensionFormState`

**Files:**
- Create: `presentation/widgets/semantic_dimension_form_state.dart`
- Test: `test/features/semantic_models/semantic_dimension_form_state_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_dimension_form_state.dart';

void main() {
  test('round-trips through fromMap / toPayload', () {
    final state = DimensionFormState.fromMap(const {
      'key': 'cidade',
      'name': 'Cidade',
      'semanticType': 'city',
      'domain': 'geography',
      'datasetKey': 'customers_demo',
      'cardinalityHint': 'medium',
      'status': 'review',
      'tags': ['geografia'],
    });
    final payload = state.toPayload();
    expect(payload['key'], 'cidade');
    expect(payload['domain'], 'geography');
    expect(payload['cardinalityHint'], 'medium');
    state.dispose();
  });

  test('empty() defaults domain to first and cardinality to unknown', () {
    final state = DimensionFormState.empty();
    final payload = state.toPayload();
    expect(payload['domain'], 'time');
    expect(payload['cardinalityHint'], 'unknown');
    expect(payload['status'], 'draft');
    state.dispose();
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_dimension_form_state_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `DimensionFormState`**

```dart
import 'package:flutter/widgets.dart';

import 'semantic_model_enums.dart';

/// Mutable editor state for a single declarative dimension.
class DimensionFormState {
  DimensionFormState._({
    required this.keyController,
    required this.nameController,
    required this.descriptionController,
    required this.datasetKeyController,
    required this.fieldKeyController,
    required this.ownerController,
    required this.semanticType,
    required this.domain,
    required this.cardinalityHint,
    required this.status,
    required this.tags,
  });

  factory DimensionFormState.empty() {
    return DimensionFormState._(
      keyController: TextEditingController(),
      nameController: TextEditingController(),
      descriptionController: TextEditingController(),
      datasetKeyController: TextEditingController(),
      fieldKeyController: TextEditingController(),
      ownerController: TextEditingController(),
      semanticType: 'unknown',
      domain: semanticDimensionDomains.first,
      cardinalityHint: 'unknown',
      status: semanticModelStatuses.first,
      tags: <String>[],
    );
  }

  factory DimensionFormState.fromMap(Map<String, Object?> map) {
    String text(String k) => (map[k] as String?)?.trim() ?? '';
    List<String> list(String k) =>
        (map[k] as List?)?.whereType<String>().toList() ?? <String>[];
    String oneOf(String k, List<String> allowed, String fallback) {
      final v = text(k);
      return allowed.contains(v) ? v : fallback;
    }

    final state = DimensionFormState.empty();
    state.keyController.text = text('key');
    state.nameController.text = text('name');
    state.descriptionController.text = text('description');
    state.datasetKeyController.text = text('datasetKey');
    state.fieldKeyController.text = text('fieldKey');
    state.ownerController.text = text('owner');
    state.semanticType = oneOf('semanticType', semanticTypes, 'unknown');
    state.domain = oneOf(
        'domain', semanticDimensionDomains, semanticDimensionDomains.first);
    state.cardinalityHint =
        oneOf('cardinalityHint', semanticCardinalityHints, 'unknown');
    state.status =
        oneOf('status', semanticModelStatuses, semanticModelStatuses.first);
    state.tags
      ..clear()
      ..addAll(list('tags'));
    return state;
  }

  final TextEditingController keyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController datasetKeyController;
  final TextEditingController fieldKeyController;
  final TextEditingController ownerController;
  String semanticType;
  String domain;
  String cardinalityHint;
  String status;
  final List<String> tags;

  Map<String, Object?> toPayload() {
    String t(TextEditingController c) => c.text.trim();
    final payload = <String, Object?>{
      'key': t(keyController),
      'name': t(nameController),
      'semanticType': semanticType,
      'domain': domain,
      'cardinalityHint': cardinalityHint,
      'status': status,
    };
    if (t(descriptionController).isNotEmpty) {
      payload['description'] = t(descriptionController);
    }
    if (t(datasetKeyController).isNotEmpty) {
      payload['datasetKey'] = t(datasetKeyController);
    }
    if (t(fieldKeyController).isNotEmpty) {
      payload['fieldKey'] = t(fieldKeyController);
    }
    if (t(ownerController).isNotEmpty) payload['owner'] = t(ownerController);
    if (tags.isNotEmpty) payload['tags'] = List<String>.from(tags);
    return payload;
  }

  void dispose() {
    keyController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    datasetKeyController.dispose();
    fieldKeyController.dispose();
    ownerController.dispose();
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_dimension_form_state_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_dimension_form_state.dart test/features/semantic_models/semantic_dimension_form_state_test.dart
git commit -m "feat(semantic-models): add DimensionFormState"
```

### Task 9: `GlossaryTermFormState`

**Files:**
- Create: `presentation/widgets/semantic_glossary_term_form_state.dart`
- Test: `test/features/semantic_models/semantic_glossary_term_form_state_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_glossary_term_form_state.dart';

void main() {
  test('round-trips through fromMap / toPayload', () {
    final state = GlossaryTermFormState.fromMap(const {
      'key': 'cliente_ativo',
      'name': 'Cliente ativo',
      'description': 'Termo declarativo.',
      'aliases': ['conta ativa'],
      'domain': 'customer',
      'relatedMeasureKeys': ['pedidos'],
      'relatedDimensionKeys': ['cidade'],
      'status': 'review',
      'tags': ['glossario'],
    });
    final payload = state.toPayload();
    expect(payload['key'], 'cliente_ativo');
    expect(payload['aliases'], ['conta ativa']);
    expect(payload['relatedMeasureKeys'], ['pedidos']);
    expect(payload['relatedDimensionKeys'], ['cidade']);
    state.dispose();
  });

  test('empty() omits empty related lists from payload', () {
    final state = GlossaryTermFormState.empty();
    state.keyController.text = 'faturamento';
    state.nameController.text = 'Faturamento';
    final payload = state.toPayload();
    expect(payload.containsKey('relatedMeasureKeys'), isFalse);
    expect(payload.containsKey('aliases'), isFalse);
    expect(payload['status'], 'draft');
    state.dispose();
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_glossary_term_form_state_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `GlossaryTermFormState`**

```dart
import 'package:flutter/widgets.dart';

import 'semantic_model_enums.dart';

/// Mutable editor state for a single declarative glossary term.
class GlossaryTermFormState {
  GlossaryTermFormState._({
    required this.keyController,
    required this.nameController,
    required this.descriptionController,
    required this.ownerController,
    required this.domain,
    required this.status,
    required this.aliases,
    required this.relatedMeasureKeys,
    required this.relatedDimensionKeys,
    required this.tags,
  });

  factory GlossaryTermFormState.empty() {
    return GlossaryTermFormState._(
      keyController: TextEditingController(),
      nameController: TextEditingController(),
      descriptionController: TextEditingController(),
      ownerController: TextEditingController(),
      domain: semanticDimensionDomains.first,
      status: semanticModelStatuses.first,
      aliases: <String>[],
      relatedMeasureKeys: <String>[],
      relatedDimensionKeys: <String>[],
      tags: <String>[],
    );
  }

  factory GlossaryTermFormState.fromMap(Map<String, Object?> map) {
    String text(String k) => (map[k] as String?)?.trim() ?? '';
    List<String> list(String k) =>
        (map[k] as List?)?.whereType<String>().toList() ?? <String>[];
    String oneOf(String k, List<String> allowed, String fallback) {
      final v = text(k);
      return allowed.contains(v) ? v : fallback;
    }

    final state = GlossaryTermFormState.empty();
    state.keyController.text = text('key');
    state.nameController.text = text('name');
    state.descriptionController.text = text('description');
    state.ownerController.text = text('owner');
    state.domain = oneOf(
        'domain', semanticDimensionDomains, semanticDimensionDomains.first);
    state.status =
        oneOf('status', semanticModelStatuses, semanticModelStatuses.first);
    state.aliases
      ..clear()
      ..addAll(list('aliases'));
    state.relatedMeasureKeys
      ..clear()
      ..addAll(list('relatedMeasureKeys'));
    state.relatedDimensionKeys
      ..clear()
      ..addAll(list('relatedDimensionKeys'));
    state.tags
      ..clear()
      ..addAll(list('tags'));
    return state;
  }

  final TextEditingController keyController;
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController ownerController;
  String domain;
  String status;
  final List<String> aliases;
  final List<String> relatedMeasureKeys;
  final List<String> relatedDimensionKeys;
  final List<String> tags;

  Map<String, Object?> toPayload() {
    String t(TextEditingController c) => c.text.trim();
    final payload = <String, Object?>{
      'key': t(keyController),
      'name': t(nameController),
      'domain': domain,
      'status': status,
    };
    if (t(descriptionController).isNotEmpty) {
      payload['description'] = t(descriptionController);
    }
    if (t(ownerController).isNotEmpty) payload['owner'] = t(ownerController);
    if (aliases.isNotEmpty) payload['aliases'] = List<String>.from(aliases);
    if (relatedMeasureKeys.isNotEmpty) {
      payload['relatedMeasureKeys'] = List<String>.from(relatedMeasureKeys);
    }
    if (relatedDimensionKeys.isNotEmpty) {
      payload['relatedDimensionKeys'] =
          List<String>.from(relatedDimensionKeys);
    }
    if (tags.isNotEmpty) payload['tags'] = List<String>.from(tags);
    return payload;
  }

  void dispose() {
    keyController.dispose();
    nameController.dispose();
    descriptionController.dispose();
    ownerController.dispose();
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_glossary_term_form_state_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_glossary_term_form_state.dart test/features/semantic_models/semantic_glossary_term_form_state_test.dart
git commit -m "feat(semantic-models): add GlossaryTermFormState"
```

---

## PHASE 3 — Web shared input + nested item editors

### Task 10: `SemanticTagInput`

**Files:**
- Create: `presentation/widgets/semantic_tag_input.dart`
- Test: `test/features/semantic_models/semantic_tag_input_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_tag_input.dart';

void main() {
  testWidgets('adds and removes tags', (tester) async {
    final tags = <String>['comercial'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SemanticTagInput(
              label: 'Tags',
              values: tags,
              onChanged: (next) => setState(() {
                tags
                  ..clear()
                  ..addAll(next);
              }),
            ),
          ),
        ),
      ),
    );

    expect(find.text('comercial'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'novo');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tags, contains('novo'));

    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();
    expect(tags, isNot(contains('comercial')));
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_tag_input_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `SemanticTagInput`**

```dart
import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// Small declarative multi-value input: type a value, press enter, it becomes
/// a removable chip. Used for tags, aliases and related-key lists. Purely a
/// metadata editor — no lookup, no validation beyond trimming/dedup.
class SemanticTagInput extends StatefulWidget {
  const SemanticTagInput({
    required this.label,
    required this.values,
    required this.onChanged,
    this.helperText,
    super.key,
  });

  final String label;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final String? helperText;

  @override
  State<SemanticTagInput> createState() => _SemanticTagInputState();
}

class _SemanticTagInputState extends State<SemanticTagInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final value = _controller.text.trim();
    if (value.isEmpty || widget.values.contains(value)) {
      _controller.clear();
      return;
    }
    widget.onChanged([...widget.values, value]);
    _controller.clear();
  }

  void _remove(String value) {
    widget.onChanged(widget.values.where((v) => v != value).toList());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.labelLarge),
        const SizedBox(height: DelfosSpacing.xxs),
        if (widget.values.isNotEmpty)
          Wrap(
            spacing: DelfosSpacing.xs,
            runSpacing: DelfosSpacing.xs,
            children: [
              for (final value in widget.values)
                InputChip(
                  label: Text(value),
                  onDeleted: () => _remove(value),
                  deleteIcon: const Icon(Icons.close, size: 16),
                ),
            ],
          ),
        const SizedBox(height: DelfosSpacing.xxs),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'Adicionar e pressionar Enter',
            helperText: widget.helperText,
            suffixIcon: IconButton(
              icon: const Icon(Icons.add, size: 18),
              tooltip: 'Adicionar',
              onPressed: _add,
            ),
          ),
          onSubmitted: (_) => _add(),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_tag_input_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_tag_input.dart test/features/semantic_models/semantic_tag_input_test.dart
git commit -m "feat(semantic-models): add SemanticTagInput"
```

### Task 11: `SemanticMeasureEditor`

**Files:**
- Create: `presentation/widgets/semantic_measure_editor.dart`
- Test: `test/features/semantic_models/semantic_measure_editor_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_editor.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart';

void main() {
  testWidgets('renders fields, a remove action and live warnings',
      (tester) async {
    final state = MeasureFormState.empty();
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticMeasureEditor(
              index: 0,
              state: state,
              onChanged: () {},
              onRemove: () => removed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('Key obrigatória.'), findsOneWidget);
    expect(find.textContaining('Nome obrigatório.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover métrica'));
    await tester.pump();
    expect(removed, isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_measure_editor_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `SemanticMeasureEditor`**

```dart
import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/governance_status_badge.dart';
import '../../../../shared/widgets/semantic/measure_card.dart';
import '../../../../shared/widgets/semantic/semantic_type_badge.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';
import 'semantic_measure_form_state.dart';
import 'semantic_model_enums.dart';
import 'semantic_nested_key_validator.dart';
import 'semantic_tag_input.dart';

/// Inline editor card for a single declarative measure. Edits metadata only —
/// no formula, no calculation, no SQL, no execution.
class SemanticMeasureEditor extends StatelessWidget {
  const SemanticMeasureEditor({
    required this.index,
    required this.state,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final int index;
  final MeasureFormState state;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final warnings = measureWarnings(
      key: state.keyController.text.trim(),
      name: state.nameController.text.trim(),
      aggregation: state.aggregation,
      semanticType: state.semanticType,
      datasetKey: state.datasetKeyController.text.trim(),
    );

    return DelfosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: DelfosSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Métrica ${index + 1}',
                        style: Theme.of(context).textTheme.titleSmall),
                    SemanticTypeBadge(
                        semanticType: state.semanticType, compact: true),
                    GovernanceStatusBadge(status: state.status, compact: true),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remover métrica',
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Key',
            controller: state.keyController,
            helperText: 'Minúsculas, números, "-" ou "_".',
            errorText: stableKeyError(state.keyController.text.trim()),
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Nome',
            controller: state.nameController,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          DelfosInput(
            label: 'Descrição',
            controller: state.descriptionController,
            maxLines: 2,
            helperText: 'Texto declarativo. Não calcula nada.',
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Agregação',
                  value: state.aggregation,
                  options: [
                    for (final a in semanticMeasureAggregations)
                      DelfosSelectOption(value: a, label: a),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.aggregation = v;
                      onChanged();
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Semantic type',
                  value: state.semanticType,
                  options: [
                    for (final t in semanticTypes)
                      DelfosSelectOption(value: t, label: t),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.semanticType = v;
                      onChanged();
                    }
                  },
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosSelect<String>(
                  label: 'Status',
                  value: state.status,
                  options: [
                    for (final s in semanticModelStatuses)
                      DelfosSelectOption(value: s, label: s),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      state.status = v;
                      onChanged();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              SizedBox(
                width: 220,
                child: DelfosInput(
                  label: 'Dataset key',
                  controller: state.datasetKeyController,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosInput(
                  label: 'Field key',
                  controller: state.fieldKeyController,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 140,
                child: DelfosInput(
                  label: 'Unidade',
                  controller: state.unitController,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 180,
                child: DelfosInput(
                  label: 'Format hint',
                  controller: state.formatHintController,
                  onChanged: (_) => onChanged(),
                ),
              ),
              SizedBox(
                width: 220,
                child: DelfosInput(
                  label: 'Owner',
                  controller: state.ownerController,
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: DelfosSpacing.sm),
          SemanticTagInput(
            label: 'Tags',
            values: state.tags,
            onChanged: (next) {
              state.tags
                ..clear()
                ..addAll(next);
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reutilizável'),
            subtitle: const Text('Marcação declarativa de governança.'),
            value: state.isReusable,
            onChanged: (v) {
              state.isReusable = v;
              onChanged();
            },
          ),
          const SizedBox(height: DelfosSpacing.sm),
          for (final warning in warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
              child: SemanticWarningCard(
                message: warning,
                severity: SemanticWarningSeverity.warning,
                compact: true,
              ),
            ),
          const SizedBox(height: DelfosSpacing.xs),
          Text('Preview', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: DelfosSpacing.xxs),
          MeasureCard(
            name: state.nameController.text.trim().isEmpty
                ? 'Sem nome'
                : state.nameController.text.trim(),
            fieldKey: state.fieldKeyController.text.trim().isEmpty
                ? state.keyController.text.trim()
                : state.fieldKeyController.text.trim(),
            aggregation: state.aggregation,
            semanticType: state.semanticType,
            datasetName: state.datasetKeyController.text.trim().isEmpty
                ? null
                : state.datasetKeyController.text.trim(),
            status: state.status,
            description: state.descriptionController.text.trim().isEmpty
                ? null
                : state.descriptionController.text.trim(),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_measure_editor_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_measure_editor.dart test/features/semantic_models/semantic_measure_editor_test.dart
git commit -m "feat(semantic-models): add SemanticMeasureEditor"
```

### Task 12: `SemanticDimensionEditor`

**Files:**
- Create: `presentation/widgets/semantic_dimension_editor.dart`
- Test: `test/features/semantic_models/semantic_dimension_editor_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_dimension_editor.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_dimension_form_state.dart';

void main() {
  testWidgets('renders fields, cardinality helper and remove action',
      (tester) async {
    final state = DimensionFormState.empty();
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticDimensionEditor(
              index: 0,
              state: state,
              onChanged: () {},
              onRemove: () => removed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('hint declarativo'), findsWidgets);
    expect(find.textContaining('Key obrigatória.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover dimensão'));
    await tester.pump();
    expect(removed, isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_dimension_editor_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `SemanticDimensionEditor`**

Build it as a structural copy of `SemanticMeasureEditor` (Task 11) with these exact differences — keep every other line identical in shape:

- Imports: swap `measure_card.dart` → `dimension_card.dart`, `semantic_measure_form_state.dart` → `semantic_dimension_form_state.dart`.
- Class/constructor: `SemanticDimensionEditor`, field `final DimensionFormState state;`.
- Warnings call:

```dart
final warnings = dimensionWarnings(
  key: state.keyController.text.trim(),
  name: state.nameController.text.trim(),
  semanticType: state.semanticType,
  domain: state.domain,
  cardinalityHint: state.cardinalityHint,
);
```

- Header label: `'Dimensão ${index + 1}'`. Remove tooltip: `'Remover dimensão'`.
- Field column: Key, Nome, Descrição (same as measure). Then a `Wrap` of selects — Semantic type (`semanticTypes`), Domínio (`semanticDimensionDomains`, binds `state.domain`), Cardinalidade (`semanticCardinalityHints`, binds `state.cardinalityHint`, **`helperText: 'Cardinalidade é hint declarativo, não cálculo real.'`**), Status (`semanticModelStatuses`). Then a `Wrap` of inputs — Dataset key, Field key, Owner. Then `SemanticTagInput` for tags. No `isReusable` switch (dimensions have none).
- Preview:

```dart
DimensionCard(
  name: state.nameController.text.trim().isEmpty
      ? 'Sem nome'
      : state.nameController.text.trim(),
  fieldKey: state.fieldKeyController.text.trim().isEmpty
      ? state.keyController.text.trim()
      : state.fieldKeyController.text.trim(),
  domainGroup: state.domain,
  cardinality: state.cardinalityHint,
  semanticType: state.semanticType,
  datasetName: state.datasetKeyController.text.trim().isEmpty
      ? null
      : state.datasetKeyController.text.trim(),
  status: state.status,
  description: state.descriptionController.text.trim().isEmpty
      ? null
      : state.descriptionController.text.trim(),
),
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_dimension_editor_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_dimension_editor.dart test/features/semantic_models/semantic_dimension_editor_test.dart
git commit -m "feat(semantic-models): add SemanticDimensionEditor"
```

### Task 13: `SemanticGlossaryTermEditor`

**Files:**
- Create: `presentation/widgets/semantic_glossary_term_editor.dart`
- Test: `test/features/semantic_models/semantic_glossary_term_editor_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_glossary_term_editor.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_glossary_term_form_state.dart';

void main() {
  testWidgets('renders term fields, AI-disclaimer helper and remove action',
      (tester) async {
    final state = GlossaryTermFormState.empty();
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticGlossaryTermEditor(
              index: 0,
              state: state,
              knownMeasureKeys: const {'pedidos'},
              knownDimensionKeys: const {'cidade'},
              onChanged: () {},
              onRemove: () => removed = true,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('não ativa IA real'), findsWidgets);
    expect(find.textContaining('Key obrigatória.'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover termo'));
    await tester.pump();
    expect(removed, isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_glossary_term_editor_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `SemanticGlossaryTermEditor`**

Structural copy of `SemanticMeasureEditor` (Task 11) with these exact differences:

- Imports: swap `measure_card.dart` → `glossary_chip.dart`, `semantic_measure_form_state.dart` → `semantic_glossary_term_form_state.dart`.
- Constructor adds two required params: `final Set<String> knownMeasureKeys;` and `final Set<String> knownDimensionKeys;` (the keys currently declared in the model — used for dangling-reference warnings).
- Header label `'Termo ${index + 1}'`, remove tooltip `'Remover termo'`. The header `Wrap` keeps only `GovernanceStatusBadge` (no `SemanticTypeBadge` — terms have no semantic type).
- Warnings call:

```dart
final warnings = glossaryTermWarnings(
  key: state.keyController.text.trim(),
  name: state.nameController.text.trim(),
  description: state.descriptionController.text.trim(),
  aliases: state.aliases,
  relatedMeasureKeys: state.relatedMeasureKeys,
  relatedDimensionKeys: state.relatedDimensionKeys,
  knownMeasureKeys: knownMeasureKeys,
  knownDimensionKeys: knownDimensionKeys,
);
```

- Field column: Key, Nome, Descrição (`maxLines: 3`). A `Wrap` of selects — Domínio (`semanticDimensionDomains`), Status (`semanticModelStatuses`). One Owner `DelfosInput`. Then **four** `SemanticTagInput`s in order: `aliases` (helperText `'Sinônimos declarativos.'`), `relatedMeasureKeys` (helperText `'Keys de métricas relacionadas.'`), `relatedDimensionKeys` (helperText `'Keys de dimensões relacionadas.'`), `tags`. After the related-keys inputs add a helper `Text('Glossário alimenta governança e IA futura, mas não ativa IA real.', style: Theme.of(context).textTheme.bodySmall)`.
- Preview: `Wrap(spacing: DelfosSpacing.xs, children: [GlossaryChip(term: <name or 'Sem nome'>, description: <description or null>)])`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_glossary_term_editor_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_glossary_term_editor.dart test/features/semantic_models/semantic_glossary_term_editor_test.dart
git commit -m "feat(semantic-models): add SemanticGlossaryTermEditor"
```

---

## PHASE 4 — Web tabs

### Task 14: Measures / Dimensions / Glossary tabs

**Files:**
- Create: `presentation/widgets/semantic_model_measures_tab.dart`
- Create: `presentation/widgets/semantic_model_dimensions_tab.dart`
- Create: `presentation/widgets/semantic_model_glossary_tab.dart`
- Test: `test/features/semantic_models/semantic_model_measures_tab_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_measure_form_state.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_measures_tab.dart';

void main() {
  testWidgets('shows empty state then add button triggers callback',
      (tester) async {
    var added = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SemanticModelMeasuresTab(
            measures: const <MeasureFormState>[],
            onAdd: () => added = true,
            onRemove: (_) {},
            onChanged: () {},
          ),
        ),
      ),
    );

    expect(find.textContaining('Nenhuma métrica'), findsOneWidget);
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pump();
    expect(added, isTrue);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_model_measures_tab_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement the three tabs**

`semantic_model_measures_tab.dart`:

```dart
import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import 'semantic_measure_editor.dart';
import 'semantic_measure_form_state.dart';

/// "Métricas" tab. Stateless — the parent drawer owns the list and lifecycle.
class SemanticModelMeasuresTab extends StatelessWidget {
  const SemanticModelMeasuresTab({
    required this.measures,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
    super.key,
  });

  final List<MeasureFormState> measures;
  final VoidCallback onAdd;
  final ValueChanged<MeasureFormState> onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Métricas declarativas. Nenhuma fórmula é avaliada, nenhuma query '
            'é executada.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: DelfosSpacing.sm),
          if (measures.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: DelfosSpacing.lg),
              child: Text('Nenhuma métrica definida.'),
            )
          else
            for (var i = 0; i < measures.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.md),
                child: SemanticMeasureEditor(
                  key: ObjectKey(measures[i]),
                  index: i,
                  state: measures[i],
                  onChanged: onChanged,
                  onRemove: () => onRemove(measures[i]),
                ),
              ),
          DelfosButton(
            label: 'Adicionar métrica',
            icon: Icons.add,
            variant: DelfosButtonVariant.secondary,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
```

`semantic_model_dimensions_tab.dart` — identical shape with `DimensionFormState`, `SemanticDimensionEditor`, class `SemanticModelDimensionsTab`, list param `dimensions`, intro text `'Dimensões declarativas. Cardinalidade é um hint, não um cálculo real.'`, empty text `'Nenhuma dimensão definida.'`, button `'Adicionar dimensão'`.

`semantic_model_glossary_tab.dart` — same shape with `GlossaryTermFormState`, `SemanticGlossaryTermEditor`, class `SemanticModelGlossaryTab`, list param `terms`. It also takes `required Set<String> knownMeasureKeys` and `required Set<String> knownDimensionKeys` and forwards both to each `SemanticGlossaryTermEditor`. Intro text `'Termos de glossário declarativos. Alimentam governança; não ativam IA real.'`, empty text `'Nenhum termo de glossário definido.'`, button `'Adicionar termo'`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_model_measures_tab_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_model_measures_tab.dart lib/features/semantic_models/presentation/widgets/semantic_model_dimensions_tab.dart lib/features/semantic_models/presentation/widgets/semantic_model_glossary_tab.dart test/features/semantic_models/semantic_model_measures_tab_test.dart
git commit -m "feat(semantic-models): add measures/dimensions/glossary tabs"
```

### Task 15: Identity tab + Quality tab

**Files:**
- Create: `presentation/widgets/semantic_model_identity_tab.dart`
- Create: `presentation/widgets/semantic_model_quality_tab.dart`
- Test: `test/features/semantic_models/semantic_model_quality_tab_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_quality_tab.dart';

void main() {
  testWidgets('summarises counts and surfaces aggregated warnings',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SemanticModelQualityTab(
            measureCount: 3,
            dimensionCount: 2,
            glossaryCount: 4,
            warnings: ['Key obrigatória.'],
          ),
        ),
      ),
    );

    expect(find.textContaining('3'), findsWidgets);
    expect(find.textContaining('Key obrigatória.'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_model_quality_tab_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement both tabs**

`semantic_model_identity_tab.dart` — stateless. Constructor params: `modelKeyController`, `nameController`, `descriptionController`, `ownerController`, `stewardController`, `certificationOwnerController`, `tagsController`, `datasetKeysController` (all `TextEditingController`), `status` (`String`), `onStatusChanged` (`ValueChanged<String>`), `modelKeyError` (`String?`), `nameError` (`String?`). Body = the exact field column currently inside `semantic_model_form_drawer.dart`'s `SingleChildScrollView` (the `PhaseSafeNotice` + the `DelfosInput`/`DelfosSelect` list), wrapped in its own `SingleChildScrollView(padding: EdgeInsets.all(DelfosSpacing.lg), ...)`. Pure relocation — no behaviour change. Status select calls `onStatusChanged`.

`semantic_model_quality_tab.dart`:

```dart
import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../shared/widgets/delfos_widgets.dart';
import '../../../../shared/widgets/semantic/semantic_quality_indicator.dart';
import '../../../../shared/widgets/semantic/semantic_warning_card.dart';

/// "Qualidade / Preview" tab — a declarative summary. It counts declared
/// items and echoes editor warnings; it never scores execution.
class SemanticModelQualityTab extends StatelessWidget {
  const SemanticModelQualityTab({
    required this.measureCount,
    required this.dimensionCount,
    required this.glossaryCount,
    required this.warnings,
    super.key,
  });

  final int measureCount;
  final int dimensionCount;
  final int glossaryCount;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final criteria = [
      QualityCriterion(label: 'Possui métricas', met: measureCount > 0),
      QualityCriterion(label: 'Possui dimensões', met: dimensionCount > 0),
      QualityCriterion(label: 'Possui glossário', met: glossaryCount > 0),
      QualityCriterion(label: 'Sem avisos pendentes', met: warnings.isEmpty),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(DelfosSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PhaseSafeNotice(
            kind: PhaseNoticeKind.metadataOnly,
            message: 'Resumo declarativo. Sem semantic engine, sem execução, '
                'sem cálculo de qualidade real.',
          ),
          const SizedBox(height: DelfosSpacing.md),
          Wrap(
            spacing: DelfosSpacing.md,
            runSpacing: DelfosSpacing.sm,
            children: [
              _CountTile(label: 'Métricas', value: measureCount),
              _CountTile(label: 'Dimensões', value: dimensionCount),
              _CountTile(label: 'Termos', value: glossaryCount),
            ],
          ),
          const SizedBox(height: DelfosSpacing.md),
          SemanticQualityIndicator(criteria: criteria, showChecklist: true),
          const SizedBox(height: DelfosSpacing.md),
          if (warnings.isEmpty)
            Text('Nenhum aviso declarativo.',
                style: Theme.of(context).textTheme.bodySmall)
          else
            for (final warning in warnings)
              Padding(
                padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
                child: SemanticWarningCard(
                  message: warning,
                  severity: SemanticWarningSeverity.warning,
                  compact: true,
                ),
              ),
        ],
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DelfosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: theme.textTheme.headlineSmall),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
```

> `PhaseSafeNotice`/`PhaseNoticeKind` are exported by the `delfos_widgets.dart` barrel (the current drawer imports them that way). If analyze reports them unresolved, add the direct import the drawer already uses.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_model_quality_tab_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_model_identity_tab.dart lib/features/semantic_models/presentation/widgets/semantic_model_quality_tab.dart test/features/semantic_models/semantic_model_quality_tab_test.dart
git commit -m "feat(semantic-models): add identity and quality tabs"
```

---

## PHASE 5 — Web wiring: domain, repository, drawer

### Task 16: Domain — draft/update carry nested arrays

**Files:**
- Modify: `domain/semantic_model.dart`

- [ ] **Step 1: Extend the domain classes**

Add to `SemanticModelDraft`: `final List<Map<String, Object?>> measures;`, `dimensions;`, `glossaryTerms;` (constructor params default `const []`), and `final Map<String, Object?>? quality;` (optional). Add the same four to `SemanticModelUpdate`, but make the three lists nullable (`List<Map<String, Object?>>?`) and `quality` nullable, so an edit can omit them. Update both constructor signatures. Do not touch `SemanticModel` — it already exposes `measures`/`dimensions`/`glossaryTerms`/`quality`.

- [ ] **Step 2: Verify it compiles**

Run: `flutter analyze lib/features/semantic_models/domain/semantic_model.dart`
Expected: No issues (callers are updated in Tasks 17–18).

- [ ] **Step 3: Commit**

```bash
git add lib/features/semantic_models/domain/semantic_model.dart
git commit -m "feat(semantic-models): carry nested arrays on draft and update"
```

### Task 17: Repository — payloads include nested arrays

**Files:**
- Modify: `data/repositories/semantic_models_repository.dart`
- Test: `test/features/semantic_models/semantic_models_repository_test.dart` (create)

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/data/repositories/semantic_models_repository.dart';
import 'package:delfos_web/features/semantic_models/domain/semantic_model.dart';

void main() {
  test('draft payload carries measures/dimensions/glossaryTerms', () {
    final draft = SemanticModelDraft(
      tenantId: 'tenant-1',
      modelKey: 'commercial_demo',
      name: 'Comercial Demo',
      status: 'draft',
      datasetKeys: const ['sales_orders_demo'],
      tags: const [],
      measures: const [
        {'key': 'faturamento', 'name': 'Faturamento', 'aggregation': 'sum'},
      ],
      dimensions: const [
        {'key': 'cidade', 'name': 'Cidade', 'domain': 'geography'},
      ],
      glossaryTerms: const [
        {'key': 'cliente_ativo', 'name': 'Cliente ativo', 'domain': 'customer'},
      ],
    );
    final payload = debugSemanticModelDraftPayload(draft);
    expect((payload['measures'] as List), hasLength(1));
    expect((payload['dimensions'] as List), hasLength(1));
    expect((payload['glossaryTerms'] as List), hasLength(1));
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_models_repository_test.dart`
Expected: FAIL — `debugSemanticModelDraftPayload` undefined / draft has no `measures`.

- [ ] **Step 3: Implement**

In `semantic_models_repository.dart`:
1. In `_draftPayload`, inside the `_withoutEmptyValues({...})` map add: `'measures': draft.measures, 'dimensions': draft.dimensions, 'glossaryTerms': draft.glossaryTerms,` plus `if (draft.quality != null) 'quality': draft.quality`.
2. In `_updatePayload`, add the same four keys reading from `update.measures`/`.dimensions`/`.glossaryTerms`/`.quality` (nullable — `_withoutEmptyValues` drops nulls and empty lists already).
3. Append a test-only accessor in the same library so the builder is unit-testable without a Dio client:

```dart
/// Test-only accessor for the draft payload builder. Not used in production.
@visibleForTesting
Map<String, Object?> debugSemanticModelDraftPayload(SemanticModelDraft draft) =>
    _draftPayload(draft);
```

Use the `@visibleForTesting` annotation already available via the file's existing imports (`package:flutter/foundation.dart` re-exports it; if not imported, add `import 'package:meta/meta.dart';`). Ensure `_draftPayload` is reachable from this accessor — if it is a private method on the repository class, add the accessor as a static/free function in the same file that constructs the call, or expose a thin `@visibleForTesting` instance method instead. Keep production code paths unchanged.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_models_repository_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/data/repositories/semantic_models_repository.dart test/features/semantic_models/semantic_models_repository_test.dart
git commit -m "feat(semantic-models): send nested arrays in repository payloads"
```

### Task 18: Drawer — 5-tab editor

**Files:**
- Modify: `presentation/widgets/semantic_model_form_drawer.dart`

- [ ] **Step 1: Extend `SemanticModelFormResult`**

Add `final List<Map<String, Object?>> measures;`, `dimensions;`, `glossaryTerms;` (constructor defaults `const []`). In `toDraft()` pass `measures: measures, dimensions: dimensions, glossaryTerms: glossaryTerms`. In `toUpdate()` pass the same three.

- [ ] **Step 2: Convert the state class to tabs**

In `_SemanticModelFormDrawerState`:
1. Add `with SingleTickerProviderStateMixin`; add `late final TabController _tabController;`.
2. Keep all existing shell controllers.
3. Add `late final List<MeasureFormState> _measures;`, `_dimensions`, `_glossary`.
4. In `initState`: `_tabController = TabController(length: 5, vsync: this);` then seed the lists:

```dart
_measures = (model?.measures ?? const <Map<String, Object?>>[])
    .map(MeasureFormState.fromMap)
    .toList(growable: true);
_dimensions = (model?.dimensions ?? const <Map<String, Object?>>[])
    .map(DimensionFormState.fromMap)
    .toList(growable: true);
_glossary = (model?.glossaryTerms ?? const <Map<String, Object?>>[])
    .map(GlossaryTermFormState.fromMap)
    .toList(growable: true);
```

5. In `dispose`: dispose `_tabController` and every item of the three lists, then the shell controllers.
6. Add the import lines for the five tab widgets, three form-state classes and the validator.

- [ ] **Step 3: Replace the scrollable body with `TabBar` + `TabBarView`**

Between the header `Divider` and the footer `Divider`, replace the current `Expanded(SingleChildScrollView(...))` with:

```dart
TabBar(
  controller: _tabController,
  isScrollable: true,
  tabAlignment: TabAlignment.start,
  tabs: const [
    Tab(text: 'Identidade'),
    Tab(text: 'Métricas'),
    Tab(text: 'Dimensões'),
    Tab(text: 'Glossário'),
    Tab(text: 'Qualidade'),
  ],
),
Divider(height: 1, color: colors.outlineVariant),
Expanded(
  child: TabBarView(
    controller: _tabController,
    children: [
      SemanticModelIdentityTab(
        modelKeyController: _modelKeyController,
        nameController: _nameController,
        descriptionController: _descriptionController,
        ownerController: _ownerController,
        stewardController: _stewardController,
        certificationOwnerController: _certificationOwnerController,
        tagsController: _tagsController,
        datasetKeysController: _datasetKeysController,
        status: _status,
        onStatusChanged: (v) => setState(() => _status = v),
        modelKeyError: _modelKeyError,
        nameError: _nameError,
      ),
      SemanticModelMeasuresTab(
        measures: _measures,
        onAdd: () => setState(() => _measures.add(MeasureFormState.empty())),
        onRemove: (m) => setState(() {
          m.dispose();
          _measures.remove(m);
        }),
        onChanged: () => setState(() {}),
      ),
      SemanticModelDimensionsTab(
        dimensions: _dimensions,
        onAdd: () =>
            setState(() => _dimensions.add(DimensionFormState.empty())),
        onRemove: (d) => setState(() {
          d.dispose();
          _dimensions.remove(d);
        }),
        onChanged: () => setState(() {}),
      ),
      SemanticModelGlossaryTab(
        terms: _glossary,
        knownMeasureKeys: _measureKeys(),
        knownDimensionKeys: _dimensionKeys(),
        onAdd: () =>
            setState(() => _glossary.add(GlossaryTermFormState.empty())),
        onRemove: (g) => setState(() {
          g.dispose();
          _glossary.remove(g);
        }),
        onChanged: () => setState(() {}),
      ),
      SemanticModelQualityTab(
        measureCount: _measures.length,
        dimensionCount: _dimensions.length,
        glossaryCount: _glossary.length,
        warnings: _aggregatedWarnings(),
      ),
    ],
  ),
),
```

Add these helpers to the state class:

```dart
Set<String> _measureKeys() =>
    _measures.map((m) => m.keyController.text.trim()).toSet();

Set<String> _dimensionKeys() =>
    _dimensions.map((d) => d.keyController.text.trim()).toSet();

List<String> _aggregatedWarnings() {
  final out = <String>[];
  for (final m in _measures) {
    out.addAll(measureWarnings(
      key: m.keyController.text.trim(),
      name: m.nameController.text.trim(),
      aggregation: m.aggregation,
      semanticType: m.semanticType,
      datasetKey: m.datasetKeyController.text.trim(),
    ));
  }
  for (final d in _dimensions) {
    out.addAll(dimensionWarnings(
      key: d.keyController.text.trim(),
      name: d.nameController.text.trim(),
      semanticType: d.semanticType,
      domain: d.domain,
      cardinalityHint: d.cardinalityHint,
    ));
  }
  for (final g in _glossary) {
    out.addAll(glossaryTermWarnings(
      key: g.keyController.text.trim(),
      name: g.nameController.text.trim(),
      description: g.descriptionController.text.trim(),
      aliases: g.aliases,
      relatedMeasureKeys: g.relatedMeasureKeys,
      relatedDimensionKeys: g.relatedDimensionKeys,
      knownMeasureKeys: _measureKeys(),
      knownDimensionKeys: _dimensionKeys(),
    ));
  }
  for (final k
      in duplicateKeys(_measures.map((m) => m.keyController.text.trim()))) {
    out.add('Métrica com key duplicada: $k.');
  }
  for (final k
      in duplicateKeys(_dimensions.map((d) => d.keyController.text.trim()))) {
    out.add('Dimensão com key duplicada: $k.');
  }
  for (final k
      in duplicateKeys(_glossary.map((g) => g.keyController.text.trim()))) {
    out.add('Termo com key duplicada: $k.');
  }
  return out;
}
```

- [ ] **Step 4: Block save on duplicate keys, pass nested payloads**

In `_submit()`, after the existing modelKey/name empty checks, add:

```dart
final hasDuplicates =
    duplicateKeys(_measures.map((m) => m.keyController.text.trim()))
            .isNotEmpty ||
        duplicateKeys(_dimensions.map((d) => d.keyController.text.trim()))
            .isNotEmpty ||
        duplicateKeys(_glossary.map((g) => g.keyController.text.trim()))
            .isNotEmpty;
if (hasDuplicates) {
  _tabController.animateTo(4); // Qualidade tab lists the duplicate warnings
  return;
}
```

Then extend the `SemanticModelFormResult(...)` returned by `Navigator.of(context).pop(...)` with:

```dart
measures: _measures.map((m) => m.toPayload()).toList(),
dimensions: _dimensions.map((d) => d.toPayload()).toList(),
glossaryTerms: _glossary.map((g) => g.toPayload()).toList(),
```

- [ ] **Step 5: Verify analyze + existing page test**

Run: `flutter analyze lib/features/semantic_models/`
Expected: No issues.
Run: `flutter test test/features/semantic_models/semantic_models_page_test.dart`
Expected: PASS (page create/edit wiring unchanged).

- [ ] **Step 6: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_model_form_drawer.dart
git commit -m "feat(semantic-models): turn form drawer into 5-tab nested editor"
```

### Task 19: Drawer widget test — add a measure, duplicate guard

**Files:**
- Test: `test/features/semantic_models/semantic_model_form_drawer_test.dart`

- [ ] **Step 1: Write the test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_form_drawer.dart';

void main() {
  testWidgets('opens, goes to Métricas, adds a measure, saves', (tester) async {
    SemanticModelFormResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await SemanticModelFormDrawer.show(
                  context,
                  title: 'Novo modelo semântico',
                  submitLabel: 'Criar modelo',
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, 'Model key').first, 'commercial_demo');
    await tester.enterText(
        find.widgetWithText(TextField, 'Nome').first, 'Comercial Demo');

    await tester.tap(find.text('Métricas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pumpAndSettle();
    expect(find.text('Métrica 1'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Key').first, 'faturamento');

    await tester.tap(find.text('Criar modelo'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.modelKey, 'commercial_demo');
    expect(result!.measures, hasLength(1));
    expect(result!.measures.first['key'], 'faturamento');
  });

  testWidgets('duplicate measure keys block save', (tester) async {
    SemanticModelFormResult? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await SemanticModelFormDrawer.show(
                  context,
                  title: 'Novo',
                  submitLabel: 'Criar modelo',
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Model key').first, 'm');
    await tester.enterText(find.widgetWithText(TextField, 'Nome').first, 'M');
    await tester.tap(find.text('Métricas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Adicionar métrica'));
    await tester.pumpAndSettle();
    final keyFields = find.widgetWithText(TextField, 'Key');
    for (final element in keyFields.evaluate()) {
      await tester.enterText(find.byWidget(element.widget), 'dup');
    }
    await tester.pump();
    await tester.tap(find.text('Criar modelo'));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.textContaining('key duplicada'), findsWidgets);
  });
}
```

- [ ] **Step 2: Run the test**

Run: `flutter test test/features/semantic_models/semantic_model_form_drawer_test.dart`
Expected: PASS. If a `find.widgetWithText` selector is ambiguous, narrow it with `.first`/`.last` or an ancestor finder — adjust the test, never weaken the widget.

- [ ] **Step 3: Commit**

```bash
git add test/features/semantic_models/semantic_model_form_drawer_test.dart
git commit -m "test(semantic-models): cover nested editor add + duplicate guard"
```

---

## PHASE 6 — Detail panel, docs, validation

### Task 20: Detail panel — cards + per-section empty states

**Files:**
- Modify: `presentation/widgets/semantic_model_detail_panel.dart`
- Test: `test/features/semantic_models/semantic_model_detail_panel_test.dart` (create)

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delfos_web/features/semantic_models/domain/semantic_model.dart';
import 'package:delfos_web/features/semantic_models/presentation/widgets/semantic_model_detail_panel.dart';

SemanticModel _model({List<Map<String, Object?>> measures = const []}) {
  return SemanticModel(
    id: 'id-1',
    tenantId: 'tenant-1',
    modelKey: 'commercial_demo',
    name: 'Comercial Demo',
    description: null,
    status: 'review',
    datasetKeys: const [],
    owner: null,
    steward: null,
    certificationOwner: null,
    tags: const [],
    measures: measures,
    dimensions: const [],
    glossaryTerms: const [],
    quality: const {},
    metadata: const {},
    settings: const {},
    createdAt: null,
    updatedAt: null,
  );
}

void main() {
  testWidgets('renders per-section empty states when no nested items',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticModelDetailPanel(model: _model()),
          ),
        ),
      ),
    );
    expect(find.text('Nenhuma métrica definida.'), findsOneWidget);
    expect(find.text('Nenhuma dimensão definida.'), findsOneWidget);
    expect(find.text('Nenhum termo de glossário definido.'), findsOneWidget);
  });

  testWidgets('renders a measure card when measures exist', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SemanticModelDetailPanel(
              model: _model(measures: const [
                {
                  'key': 'faturamento',
                  'name': 'Faturamento',
                  'aggregation': 'sum',
                },
              ]),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Faturamento'), findsWidgets);
  });
}
```

> Before running, open `domain/semantic_model.dart` and confirm the real `SemanticModel` constructor — adjust the `_model()` named arguments to match it exactly (the panel test must compile against the real type).

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/semantic_models/semantic_model_detail_panel_test.dart`
Expected: FAIL — empty-state texts not present (panel still renders tables).

- [ ] **Step 3: Replace the three sections**

In `semantic_model_detail_panel.dart`, replace the Measures / Dimensions / Glossário `CatalogDetailTable` blocks with card lists.

Measures:

```dart
CatalogDetailSection(
  title: 'Measures',
  children: [
    if (model.measures.isEmpty)
      const Text('Nenhuma métrica definida.')
    else
      for (final m in model.measures.map(sanitizeDeclarativeMetadata))
        Padding(
          padding: const EdgeInsets.only(bottom: DelfosSpacing.xs),
          child: MeasureCard(
            name: displayValue(m['name']),
            fieldKey: displayValue(m['fieldKey'] ?? m['key']),
            aggregation: m['aggregation'] as String?,
            semanticType: m['semanticType'] as String?,
            datasetName: m['datasetKey'] as String?,
            status: m['status'] as String?,
            description: m['description'] as String?,
          ),
        ),
  ],
),
```

Dimensions — same shape with `DimensionCard` (`domainGroup: m['domain'] as String?`, `cardinality: m['cardinalityHint'] as String?`), empty text `'Nenhuma dimensão definida.'`.

Glossário — `Wrap(spacing: DelfosSpacing.xs, runSpacing: DelfosSpacing.xs, children: [...])` of `GlossaryChip(term: displayValue(m['name']), description: m['description'] as String?)` for each `model.glossaryTerms.map(sanitizeDeclarativeMetadata)`; when empty render `const Text('Nenhum termo de glossário definido.')`.

Keep the existing `sanitizeDeclarativeMetadata`/`displayValue` helpers. Remove `_safeRowsFromMaps`/`_readFirstSafeValue` if nothing else references them. Add imports for `MeasureCard`, `DimensionCard`, `GlossaryChip`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/semantic_models/semantic_model_detail_panel_test.dart`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/features/semantic_models/presentation/widgets/semantic_model_detail_panel.dart test/features/semantic_models/semantic_model_detail_panel_test.dart
git commit -m "feat(semantic-models): render nested items as cards with empty states"
```

### Task 21: Web full validation gate

- [ ] **Step 1: Analyze**

Run: `flutter analyze`
Expected: No issues found.

- [ ] **Step 2: Format the touched files**

Run: `dart format lib/features/semantic_models/ test/features/semantic_models/`
Then: `dart format --set-exit-if-changed lib/features/semantic_models/ test/features/semantic_models/`
Expected: exit 0.

- [ ] **Step 3: Full test run**

Run: `flutter test`
Expected: All pass. Count rises from 353 by the new tests (~13) → record the exact number from the output.

- [ ] **Step 4: Commit any format fixups**

```bash
git add -A
git commit -m "chore(semantic-models): format editor files"
```

### Task 22: Docs

**delfos-api:**
- `docs/foundation-stability-checkpoint.md` — API test count → 425 (or the real number from Task 4).
- `docs/testing-guide.md` — note the seed now includes a semantic-model demo; fix the API count if cited.
- `docs/adr/adr-0034-semantic-layer-foundation-declarative-model.md` — append a dated note: the declarative nested editor (measures/dimensions/glossary) and the `commercial_demo` seed shipped; still no engine/execution/SQL/AI.

**delfos-web:**
- `README.md` — semantic models entry now mentions editable measures/dimensions/glossary.
- `AGENTS.md` — `semantic_models` row notes the nested editor.
- `CHANGELOG.md` — new `### Added` bullet for the builder; Flutter test count → real new total from Task 21.
- `docs/web-execution-phase-checkpoint.md` — add a phase entry, or create a short `docs/semantic-models-builder-checkpoint.md`.

- [ ] **Step 1: Apply doc edits**

Every doc keeps the Phase-1 language: the editor is **declarative**, there is **no semantic engine, no execution, no SQL, no AI, no runtime**. Use the real test counts observed in Tasks 4 and 21 — do not guess.

- [ ] **Step 2: Commit (per repo)**

```bash
# in delfos-api
git add docs/ && git commit -m "docs: record semantic models builder and demo seed"
# in delfos-web
git add README.md AGENTS.md CHANGELOG.md docs/ && git commit -m "docs: record semantic models nested editor"
```

### Task 23: Final gate + optional E2E

- [ ] **Step 1: Re-run both suites clean**

delfos-api: `npm run lint`, then `npm test`, then `npm run build`.
delfos-web: `flutter analyze`, then `flutter test`.
Expected: all green.

- [ ] **Step 2: Optional — Playwright route smoke**

If the Playwright `e2e:web` harness runs in this environment, extend a smoke that loads `/#/catalog/semantic-models` and opens the form drawer. If not runnable, record it as a manual pendency. Do NOT block the plan on it.

- [ ] **Step 3: Final report**

Produce the delivery report: phase summary, files per repo, the three editors, validations, detail panel, API confirmed unchanged except seed, tests added, docs, Phase-1 confirmation (no engine/execution/SQL/runtime/dispatch/decrypt/AI; ADR-0021/0022 intact), lint/test/build/analyze results, next recommendations.

---

## Self-Review

**Spec coverage:**
- Seed dev → Tasks 1–3 (`commercial_demo`; exact measures/dimensions/glossary requested; idempotent; no secret/SQL/execution).
- Measure editor (A) → Tasks 7, 11 — all fields, badges, `MeasureCard` preview, warnings, helper text, remove; no formula/calc.
- Dimension editor (B) → Tasks 8, 12 — fields, `DimensionCard`, cardinality "hint declarativo" helper.
- Glossary editor (C) → Tasks 9, 13 — aliases/related keys, `GlossaryChip`, dangling-ref warnings, AI-disclaimer helper.
- Form drawer structure (D) → Tasks 15, 18 — 5 tabs, stateless subwidgets, no mega-file.
- Validation UX (E) → Tasks 6, 18 step 4 — unique keys, key format, required fields, enums constrained by selects, related-key existence, visual warnings, save blocked on duplicates.
- Detail panel (F) → Task 20 — cards, counters (quality tab), per-section empty states.
- API adjustments (G) → none needed (Reference Facts); seed is the only API change.
- Tests (H) → Tasks 1,2,6–15,17,19,20.
- Docs (I) → Task 22. Validations (J) → Tasks 4, 21, 23.

**Placeholder scan:** Tasks 12 and 13 specify the Dimension/Glossary editors as explicit structural deltas against the fully-written Task 11 (every differing field, enum list, tooltip, helper string and preview widget is named) rather than re-quoting ~250 near-identical lines. Task 14 gives one tab in full and the other two as named deltas. Task 15's identity tab is a verbatim relocation. No "TBD"/"handle edge cases"; every symbol referenced is defined in an earlier task.

**Type consistency:** `FormState` classes expose `keyController`/`nameController` + named string fields + typed lists — used identically in editors, tabs, drawer and `_aggregatedWarnings`. `toPayload()` → `Map<String,Object?>`; drawer collects `List<Map<String,Object?>>`; `SemanticModelFormResult`/`SemanticModelDraft`/`SemanticModelUpdate`/repository all agree on `List<Map<String,Object?>>`. Validator names (`stableKeyError`, `duplicateKeys`, `measureWarnings`, `dimensionWarnings`, `glossaryTermWarnings`) and enum-list names (`semanticModelStatuses`, `semanticMeasureAggregations`, `semanticTypes`, `semanticDimensionDomains`, `semanticCardinalityHints`) are consistent across all tasks.

**Executor verification points (flagged inline, not gaps):** exact `SemanticModel` domain constructor (Task 20), the DI token for the seed model (Task 3), `PhaseSafeNotice` import path vs barrel (Task 15), and `_draftPayload` visibility for the test accessor (Task 17).
