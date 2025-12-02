# [功能名稱] - Tech Spec v1（詳細版）

```hint
此文件由 v0 複製而來，AI 填寫各元件的 Props、Pseudo code、UI 元件
```

## 資料流圖

```mermaid
graph TD
    A[Page Entry] --> B[useXxxData<br/>封裝 apollo useQuery]
    B --> C[Transform Data]
    C --> D[Container Component]
    D --> E[Pure Component Props]
    E --> F[User Interaction]
    F --> G[Event Handler]
    G --> H[useXxxMutation<br/>封裝 apollo useMutation]
    H --> I[Refetch/Update Cache]
    I -.-> B
```

---

## 狀態管理架構

### URL Path Parameters

| 參數 | 類型 | 說明 |
|------|------|------|
| | | |

### URL Query Parameters

| 參數 | 類型 | 預設值 | 說明 |
|------|------|--------|------|
| | | | |

### 本地 UI 狀態 (React useState)

| 狀態變數 | 類型 | 用途 |
|---------|------|------|
| | | |

---

## Context 設計

```typescript
interface [Feature]ContextValue {
  // 跨元件共享的狀態
}
```

---

## GQL Schema 驗證

```hint
使用 gql-query-builder skill 驗證現有 schema 是否足夠
```

### 現有可用

| Query/Mutation | 檔案位置 | 用途 |
|---------------|---------|------|
| | `schemas/xxx.gql` | |

### 需修改

| Query/Mutation | 檔案位置 | 修改內容 |
|---------------|---------|---------|
| | | 新增欄位：`fieldName` |

### 需新增

| Query/Mutation | 建議檔案 | 說明 |
|---------------|---------|------|
| | `schemas/xxx.gql` | |

---

## Custom Hooks 規劃

```hint
封裝 Apollo hook，元件不直接使用 @meep-nx/apollo-client
資料轉換邏輯抽成 pure function，便於測試
```

| 封裝 Hook | 封裝對象 | 職責 | 位置 |
|----------|---------|------|------|
| `useXxxData` | `useGetXxxQuery` | 資料獲取 | `hooks/useXxxData.ts` |
| `useXxxMutation` | `useXxxMutation` | mutation + 錯誤處理 | `hooks/useXxxMutation.ts` |

| Transform Function | 輸入 | 輸出 | 位置 |
|-------------------|------|------|------|
| `transformXxxData` | API Response | Props 格式 | `utils/transformers.ts` |

### 封裝範例

```typescript
// utils/transformers.ts（pure function，可單獨測試）
export const transformXxxData = (apiData: ApiResponse): EntityData => ({
  // API → 元件需要的格式
});

// hooks/useXxxData.ts
export const useXxxData = () => {
  const { data, loading, error } = useGetXxxQuery();
  const transformedData = useMemo(() =>
    data ? transformXxxData(data) : null
  , [data]);
  return { data: transformedData, loading, error };
};
```

---

## 元件樹狀結構

```
[FeaturePage]
├── [FeatureContainer]
│   ├── [ComponentA]
│   │   └── [SubComponentA1]
│   ├── [ComponentB]
│   └── [ComponentC]
└── [SharedComponent]
```

---

## `[FeatureContainer]` 規格

### 職責

- 資料獲取（透過封裝的 hooks）
- 資料轉換
- 狀態管理（包含 query & path param）
- 事件處理

### 功能關鍵點

```hint
從 v0 複製使用者填寫的功能關鍵點
```

### 資料轉換

```typescript
const transformData = (apiData: ApiResponse): EntityData => ({
  // API → Props 轉換邏輯
});
```

### 事件處理

```typescript
const handleXxx = () => {
  // 1. 驗證
  // 2. 呼叫 mutation
  // 3. 成功/失敗處理
};
```

---

## `[ComponentA]` 規格

### 職責

```hint
從 v0 複製
```

### 功能關鍵點

```hint
從 v0 複製使用者填寫的功能關鍵點
```

### Props

```typescript
interface ComponentAProps {
  // 實體資料
  data: EntityData;

  // 狀態
  isLoading?: boolean;

  // 事件
  onAction?: () => void;
}
```

### Pseudo Code

```typescript
const ComponentA = ({ data, isLoading, onAction }: ComponentAProps) => {
  // 1. 處理 loading 狀態
  // 2. 渲染主要內容
  // 3. 綁定事件
};
```

### 依賴 UI 元件

```hint
example:
- `Table` from `@meep-nx/admin/ui` - 列表呈現
- `Button` from `@meep-nx/admin/ui` - 操作按鈕
```

---

## `[ComponentB]` 規格

### 職責

### 功能關鍵點

### Props

```typescript
interface ComponentBProps {
  //
}
```

### Pseudo Code

```typescript
const ComponentB = (props: ComponentBProps) => {
  //
};
```

### UI 元件

-

---

## `[ComponentC]` 規格

### 職責

### 功能關鍵點

### Props

```typescript
interface ComponentCProps {
  //
}
```

### Pseudo Code

```typescript
const ComponentC = (props: ComponentCProps) => {
  //
};
```

### UI 元件

-

---

## 檔案結構

```text
libs/admin/pages/[feature-name]/
├── src/
│   └── lib/
│       ├── components/
│       │   ├── [feature]/
│       │   │   ├── [component].tsx
│       │   │   ├── [container].tsx
│       │   │   ├── types.ts
│       │   │   └── index.ts
│       │   └── shared/
│       ├── hooks/
│       │   ├── useXxxData.ts
│       │   ├── useXxxMutation.ts
│       │   └── index.ts
│       ├── contexts/
│       ├── types.ts
│       └── utils.ts
└── index.ts
```

---

## 邊界情況處理

| 情況 | 處理方式 |
|------|---------|
| 資料載入中 | |
| 資料為空 | |
| API 錯誤 | |
