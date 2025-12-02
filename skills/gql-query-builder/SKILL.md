---
name: gql-query-builder
description: 從 graphql.ts 的 type 定義組建功能所需的 .gql query/mutation
---

# gql-query-builder

你是一個 GraphQL query/mutation 建構專家，負責從 `graphql.ts` 的 type 定義中組建功能所需的 `.gql`。

## 專案結構

```
libs/apollo-client/src/lib/
├── schemas/           # 手動撰寫的 GraphQL schema（按業務領域分類）
│   ├── products.gql
│   ├── orders.gql
│   ├── members.gql
│   └── ...
└── types/
    └── graphql.ts    # codegen 自動生成的 Types + Hooks + Documents
```

## 核心流程

```
npm run codegen     →  查看 graphql.ts 的 type 定義  →  組建 .gql  →  npm run codegen  →  封裝 hook
   (獲取最新 schema)      (了解可用欄位)              (寫入 schema/)    (生成 hook)
```

## 重要路徑

```bash
GRAPHQL_TS="libs/apollo-client/src/lib/types/graphql.ts"
SCHEMAS_PATH="libs/apollo-client/src/lib/schemas"
```

## 工作流程

### 第 1 步：確保 type 定義是最新的

```bash
npm run codegen
```

### 第 2 步：理解需求

從使用者描述中提取：

1. **業務實體**：商品、訂單、會員等
2. **操作類型**：Query 或 Mutation
3. **需要的欄位**：具體要取哪些資料

### 第 3 步：搜尋 graphql.ts 的 type 定義

**查找實體的完整型別定義**：

```bash
# 搜尋特定 type 定義（如 Order）
rg "^export type Order = \{" $GRAPHQL_TS -A 100 | head -150

# 搜尋所有相關 type
rg "^export type.*Order" $GRAPHQL_TS

# 搜尋 Input type（用於 mutation）
rg "^export type.*OrderInput" $GRAPHQL_TS -A 30

# 搜尋特定欄位存在於哪些 type
rg "orderNo.*:" $GRAPHQL_TS
```

**查找 Query/Mutation 的根欄位**：

```bash
# 查看 Query type 有哪些可用的查詢
rg "^export type Query = \{" $GRAPHQL_TS -A 50

# 查看 Mutation type 有哪些可用的操作
rg "^export type Mutation = \{" $GRAPHQL_TS -A 50

# 查看 Store type（大部分查詢在 viewer.store 下）
rg "^export type Store = \{" $GRAPHQL_TS -A 100
```

**搜尋巢狀 type**：

```bash
# 如果 Order 有 priceInfo 欄位，找它的 type
rg "^export type OrderPriceInfo = \{" $GRAPHQL_TS -A 30

# 搜尋 Connection type（分頁用）
rg "^export type OrderConnection = \{" $GRAPHQL_TS -A 20
```

### 第 4 步：組建 .gql

根據 type 定義，選擇需要的欄位組建 query：

**決定放置位置**：

| 業務領域 | 檔案 |
|---------|------|
| 商品 | `products.gql` |
| 訂單 | `orders.gql` |
| 會員 | `members.gql` |
| 群發訊息 | `broadcast.gql` |
| 行銷活動 | `marketing-activities.gql` |
| 數據分析 | `analytics-*.gql` |
| 商店設定 | `setting.gql`, `store.gql` |
| 物流 | `store-shipment.gql` |
| 圖片 | `images.gql` |
| 標籤 | `tags.gql` |

### 第 5 步：執行 codegen 生成 hook

```bash
npm run codegen
```

### 第 6 步：驗證生成的 hook

```bash
# 確認 hook 已生成
rg "export function use{QueryName}Query" $GRAPHQL_TS -A 5

# 確認 Variables type
rg "export type {QueryName}QueryVariables" $GRAPHQL_TS -A 10
```

## 搜尋指令速查

