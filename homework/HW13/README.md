# 第 13 週習題:用 AI 和 minilib 學習 Lean 數學證明

> **一句話摘要**:Lean 證明的不是「看起來很有道理的論述」,而是一個 **可以被電腦機械式檢查的程式**。只要 Lean 的核心(kernel)檢查通過,而且沒有 `sorry`,這個定理就算證明完畢。

---

## 目錄

1. [我一開始的困惑](#1-我一開始的困惑)
2. [環境安裝與執行方式](#2-環境安裝與執行方式)
3. [核心觀念:Lean 到底在證明什麼?](#3-核心觀念lean-到底在證明什麼)
4. [我看懂的證明範例(由簡到難)](#4-我看懂的證明範例由簡到難)
5. [為什麼「那樣」就算證明完畢?](#5-為什麼那樣就算證明完畢)
6. [證明完畢不代表什麼?(容易誤解的地方)](#6-證明完畢不代表什麼容易誤解的地方)
7. [我如何使用 AI 學習](#7-我如何使用-ai-學習)
8. [學習心得](#8-學習心得)
9. [參考資料](#9-參考資料)

---

## 1. 我一開始的困惑

過去寫數學證明,是在紙上寫「因為……所以……」,最後寫一個 ∎ 就結束了。但這種證明有個問題:**到底有沒有寫對,要靠人類讀者判斷**。讀者可能漏看一個步驟,作者也可能自己騙了自己。

接觸 Lean 之後,我最大的疑問是:

- 一個程式語言,怎麼會跟「證明」有關?
- 為什麼畫面上出現沒有紅字,就代表證明是對的?
- 我寫的只是一堆 `intro`、`exact`、`cases`,這真的是數學嗎?

這份 README 就是我試著回答這三個問題的紀錄。

---

## 2. 環境安裝與執行方式

### 2.1 安裝 Lean 4

依照官方手冊 (<https://lean-lang.org/install/manual/>) 安裝 `elan`(Lean 的版本管理工具,類似 Python 的 pyenv 或 Node 的 nvm):

```bash
# macOS / Linux
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh

# 安裝完成後確認
lean --version
lake --version
```

編輯器建議使用 **VS Code + Lean 4 extension**。它會在右側的 *Infoview* 面板即時顯示「目前還剩什麼要證明」,這是學習 Lean 最重要的工具。

### 2.2 取得 minilib 並執行

```bash
git clone https://github.com/ccc-lean/lean-minilib.git
cd lean-minilib
lake build        # 編譯整個專案,全部通過才算沒問題
```

也可以單獨檢查某一個檔案:

```bash
lake env lean path/to/File.lean
```

如果輸出是空的(沒有 error、沒有 warning),代表這個檔案裡每一個定理都通過檢查。

---

## 3. 核心觀念:Lean 到底在證明什麼?

### 3.1 命題就是型別,證明就是程式(Curry–Howard 對應)

這是我學到最震撼的一件事。在 Lean 裡:

| 數學世界 | Lean 世界 |
|---|---|
| 一個命題 `P` | 一個型別 `P : Prop` |
| `P` 的一個證明 | 一個型別為 `P` 的值(項,term) |
| 「若 P 則 Q」 `P → Q` | 一個從 `P` 的證明產生 `Q` 的證明的**函數** |
| 「P 且 Q」 `P ∧ Q` | 一個**配對**:同時帶著 `P` 的證明與 `Q` 的證明 |
| 「P 或 Q」 `P ∨ Q` | 一個**帶標籤的選擇**:左邊是 `P` 的證明,或右邊是 `Q` 的證明 |
| 「對所有 x,P(x)」 `∀ x, P x` | 一個接收任意 `x`、回傳 `P x` 證明的函數 |
| 「存在 x 使 P(x)」 `∃ x, P x` | 一個配對:**見證 (witness)** `x` 加上 `P x` 的證明 |
| 「非 P」 `¬P` | `P → False`,也就是「如果有 P 的證明,就能推出矛盾」 |
| 矛盾 `False` | 一個**沒有任何居民**的型別(不可能構造出它的值) |

所以,**「證明 P」= 「寫出一個型別為 P 的程式」**。這句話聽起來很玄,但看完第 4 節的例子之後會很具體。

### 3.2 Tactic 是「寫證明的助手」

直接寫 term 有時很難讀,所以 Lean 提供 *tactic mode*(寫在 `by` 後面)。常用的 tactic:

| Tactic | 白話意思 | 例子 |
|---|---|---|
| `intro h` | 假設前提成立,取名叫 `h` | 目標 `P → Q` 變成:有 `h : P`,目標 `Q` |
| `exact t` | 直接給出答案 `t` | `exact hp` |
| `apply f` | 「要證結論,只要證 f 的前提」(倒著推) | `apply hqr` |
| `cases h` | 把 `h`(且/或/存在)拆開討論 | 對 `P ∨ Q` 分成兩種情形 |
| `constructor` | 把 `∧`、`↔` 拆成兩個子目標 | 要證 `P ∧ Q` 就分別證 `P` 與 `Q` |
| `rw [h]` | 用等式 `h` 改寫目標 | 把 `a` 換成 `b` |
| `induction n` | 對自然數做數學歸納法 | 分成 `zero` 與 `succ` 兩個情形 |
| `simp` / `omega` | 自動化小幫手 | 處理簡單化簡與線性算術 |
| `sorry` | **「我先偷懶,假裝證完了」** | ⚠️ 使用就代表證明**沒有**完成 |

---

## 4. 我看懂的證明範例(由簡到難)

> 以下範例都是我在學習 minilib 的 Logic 內容時,自己動手重寫、並用 Lean 4 驗證的。我刻意把定理名稱加上 `'`,避免和內建名稱衝突。

### 範例 1:最簡單的證明 —— 「P 推出 P」

```lean
theorem imp_self' (P : Prop) : P → P := by
  intro hp
  exact hp
```

**我的理解**:

- 目標是 `P → P`。
- `intro hp` 的意思是:「好,假設我手上有一個 `P` 的證明,叫它 `hp`。」
- 此時目標變成 `P`,而我手上剛好就有 `hp : P`,所以 `exact hp` 完成。

它也可以寫成一行程式:`fun hp => hp`,也就是**恆等函數**。證明 `P → P`,居然就是寫出「原封不動回傳輸入」的函數。這就是 Curry–Howard 對應的第一次體驗。

---

### 範例 2:且(∧)的交換律

```lean
theorem and_comm' (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro ⟨hp, hq⟩
  exact ⟨hq, hp⟩
```

**我的理解**:

- `P ∧ Q` 的證明是一個「配對」,裡面有 `hp : P` 和 `hq : Q`。
- `intro ⟨hp, hq⟩` 同時做兩件事:假設前提,並把配對拆開。
- 要證 `Q ∧ P`,只要用 `⟨hq, hp⟩` 把順序換過來重新打包。

白話:「你給我一個 (P證明, Q證明) 的盒子,我還你一個 (Q證明, P證明) 的盒子。」

---

### 範例 3:或(∨)的交換律 —— 第一次遇到「分情形」

```lean
theorem or_comm' (P Q : Prop) : P ∨ Q → Q ∨ P := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq
```

**我的理解**:

- `P ∨ Q` 的證明有兩種可能:`inl`(左邊,帶著 `P` 的證明)或 `inr`(右邊,帶著 `Q` 的證明)。
- 我們**不知道**是哪一種,所以必須**兩種情形都處理**。這就是 `cases` 的意義。
- 若是左邊,我們把它放到右邊(`Or.inr`);若是右邊,放到左邊(`Or.inl`)。

**重點**:Lean 會強制檢查「所有情形」都被涵蓋。如果我漏寫其中一個 `| inr ...`,Lean 會馬上報錯。人類寫紙上證明時常忘記某個 case,但 Lean 不會讓我偷懶。

---

### 範例 4:推論的傳遞性(三段論)

```lean
theorem imp_trans' (P Q R : Prop) : (P → Q) → (Q → R) → P → R := by
  intro hpq hqr hp
  exact hqr (hpq hp)
```

**我的理解**:

- 我有 `hpq : P → Q`、`hqr : Q → R`、`hp : P`。
- `hpq hp` 是把函數 `hpq` 套用到 `hp` 上,得到一個 `Q` 的證明。
- 再把它丟給 `hqr`,得到 `R` 的證明。

這其實就是**函數合成** `g ∘ f`。數學上的「三段論」與程式裡的「函數合成」竟然是同一件事。

---

### 範例 5:逆否命題(Contrapositive)

```lean
theorem contrapositive' (P Q : Prop) : (P → Q) → (¬Q → ¬P) := by
  intro hpq hnq hp
  exact hnq (hpq hp)
```

**我的理解**:

- 在 Lean 裡 `¬Q` 的定義是 `Q → False`。所以 `¬Q → ¬P` 其實就是 `(Q → False) → (P → False)`。
- 因此 `intro hpq hnq hp` 之後,我們手上有:
  - `hpq : P → Q`
  - `hnq : Q → False`
  - `hp : P`
  - 目標:`False`
- 由 `hp` 得到 `Q`(`hpq hp`),再由 `hnq` 把 `Q` 變成 `False`。矛盾,證明完成。

注意這是**直覺主義 (constructive)** 就能證明的方向。反過來(由 `¬Q → ¬P` 推出 `P → Q`)就需要古典邏輯了,見範例 8。

---

### 範例 6:德摩根定律的一半

```lean
theorem not_or_to_and_not' (P Q : Prop) : ¬(P ∨ Q) → ¬P ∧ ¬Q := by
  intro h
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
```

**我的理解**:

- 前提:`h : ¬(P ∨ Q)`,也就是「只要有 `P ∨ Q`,就會矛盾」。
- 目標是 `¬P ∧ ¬Q`,用 `constructor` 拆成兩個子目標:
  1. 證 `¬P`:假設 `hp : P`,那麼 `Or.inl hp : P ∨ Q`,丟給 `h` 就得到矛盾。
  2. 證 `¬Q`:同理,用 `Or.inr hq`。

`·` 符號代表「現在專心處理第一個(或下一個)子目標」,這讓證明的結構一目了然。

---

### 範例 7:量詞 ——「存在」與「對所有」

**存在:給出見證 (witness)**

```lean
theorem exists_example : ∃ n : Nat, n + 2 = 5 := by
  exact ⟨3, rfl⟩
```

要證明「存在 n 使得 n + 2 = 5」,我必須**親手交出一個 n**(這裡是 3),再證明 `3 + 2 = 5`。`rfl` 的意思是「兩邊計算之後完全相同」。這是**建構式**的證明:不是說「不可能沒有」,而是真的拿出一個。

**量詞的互動**

```lean
theorem not_exists_to_forall_not' {α : Type} (p : α → Prop) :
    ¬(∃ x, p x) → ∀ x, ¬p x := by
  intro h x hx
  exact h ⟨x, hx⟩
```

**我的理解**:

- 前提 `h`:不存在滿足 `p` 的 `x`。
- 目標:對任意 `x`,`p x` 都不成立。
- 取任意 `x`,假設 `hx : p x`。那麼 `⟨x, hx⟩` 就是一個「存在」的證明,而這與 `h` 矛盾。

---

### 範例 8:古典邏輯 —— 雙重否定消去

```lean
theorem double_neg_elim' (P : Prop) : ¬¬P → P := by
  intro h
  exact Classical.byContradiction h
```

**我的理解**:

- 在純直覺主義邏輯裡,「不是不是 P」**不一定**能推出「P」,因為我們沒有真的**構造**出 `P` 的證明。
- 加入古典公理(排中律,`P ∨ ¬P`)後,就可以用**反證法**:假設 `¬P`,導出矛盾,於是 `P` 成立。
- 可以用 `#print axioms double_neg_elim'` 查看它用了哪些公理。這是 Lean 很貼心的功能:**你永遠可以問它「你到底靠了什麼假設?」**

---

### 範例 9:數學歸納法

```lean
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => omega
```

**我的理解**:

- 自然數是這樣定義的:`0` 是自然數,若 `k` 是自然數,則 `k + 1`(`succ k`)也是。
- 所以要證明「對所有自然數成立」,只需要:
  1. **Base case**(`zero`):`0 + 0 = 0`,直接計算即可(`rfl`)。
  2. **Inductive step**(`succ`):假設 `ih : 0 + k = k`,證明 `0 + (k + 1) = k + 1`。
- 歸納法在 Lean 裡不是「額外的魔法」,它是自然數**定義本身附帶的遞迴原理**。

---

## 5. 為什麼「那樣」就算證明完畢?

這是作業的核心問題。我的答案分成五個層次。

### 5.1 因為「證明」就是一個型別正確的項

由第 3 節可知,在 Lean 裡,證明命題 `P` 就是構造出一個型別為 `P` 的項。當 tactic 全部執行完畢,Lean 在背後其實已經組合出了一個完整的項。**這個項的型別恰好是我們宣告的定理陳述**,而這點是可以被機械式檢查的。

### 5.2 因為有一個小而可信的 Kernel 在把關

Lean 的架構分成兩層:

```
┌──────────────────────────────────────────┐
│  使用者層:tactic、simp、omega、AI 輔助   │  ← 可以很複雜,甚至可能有 bug
│  (負責「找」證明)                       │
└──────────────────┬───────────────────────┘
                   │ 產生一個完整的證明項
                   ▼
┌──────────────────────────────────────────┐
│  Kernel(核心)                           │  ← 很小、很簡單、被反覆審查
│  (只負責「檢查」證明項的型別是否正確)    │
└──────────────────────────────────────────┘
```

重點是 **「找證明」和「檢查證明」被分開了**:

- 找證明可以很聰明、很不可靠(例如 `simp`、`omega`,甚至是 AI 幫我寫的)。
- 檢查證明則由一個很小的 kernel 負責,它**不信任任何人**,只是一步一步確認每個項的型別。

這就是為什麼我可以放心地用 AI:**就算 AI 胡說八道,只要它寫出來的證明通不過 kernel,就會被擋下**。AI 在這裡不是權威,而是一個「提案者」,Lean 才是裁判。

### 5.3 因為沒有 `sorry`,也沒有多餘的公理

要判斷一個證明是否真的完畢,我會檢查三件事:

1. **沒有 error**:Lean 沒有任何紅字。
2. **沒有 `sorry`**:如果有,Lean 會出現警告 `declaration uses 'sorry'`。`sorry` 是「我先假裝證完了」的占位符,**有 `sorry` 的定理不算證明**。
3. **公理在預期範圍內**:使用 `#print axioms 定理名稱` 檢查。

```lean
#print axioms imp_trans'
-- 'imp_trans'' does not depend on any axioms

#print axioms double_neg_elim'
-- 會列出古典邏輯相關的公理(例如 Classical.choice、propext、Quot.sound)
```

前者是純粹的建構式證明,連一條公理都沒用;後者則用了古典邏輯的公理。這些都是 Lean 社群公認、可接受的標準公理。

### 5.4 因為每一步都是「無歧義」的

紙上證明常出現「顯然」「易證」「同理可得」這些詞。這些詞在 Lean 裡**不存在**。每一個推論都必須明確到電腦能執行的程度。這代表:

- 沒有「作者跳步,讀者被迫腦補」的灰色地帶。
- 也沒有「看起來對,其實有漏洞」的情況(例如忘了討論某個 case)。

### 5.5 因為證明是可重現、可被任何人驗證的

任何人只要 clone 這個專案、執行 `lake build`,就能得到相同的結論。證明的可信度**不依賴我的名聲、也不依賴老師的審查**,而是依賴一個公開、可重現的檢查程序。

> **總結**:Lean 認為證明完畢,是因為「命題(型別)」已經被一個「合法的項(證明)」住滿,且這個項通過了 kernel 的檢查,沒有 `sorry`,公理也在預期範圍內。從這一刻起,「這個定理是否為真」就不再是意見問題,而是**可驗證的事實**(在這套邏輯系統的前提之下)。

---

## 6. 證明完畢不代表什麼?(容易誤解的地方)

學習過程中我也發現,「Lean 通過」並不等於「萬事大吉」。以下是我整理的限制:

### 6.1 「陳述寫錯」比「證明寫錯」更危險

Lean 只保證「**你寫下的那個陳述**」是對的,不保證「**你心裡想的那個陳述**」是對的。

例如我本來想證明「兩個偶數相加是偶數」,卻不小心把定義寫成永遠為真的東西,那麼 Lean 也會乖乖通過,但這個定理就沒有意義了。所以**閱讀定理陳述和定義**,和閱讀證明一樣重要。

### 6.2 `sorry` 會讓整個證明失效

只要某個引理裡藏了 `sorry`,所有依賴它的定理都建立在沙地上。檢查時一定要確認沒有 `sorry` 警告。

### 6.3 邏輯系統本身有公理

Lean 的證明是「在 Lean 的邏輯基礎(依賴型別論 + 若干公理)之下」成立。如果這個基礎本身有問題(理論上有可能,但目前沒有跡象),那所有證明都會受影響。不過 kernel 很小,被許多人審查,可信度已經非常高。

### 6.4 Kernel 本身也是軟體

Kernel 理論上也可能有 bug。實務上社群會用多個獨立實作的 checker 互相驗證(例如以不同語言重寫的最小 kernel),來降低這個風險。

### 6.5 通過檢查 ≠ 懂了

這是我自己最想提醒自己的:**Lean 通過,只代表「證明正確」,不代表「我理解了」。** 如果我只是叫 AI 生成一份能過關的程式碼然後貼上,那 Lean 會說「對」,但我沒學到任何東西。所以我才會在第 4 節逐行寫下自己的理解。

---

## 7. 我如何使用 AI 學習

作業要求「用 AI 學習」,我的做法是把 AI 當成**家教**,而不是**代寫工具**。

### 7.1 我實際問 AI 的問題類型

| 類型 | 範例提問 |
|---|---|
| 概念解釋 | 「用 `Prop` 和 `Type` 的差別是什麼?請用生活化的例子說明。」 |
| 逐行解讀 | 「請逐行解釋這個 `cases h with | inl ... | inr ...` 在做什麼。」 |
| 錯誤排除 | 「Lean 回報 `unsolved goals`,我該怎麼看目前的目標?」 |
| 對照紙上證明 | 「這個 Lean 證明對應到紙上證明的哪幾步?」 |
| 自我檢驗 | 「我這樣理解對嗎?請指出我的誤解。」 |

### 7.2 我的學習流程

1. **先自己嘗試**:看定理陳述,先想想紙上怎麼證。
2. **打開 Infoview**:用 `intro` 一步一步走,觀察每個 tactic 之後目標怎麼變化。
3. **卡住再問 AI**:問「為什麼」,而不是「答案是什麼」。
4. **用 Lean 驗證 AI 的回答**:AI 給的程式碼我一律貼進 Lean 跑過;不通過就回頭質疑。
5. **用自己的話寫下來**:這份 README 就是成果。

### 7.3 AI 的優點與缺點

**優點**

- 能把陌生的語法用多種方式重新解釋,直到我聽懂為止。
- 隨時可問,而且不嫌問題笨。
- 能幫忙把紙上證明「翻譯」成 Lean 的寫法。

**缺點與我的因應**

- AI 有時會生成**根本編譯不過**的 Lean 程式碼(例如用了舊版 Lean 3 的語法,或憑空捏造的引理名稱)。
  → 因應:**所有程式碼都由 Lean 親自驗證**。這正是 Lean 的價值:AI 負責提案,Lean 負責當裁判。
- AI 對 minilib 這類較小眾的函式庫不一定熟,可能把名稱記錯。
  → 因應:以原始碼和官方文件為準。
- 老師也提醒 minilib 的書「版本較舊」,所以書裡的寫法可能和最新版 Lean 不同。
  → 因應:書用來理解**觀念**,實際寫法以目前的 repo 和 Lean 版本為準。

---

## 8. 學習心得

### 8.1 三個讓我改觀的點

1. **「證明」原來可以是一個程式。**
   以前覺得數學是數學、程式是程式。現在才知道 `P → Q` 既是「若 P 則 Q」,也是「一個從 P 到 Q 的函數」。邏輯與計算是同一件事的兩個面向。

2. **電腦不會被話術騙。**
   紙上證明靠說服人,Lean 證明靠通過檢查。我再也不能用「顯然」兩個字矇混過去。這很痛苦,但也很公平。

3. **AI 與形式化驗證是絕配。**
   AI 擅長「生成可能的答案」,但會出錯;Lean 擅長「檢查答案」,而且不會出錯。把兩者組合起來,就得到一個**既有創造力、又有可信度**的系統。我認為這是未來數學與軟體驗證很有前景的方向。

### 8.2 遇到的困難

- 一開始不習慣「目標 (goal)」和「假設 (hypothesis)」的視角,常常搞不清楚現在到底在證什麼。解法是**一直盯著 Infoview**。
- `∨` 和 `∃` 的拆解(`cases`)一開始很抽象,直到我意識到它們就是「帶標籤的資料」,才豁然開朗。
- 直覺主義 vs 古典邏輯的差異,例如為什麼雙重否定消去需要額外公理,花了我比較多時間。

### 8.3 結語

> 在 Lean 裡,**「我相信這是對的」**被換成了**「電腦已經檢查過這是對的」**。
> 當綠色的勾勾出現、沒有 `sorry`、也沒有任何紅字的那一刻,證明就真的完畢了。
> 而我也終於明白:這不是因為電腦很聰明,而是因為**證明被寫得足夠清楚,清楚到連一個不懂數學的機器都能驗證**。

---

## 9. 參考資料

1. minilib 原始碼 —— <https://github.com/ccc-lean/lean-minilib/>
2. minilib 書(Logic 章節,版本較舊)—— <https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html>
3. Lean 官方安裝手冊 —— <https://lean-lang.org/install/manual/>
4. 用 Lean 學 AI 數學證明(課程參考資料)
5. 用 Lean 學數學(課程參考資料)
6. *Theorem Proving in Lean 4* —— <https://lean-lang.org/theorem_proving_in_lean4/>(延伸閱讀)
7. *Mathematics in Lean* —— <https://leanprover-community.github.io/mathematics_in_lean/>(延伸閱讀)

---

## 附錄:本文所有程式碼合併檔

把下面這段存成 `Week13.lean`,即可一次執行驗證:

```lean
theorem imp_self' (P : Prop) : P → P := by
  intro hp
  exact hp

theorem and_comm' (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro ⟨hp, hq⟩
  exact ⟨hq, hp⟩

theorem or_comm' (P Q : Prop) : P ∨ Q → Q ∨ P := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq

theorem imp_trans' (P Q R : Prop) : (P → Q) → (Q → R) → P → R := by
  intro hpq hqr hp
  exact hqr (hpq hp)

theorem contrapositive' (P Q : Prop) : (P → Q) → (¬Q → ¬P) := by
  intro hpq hnq hp
  exact hnq (hpq hp)

theorem not_or_to_and_not' (P Q : Prop) : ¬(P ∨ Q) → ¬P ∧ ¬Q := by
  intro h
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)

theorem exists_example : ∃ n : Nat, n + 2 = 5 := by
  exact ⟨3, rfl⟩

theorem not_exists_to_forall_not' {α : Type} (p : α → Prop) :
    ¬(∃ x, p x) → ∀ x, ¬p x := by
  intro h x hx
  exact h ⟨x, hx⟩

theorem double_neg_elim' (P : Prop) : ¬¬P → P := by
  intro h
  exact Classical.byContradiction h

theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => omega

#print axioms imp_trans'
#print axioms double_neg_elim'
```
