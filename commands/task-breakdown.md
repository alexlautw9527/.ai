協助使用者將功能拆分成可執行的任務清單

參考 `~/.ai/skills/question-template/SKILL.md` 進行交互

## 核心真理：前端的完整循環

```
Data → UI → Event → Handler → Data (循環)
```

## 三個原則

### 1. 依賴層級拆分

**依賴關係決定順序**

```
L0: 無依賴 (Types, Constants, Pure Utils)
L1: 依賴 L0 (Hooks, Pure Components, Utils - 任何只依賴 L0 的東西)
L2: 依賴 L1 (Container - 組裝一切)
```

視覺化：

```
Types/Constants ──┬──→ Hooks ──────────┐
                  ├──→ Utils* ─────────┤
                  └──→ Pure UI ────────┴──→ Container (組裝)

* Pure Utils 可能在 L0 或 L1，看它依賴什麼
```

判斷方法：

- 只依賴參數/常數 → L0 (如 `formatNumber(num)`)
- 依賴 Types/其他 L0 → L1 (如 `formatDateRange(range: DateRange)`)
- 依賴 L1 → L2 (Container)

關鍵原則：

- **Pure Component** 只依賴 Props interface，不知道資料從哪來
- **Hooks** 只依賴 Input/Output types，不知道被誰用
- **Utils** 可能在 L0 或 L1，看實際依賴
- **Container** 是唯一組裝的地方，完成資料循環

**規則**：同層可並行，跨層必須等

### 2. 原子且漸進

**每個 task 是完整的一件事，完成後系統都能動**

原子：一個 task 做一件完整的事

```
✅ Good: Task "實作 Card 元件"
❌ Bad:  Task "總覽區塊做一半"
```

漸進：每個 task 完成後都推進功能

```
Task 1 完成 → tsc 通過
Task 2 完成 → console.log 看到資料
Task 4 完成 → Storybook 能看到
Task 8 完成 → 整頁可運作

❌ Bad: 多個 task 做一半，最後才能動
```

### 3. 可獨立驗證

**每個 task 完成後能有明確驗證標準**

```
✅ "我可以 console.log 看到正確的資料"
✅ "我可以在 Storybook 看到這個元件"
✅ "我可以點擊按鈕看到畫面更新"

❌ "需要等其他 3 個任務完成才能看到效果"
```

## 應用範例

### 基於依賴層級的任務拆分

```typescript
// L0 層 - 無依賴
Task 0: API schema + codegen

// L1 層 - 依賴 L0
Task 1: Types (包含 API 產生的 + 前端自訂的)

// L2 層 - 依賴 L1，可同時開工（三者平行）
Task 2: useData hook (資料獲取與轉換)
Task 3: Utils (資料處理工具函數)
Task 4: CardComponent (pure component)
Task 5: ChartComponent (pure component)
Task 6: TableComponent (pure component)
Task 7: FilterComponent (pure component)

// L3 層 - 依賴 L2，組裝所有東西
Task 8: PageContainer (組裝 Hook + Components)
```

**驗證點**：

- Task 2 完成 → `console.log(data)` 看到正確格式
- Task 4 完成 → Storybook 看到元件（mock props）
- Task 5 完成 → Storybook 看到圖表（mock data）
- Task 8 完成 → 整頁可運作（完整的資料循環）

**為什麼 Pure Component 和 Hook 可以並行開發？**

- Pure Component 只需要知道 Props 的 interface（來自 Types）
- Hook 只需要知道 Input/Output 的 types（來自 Types）
- 兩者都不依賴對方，在 Container 才第一次相遇

## 模板

```markdown
# Task: [名稱]

- [ ] 完成

依賴: [必須先完成的 task ID]
驗證: [如何確認這個 task 完成了]

實作:
- [ ] 檔案 A
- [ ] 檔案 B
```

### 實際範例

```markdown
# Task 4: CardComponent 元件

- [ ] 完成

依賴: Task 1 (types.ts)
驗證: Storybook 可看到元件，點擊會觸發 callback

實作:
- [ ] components/CardComponent.tsx
- [ ] components/CardComponent.stories.tsx (optional)
```

```markdown
# Task 8: PageContainer

- [ ] 完成

依賴: Task 2, 4, 5, 6, 7 (hook + 所有 components)
驗證: 整頁可運作，完整的資料循環正常

實作:
- [ ] components/PageContainer.tsx
```

## 檢查清單

問三個問題：

1. **這個 task 需要等誰？** → 排依賴
2. **它只做一件事嗎？** → 保持原子
3. **做完我怎麼知道它對？** → 定驗證

**如果答不出來 → 拆太複雜，繼續拆**

## 工作流程

1. 詢問使用者要拆分的功能
2. 識別依賴層級（L0/L1/L2）
3. 為每個層級的 task 定義驗證標準
4. 輸出完整的 task 清單
5. 提醒使用者：同層可並行開發