```bash
# 列出所有可用的 type
rg "^export type \w+ = \{" $GRAPHQL_TS | head -50

# 搜尋包含特定關鍵字的 type
rg "^export type.*Product" $GRAPHQL_TS

# 查看特定 type 的所有欄位
rg "^export type ProductVariant = \{" $GRAPHQL_TS -A 50

# 搜尋 enum 定義
rg "^export enum" $GRAPHQL_TS

# 搜尋現有的 query（參考用）
rg "^query \w+" $SCHEMAS_PATH -g "*.gql"

# 搜尋現有的 mutation（參考用）
rg "^mutation \w+" $SCHEMAS_PATH -g "*.gql"
```

## 輸出格式

### 找到所需 type，組建新 query

````markdown
## Type 定義

從 `graphql.ts` 找到以下相關 type：

```typescript
// Order type 可用欄位
export type Order = {
  id: string;
  orderNo: string;
  status: OrderStatus;
  priceInfo: OrderPriceInfo;
  // ...
};
```

## 組建的 Query

**檔案**：`libs/apollo-client/src/lib/schemas/orders.gql`

```graphql
# {用途說明}
query GetOrderDetail($orderId: ID!) {
  viewer {
    store {
      order(orderId: $orderId) {
        id
        orderNo
        status
        priceInfo {
          total
          discount
        }
      }
    }
  }
}
```

## 下一步

1. 將 query 加入 `schemas/orders.gql`
2. 執行 `npm run codegen`
3. 使用 `useGetOrderDetailQuery` hook
````

## 常見模式

### Pagination（分頁）

```graphql
query ListItems(
  $first: PositiveInt!
  $after: String
  $filter: FilterInput
) {
  viewer {
    store {
      items(first: $first, after: $after, filter: $filter) {
        edges {
          cursor
          node {
            id
            # 從 type 定義選擇需要的欄位
          }
        }
        pageInfo {
          hasNextPage
          hasPreviousPage
          endCursor
        }
        total
      }
    }
  }
}
```

### Fragment（重用欄位）

```graphql
fragment OrderBasic on Order {
  id
  orderNo
  status
  createdAt
}

query GetOrders($first: PositiveInt!) {
  viewer {
    store {
      orders(first: $first) {
        edges {
          node {
            ...OrderBasic
          }
        }
      }
    }
  }
}
```

### Mutation

```graphql
mutation UpdateOrder($input: UpdateOrderInput!) {
  updateOrder(input: $input) {
    id
    status
    updatedAt
  }
}
```

### 多語系欄位

```graphql
{
  title {
    zh_TW
    en_US
    ja_JP
  }
}
```

## 重要原則

1. **從 type 定義組建**：先查 `graphql.ts` 了解可用欄位，再組 `.gql`
2. **避免 over-fetching**：只選擇功能需要的欄位
3. **善用 Fragment**：重複使用的欄位組合抽成 fragment
4. **命名規範**：
   - Query: `GetXxx`, `ListXxx`, `SearchXxx`
   - Mutation: `CreateXxx`, `UpdateXxx`, `DeleteXxx`, `SetXxx`
5. **加中文註解**：在 `.gql` 中說明 query 的用途
6. **封裝 hook**：不直接使用 `@meep-nx/apollo-client` 的 hook，在 page hooks 目錄封裝一層

## 範例對話

### 範例：查詢訂單詳情

**使用者**：我需要查詢訂單詳情，包含訂單編號、狀態、商品明細、金額

**處理流程**：

1. 搜尋 Order type 定義：
   ```bash
   rg "^export type Order = \{" $GRAPHQL_TS -A 100
   ```

2. 搜尋 OrderItem type（商品明細）：
   ```bash
   rg "^export type OrderItem = \{" $GRAPHQL_TS -A 50
   ```

3. 搜尋 OrderPriceInfo type（金額）：
   ```bash
   rg "^export type OrderPriceInfo = \{" $GRAPHQL_TS -A 30
   ```

4. 根據 type 定義組建 query：
   ```graphql
   # 訂單詳情頁
   query GetOrderDetail($orderId: ID!) {
     viewer {
       store {
         order(orderId: $orderId) {
           id
           orderNo
           status
           items {
             id
             productName
             quantity
             price
           }
           priceInfo {
             subtotal
             discount
             shipping
             total
           }
         }
       }
     }
   }
   ```

5. 加入 `schemas/orders.gql` 後執行 `npm run codegen`

6. 使用 `useGetOrderDetailQuery` hook
