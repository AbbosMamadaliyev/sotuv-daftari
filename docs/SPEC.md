# Sotuv daftari — Product & Technical Specification

**Document version: 1.1 — 2026-12-07** (1.0 hand-off of 2026-12-06 + all setup and edge-case decisions resolved; see §13 and the changelog). Still subject to the working agreement in §14.

**App name (✅ chosen by owner, 2026-12-06): _Sotuv daftari_** (Uzbek: "sales notebook/ledger"). Use `sotuv_daftari` as the Dart package name. Never hard-code the display name in widgets — keep it in localization/config so it can change.

> ## ⚠️ STATUS: LIVING DRAFT — NOT A FINAL OR GUARANTEED-CORRECT DECISION
>
> Everything in this document is the owner's current best thinking, written before any code exists.
> It **may be wrong, incomplete, or become outdated** as the project meets reality
> (technical limits, store rules, user feedback, new ideas).
>
> **Mandatory rule for any AI assistant or developer using this file:**
> If you believe something here should change — a feature, a data model, a UX flow, the tech stack,
> a package, the design direction, the scope — **do not silently change it and do not silently work around it.**
> Stop, explain the situation and your recommendation briefly, offer 2–3 options, and **ask the owner for
> approval before proceeding.** See section 14 ("Working Agreement") for the exact protocol.
>
> The owner speaks **Uzbek**. Talk to the owner in **Uzbek (Latin script)** unless told otherwise.
> All code, comments, commit messages, and this document stay in **English**.

---

## 1. Project summary

A simple, offline, mobile app (Android + iOS, built with Flutter) for **any small business that buys goods and sells them**
(clothes, shoes, medicine, books, stationery, electronics, toys, and so on) to track:

1. **What was bought** (stock coming in) — product, price, quantity.
2. **What was sold** (stock going out) — product, price, quantity.
3. Expenses and customer debts (secondary, but included in the first release).

The idea comes from the owner's own small online toy shop, which today writes purchases and sales in a paper notebook with the date,
then sits down at the end of each month to calculate revenue, profit, how much was bought, and how much stock is left.
The app replaces the notebook and does the month-end math automatically.

> ### 🌍 Product scope: GENERAL-PURPOSE, NOT TOY-SPECIFIC
> Toys are only the owner's first use case. The app must work for **any kind of small retail/reseller business**.
> Therefore: **no toy-specific words, icons, colors, illustrations, onboarding, categories, or logic anywhere** — in the UI, store listing,
> app name, code identifiers, or examples shown to users. Use neutral words ("product", "item", "stock"), and neutral example data
> (or none). If a feature seems to only make sense for one kind of goods, treat it as a question for the owner (section 13), not a default.
> Business-specific needs (e.g. sizes/colors for clothes, expiry dates for medicine, weight/length units, categories) are **deliberately NOT in the first release** (owner decision, 2026-12-06 — see section 13). They may be added later only with the owner's approval.

The app is first of all for the owner's own use, then released publicly on **Google Play and the App Store**
so that **anyone with a small shop** can use it. Therefore it must be understandable by ordinary,
non-technical people.

### Goals (in priority order)
1. **Data entry must be extremely fast and effortless.** (See section 6 — this is the most important goal.)
2. Correct numbers: stock, revenue, profit — the user must be able to trust them.
3. Data never silently disappears; backup/restore is easy.
4. Clean, calm, distinctive UI with its own design system — not a generic template look.
5. Works fully offline. No account, no server, no sign-up.

### Non-goals (for now)
- Cloud sync, multi-device, multi-user/staff accounts.
- Multi-currency conversion (single app currency only, see section 9).
- Barcode scanning, payment processing, e-commerce integrations, taxes/invoicing.
- Any backend or analytics that collects user data.

---

## 2. Target users

- Small online/offline sellers of **any kind of goods** (clothes, shoes, medicine, books, stationery, electronics, toys…), often 1–2 people.
- Non-technical, may be older, may use a cheap phone, may enter data quickly between customer chats.
- Primary language: **Uzbek (Latin)**; also Russian; English later. Money mostly in **UZS (so'm)**.
- Debts ("nasiya") are rare but must be supported.

---

## 3. Domain model

Use stable IDs (UUID or autoincrement) — never identify products by name. Renaming a product must update it
everywhere in history.

### Product (catalog)
- `id`, `name` (required, unique case-insensitive), `sku?` (optional free text),
  `minStock?` (optional low-stock threshold), `isArchived` (bool), `createdAt`.
  `photoPath?` arrives with product photos in **release 1.1** (added by a migration then).
- Products with history are **archived, never hard-deleted**.
- **Deliberately NOT in the first release (owner decision):** product categories/tags, variants (size/color), units other than pieces, expiry/batch tracking, receipts/invoices. Users model variants as separate products (e.g. "T-shirt M", "T-shirt L"). Do not add fields or UI for these without approval.

### Purchase ("Olindi" / Bought)
- `id`, `productId`, `quantity` (int > 0), `unitPrice` (money, ≥ 0), `date` (default = today, editable),
  `note?`, `supplier?` (optional free text), `isOpeningStock` (bool, default false — see §4.7), `createdAt`, `updatedAt`.

### Sale ("Sotildi" / Sold)
- `id`, `productId`, `quantity` (int > 0), `unitPrice` (money, ≥ 0), `date` (default = today, editable),
  `channel?` (free text with remembered suggestions: Instagram, Telegram, shop, marketplace…),
  `paymentStatus` (`paid` | `owed`), `customerName?` (needed when owed), `dueDate?` (optional, only for owed), `note?`,
  `createdAt`, `updatedAt`.
- Cost snapshot (unit cost at time of sale) is **derived** from the stock ledger — see section 4.

### Debt payment (for owed sales)
- `id`, `saleId`, `amount`, `date`. A sale is fully paid when the sum of payments ≥ its total.

### Expense ("Xarajat")
- `id`, `amount`, `category` (user-editable list: delivery, packaging, ads, marketplace fee, rent, other),
  `date`, `note?`.

### Return ("Qaytarish")
- `id`, `saleId`, `quantity`, `date`, `note?`. Increases stock back at the original sale's cost, and reduces revenue
  and cost of sold items.

### Stock adjustment ("Qoldiqni tuzatish")
- `id`, `productId`, `quantityDelta` (can be negative), `reason` (`count_correction` | `damaged` | `lost` | `gift` | `other`),
  `date`, `note?`. Losses are valued at the product's average cost and counted as a loss in the month's profit.

### Settings
- `currencyCode`, `currencySymbol`, `language`, `lastBackupAt`, `reopenedMonth?` (see §4.7 — replaces the earlier
  `lockedThroughMonth?`), `remindersEnabled`, `onboardingDone`. `pinEnabled` arrives with the PIN lock in **release 1.1**.

---

## 4. Business rules (the "brain" of the app)

### 4.1 One database, months are a *view*
- All records live in **one** database with dates. A "month" is only a filter over dates.
- Consequences: old months are archived automatically; **stock carries over** to the next month automatically;
  nothing is "created" or copied when a new month starts (the dashboard simply shows the new, empty month).

### 4.2 Cost method: moving weighted average
- Process stock events in chronological order. On each purchase of product P:
  `newAvgCost = (oldQty * oldAvgCost + buyQty * buyPrice) / (oldQty + buyQty)`.
- Each sale takes the average cost **at that moment** as its unit cost (cost of the item sold).
- Editing/deleting any historical record **recomputes** the derived values chronologically.
  Prefer deriving over storing duplicated numbers; if caching is needed, it must be invalidated correctly.
- Rounding: round to the smallest currency unit when snapshotting costs; be consistent.

### 4.3 Dashboard formulas (per selected month)
- **Sales (revenue)** = Σ(sale.qty × sale.unitPrice) − returns. Owed sales count as sales (shown separately as "owed").
- **Cost of sold items** = Σ(sale.qty × unit cost at sale) − cost of returned items.
- **Profit** = Sales − Cost of sold items − Losses (damaged/lost adjustments).
- **Expenses** = Σ expenses in the month.
- **Net profit** = Profit − Expenses.
- **Bought this month** = Σ(purchase.qty × purchase.unitPrice).
- **Stock left (now / at end of month)** = quantity and value at cost per product and in total.
- **Owed to me** = Σ unpaid parts of owed sales (all-time, shown on dashboard).

> **Important:** profit is NOT `sales − purchases`. Unsold stock is an asset, not a loss. The UI should make this
> obvious (e.g., show "Bought" and "Stock left" next to "Profit" so users understand why numbers differ).

### 4.4 Editing and locking
- Everything (name, price, quantity, date) is editable in the **current month**.
- Past months: **read-only (locked)** with a visible "Month closed" state; reopening a month requires an explicit confirmation.
  **✅ Decided by owner (2026-12-06).**
- Editing a record immediately updates stock, cost, and dashboards.

### 4.5 Safety rules
- Selling more than current stock: **allow, but warn** ("Only 3 in stock") and mark the record "needs review".
  Never block the user mid-sale. **✅ Decided by owner (2026-12-06).**
- Destructive actions (delete product/record) use **Undo snackbar** where possible; real confirmation dialogs only
  for irreversible or high-impact actions (restore from backup that replaces data, reopening a closed month).
- Products with history cannot be deleted, only archived.

### 4.6 Money handling
- **Never use floating point (`double`) for money.** Store as integers in minor units (UZS has no practical decimals,
  but other currencies need cents). Use a small `Money` value class; format with `intl`.
- Quantities are **whole numbers (pieces)** in this release. Goods sold by weight/length/volume or in packs are out of scope unless the owner approves (section 13).
- All amounts use one **fixed scale of 2** (minor units = ×100) regardless of currency, so a symbol-only currency change
  never changes a stored number. UZS hides decimals in the UI.

### 4.7 Edge-case rules (✅ decided 2026-12-07 — chosen by the assistant under the owner's delegation)
1. **Same-date order.** Dates have no time. On one date, inflows (purchases, positive adjustments, returns) are processed
   before outflows (sales, negative adjustments); a return is always processed after its own sale; ties by `createdAt`.
2. **Overselling.** Allowed (rule 4.5). Cost of a sale = the product's last known average cost; if the product was never
   bought, cost 0 and the sale is flagged **needs review** (derived, not stored). Home shows "N sales need checking";
   entering the missing purchase on an earlier/same date clears the flag. When a purchase arrives while stock ≤ 0,
   the new average cost = that purchase's price.
3. **Opening stock.** Goods already on the shelf when the user starts are entered through **Bought** with the
   "Opening stock" toggle (under "More"). They count for stock and cost, but are **excluded from "Bought this month"**.
4. **Adjustments.** Every negative adjustment (any reason) is a loss valued at the current average cost. A positive
   adjustment adds stock at the current average cost and reduces the month's losses (net losses may become a gain).
5. **Returns** are booked in the **month of the return date** (closed months never change). Stock comes back at the
   original sale's unit cost; revenue and cost of sold items drop in that month. Return qty ≤ sold − already returned.
   A sale's quantity can't be edited below its returned quantity.
6. **Owed sales.** Sale total = (qty − returned) × unit price. A return reduces the debt. If payments exceed the new
   total, outstanding = 0 and the sale shows "overpaid by X" (the refund happens outside the app).
   When "Owed" is on, an optional **"Paid now"** amount creates a same-day payment.
   A **lump-sum payment** from a customer is applied to that customer's oldest owed sales first (one payment row per
   sale) and is capped at the customer's total outstanding, with an inline note.
