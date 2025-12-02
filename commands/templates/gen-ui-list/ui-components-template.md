# UI Components Reference

generated: {YYYY-MM-DD}

## Sources

| Library | Path | Import |
|---------|------|--------|
| {name} | `{path}` | `{import}` |

## Usage Principles

1. 優先使用專案封裝元件
2. 未列於此者，直接使用 antd
3. 專案元件包含客製樣式、預設值或額外功能

---

## Quick Reference

一覽表，快速查找元件：

| Component | Description | Import |
|-----------|-------------|--------|
| `ButtonGroup` | 響應式按鈕群組，自動收合 | `@meep-nx/admin-ui` |
| `PageTitle` | 頁面標題 + 麵包屑 + 操作按鈕 | `@meep-nx/admin-ui` |
| `Table` | 增強表格：選擇、拖曳、無限滾動 | `@meep-nx/admin-ui` |
| ... | | |

---

## {Import Path}

### {ComponentName}

{一句話描述功能}

```typescript
{Props interface - 僅列出關鍵 props，省略 className 等通用屬性}
```

**When:** {使用場景}

```tsx
{最簡範例}
```

---

## Re-exports

以下元件從 antd re-export，僅加入專案樣式：

{按字母排序列出}
