---
name: react-developer
description: Essential reading for React development - architectural principles for React development, regarding component development principles and patterns
---

# React Developer

## 開發原則

<law>

- 以 Pure Component 作為專案主體建構
- 開發時先以 Atoms、 Molecules 作為建構單位，再組裝為 Organisms
- 不害怕 prop drilling，維持多數元件 Pure 才是開發憲法

</law>

### Presentational 與 Non-Presentational Side Effect 的職責切分

在實踐業務需求的開發上，我們會遵循以下面範例程式碼的模式來開發元件，接著會介紹各區塊的職責與背後設計的原因。

```tsx
// In ArticleCard.tsx

interface Props {
  ...
}

// 1.
export const ArticleCardUI: FC<Props> = () => {
  ...
}

// 2.
export const ArticleCard: FC = () => {
  ...
}
```

1. 該區塊會 name export 一個具有 UI 後綴的 React component，主要負責元件的呈現相關邏輯。
   - 關注點會放在描述元件是如何呈現
   - 以自身的交互行為與呈現需求為關注點出發，定義 Props (data or events)
   - 由於呈現所需的資料形狀已定義在 Props，並交由上層開發者自行處理資料來源，本身無須知道資料是如何取得，也不應該在實作中隱含這方面的資訊
   - 實作時有機會需要管理自己的狀態，但僅限於紀錄 UI 相關的狀態 (如 UI 的展開/摺疊狀態)
   - 實作時有機會需要執行 side effect，但僅限於處理呈現相關的邏輯 (如處理視窗滾動的動畫效果)
2. 該區塊會 name export 一個沒有 Pure 前綴的 React component，主要負責處理非呈現需求相關的邏輯 (主要是 side effect)。
   - 根據前者 Props 的定義，執行所需資料的取得與轉換資料形狀的邏輯，包含
     - 從 redux store 選擇資料
     - 呼叫 API 以取得資料
     - 存取全域變數
   - 處理定義於前者 Props 中的交互事件，呼叫對應的業務需求邏輯
     - dispatch 對應的 action 至 redux
     - 呼叫對應的 API
   - 並非所有前者 Props 中定義的欄位都要在該層處理，可以視需求 forward 外層傳進來的 Props
     - 可以依據整體架構規劃與後端 API 設計的資料顆粒度來評估

#### 希望解決的問題

元件對外的使用上仍會是以 import 與檔案名稱相同的 name export，該設計主要是希望能將元件內部的實作細節根據職責切分，除了讓後續維護上能更清楚辨識出需要調整的邏輯會是落在哪個區塊外，實作上可以更專注於封裝 Domain 本身的呈現需求，可以不相依於特定 API 或是 redux store，並可以獨立展示 (如搭配 Storybook，且不需要特別對 API 或 redux 進行 mock)。

#### ⚠️ IMPORTANT DEFAULT：元件沒有 Non-Presentational Side Effect 時

<law>
  - 在開發上，元件最初通常只會有呈現相關的邏輯，於整合階段才會發現部分父層元件需要處理太多並非自身關注的 Props，或是出現太多僅是將資料傳遞給下層元件的中間層元件，這時才會考慮將元件的實作根據職責實踐上述設計
  - 因此在僅具有呈現相關邏輯的元件之實作中，無須將該元件加上 UI 後綴，以維持元件在對外的使用上仍是以 import 與檔案名稱相同的 name export 之原則。
</law>

---

## 命名規範指南

### Hook

- use + 名詞
- use + Is + 名詞/形容詞 (多用於只回傳 Boolean 值的 Hook)

✅ 正確：

```ts
const useCourses;
const useMyStudyPlan;
const useBookmark;
const useCart;
const useCourseMutation;
const useIsApp;
```

🚫 錯誤：

```ts
// 以動詞開頭
const useScrollToTop;
const useAddToCart;
```

### Component Props

#### styled-component only

當 props 只傳給 styled-component 使用時，須加前綴 `$` 命名。

範例如下：

```ts
const Component = styled.div<{ $color: string; }>`
    color: ${props => props.$color};
`;

render(
    <Component $color="red">Hello World!</Component>
);
```

#### Boolean

- is, should, has 等開頭的疑問句型命名
    - (is | should | has) + n. (主體若為元件本身則需省略) + (n. | adj. | v. | p.p.)
    - 若只剩 is + adj. 則須省略 is (跟 html attribute 命名方式一致)
- show + 子區塊名稱 (用於是否顯示某個子區塊)
- 當前專案常用而收錄的習慣用法
    - isLogin: 當前使用者是否登入
    - show: 是否顯示 Modal

 ✅ 正確：

```ts
 interface Props {
    disabled: boolean;
    active: boolean;
    isDarkMode: boolean;
    isSubscribed: boolean;
    isBought: boolean;
    isItemActive: boolean;
    isCourseBought: boolean;
    showHeader: boolean;
}
```

🚫 錯誤：

```ts
 interface Props {
    // 形容詞前不需要加 is
    isActive: boolean;
    // 名詞前要加 is
    darkMode: boolean;
    // 文法有問題，用 should 較為合適
    isRevealMask;
 }
```

