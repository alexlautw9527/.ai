掃描專案 UI lib 目錄，產生 `ui-components.md` 供 LLM 開發時參考。

## 執行步驟

### Step 1: 找出 UI lib 目錄

```bash
fd -t d -E node_modules -E dist "^ui$|^components$" $ARGUMENTS
```

確認目錄中有 `index.ts` 或 `index.tsx`。若找到多個目錄，全部處理。

### Step 2: 掃描 export 的元件

讀取各 lib 的 `index.ts`，找出所有 export：

```bash
rg "export \* from|export \{" {lib}/src/index.ts
```

### Step 3: 分類元件

將元件分為三類：

| 類別 | 條件 | 文件詳細度 |
|------|------|-----------|
| Core | 有自訂 Props interface 且非純 re-export | 完整（Props + When + Usage） |
| Extended | 純 re-export 但有額外子元件（如 `Component.SubComponent`） | 簡要（列出子元件） |
| Re-export | 純 re-export antd | 僅列名稱 |

### Step 4: 提取 Props interface

對 Core 類別元件，讀取 `.tsx` 檔案提取 Props：

```bash
rg "^(export )?(interface|type) \w+Props" {component}.tsx -A 30
```

### Step 5: 產生 ui-components.md

輸出至 `{project}/ui-components.md`，使用模板：[ui-components-template.md](./templates/ui-components-template.md)

---

## 模板規則

1. **Props 精簡原則**
   - 省略 `className`、`style` 等通用屬性
   - 複雜巢狀類型用註解說明而非展開
   - 超過 15 行的 Props 需精簡

2. **範例精簡原則**
   - 每個元件最多 10 行範例
   - 只展示最常見用法
   - 進階用法用註解提示

3. **排序原則**
   - Core 元件按使用頻率排序（高頻在前）
   - Re-export 按字母排序

4. **When 撰寫原則**
   - 一句話說明「什麼情況下該用這個元件」
   - 避免重複元件名稱