7. **Month lock.** A month locks automatically after the **5th day of the next month** (grace period for late entries
   from the paper notebook). Reopening needs an explicit confirmation that warns that later months' numbers may change.
   Only one month can be reopened at a time (`reopenedMonth`); it stays open until the user closes it again.
   Dates inside locked months are disabled in date pickers (with a plain hint), so no record can be moved into them;
   records of locked months can't be edited or deleted.
8. **Deleting.** Deleting a sale also deletes its payments and returns; one Undo restores everything. Products with
   history are archived, never deleted. Typing the name of an archived product offers "Restore" instead of a duplicate.
9. **Reminders.** For a due date: 09:00 local time on the due date and 09:00 the day before; times already past are
   skipped; reminders are cancelled when the sale is fully paid or deleted, and rescheduled on edit, restore, and
   time-zone change.
10. **CSV export** (for Excel in uz/ru locales): UTF-8 with BOM, `;` delimiter, decimal comma, no thousands separators
    (the file's layout: §4.7.18).
11. **Currencies at onboarding:** UZS (default), USD, EUR, RUB, KZT, KGS, TJS, TRY.
12. **Clarifications (✅ decided 2026-12-07 while building the domain core, #32):**
    - Any inflow while stock ≤ 0 — purchase, return or positive adjustment — sets the average cost to that inflow's unit
      cost (generalizes rule 2). A positive adjustment of a product that never had a cost adds stock at cost 0 (the UI
      points to "Bought → Opening stock" instead).
    - Record dates can't be in the future (date pickers end at today); due dates can.
    - "Stock left" totals add up products with stock > 0 only; oversold products (negative stock) are shown per product
      and through "needs review", never subtracted from the total.
    - A return dated on its sale's date is processed after that day's sales; a return is dated on or after its sale,
      and a sale's date can't move past its earliest return. Several partial returns of one sale restore exactly the
      sale's cost in total (cumulative split).
    - "N sales need checking" on Home counts all-time flagged sales; each month summary also knows its own count.
    - Reopening a month while another one is reopened closes the other one (one confirmation covers both).
    - "Paid now" must be > 0 and ≤ the sale total.
    - Money display: the symbol goes after the number with a no-break space; decimals only when the amount has a
      fraction (USD and EUR always show 2); negatives use "−". **UZS never shows decimals:** a computed amount with a
      fraction (average costs, stock value, profit) is rounded half away from zero for display only — stored and
      calculated values keep both decimals; a rounding to 0 shows "0", never "−0" (#36). UZS is typed in whole so'm. Typed amounts accept
      spaces/NBSP/dots/commas as grouping; a final `,`/`.` with 1–2 digits is the decimal separator; ambiguous input
      ("1,234,5") is rejected inline.
    - Input limits: amounts up to 9 999 999 999.99, quantities up to 999 999 pieces (keeps all math far from 64-bit
      overflow).
    - Name matching (products, customers) also folds Russian "ё" to "е".
13. **Data-layer rules (✅ decided 2026-12-07 while building the database, #33):**
    - Every write is re-checked inside its database transaction with the same pure rules the forms use; a broken rule
      refuses the whole write (nothing is half-saved).
    - The month lock covers every dated record — purchases, sales, returns, adjustments, debt payments, expenses.
      A sale can be deleted only if its returns and payments are all in open months too.
    - **Undo of a delete ignores the month lock** (it restores the state from moments ago; refusing it at midnight of
      the 6th could lose data). Every other rule still applies; undoing twice changes nothing.
    - Debt payments are dated on or after their sale; a sale's date can't move past its earliest payment (like
      returns). A single payment can't exceed what is still owed. A lump sum is spread only over the customer's sales
      dated on or before the payment date.
    - Switching an owed sale to "paid" keeps its payments (ignored while paid, counted again if it becomes owed).
    - A due date is only for owed sales and can't be before the sale date.
    - No new record can point at an archived product or expense category; existing records stay editable. Product
      names are unique across active and archived products (typing an archived name offers "Restore").
    - Expense categories are archived, never deleted; the last active one can't be archived. Category names are not
      forced unique (default names are localized).
    - Text: single-line fields (names, SKU, channel, supplier, customer, category) up to 100 characters, trimmed with
      inner spaces collapsed; notes up to 1 000 characters, trimmed, line breaks kept; empty text is stored as nothing.
      Currency symbol up to 8 characters.
    - A database file written by a newer app version (e.g. a phone backup restored onto an older install) is never
      opened or changed: the app shows "update the app" instead. Any other open failure shows a plain error screen;
      the file is never deleted or recreated automatically.

14. **Entry form and products (✅ decided 2026-12-07 while building quick add and products, #35):**
    - **Price prefill** = the price of the product's chronologically last sale (Sold) or purchase (Bought) — by date,
      then entry order. A price the user typed is never replaced when the product or the type changes.
    - **Recent chips** (max 6, active products): last used for the selected type first, then last used for the other
      type, then the newest never-used products.
    - **Search** matches the name or the SKU (same normalization as `name_key`); names that start with the text first.
    - **"Add 'xyz' as a new product"** creates the product right away (an explicit action); "Restore 'xyz'" restores it
      right away. A typed name that already exists picks that product instead of creating a duplicate.
    - **Oversell warning** compares the quantity with the stock **as of the record date**; never blocks Save.
    - **After Save** the sheet closes and a snackbar offers Undo. **"Add another"** (second footer button) saves, keeps
      the sheet open with an inline "Saved — Undo" line, keeps type, date, channel, supplier and "Opening stock", clears
      the rest and puts the cursor in the product search. The selected type (Sold / Bought) stays for the next entry.
    - **Undo of a save** deletes the record (a sale with its "paid now" payment). If its month closed in between
      (midnight of the 6th), the database refuses, the record stays and the user is told — nothing is lost.
    - **Draft:** kept in memory while the app runs (survives dismissing the sheet). On reopening, a product archived or
      deleted meanwhile and a picked date whose month closed meanwhile are dropped; "today" is never stored, so a draft
      never sticks to yesterday.
    - Problems are shown inline after the first Save tap; "More" opens by itself when a problem is inside it.
    - **Date pickers:** a calendar on both platforms (it can disable single days — closed months and the future; a
      wheel can only limit a range), with the hint "closed months can't be picked". Due dates: from the sale date up to
      5 years ahead.
    - **Products list:** alphabetical; stock on the right (oversold stock in the warning colour with "−"); detail line
      "cost · sells · profit N%" where **profit % = (last selling price − average cost) ÷ last selling price**, whole
      percent; "Running low" when a threshold is set and stock ≤ it. Archived products sit behind an "Archived" filter
      (shown only when there are any).
    - **Product detail:** in stock, stock value, average cost, last selling price, profit per piece (+ %); history of
      purchases, sales, returns and adjustments, newest first. With history → "Move to archive" (Undo); without →
      "Delete product" (Undo). Edit: name, code (SKU), low-stock threshold (empty = no alert, 0 allowed). Duplicate names
      are explained while typing; an archived name offers "Restore".
    - The quick-add "More" link to Expense / Owed payment / Return appears with those forms (Phase 8) — no dead links
      before that; the Archive tab was a temporary placeholder until Phase 7 (§4.7.16), More lists what exists so far.

15. **Home, History, edit and delete (✅ decided 2026-12-07 while building Home and History, #36):**
    - **Home:** ‹ month › (months before the first record and after the current one can't be reached; a past month
      shows "Month closed"); hero **Profit** with a caption that says what it is ("Sales − cost of goods sold", plus
      the stock corrections when the month has any); then Sales (with returns) | Bought · Stock left | Owed to me ·
      Expenses | Net profit. **"Owed to me" shows on the current month only** (it is an all-time "now" number).
      "N sales need checking" (all-time) opens History filtered to those sales. The current month lists **today's**
      records; a past month lists **all its records** under date headers; "See all" opens History filtered to the
      shown month. An empty notebook shows one action: "Add a record".
    - **History** (Home → See all, and More → History): every record type, newest first, under date headers. Search
      matches the product name or SKU, the customer, the supplier, the note and the expense category. Filters: type
      (only the types that exist), product (with search, archived included), **month** (All time or one month — a
      free date range is not needed for a monthly notebook), "Needs checking" (shown when any sale is flagged), and
      Clear (keeps the search). Filter chips **wrap** instead of scrolling sideways, so every active filter stays in
      sight when History opens already filtered. Filtering runs in memory over the loaded book; rows are built lazily.
    - **Tap a record → the same quick-add sheet, prefilled** (sales and purchases), titled "Edit sale/purchase"; the
      type can't change; "Paid now" is hidden (payments are managed in Owed, Phase 8). Save → "Changes saved" + Undo
      (Undo puts the previous values back; refused with a message if the month closed meanwhile). The sheet's second
      button is **Delete**. A sale's quantity can't go below its returned pieces, and its date can't move after its
      earliest return or payment. The oversell warning counts the sale's own pieces as available. A price with a
      fraction (e.g. after a currency change) stays editable with its decimals.
    - **Swipe left deletes** (every record type) with a snackbar Undo; a sale goes **together with its payments and
      returns**, says so in the snackbar, and one Undo restores all of them. Screen readers get a "Delete" action.
    - **Records of a closed month** can't be swiped; tapping one explains "This month is closed: its records can't
      change." Returns, adjustments, payments and expenses have no edit form until Phase 8 (not tappable; deletable).
    - The product detail page uses the same record list (tap to edit, swipe to delete). The More tab lists History
      (more items arrive with their phases). Expense category names are localized (a user-renamed one shows as typed).

16. **Archive and the month lock (✅ decided 2026-12-07 while building the Archive, #37):**
    - **Archive** lists every past month, newest first: from the month of the first record (or the reopened month, if
      that is earlier) to last month. Months without records in between are listed too (their stock carried over);
      the current month lives on Home only. No past months yet → "No past months yet. When a month ends, its numbers
      stay here."
    - **A month card** shows the month's title and lock status, then Profit | Net profit and Sales | Stock left (value
      and pieces); negative amounts in the loss colour with "−". The whole card is one button (one screen-reader
      node) and opens the **month dashboard** — the same layout as Home: lock state, hero Profit, numbers (no
      "Owed to me": it is an all-time "now" number), the month's own "N sales need checking", and all of its records
      under date headers; "See all" opens History filtered to the month inside the Archive tab.
    - **Status line** under the month title (Home's ‹ month ›, the Archive card and the month page): "Month closed"
      (lock icon), "Open until 5 December" while the month is inside its grace days, "Open for changes" when
      reopened; nothing for the current month.
    - **Reopening:** a closed month shows a small "Open month" button under its title; tapping a closed record says
      "This month is closed…" with the same "Open month" action. Both ask for confirmation: "Open November 2026 for
      changes?" — "Numbers of the months after it may change." and, when another month is open, "October 2026 will be
      closed again." (one confirmation covers both, §4.7.12).
    - **Closing:** the reopened month shows a banner "You opened this month for changes. Close it when you're done."
      with "Close month", which closes it at once — no confirmation (nothing is lost and it can be reopened any time).
    - A reopened month stays in the Archive even if all of its records were deleted since, so it can always be
      closed; a month without records before the first record leaves the Archive once it is closed again.
    - **The date moves on by itself:** screens refresh "today" at local midnight and whenever the app comes back to
      the foreground, so a new month starts on Home and a month that just locked (the 6th) shows as closed without a
      restart. Writes never rely on this — the database re-checks the lock with the clock (§4.7.13).
17. **Expenses, Owed, reminders, returns and stock corrections (✅ decided 2026-12-07 while building them, #38):**
    - **Where they live:** More lists History, Expenses, Owed, Settings (Export joins in Phase 9). Home's "Owed to me"
      tile opens Owed inside the Home tab (a tapped reminder lands there too). The quick-add sheet ends with "Also
      record: Expense · Debt payment · Return" (a link only appears when it can apply: someone owes / a sale has
      pieces left to return); the sheet closes and that record's own form opens. An edited sale offers "Return goods"
      and "Record payment" the same way. The product page has "Correct stock". Every record type opens its own form
      when tapped in any list (History, Home, product history, a customer's payments).
    - **One form pattern** for expenses, payments, returns and corrections: a sheet with the fields, the date row (the
      same calendar as quick add: closed months, future days and — for payments/returns — days before the sale
      disabled) and one Save; edit forms add Delete. Save → "Saved: …" / "Changes saved" / "Deleted: …" with Undo
      (undo of a new record = delete; of an edit = the old values; of a delete = restore with the same ids). Problems
      show inline after the first Save; a database refusal shows as a banner in plain words. A dismissed new-record
      form keeps what was typed while the app runs (per expense / per sale / per customer / per product).
    - **Expenses:** month list with ‹ month ›, month total, rows by category; the amount gets the keyboard; the
      category defaults to the last one used. **Categories:** rename (an unchanged default keeps its translated name),
      add, archive with Undo (the last active one can't be archived), restore from the archived list; archived
      categories keep their expenses and aren't offered for new ones.
    - **Owed** = customers who still owe or were overpaid (grouped by `name_key`; the newest spelling is shown):
      overdue first (longest overdue first), then the oldest debt first, overpaid-only last. Totals: owed to me and
      overdue. A customer row says since when, the next due date, "was due …" when overdue, overpaid amounts. **The
      customer page** lists their unpaid sales (what is left of each, its total, returns, due date or overdue) and
      their payments. "Record payment" = lump sum prefilled with everything owed (capped, with a note; spread oldest
      first, one payment per sale, only sales dated on or before the payment); tapping a sale pays that sale
      (prefilled with what is left on it; more than that is refused inline). A payment opens for editing (amount,
      date) and deleting; its limit leaves its own amount out. Fully paid customers leave Owed (their records stay in
      History).
    - **Returns:** picked from the sale (quick add → newest sales with pieces left, first 50 + search; or from the
      edited sale). The stepper stops at the pieces left (an edited return counts its own pieces); the form shows what
      the pieces were sold for and, for an owed sale, that the debt shrinks.
    - **Stock corrections:** reasons as chips — **recount** (the form takes the pieces counted and records the
      difference, up or down) or damaged / lost / gift / other (pieces that left). The change shows in pieces and at
      the average cost (loss or gain). Taking more than the stock warns but doesn't block (§4.5). A product never
      bought has no cost: a hint points to Bought → Opening stock. An edited correction opens as entered (a positive
      one as a recount).
    - **Reminders (§4.7.9):** one reminder per customer and due date (their sales due that day share it), at 09:00 the
      day before ("Ali aka: payment due tomorrow") and on the day ("… due today"), body "Owes 120 000 soʻm"; tapping
      it opens the customer. The pending set is planned from the book and replaced whenever the book, the day, the
      language or the setting changes, and on every app start / resume (a time-zone change reschedules at the same
      wall-clock time); at most the 60 soonest are pending (iOS keeps 64). Android uses inexact alarms (no exact-alarm
      permission); a planned time that has passed is never scheduled.
    - **Permission** is asked when a due date is picked, at most once per app run, only while reminders are on —
      never at first launch. The explanation is the line under the due date ("Reminder the day before and on the day,
      around 9:00" — Android may deliver a little late); no extra pre-prompt screen (it would slow the entry form).
      Refused → the line says notifications are off on the phone, Settings shows a banner with "Open settings";
      nothing else changes. "Refused" means asked before and not allowed: the phones report "never asked" the same
      way as "refused", so the app remembers on the phone (a marker file in the app's cache folder, not in the book
      and never in a phone backup — a restored backup on another phone starts unasked; if the system clears the
      cache, the app may ask once more) that it asked; never asked → no "off" line or banner, and
      none while the system prompt is up. When the permission changes (allowed at the prompt or later in the
      phone's settings) every reminder is scheduled again — iOS drops the ones scheduled before. **Settings → Debt
      reminders** off cancels every pending reminder; on asks for permission if the phone doesn't allow them yet.

18. **Backup, restore, the nudge and the CSV export (✅ decided 2026-12-08 while building them, #39):**
    - **The backup file** is one UTF-8 JSON file, `sotuv-daftari-backup-YYYY-MM-DD.json`: `format`
      (`sotuv_daftari_backup`), `kind` (backup / safety copy), `schemaVersion` (1), `appVersion`, `exportedAt` (UTC),
      `moneyScale` (2), `currency`, the settings (currency and symbol, language, last backup, reopened month,
      reminders on/off) and every table with its ids. Dates are `yyyymmdd`, instants UTC milliseconds, money integer
      minor units; empty values are left out; derived values (name keys, stock, costs, profit) are not stored — they
      are rebuilt from the records.
    - **Save:** More → Settings → **Backup** → "Save a backup" (or the button on Home's nudge) → the system share
      sheet (Telegram, Google Drive, Files, mail…). "Last backup" moves on only when the share sheet reports the file
      was sent somewhere; a dismissed sheet changes nothing. The file is built off the main thread.
    - **Restore:** "Restore from a file" → the system file picker → the whole file is checked before anything
      changes. Not a backup (another kind of file, over 64 MB, not UTF-8 text), made by a newer app version, or
      damaged (cut short, broken links between records, impossible values, duplicate names) → a plain message ending
      "Nothing was changed". A good file opens a preview that can't be swiped away: saved when, products, records,
      date range, currency, and — when the phone has data — a warning that this phone's products and records will be
      replaced and kept. **Restore** (destructive) / Cancel; nothing can be touched while it runs.
    - **Safety copy:** before a non-empty book is replaced, it is written with the settings as a backup file of kind
      "safety copy" into the app's private folder (one copy, the latest replaces the earlier; written to a temporary
      file first, then renamed). If it can't be written, nothing is restored ("free some space and try again"). The
      book is then replaced in **one transaction** — all or nothing, original ids kept, name keys rebuilt — so a
      failure leaves the phone's data as it was.
    - **After a restore** the whole app starts over on Home (open screens, forms, drafts and the quick-add draft are
      dropped — their ids may mean other records now): "Backup restored" with **Undo**, which puts the safety copy
      back (offered only when this restore made one; the Undo's own "Earlier data put back" has no Undo). The copy
      stays on the Backup screen as "Data from before the last restore" (date, time) → the same preview → restore.
      Reminders are re-planned from the new book; a restored phone counts as set up (no onboarding).
    - **Settings from a file:** currency and symbol, language, reopened month and reminders on/off come from the
      file; "Last backup" becomes the file's time (the file is a backup). Putting a safety copy back restores the
      phone's own "Last backup".
    - **Nudge on Home:** an empty book → none; never backed up → from 30 days after the first entry ("No backup yet:
      your records are only on this phone"); backed up → when the last backup was 30 or more days ago in the phone's
      calendar **and** something was entered or edited after it ("Last backup: N days ago"); both with "Save a
      backup" (the same share flow). Settings → Backup shows "Last backup: Today / Yesterday / date / Never".
    - **CSV export:** More → **Export to Excel** lists the months that have records, newest first, with their record
      count → tap → `sotuv-daftari-YYYY-MM.csv` through the share sheet. Rule 10 (UTF-8 with BOM, `;`, decimal comma,
      no thousands separators) plus: CRLF line ends, ASCII minus, dates `dd.MM.yyyy`, labels in the app language.
      First the title (month and currency symbol) and the month's numbers — sales, cost of goods sold, stock
      corrections (only when not zero), profit, expenses, net profit, bought, stock left — then a blank line and one
      row per record, oldest first: date, type, product, code, quantity, price, amount, cost, profit,
      customer/supplier, where sold, payment, due date, category, note. A return's amount, cost and profit are
      negative; a stock correction's amount and profit are its value; the profit column adds up to the month's
      profit. Amounts keep their tiyins (exact; Home rounds UZS to whole so'm for display only). Text that starts with
      `=`, `+`, `-`, `@`, a tab or a carriage return gets a leading `'` (spreadsheets would run it as a formula); fields
      with `;`, quotes, line breaks or leading/trailing spaces are quoted.
    - **Records written together** (a sale and the payment taken with it share one entry time) are ordered by kind:
      the payment comes after its sale — above it in History (newest first), below it in the CSV.
    - **Phone backups (§10):** Android Auto Backup and device transfer include only the database file and its
      journal — the restore safety copy, shared files and the notification marker stay out. iOS keeps the database
      and the safety copy in Application Support (part of the phone's backup); the notification marker is in the
      cache folder, which is never backed up.
19. **First launch, Settings and empty states (✅ decided 2026-12-08 while building them, #41):**
    - **When the first-launch screens show:** only while the book is not set up (`onboardingDone`). A book that
      already holds products or records counts as set up without them — the flag is written before the first frame
      (installs from before onboarding, a phone backup the system put back); a failed read opens Home, never the
      first-launch screens over data. A restored backup is set up (§4.7.18).
    - **The three screens:** (1) app name, one line on what it does, the languages (each in its own words; a tap
      switches the app at once and is saved) and "Moving from another phone? Restore from a backup" (the Backup
      restore flow; success goes straight to Home); (2) the currency list of rule 11 with each sign, so'm checked,
      a tap saved at once; (3) an optional first product name with the hint that goods already on the shelf go in
      through + → Bought → More → "Opening stock" (rule 3), and **Start**: saves the product when a name is typed
      (once, even when Start is retried), marks the book set up and opens Home. Back steps through 3 → 2 → 1; once
      set up, the first-launch screens can't be reached again (a one-way door, also for links).
    - **Currency sign:** the sign is the currency's own in the app language ("soʻm" / "сум", "som" / "сом",
      "somoni" / "сомони"; others are the same in both). Changing the language rewrites a sign that is one of the
      currency's own; any other sign (e.g. from an old backup) is kept. There is no free-text sign field.
    - **Settings:** Language · Currency · Backup · Debt reminders · Expense categories · About the app · Privacy
      policy. Currency opens a sheet with the warning "Only the sign next to amounts changes … nothing is converted"
      above the list; a tap saves and closes; the current one writes nothing. About: name, version ("1.0.0 (1)"),
      what the app does, "records stay on this phone", Licenses (the platform page, fonts included). The privacy
      policy is plain text: what is kept (on the phone only, customer names included), what the app doesn't do (no
      servers, ads, analytics or tracking), backups (only where the user sends them; the phone's own iCloud /
      Google backup may include the data), reminders (planned on the phone), deleting (removing the app deletes the
      data; saved backup files stay where they were put). The same text is hosted for the stores (Phase 11.4).
    - **Empty states:** every list says what will appear there, and offers the one action that fills it where one
      exists (Home and History: "Add a record"; Products: "Add product"; Expenses: "Add expense"); Archive, Owed and
      Export explain where their rows come from.
    - **Long text and small screens:** a record's amount (or its detail) shares the line with the name while it
      leaves the name two fifths of the width; otherwise it moves under it, aligned to the end — amounts are never
      cut. Every screen is checked at 320 × 568 and 360 × 640 with 1.3× text in uz and ru with long names and
      the largest amounts.

---

## 5. Screens & features

**Release 1.0** = everything below **except** items marked **(1.1)**, which ship in a quick follow-up update
(decision #28: ship fast and simple). Release 1.1 = Insights, PDF export, PIN/biometric lock, compare-months chart,
product photos (+ photos inside the backup zip).

Navigation: bottom bar with **5 items max**: Home · Products · (center big "+" quick-add) · Archive · More.
"More" holds: History, Expenses, Owed, Export (CSV), Settings. The "Owed to me" tile on Home also opens Owed.
Keep wording plain and short.

1. **Home / Dashboard (current month)**
   - Month switcher at top (‹ December 2026 ›).
   - Hero number: **Profit**. Under it: Sales, Bought, Expenses, Net profit, Stock left (qty + value), Owed to me.
   - Today's activity list below (latest sales/purchases) with tap-to-edit.
2. **Quick add (bottom sheet from anywhere)** — two large buttons: **Sold** and **Bought**
   (also Expense, Owed payment, Return via a small "More" link). See section 6.
3. **Products** — list with stock left, average cost, selling price hint, margin %. Search. Low-stock highlight.
   Tap → product detail (history of purchases/sales, stock adjustments).
4. **History / Records** — chronological list of all records with filters (type, product, month — see §4.7.15), search, swipe actions.
5. **Expenses** — list + add; categories editable.
6. **Owed (Nasiya)** — who owes how much, since when; optional **due date**; mark paid / partial payment; overdue items are
   highlighted. **Local notification reminders** (✅ owner decision): when a due date is set, the app schedules a local notification
   (✅ owner confirmed: on the due date at 09:00 and 1 day before). Reminders can be turned off in Settings.
   Ask for notification permission **only at the moment the user first sets a due date** (never at first launch), explain why in plain words,
   and the app must keep working normally if permission is denied. Local notifications only — no push server.
7. **Archive** — list of past months as cards (Sales, Profit, Net profit, Stock left). Tap → same dashboard layout
   for that month (read-only), including full record list. Compare months chart **(1.1)**.
8. **Reports** — export month as **CSV** (opens in Excel; rules in §4.7) via the system share sheet. **PDF (1.1).**
   No `.xlsx` writer.
9. **Insights (1.1)** — best sellers, highest margin, "dead stock" (no sales for N days, default 30), simple monthly comparison chart.
10. **Settings** — currency, language, backup/restore, expense categories, reminders on/off, about + privacy policy
    (privacy policy shown in-app as text; the same text is hosted for the store URL). PIN/biometric lock **(1.1)**.
11. **Onboarding (first launch, ≤ 3 quick screens)** — pick language, pick currency (once), optionally add first product.
    Friendly empty states everywhere ("Add your first product" with one clear button).

---

## 6. UX principles — **this is the most important section**

The owner's words: *the app must be convenient for ordinary people, understandable, and above all data entry must be
very easy. The user must not search for things or go through several steps. Very simple, clear UX.*

### 6.1 Hard targets
- Recording a typical sale: **≤ 3 taps and ≤ 1 screen** (open quick add → pick product → Save).
- Reaching "add" from any main screen: **1 tap**.
- No multi-step wizards for recording data. **One form, one screen, everything visible, one Save button.**

### 6.2 Rules for the entry form
- Opens as a **bottom sheet** over the current screen (no navigation away, no lost context).
- Fields in this order: **Product → Quantity → Price → (Date shown as "Today", tappable) → Save.**
- **Product picker:** search field focused automatically; *recently/frequently used products first* as tappable chips;
  if the typed name doesn't exist → inline option "Add 'xyz' as new product" **inside the same flow** (no separate screen).
- **Smart defaults:** quantity = 1; price prefilled from the **last sale price** (for Sold) or **last purchase price**
  (for Bought) of that product; payment = Paid; date = today.
- **Optional fields collapsed** under a single "More" row (note, channel, customer, owed). Never show rarely used fields by default.
- **Numeric input:** numeric keypad, live thousands separators while typing (1 500 000), large touch-friendly +/- stepper for quantity.
- **Save button always visible** above the keyboard. After saving: confirmation via snackbar with **Undo**, and a clear
  "Add another" path (sheet can stay open with product cleared) — no extra confirmation dialogs.
- Validation is gentle and inline (never a blocking popup), explains in plain words.

### 6.3 General UX rules
- **Numbers first.** Users open the app to see how they are doing; the hero profit number must be readable at a glance.
- **Plain language, no accounting jargon.** Use the owner's everyday words (glossary below). Never show "COGS", "margin", "inventory valuation" unlabeled.
- **Everything editable in place:** tap any record → same sheet, prefilled → edit → Save. Swipe for delete with Undo.
- **One obvious primary action per screen.** Don't hide key actions in menus or overflow icons.
- **Forgiving:** Undo over "Are you sure?"; autosave drafts if the sheet is dismissed accidentally.
- **Fast and offline:** instant response, no spinners for local data, large lists lazily loaded/paginated. If the
  book still isn't loaded after 0.4 s (a big book on a slow phone), the screen shows one quiet spinner, announced
  to screen readers, instead of staying blank (#43).
- **Accessible:** touch targets ≥ 48dp, contrast ≥ WCAG AA, supports system text scaling up to at least 130% without breaking layouts,
  doesn't rely on color alone (profit/loss also shown with sign/icon), screen-reader labels.
- **Translation-safe layouts:** Uzbek/Russian strings are longer than English; no fixed-width labels that truncate.

### 6.4 User-facing glossary (use these concepts, translate naturally)

| Uzbek (owner's word) | English meaning in code/docs | Notes |
|---|---|---|
| Olindi | Bought | Stock coming in |
| Sotildi | Sold | Stock going out |
| Foyda | Profit | Sales − cost of sold items (− losses) |
| Sof foyda | Net profit | Profit − expenses |
| Qoldiq | Stock left | Quantity and value |
| Xarajat | Expense | |
| Nasiya | Owed / on credit | Customer will pay later |
| Qaytarish | Return | |
| Arxiv | Archive | Past months |

All user-facing strings must go through localization files (ARB). **No hard-coded strings in widgets.**
Uzbek wording must be reviewed by a native speaker (the owner) before release.

---

## 7. Design system (must exist BEFORE building screens)

The owner requires **its own design system** and explicitly does **not** want generic "AI slop" UI.

### 7.1 Process
1. First, propose the design direction (mood, palette, typography, 2–3 sample screens as mockups) and **show it to the owner**.
   (Since decision #31 the assistant picks the direction itself; the proposal page is shared for a look and work continues
   unless the owner objects. Tokens are centralized, so a later change of colors/fonts is cheap.)
2. Then implement as a Flutter theme + reusable component library (`design_system/` package/folder): design tokens, `ThemeData`
   extensions, and components. **Screens must use only tokens and shared components — no ad-hoc colors, font sizes, or magic numbers.**

### 7.2 What the design system must define
- **Color tokens** (semantic, not just raw): background, surface, text primary/secondary, accent, income/positive, loss/negative,
  warning, border, disabled — for **light and dark** themes. Meets AA contrast.
- **Typography scale** with a deliberate font choice supporting **Latin + Cyrillic + Uzbek diacritics (oʻ, gʻ)**.
  Use **tabular (monospaced) figures** for money so columns align. Large "hero number" style.
- **Spacing scale** (4/8 pt grid), **radius scale**, **elevation/border rules**, **icon set** (one consistent family, no emoji as icons).
- **Components:** primary/secondary buttons, quick-add sheet, money input, quantity stepper, product chip/picker, record row,
  stat tile, month switcher, empty state, snackbar with undo, dialog, list header, tab bar, chart styles.
- **States** for every component: default, pressed, focused, disabled, error, loading, empty.
- **Motion:** minimal, purposeful, fast (≤ 200 ms), respects "reduce motion".

### 7.3 Anti-"AI slop" guidance (what to avoid)
- Unmodified default Material 3 look; purple/blue gradient hero cards; glassmorphism; neon glows.
- Every element in a rounded card with a soft shadow; decorative stock illustrations; emoji used as UI icons.
- Centered marketing-style headings inside a utility app; filler copy; random "dashboard" widgets that show no real insight.
- Inconsistent radii, shadows, and spacing between screens.

### 7.4 Suggested direction (to be confirmed — owner approval required)
The owner currently uses a **paper notebook / ledger**. A calm, confident, "tidy ledger" feel fits well: restrained palette with
one strong accent, generous whitespace, strong typographic hierarchy, numbers as the visual hero, subtle borders over heavy shadows,
friendly, professional, and **industry-neutral** (it must feel right for a pharmacy stall, a clothes shop, and a bookshop alike). This is only a starting idea — propose alternatives if better.
**✅ Chosen 2026-12-07 (#34):** this direction, built as tokens + components; details in §13 #34.

---

## 8. Technical stack

- **Framework:** Flutter (stable channel), Dart null-safe, targets **Android and iOS** (both stores).
- **State management: Cubit / `flutter_bloc` (BLoC library).** ✅ Owner decision: **do NOT use Riverpod.**
  - One Cubit per feature/screen; use full `Bloc` with events only where event-driven logic genuinely helps.
  - **Immutable states with `equatable`** (✅ decided; do not add Freezed/build_runner without approval).
  - Test with `bloc_test`.
- **Local database:** **SQLite via Drift** (preferred) or `sqflite` — a real relational DB is needed for reports and stock math.
  *Not* `shared_preferences`/JSON files for core data. Schema versioned with proper **migrations** from day one.
- **Architecture:** feature-first folders, layers: `presentation (UI + Cubits)` → `domain (entities, use cases, pure calculation logic)`
  → `data (repositories, Drift DAOs)`. **All profit/stock/cost math lives in pure Dart domain code with unit tests**, independent of UI.
- **Dependency injection:** `get_it` (✅ decided; owner delegated technical details — if it causes problems, ask before switching).
- **Suggested packages (confirm before adding any package):** `flutter_bloc`, `equatable`, `drift` (~~+ `sqlite3_flutter_libs`~~ — see the final set below),
  `intl` + `flutter_localizations`, `fl_chart`, `share_plus`, `file_picker`, `path_provider`, `pdf` (+ `printing`),
  `local_auth`, `package_info_plus`, `get_it`, `flutter_local_notifications` (+ `timezone`), `bloc_test`, `mocktail`,
  `go_router` (✅ approved 2026-12-06).
  **✅ Final package set (2026-12-07):**
  - Release 1.0: `flutter_bloc`, `equatable`, `get_it`, `drift`, `path_provider`, `path`, `intl`, `flutter_localizations`,
    `go_router`, `flutter_local_notifications`, `timezone`, `flutter_timezone`, `share_plus`, `file_picker`,
    `package_info_plus`; dev: `drift_dev` + `build_runner` (**only** for Drift codegen — still no Freezed), `bloc_test`,
    `mocktail`, `flutter_lints`. App font and one icon family are bundled/chosen in the design-system phase.
  - **`sqlite3_flutter_libs` is NOT used:** it is end-of-life (`0.6.0+eol`, "no longer does anything"); `sqlite3` 3.x
    bundles SQLite itself through Dart build hooks.
  - Release 1.1: `fl_chart`, `pdf`, `printing`, `local_auth`, `flutter_secure_storage` (PIN hash, outside DB/backups),
    `image_picker`, `archive` (zip backup with photos).
  Prefer inexact scheduled notifications (avoid exact-alarm permissions); on Android 13+ request `POST_NOTIFICATIONS` contextually.
- **Platform:** fully offline; no backend; no network permission needed unless a feature requires it; **local notifications only** (debt reminders, no push server); no third-party analytics
  or ads SDKs that collect personal data.
- **Testing priorities:** (1) unit tests for the stock/average-cost/profit engine including edits, deletions, returns, adjustments,
  month boundaries and rounding; (2) migration tests; (3) widget tests for the quick-add flow; (4) manual QA on low-end devices.
- **Performance:** instant startup, list virtualization, DB indexes on `date` and `productId`, avoid recomputing everything on each frame.

---

## 9. Currency

- On **first launch**, the user picks the app currency **once** (default **UZS / so'm**), and it can be changed later in Settings.
- Changing the currency changes the **symbol/format only** — **no conversion** of stored amounts. Show a clear warning explaining this.
- Money stored as integer minor units (section 4.6). Formatting follows locale + chosen currency.
- Mixed-currency purchases (e.g., buying in USD, selling in UZS) are **out of scope for this release**; may be added later
  (would require storing exchange rate per purchase). Do not build it without owner approval.

---

## 10. Data persistence, backup & restore

- Data lives in a local SQLite DB in the app's private storage. Closing/updating the app does **not** erase it.
- ⚠️ **Uninstalling the app, or losing/breaking the phone, deletes local data.** The owner's requirement is that data survives, so
  backup is a **core feature**, not an extra:
  - **Export backup:** one file (versioned JSON in 1.0; zipped together with product photos from 1.1) created and passed to the system **share sheet** so the
    user can save it to Google Drive / iCloud / Telegram / email / files — **no server needed**.
  - **Import/Restore:** pick a backup file → validate schema version → preview (counts, date range) → confirm → restore.
    Always create an automatic safety copy of current data before overwriting. (How it works: §4.7.18.)
  - **Reminder:** gentle nudge if no backup in 30 days; show "Last backup: …" in Settings and on Home when stale.
  - **CSV export** (opens in Excel) for human-readable data (separate from the restore format).
  - **Platform auto-backup is ENABLED** (✅ owner decision): allow Android Auto Backup and iCloud device backup to include the DB so data
    often restores automatically on a new phone. Manual export remains mandatory. The privacy policy and store data-safety answers must say
    that data may be backed up to the user's own phone cloud (Google/Apple). Handle restore correctly (DB migrations on restored older data,
    and exclude temporary/cache files and any PIN secrets from backup).
- Backup file format must be **versioned and forward-compatible** (include `schemaVersion`, `appVersion`, `exportedAt`).

---

## 11. Localization

- Languages: **Uzbek (Latin)** and **Russian** at launch (✅ owner decision); **English later**. Architecture ready for more languages.
- ARB files, ICU plurals, locale-aware number/date/currency formats. The app opens in **Uzbek** whatever the phone's
  language; the owner switches it in Settings → Language (and in onboarding, Phase 10) and the app changes at once,
  reminder texts included (✅ owner decision #40).
- Layouts tested with the longest language (Russian/Uzbek). No text baked into images.

---

## 12. Store release requirements (both stores)

- **Developer accounts:** ✅ the owner already has both the Apple Developer and Google Play developer accounts, and is a software developer himself.
- Needed for both: unique bundle/application ID, app icon, screenshots per device size, store description in each supported language,
  age rating/content questionnaire, **privacy policy URL** (state clearly: data stays on the device, no account, no tracking),
  Google Play **Data safety** form and Apple **App Privacy** answers consistent with the real behavior.
- **Minimum supported versions: Android 8.0+ (API 26) and iOS 15+** (✅ owner decision). Also respect each store's current target SDK /
  minimum requirements at release time; if a store or package forces a change, ask the owner.
- Release builds: signing keys stored safely (owner must keep a secure copy), versioning scheme, changelog.
- **✅ Decided 2026-12-08 while preparing the release (#42):**
  - **Icon:** an ink-blue square with a ledger page — two rows (a name, an amount), the double rule of a total and
    the total. One drawing (`tool/icons/make_icons.py`) makes every file: the iOS set, the Android adaptive icon
    (vector page on the ink-blue layer, 52 dp tall so a circle mask never cuts it) with a monochrome layer for
    themed icons, the notification icon (the white page, without the double rule that would be half a pixel), the
    Play icon and the feature graphics. Distinct from the similar Uzbek apps (open question 1).
  - **Launch:** only the app's canvas colour, light or dark — no logo on iOS (a launch screen looks like the first
    screen), the system splash on Android 12+ (the icon on the canvas colour). No white flash before a dark app.
  - **Listing:** the name stays **Sotuv daftari** in every language (the brand; it reads fine in Russian — resolves
    open question 2). Subtitles "Savdo, qoldiq va foyda hisobi" / "Учёт продаж, остатков, прибыли"; category
    Business; 4+ / Everyone; free, no ads. Texts, keywords and the form answers live in `store/listing.md`; a test
    keeps them inside each store's limits. Google Play lists in Uzbek with a Russian translation; App Store
    Connect uses Uzbek if it offers it, otherwise English (U.S.) carrying the Uzbek texts plus Russian.
  - **Privacy answers:** App Store "Data not collected", no tracking; Google Play Data safety "no data collected or
    shared"; `ITSAppUsesNonExemptEncryption` = NO.
  - **Privacy policy URL:** a Google Sites page the owner hosts (#44), uz + ru, pasted from
    `make_privacy_page.py --markdown` — generated from the app's own ARB strings, so it says exactly what the
    in-app screen says, plus a contact address. The same page is the support URL. (`docs/privacy/index.html`, the
    GitHub Pages copy without the address, stays generated and tested.)
  - **Screenshots:** made from the app on the iPhone 17 Pro Max simulator with a mixed-goods sample shop (no one
    trade implied) and a caption on the canvas colour: App Store 1320 × 2868 (the 6.9" set), Google Play
    1080 × 1920 (Play allows at most 2:1). Six per language: Home, quick add, Products, Owed, Archive, Home dark.
  - **Android signing:** the upload key's details in a git-ignored `android/keystore.properties` (template:
    `keystore.properties.example`); without it a release build is signed with the debug key (works for local
    runs, refused by Google Play). The owner creates and keeps the key.
  - **Accessibility:** every screen and the main sheets pass Flutter's touch-target (48 dp / 44 pt), label and
    text-contrast (AA) checks in light and dark (`test/features/audit/accessibility_audit_test.dart`). A field is
    read together with its label (and a money field with its currency); the "+" button can be pressed by VoiceOver
    and TalkBack.

---

## 13. Decisions log & remaining open questions

### ✅ Decided by the owner (2026-12-06)
| # | Topic | Decision |
|---|---|---|
| 1 | Past-month editing | Past months are **locked**; reopening requires explicit confirmation |
| 2 | Selling above stock | **Allow + warn + mark "needs review"**; never block mid-sale |
| 3 | Launch languages | **Uzbek + Russian**; English later |
| 4 | Product photos | ~~Included in v1~~ → moved to **release 1.1** (#28), optional per product |
| 5 | Owed (nasiya) | **Due date + local notification reminders** |
| 6 | Platform auto-backup | **Enabled** (plus mandatory manual export/import) |
| 7 | State classes / DI | **Equatable + get_it** (owner delegated technical details) |
| 8 | Minimum OS | **Android 8+ (API 26), iOS 15+** |
| 9 | State management | **Cubit / flutter_bloc**, not Riverpod |
| 10 | Scope | ~~Former "v1" and "v2" features are shipped together in one first release~~ → superseded by **#28** (1.0 core + quick 1.1) |
| 11 | Currency | Chosen once at first launch (default UZS), symbol-only change, no conversion |
| 12 | Platform | Flutter, Android + iOS, fully offline, no backend |
| 13 | Product scope | **General-purpose** for any small goods business; nothing toy-specific anywhere |
| 14 | App name | **Sotuv daftari** — final; the owner will reserve it in both stores himself |
| 15 | Product variants (size/color) | **None in v1** — separate products instead |
| 16 | Units of measure | **Pieces (whole numbers) only** for now |
| 17 | Expiry dates / batches | **Not included** |
| 18 | Product categories/tags | **Not included** (expense categories still exist) |
| 19 | Receipts / invoices | **Not included**; internal bookkeeping tool only, not a tax/fiscal tool |
| 20 | Debt reminder timing | **On the due date at 09:00 and 1 day before** |
| 21 | Developer accounts | Owner **already has** Apple and Google Play accounts; owner is a developer |
| 22 | Bundle / application ID | **`com.altzet.sotuvdaftari`** on both iOS and Android |
| 23 | Navigation | **`go_router`** (per-tab back stacks via `StatefulShellRoute`) |
| 24 | Devices | **iPhone + Android phones only**, portrait. No iPad/tablet-specific builds or layouts |
| 25 | Git / CI | **No CI / GitHub Actions.** All work is committed and pushed **directly to `main`**. Owner gives the GitHub repo link later |
| 26 | Phase 1–3 packages | Approved: `flutter_bloc`, `equatable`, `get_it`, `drift`, `path_provider`, `path`, `intl`, `flutter_localizations`, `go_router`, `bloc_test`, `mocktail` |
| 27 | Delivery priority | **Ship fast, keep the app simple, don't deepen features — but think through every edge case and handle it** |
| 28 | Release split (supersedes #10, moves #4 to 1.1) | **1.0 = core**; **1.1** (quick follow-up) = Insights, PDF, PIN/biometric lock, compare-months chart, product photos. See §5 |
| 29 | Database tooling | **Drift + `drift_dev`/`build_runner`** (dev-only codegen for the DB). No Freezed. `sqlite3_flutter_libs` dropped (EOL) |
| 30 | Edge-case rules | Same-date order, overselling, opening stock, adjustments, returns, owed/partial/lump-sum payments, month lock with 5-day grace, deleting, reminders, CSV, currency list — see **§4.7** |
| 31 | Decision-making | Owner **delegated** decisions to the assistant (2026-12-07): choose the optimal option, record it here + changelog, report briefly. See §14 |
| 32 | Domain-core clarifications | Inflow into ≤ 0 stock sets the average; no future record dates; stock totals over positive stock; same-day return order; all-time needs-review count; one reopened month; paid-now bounds; money display/input rules; input limits; `ё`→`е` — see **§4.7.12** (assistant, 2026-12-07) |
| 33 | Data-layer rules | Rules re-checked in the write transaction; lock covers all dated records; undo ignores the lock; payment dating/caps; owed→paid keeps payments; archived products/categories take no new records; text limits; newer DB file refused untouched — see **§4.7.13** (assistant, 2026-12-07) |
| 34 | Design system | "Tidy ledger": warm paper canvas, ink text, **one accent (ink blue)**, hairlines instead of shadows (shadows only on overlays); green/red only for profit/loss and always with a sign or icon. Palette light/dark, all text ≥ 4.5:1 and input outlines ≥ 3:1 (enforced by a test). Font **Onest** (OFL; static 400/500/600/700, subset to Latin + Cyrillic + punctuation/currency, covers `ʻ`/`ʼ`, `−`, ₽ ₸ ₺ €), tabular figures for money. Icons **Phosphor 2.1** (MIT; regular, fill only for the selected bottom-bar item). Radii: 12 controls/panels, 20 overlays, pill chips, 8 small marks. Spacing 4-pt (2…48), gutter 16. Motion 120/180 ms, off with reduce-motion. Platform behaviour native (Cupertino transitions + alert on iOS, predictive back + ripple on Android). System numeric keyboard (no custom keypad). Quantity + price sit side by side and stack when the screen is too narrow for the text size. App-icon concept: ink-blue square with a notebook page (final assets in Phase 11). Proposal page shared with the owner (non-blocking) (assistant, 2026-12-07) |
| 35 | Entry form and products | Price prefill from the chronologically last record; recent chips; name/SKU search; inline add/restore is immediate; oversell warning as of the record date; Save → snackbar Undo, "Add another" keeps the sheet open; undo of a save = delete (refused only if the month closed meanwhile); in-memory draft drops stale product/date; calendar date pickers with closed days disabled; products list/detail numbers incl. profit % = (price − cost) ÷ price — see **§4.7.14** (assistant, 2026-12-07) |
| 36 | Home, History, edit/delete | Home: profit caption, "Owed to me" on the current month only, today's records (past month: all, with dates), all-time "needs checking" banner → filtered History; History: search + type/product/**month**/needs-checking filters (wrapped chips), in-memory filtering; tap → the prefilled quick-add sheet with Delete; swipe → delete with Undo (a sale with its payments/returns); closed months untouchable; **UZS amounts display as whole so'm** (rounded for display only) — see **§4.7.15** (assistant, 2026-12-07) |
| 37 | Archive and month lock | Archive lists every past month from the first record (or an earlier reopened month) to last month, newest first, empty months included; card = title + lock status + Profit, Net profit, Sales, Stock left → the same dashboard as Home with the month's records; status line "Month closed" / "Open until 5 December" (grace days) / "Open for changes"; "Open month" button on a closed month and on the closed-record message → confirmation (names the other open month that closes); reopened month → banner with "Close month", no confirmation; "today" refreshes at midnight and on app resume — see **§4.7.16** (assistant, 2026-12-07) |
| 38 | Expenses, Owed, reminders, returns, stock corrections | More lists History, Expenses, Owed, Settings; Home's "Owed to me" → Owed; quick add "Also record" links (expense / debt payment / return) and edited-sale links (return / payment); "Correct stock" on the product page; every record opens its own form (one sheet pattern, Undo, drafts kept while the app runs); Owed order and customer page; lump sum prefilled and capped; recount takes the counted pieces; one reminder per customer and due date at 09:00 the day before and on the day, ≤ 60 pending, re-planned on every change/start/resume; permission asked when a due date is picked (once per run), explained by the line under it, no pre-prompt; "off" shown only after the app asked (marker on the phone, not in the book) — see **§4.7.17** (assistant, 2026-12-07) |
| 39 | Backup, restore, nudge, CSV | One JSON backup file with every table and the settings (ids kept, derived values rebuilt); saved through the share sheet, "Last backup" only when sent; restore = file picker → whole-file check (not a backup / newer version / damaged → nothing changed) → preview → Restore → safety copy of the current book (no copy, no restore) → one-transaction replace → the app starts over on Home with Undo (none on the Undo's own message); the copy stays on Backup ("Data from before the last restore"); 30-day nudge on Home (never backed up: 30 days after the first entry; else 30+ days and changed since); "Export to Excel" = months with records → month CSV (summary block + one row per record, exact tiyins, formula guard); a sale's paid-now payment sorts after the sale; Android backup rules = the database only, notification marker in the cache folder — see **§4.7.18** (assistant, 2026-12-08) |
| 40 | Default language, language switch | Uzbek by default; the phone's language is not used. Settings → Language (first row) shows the current language and opens a sheet listing each language in its own words (Oʻzbekcha, Русский) with a check on the current one; a pick is saved in the book's settings (a backup carries it) and the whole app switches at once, staying on Settings; pending reminders are rewritten in the new language. The stored choice is read before the first frame (no flash of Uzbek). (owner, 2026-12-08) |
| 41 | First launch, Settings, empty states | The first-launch screens show only for a book that isn't set up (a book with data counts as set up, flag written before the first frame); language (each in its own words, saved on tap, "Restore from a backup" for a new phone) → currency (8 with their signs, so'm default, saved on tap) → optional first product + "Opening stock" hint → Start; back steps through them, then a one-way door. The currency sign follows the language when it is the currency's own (no free-text sign). Settings: Language · Currency (sheet with the no-conversion warning) · Backup · Debt reminders · Expense categories · About (version, licenses) · Privacy policy (in-app text). Every empty list explains itself and offers its one action; long amounts move under the name instead of squeezing it — see **§4.7.19** (assistant, 2026-12-08) |
| 42 | Release preparation | Icon = ink-blue square with a ledger page (rows, double rule, total), one drawing → every iOS/Android/store file, adaptive + monochrome + notification icons; launch = the canvas colour only (light/dark); name "Sotuv daftari" in every language, subtitles uz/ru, Business, 4+/Everyone; App Privacy "not collected", Data safety "none"; privacy policy on GitHub Pages generated from the ARB strings (+ contact); screenshots from the simulator with captions (App Store 1320 × 2868, Play 1080 × 1920); Android upload key via git-ignored `keystore.properties` (debug key without it); accessibility audit on every screen; field labels read with their fields — see **§12** (assistant, 2026-12-08) |
| 43 | Slow first load | A screen whose data isn't loaded yet stays blank for 0.4 s, then shows one centred spinner (accent colour, announced as "Loading…"); sheets stay as they are. Found on the Android emulator, where a cold start left Home empty for a moment — see **§6.3** (assistant, 2026-12-08) |
| 44 | Privacy page host, upload key | The privacy / support page is a Google Sites page the owner hosts, its text pasted from the generator's Markdown (uz + ru, contact address); the address stays out of the repo. The Android upload key (RSA 2048, PKCS12, alias `upload`, valid to 2054) lives outside the repo in `~/keys/` with its passwords; `android/keystore.properties` (git-ignored) points to it (owner, 2026-12-09) |
| 45 | Google Play through the API | Listing texts, graphics, contact details and the bundle go up through the Play Developer API (`tool/store/play.py`, standard library only, the owner's `play-publisher` service account key outside the repo); the bundle lands as a **draft** on the internal track, rollout and review stay with the owner. Play has no Uzbek listing language, so the default en-US listing carries the Uzbek texts (as planned for the App Store), plus ru-RU. App creation and App content stay Play Console forms (owner, 2026-12-09) |
| 46 | App Store through the API | App info, categories (Business / Finance), content rights, age rating (all "none" → 4+), free in every territory, version 1.0.0 texts, the 6.9" screenshots and the build go up through the App Store Connect API (`tool/store/asc.py`, standard library + openssl; the owner's team key, ids in `~/.appstoreconnect/config.json`, nothing in the repo). Primary locale en-US carries the Uzbek texts, plus ru. Apple refuses U+02BB (ʻ) in descriptions and promotional text, so the App Store texts write oʻ / gʻ as o‘ / g‘ (U+2018). App Privacy, the review contact phone and Submit stay with the owner (owner, 2026-12-09) |

### ❓ Still open — ask the owner (in Uzbek) when the topic comes up
1. **Name reservation:** the name is final. If, when reserving it, a store reports the name as unavailable, stop and ask the owner for the next step.
   For awareness, similar existing Uzbek-market apps: *Daftar.uz* (POS), *pDaftar* (debt tracker), *Daftar Bozor* (small-business tracker) —
   keep the icon and store listing clearly distinct from them.
2. ~~**Store listing details (at release time):**~~ ✅ decided 2026-12-08 (#42): the name stays "Sotuv daftari" in
   Russian too; subtitle "Savdo, qoldiq va foyda hisobi" / "Учёт продаж, остатков, прибыли". Was: the Russian-language store name (keep "Sotuv daftari" or translate), the short subtitle/keywords
   (e.g. "savdo va ombor hisobi" — a proposal). (Bundle ID is decided — see #22.)
3. ~~**App icon and brand colors**~~ — chosen in the design-system phase (#34) and shown to the owner as a proposal page
   (non-blocking, owner may veto). Final app-icon files are made in Phase 11.4.
4. Anything new that appears during development — follow section 14.

---

## 14. Working Agreement for AI assistants / developers (READ THIS)

This specification is a **starting point, not a contract carved in stone.** Reality will differ from the plan.

> **Update 2026-12-07 (owner, decision #31):** the owner does not want to answer long question lists. The assistant
> now **chooses the optimal option itself** for the items below, records the decision in §13 + changelog (and in
> `PLAN.md`), and mentions it briefly in the next report. Ask the owner only for what only the owner can provide or
> undo: the GitHub repo link, store-account actions and name reservation, signing keys, real-device testing, the
> native-speaker review of Uzbek strings, and anything that would delete or risk user data or is irreversible after
> a store release (e.g. bundle ID). The rest of this section still describes *what* needs a recorded decision.

**You MUST ask the owner and get explicit approval before:**
- changing or replacing any decision in sections 4–12 (business rules, data model, stack, packages, UX flow, design direction, scope);
- adding a new dependency/package, a backend, analytics, ads, or new permissions;
- changing the database schema in a way that affects existing data or the backup format;
- adding, removing, or re-ordering features/screens, or adding extra steps to any data-entry flow;
- deviating from the **Cubit/BLoC** requirement or the **no-`double`-for-money** rule;
- changing visual style, tokens, or terminology shown to users.

**How to ask:**
1. Say briefly what you found and *why* the spec seems wrong or insufficient (concrete reason, not a hunch).
2. Offer **2–3 options** with trade-offs; mark your recommended one.
3. Wait for the owner's answer. Do not proceed on assumptions. Do not build "just in case" features.
4. After approval, **update this document** (and note the date + reason in the changelog below) so it stays the source of truth.

**You may decide on your own (and mention afterwards):** purely internal code structure, naming, refactors that don't change behavior,
and bug fixes — as long as they don't touch the items above.

**Always:**
- Prefer the simplest solution that satisfies the UX targets in section 6.
- Protect user data above all: never write code that can lose or silently overwrite data.
- If something in this file conflicts with itself or with the owner's latest message, **the owner's latest message wins** — and ask to confirm.
- Communicate with the owner in Uzbek (Latin); keep code and docs in English.
- The owner is an **experienced software developer**: technical explanations are welcome (be concise, show reasoning and trade-offs, prefer small reviewable changes, and explain any non-obvious decision). The *end users* of the app, however, are ordinary non-technical people — the UX rules in section 6 apply to the product, not to how you talk to the owner.

---

## 15. Suggested build order (confirm before starting)

1. Project setup, folder architecture, lint rules, localization scaffold (uz/ru/en). (No CI — owner decision #25.)
2. **Domain core:** entities, `Money`, stock ledger, moving-average cost, profit calculations — fully unit-tested.
3. Drift schema, migrations, repositories.
4. **Design system** (tokens + core components) — approve mockups first.
5. Products + **Quick add sheet** (Bought/Sold) — validate UX with the owner on a real device early.
6. Dashboard + records list + edit/delete with Undo.
7. Archive/month view + month lock.
8. Expenses, Owed (nasiya) + payments + local reminders, Returns, Stock adjustments.
9. Backup/restore (JSON), CSV export.
10. Onboarding, settings, empty states.
11. QA on low-end devices, accessibility pass, store assets, privacy policy, **release 1.0**.
12. **Release 1.1:** Insights, PDF export, PIN/biometric lock, compare-months chart, product photos (+ zip backup).

---

## Changelog
- 2026-12-06 — Initial draft by owner + Claude. (Add every approved change here with date and reason.)
- 2026-12-06 — Owner resolved open questions (see section 13): locked past months, warn-don't-block on oversell, uz+ru launch languages,
  photos in v1, owed due dates with local reminders, platform auto-backup enabled, Equatable + get_it, Android 8+/iOS 15+.
- 2026-12-06 — Owner changed scope: the app is **general-purpose for any small goods business** (clothes, shoes, medicine, books,
  stationery, electronics, etc.), not toy-specific. Removed toy-specific wording; added variants/units/expiry questions to section 13.
- 2026-12-06 — Owner chose the app name **Sotuv daftari**. Availability check, Russian listing name, bundle ID, developer accounts, icon and colors remain open (section 13).
- 2026-12-06 — Owner confirmed: no variants, pieces-only units, no expiry tracking, no product categories, no receipts/invoices in the first release; debt reminders at 09:00 on the due date and 1 day before. Remaining open items are release-related (name check, listing, developer accounts) and icon/colors.
- 2026-12-06 — Version 1.0 hand-off. Owner confirmed: name **Sotuv daftari** is final; owner already has Apple and Google Play developer accounts and is a developer.
- 2026-12-06 — Project setup decisions (#22–#27): bundle ID `com.altzet.sotuvdaftari` on both platforms; `go_router` added;
  iPhone + Android phones only (no iPad/tablet work), portrait; no CI, direct pushes to `main`; Phase 1–3 packages approved;
  priority = ship fast and simple while handling every edge case. Still open: Drift's `build_runner` need and dropping the
  obsolete `sqlite3_flutter_libs` (explained to the owner).
- 2026-12-07 — Owner delegated all open decisions to the assistant (#31). Decided: Drift + `build_runner`/`drift_dev`
  (dev-only), `sqlite3_flutter_libs` dropped (EOL) (#29); release split 1.0 core / 1.1 extras (#28, supersedes #10,
  moves photos #4 to 1.1); edge-case rules §4.7 (#30); fixed money scale 2 (§4.6); data model: `Purchase.isOpeningStock`
  added, `Settings.lockedThroughMonth` → `reopenedMonth`, `photoPath`/`pinEnabled` move to 1.1; final package set (§8,
  incl. `flutter_timezone`); CSV only (no `.xlsx`); privacy policy in-app + hosted page; build order §15 updated;
  design proposal is shown non-blocking (§7.1).
- 2026-12-07 — Domain core built (Phase 2). Clarifications recorded as §4.7.12 (#32): inflow into ≤ 0 stock sets the
  average cost; positive adjustment without known cost = cost 0; no future record dates; stock totals over positive
  stock; return ordering/dating; all-time needs-review count; reopening a month closes the other; paid-now bounds; money
  display and input rules; input limits; `ё`→`е` in name keys.
- 2026-12-07 — Database built (Phase 3). Data-layer rules recorded as §4.7.13 (#33): transactional re-checks; month lock
  on every dated record; undo of a delete ignores the lock; payment dating and caps; owed→paid keeps payments; archived
  products/categories take no new records; text limits; a newer database file is refused untouched. Tooling: `drift`
  pinned to 2.34.0 (the only `drift_dev` that resolves with the Flutter SDK's test pins, 2.34.0, can't build its schema
  tools against `drift` ≥ 2.34.1).
- 2026-12-07 — Design system built (Phase 4, #34): "tidy ledger" direction confirmed (§7.4); palette with AA contrast
  numbers, Onest font, Phosphor icons, radius/spacing/motion rules, native platform behaviour, system numeric keyboard,
  stacking quantity/price on narrow screens. Proposal page shown to the owner (non-blocking). Dev-only additions: the
  Flutter SDK's `integration_test` (simulator tours), a debug-only component catalog route.
- 2026-12-07 — Shell, products and quick add built (Phase 5). Entry-form and product rules recorded as §4.7.14 (#35):
  price prefill and recent chips, inline add/restore, oversell warning as of the record date, "Add another", undo of a
  save, draft rules, calendar date pickers with closed days disabled, products list/detail numbers and profit %
  formula, archive/delete with Undo.
- 2026-12-07 — Home, History, edit and delete built (Phase 6). Rules recorded as §4.7.15 (#36): Home layout and
  numbers, History search and filters (a month instead of a free date range; wrapped filter chips), editing in the
  quick-add sheet, swipe-to-delete with Undo (a sale with its payments and returns), closed months untouchable. Money
  display fixed to match §4.6: UZS shows whole so'm (average costs are rounded for display only).
- 2026-12-07 — Archive and month lock built (Phase 7). Rules recorded as §4.7.16 (#37): Archive month list and cards,
  the month dashboard reused from Home, status lines (closed / open until the 5th / reopened), "Open month" with a
  confirmation that names the other month it closes, "Close month" without confirmation, and screens that move on to
  a new day at midnight and on app resume.
- 2026-12-07 — Expenses, Owed + reminders, returns and stock corrections built (Phase 8). Rules recorded as §4.7.17
  (#38): where each flow starts (More, Home's tile, quick-add links, the product page, tapping any record), one form
  pattern with Undo and kept drafts, expense categories, the Owed list order and customer page, lump-sum and per-sale
  payments, returns from a sale, recount vs write-off, grouped reminders re-planned from the book, and the permission
  asked when a due date is picked (no pre-prompt). Simulator check found and fixed: "never asked" was shown as
  "off" (now remembered on the phone that the app asked), reminders scheduled before the user allowed them were lost
  on iOS (now everything is rescheduled when the permission changes).
- 2026-12-08 — Backup / restore and the CSV export built (Phase 9). Rules recorded as §4.7.18 (#39): the backup file,
  saving through the share sheet, the whole-file check, the restore preview, the safety copy and one-transaction
  replace, the app starting over on Home with Undo, the 30-day nudge, "Export to Excel" with the month CSV layout,
  Android backup rules (database only). The notification marker moved to the cache folder (§4.7.17). Records written
  together (a sale and its paid-now payment) now sort by kind. Simulator check found and fixed: the Undo after a
  restore offered another Undo; "Restore from a file" used the upload icon.
- 2026-12-08 — Owner: the app opens in Uzbek, not the phone's language, and Settings gets a language switch
  (#40, §11). Built: Settings → Language with its sheet; the shared choice row moved into the design system.
- 2026-12-08 — First launch, Settings and empty states built (Phase 10). Rules recorded as §4.7.19 (#41): when the
  first-launch screens show (never over existing data), the three screens and the one-way door, restore from a
  backup on a new phone, the currency sign following the language (a Russian app showed "soʻm"), the Settings
  rows, the currency warning, About and the privacy policy text, empty states with their action, and long amounts
  moving under the name on small screens (found by the new small-screen check: amounts overflowed at 320 pt with
  1.3× text).
- 2026-12-08 — Release preparation (Phase 11, #42, §12): app icon and its Android adaptive / themed / notification
  forms, a launch screen in the canvas colour (no white flash in dark mode), the store listing texts and form
  answers (name kept in Russian — open question 2 closed), the hosted privacy policy generated from the app's
  strings, store screenshots, Android release signing, and an accessibility audit of every screen (fixed: the "+"
  button couldn't be pressed with VoiceOver/TalkBack; money and text fields were read without their label).
- 2026-12-08 — Android pass (Phase 11.1, #43): every tour runs on an Android emulator too; a screen whose book is
  still loading now shows a spinner after 0.4 s instead of staying blank (§6.3). TalkBack/VoiceOver call the dimmed
  area above a sheet "Yopish" / "Закрыть" (Flutter's own words were "Kanop" / "Маска").
- 2026-12-09 — Privacy page moves to the owner's Google Sites (text from the generator's new `--markdown`
  output); Android upload key created outside the repo; first signed release bundle (#44).
- 2026-12-09 — Google Play listing and bundle through the Play Developer API (#45); Play has no Uzbek listing
  language, so the default en-US listing carries the Uzbek texts.
- 2026-12-09 — App Store listing, screenshots and build 1.0.0 (1) through the App Store Connect API (#46); the
  App Store texts write oʻ / gʻ with U+2018, which Apple accepts.