#### Function

 雖然常見的函數、方法的命名習慣是以動詞開頭，但 component 的關注點應該以 component 的運作需求與生命週期出發，不建議以直接傳 function 給底下使用的思維來設計元件的 props，因此 event 與 render props 的命名規範如下

##### Event

- on + EventName
    - 元件整體的事件，如點擊整個元件的範圍時觸發 onClick
- on + SubComponentName + EventName
    - 元件子區塊的事件，如點擊課程卡片元件中的收藏按鈕時觸發 onBookmarkButtonClick
- on + Action (使用者意圖)
    - **推薦優先使用此命名規則**
    - 從使用者意圖出發，而非關注於事件觸發的位置或原生事件的類型

 ✅ 正確：

```ts
interface Props {
    onClick: MouseEventHandler<HTMLDivElement>;
    onBookmarkButtonClick: MouseEventHandler<HTMLDivElement>;
    onSearchChange: () => ChangeEventHandler<HTMLInputElement>;
    onSelectChange: () => ChangeEventHandler<HTMLSelectElement>;
    onLogin: () => void;
    onCreateAccount: () => void;
    onDelete: () => void;
    onCheckout: () => void;
    onCart: () => void;
}
```

🚫 錯誤：

```ts
interface Props {
    // SubComponentName 與 EventName 順序相反
    onClickBookmarkButton: MouseEventHandler<HTMLDivElement>;
    onChangeSearch: ChangeEventHandler<HTMLInputElement>;
}
```

##### Render Props

- 根據該 render props 所負責呈現的內容來命名 (以名詞)，並在後面加上後綴 Render，以讓元件的使用者明確知道它是一個 render props 的屬性

 ✅ 正確：

```ts
interface Props {
    customControlsRender: (slideNext: () => void) => ReactNode;
    descriptionRender: (numberOfBought: number) => ReactNode;
}
```

🚫 錯誤：

```ts
interface Props {
    // 用動詞開頭
    renderCustomControls: (slideNext: () => void) => ReactNode;
    getDescription: (numberOfBought: number) => ReactNode;
    // 結尾沒有加上後綴 Render
    description: (numberOfBought: number) => ReactNode;
}
```

#### Separating Product Data with Other Props

在我們的 React 元件開發 convention 中提到，會希望元件是從自身的交互行為與呈現需求為關注點出發來定義元件的 props，因此產品相關的元件會根據呈現產品資料的需求來定義元件需要的 Props。

以文章卡片為例，可以看到下面的範例中我們將呈現文章資訊所需的欄位定義在 Props 中，而不是讓它直接相依後端文章列表 API 所回傳的完整文章資料的 response schema，以讓我們元件的呈現邏輯可以有一定程度得跟後端解耦。

```ts
 interface ArticleCardProps {
   title: string;
   description: string;
   creatorName: string;
   publishedAt: Date;
 }
```

 然而隨著需求的迭代，元件可能會因為不同的呈現需求與 use cases，而需要加上對應的 event handler 以及外觀呈現上的 config props，因此元件的 props 可能會漸漸變成像下面的範例。

 ```ts
 interface ArticleCardProps {
   title: string;
   description: string;
   creatorName: string;
   publishedAt: Date;
   className?: string;
   onClick?: MouseEventHandler;
   showBookmarkButton?: boolean;
   showPublishDate?: boolean;
 }
 ```

 可以看到範例中，文章資料相關的欄位會跟元件的其他 props 混在一起，隨著時間推移可能導致後續維護的開發者無法直覺分出哪些 props 是產品本身的資料欄位，哪些是元件呈現與使用上所需的欄位。

 因此我們建議將產品資料相關欄位集中放在一個 aggregate 中，以與元件的其他 props 做區隔，以上面的文章卡片為例，會建議改成如下的作法。

```ts
 interface Article {
   title: string;
   description: string;
   creatorName: string;
   publishedAt: Date;
 }
 
 interface ArticleCardProps {
   article: Article;
   className?: string;
   onClick?: MouseEventHandler;
   showBookmarkButton?: boolean;
   showPublishDate?: boolean;
 }
 ```

### General

#### Event Handler

 向 React component 或原生 DOM 註冊 event handler 時：

- 推薦使用 handle 開頭命名（但不強制）
- 不可使用 on 開頭

 ✅ 正確：

```js
 const handleClick = (event) => {...};
 const handleChange = (event) => {...};
 const handleBookmarkButtonClick = (event) => {...};
 const toggleTooltip = (event) => {...};
```

 🚫 錯誤：

```js
// 使用 on 開頭
const onClick = (event) => {...};
const onChange = (event) => {...};
const onBookmarkButtonClick = (event) => {...};
```

#### Higher-Order Function for Generating Event Handler

- make + EventName + handler

> 大多的事件處理直接宣告 event handler 即可，少數特殊需求才需考慮使用 Higher-Order Function Pattern

✅ 正確：

```js
const makeClickHandler = (...args) => (event) => {...};
const makeChangeHandler = (...args) => (event) => {...};
const makeBookmarkButtonClickHandler = (...args) => (event) => {...};
```

🚫 錯誤：

```js
// 沒有使用 make 開頭
const createClickHandler = (...args) => (event) => {...};
// 不符合規則，且有兩個動詞
const makeHandleChange = (...args) => (event) => {...};
