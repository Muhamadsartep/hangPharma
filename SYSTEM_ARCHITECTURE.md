# Hang Pharma — System Architecture & Technical Documentation

This document serves as the single source of truth for the Hang Pharma application architecture across both frontend (`/web`) and backend (`/src`). Consult this document before making any codebase modifications to maintain architectural consistency and avoid redundant code searches.

> [!IMPORTANT]
> **CRITICAL MAINTENANCE RULE**: Always use `SYSTEM_ARCHITECTURE.md` as your primary context before planning or making any changes to the codebase. Every time you add a new feature, modify existing logic, or change the UI, you **MUST** update `SYSTEM_ARCHITECTURE.md` at the end of your task to accurately reflect the new changes. Never finish a task leaving the documentation out of sync with the codebase.

---

## 1. High-Level Overview & Architecture

Hang Pharma is an enterprise-grade Progressive Web Application (PWA) tailored for pharmacy order management, procurement, inventory synchronization, and invoicing.

```mermaid
graph TD
    Client[React 19 PWA - Web Clients & Mobile]
    ServiceWorker[Workbox Service Worker & IndexedDB Sync]
    ApiGateway[Express 5 REST API Gateway /api/v1]
    AuthEngine[JWT & Refresh Token Engine with Web Locks]
    Postgres[(PostgreSQL with pg_trgm & Row-Level Locks)]
    
    Client -->|Online Requests| ApiGateway
    Client -->|Offline Queue / IndexedDB| ServiceWorker
    ServiceWorker -->|Background Replay| ApiGateway
    ApiGateway --> AuthEngine
    ApiGateway --> Postgres
    Client <-->|BroadcastChannel hp-auth & hp_stock_sync| Client
```

### Key Architectural Tenets
1. **Pessimistic & Optimistic Concurrency**: Row-level locking (`FOR UPDATE NOWAIT`, `FOR UPDATE SKIP LOCKED`, `FOR SHARE`) paired with optimistic version fields (`version: Int`) on all transactional models to prevent race conditions in multi-user pharmacy environments.
2. **Gapless Sequential Numbering**: Strict transaction-held counter locking on `invoice_sequences` guarantees contiguous numbering for legal compliance on Invoices and Purchase Orders.
3. **Idempotency & Offline Resilience**: Atomic mutation endpoints enforce `Idempotency-Key` headers. When offline, Workbox queues requests and replays them safely upon reconnection without duplicate execution.
4. **Cross-Tab & Real-Time Sync**: Utilizes native browser `BroadcastChannel` APIs (`hp-auth`, `hp_stock_sync`) so that changes in one tab (e.g., stock update or auth session renewal) immediately sync across all open tabs.
5. **Role-Based Access Control (RBAC) & Granular Permissions**: Backend validates roles and granular permissions on every protected endpoint. The database `User` model stores a PostgreSQL scalar string array (`permissions: String[] @default([])`). Super Admin (`role === 'Admin'`) inherently possesses all permissions. The system provides granular permissions covering all primary modules and actions:
   - **Page Access**: `ACCESS_NOTEBOOK`, `ACCESS_ORDERS`, `ACCESS_PRODUCTS`, `ACCESS_PROCUREMENT`, `ACCESS_SUPPLIERS`, `ACCESS_SPECIAL_ORDERS`, `VIEW_REPORTS`, `ACCESS_INVOICES`.
   - **Action Privileges**: `MANAGE_USERS`, `DELETE_RECORDS`.
   The frontend strictly mirrors this architecture:
   - Navigation links in `Sidebar.tsx` and `BottomNav.tsx` are dynamically hidden if the user lacks the specific page permission.
   - React Router routes are guarded with `<RequireAuth permission="..." />`, rendering a dedicated `<AccessDenied />` fallback screen with back-navigation to allowed modules.
   - The root index route (`IndexRoute.tsx`) evaluates permissions, automatically forwarding users to their first authorized module if they lack `ACCESS_NOTEBOOK`.
   - Administrators manage all permissions via a grouped toggle modal (`UserPermissionsModal.tsx` via `PATCH /api/v1/users/:id/permissions`). Note that "Manager" refers to `Admin | Pharmacist`.

---

## 2. Tech Stack & Styling Principles

### Frontend Stack (`/web`)
- **Core**: React 19, TypeScript (~7.0), Vite 8
- **Routing**: React Router v7 (`createBrowserRouter`) with route-level code splitting (`lazy: async () => import(...)`)
- **Styling**: Tailwind CSS v4 (`@tailwindcss/vite`, `@import 'tailwindcss';` in `index.css`)
- **State Management**: Zustand v5 (with `persist` middleware for `localStorage` and `BroadcastChannel` for cross-tab sync)
- **Forms & Validation**: React Hook Form v7 + Zod v4 (`@hookform/resolvers/zod`)
- **Icons**: Lucide React
- **PWA & Offline**: `vite-plugin-pwa`, Workbox (`workbox-precaching`, `workbox-background-sync`, `workbox-window`)
- **PDF & Printing**: `jspdf`, `jspdf-autotable`, bespoke HTML print stylesheets (`supplier-print.ts`)

### Backend Stack (`/src`)
- **Runtime**: Node.js (ES Modules, TypeScript)
- **Framework**: Express 5
- **ORM & DB**: Prisma ORM with PostgreSQL (native `gen_random_uuid()`, `pg_trgm` trigram search, keyset pagination)
- **Validation**: Zod (strict schema parsing on params, queries, and request bodies)
- **Security**: Argon2id password hashing (OWASP parameters: 19 MiB memory, 3 iterations, 1 lane), short-lived JWTs (15m), SameSite=Strict HTTP-only refresh cookies, `Origin` verification header check, `helmet` security headers, strict CORS policy, multi-tier `express-rate-limit`, strict file upload whitelisting, and comprehensive Zod schema sanitization

### Typography, Fonts & Styling Principles
- **Modern Native-Mobile Card-Based Aesthetic**:
  - Soft gray application canvas (`bg-slate-50`) across the entire app shell, contrasting with crisp white content cards.
  - Content sections use `bg-white rounded-xl shadow-sm border border-slate-200` on desktop (`sm:` and up) and `bg-white rounded-2xl shadow-sm border border-slate-100` on mobile (`< sm`).
  - Inputs, date pickers, and search bars feature softer styling (`bg-slate-50/80 border-slate-200 shadow-2xs focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20`).
- **Text Minimalism & Intuitive UI Principles**:
  - **Zero Page Subtitles**: All main page headers (`PageHeader.tsx` across Notebook, Orders, Procurement, Products, Suppliers, Users, Rare Items, Invoices) omit descriptive subtext. Single-word/short titles provide immediate clarity with zero visual clutter.
  - **Punchy Empty States**: Empty states use ultra-short, punchy phrases ("No shortages", "No products", "No suppliers", "No users", "No purchase orders", "All allocated", "No pending orders") instead of multi-sentence paragraphs.
  - **No Instructional Clutter**: Eliminated instructional guide boxes (such as the draft order quick add helper box). Empty states remain truly clean with immediate focus on primary search and action inputs.
  - **Concise Placeholders**: Input placeholders are strictly minimal ("Search...", "Name", "Brand", "Barcode", "Bonus", "Remarks...") rather than verbose examples or instructions.
- **Color Palette**:
  - **Brand / Success**: Emerald (`bg-emerald-600`, `text-emerald-800`, `bg-emerald-50`, `border-emerald-200`)
  - **Grayscale**: Slate (`text-slate-900` for headings, `text-slate-700` for body, `text-slate-500` for subtitles/metadata, `border-slate-200` for dividers)
  - **Zero Stock / Shortages**: Amber (`bg-amber-50`, `text-amber-800`, `border-amber-200`)
  - **Destructive / Errors**: Red (`bg-red-50`, `text-red-700`, `border-red-200`, `bg-red-600`)
  - **Role Accents**: Violet (`Admin`), Sky (`Pharmacist`), Slate (`DataEntry`)
- **Tabular Precision**: `tabular-nums` applied to all monetary figures (IQD), stock numbers, quantities, and dates to ensure visual alignment in tables.
- **Font & Language Usage**:
  - System UI font stack (`-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif`) for the general English application interface.
  - **NRT & KFGQPC Uthmanic Fonts**: Used for Arabic and Kurdish pharmaceutical text, trade names, medicine catalogs, and printable supplier order sheets to guarantee proper rendering of Arabic script, ligatures, and diacritics.

### iOS-Like Glassmorphic Mobile UI Patterns
- **Bottom Navigation (`BottomNav.tsx`)**: Floating frosted capsule (`rounded-full bg-white/85 backdrop-blur-xl border border-white/70 shadow-[0_12px_36px_-6px_rgba(15,23,42,0.16)] ring-1 ring-slate-900/5`) suspended 14px above screen bottom with iPhone home-indicator safe inset (`pb-[env(safe-area-inset-bottom)]`). Features an animated sliding emerald-to-teal gradient pill (`bg-gradient-to-r from-emerald-600 to-teal-500 shadow-md shadow-emerald-600/30`) with springy cubic-bezier physics. Minimalist typography: inactive tabs display clean SVG icons only; active tabs reveal bold micro-labels (`text-[10px] font-semibold text-white`). Includes a floating glassmorphic `MoreSheet` bottom drawer for overflow items.
- **Mobile Header (`MobileHeader.tsx`)**: Premium sticky header (`bg-white/80 backdrop-blur-md border-b border-slate-200/60`). Logo (`h-7`) + app name (`text-sm font-semibold text-slate-900`) + emerald role pill (`rounded-full bg-emerald-50 text-emerald-700 text-[10px]`). Logout = `size-9 rounded-full text-slate-400 hover:bg-slate-100 hover:text-red-500 transition-colors` — subtle circular icon button.
- **Filter Inputs & Collapsible Mobile Search**:
  - `NotebookPage.tsx`: Compact filter toggle with transparent native select overlay on mobile (`sm:hidden`) and standard labeled select on desktop (`hidden sm:flex`).
  - `ProductsPage.tsx`: Search inputs are collapsed by default on mobile behind an ergonomic toggle button (`Filter` icon, `p-2 rounded-full`). When opened, reveals a compact card (`bg-slate-50/50 border border-slate-100 rounded-xl p-3 mb-4`) with `text-[10px]` uppercase labels and slim inputs (`h-8 text-xs`), preserving vertical screen space while remaining permanently open on desktop (`hidden sm:block`).
- **Responsive Header Action Buttons**: Primary actions (e.g., "Add Supplier", "Add Product", "Import Excel", "Browse catalog") render as compact icon buttons on mobile view (`sm:hidden`) while preserving full text labels on tablet and desktop (`hidden sm:inline`).

### System-Wide Mobile Responsiveness & Native Card Standards
- **Dual-Mode Presentation (Mobile Cards vs. Desktop Tables)**:
  - **Mobile View (`< sm`)**: 
    - Tables and cramped grids across all primary modules (`OrderSheetsPage`, `ProductsPage`, `ProcurementPage`, `SuppliersPage`, `UsersPage`) transform into vertically stacked native cards (`block sm:hidden`).
    - Every list item renders as a clean white card (`bg-white rounded-2xl shadow-sm border border-slate-100 p-4 space-y-3`) with clear visual hierarchy: prominent titles, secondary badges, structured 2-column detail grids, and live `StockBadge` elements.
    - Action buttons on mobile are prominent, ergonomic, and full-width (`w-full h-9 rounded-xl font-semibold`), eliminating tiny or cramped action targets.
  - **Desktop View (`sm:` and up)**:
    - Retains high-density, functional tabular layouts and multi-column workbench cards (`hidden sm:block`) enclosed within crisp white containers (`rounded-xl border border-slate-200 bg-white shadow-sm overflow-hidden`).
- **Global Layout & Overflow Containment**:
  - `index.css`: Viewport boundary clipping (`html, body { overflow-x: clip; max-width: 100vw; }`) eliminates horizontal page bounce and unintentional layout overflow across all devices.
  - `AppLayout.tsx`: The primary app wrapper enforces `w-full max-w-full overflow-x-hidden` on both outer and inner content columns, with `min-w-0` on flex items to prevent wide child elements from blowing out parent widths.
  - Header & Action Bars (`PageHeader.tsx`, filter toolbars): Use `flex flex-wrap items-center gap-2 sm:gap-3` so action buttons wrap neatly instead of causing horizontal scroll.
- **Tables & Data Grids**:
  - **Universal Overflow Isolation**: Desktop tables are enclosed within a dedicated `w-full overflow-x-auto` container, ensuring any table overflow is confined strictly within its own boundary and never spills onto the page body.
  - **Progressive Column Hiding**: Secondary columns are hidden on small and tablet breakpoints using Tailwind responsive utilities (`hidden sm:table-cell`, `hidden md:table-cell`, `hidden lg:table-cell`).
  - **Contextual Mobile Subtitles**: When secondary columns are hidden, the primary column renders compact subtitles displaying the essential hidden metadata (timestamps, requester tags, allocation chips).
  - **Compact Cell Padding & Responsive Global Pagination**:
    - Tables use `px-3 sm:px-4 py-2.5 sm:py-3`.
    - **Global Standardized Pagination UI (`Pagination.tsx`)**: Reusable, accessible component displaying "Previous", "Next", and current page numbers with ellipsis windowing. Supports `currentPage`, `totalPages`, and `onPageChange`.
    - **Responsive Page Limit Hook (`usePaginationLimit.ts`)**: Evaluates window media query `(max-width: 768px)` to enforce `limit = 5` items per page on mobile devices and `limit = 10` items on desktop viewports.
    - On `< sm` viewports, controls collapse into a sleek compact bar with full-width ergonomic touch targets and centered `Page X of Y` indicator.
    - On `sm:` viewports, renders a balanced split layout with item range summary on the left and windowed numeric page buttons on the right.
- **Modals & Dialogs**:
  - All dialog components (`Modal.tsx`, `ProductSelector.tsx`, `ProductImportModal.tsx`, `NewSpecialOrderModal`, etc.) use responsive relative widths: `w-full max-w-full sm:w-[95vw] sm:max-w-lg overflow-hidden`.
  - **Global Confirmation Modal (`ConfirmModal.tsx`)**: Reusable standardized confirmation dialog replacing all native browser `window.confirm()` popups. Features a dark backdrop blur overlay (`bg-slate-900/60 backdrop-blur-sm`), centered white card with subtle entry animation, dynamic title and description, semantic icons (`Trash2`, `AlertTriangle`, `Info`), subtle 'Cancel' button, and distinct action button styled per variant (`danger`, `warning`, `primary`, `neutral`) with built-in loading spinner support.
  - Headers feature `truncate` and `min-w-0` to protect modal titles from overflowing close buttons.
  - Footers integrate safe-area-inset padding (`pb-[max(0.75rem,env(safe-area-inset-bottom))]`).
- **Toasts & Notifications**:
  - `ToastContainer` uses `fixed top-4 right-4 left-4 sm:left-auto sm:max-w-sm` to guarantee alerts never extend past the screen edges on narrow mobile viewports.

---

## 3. Routing & Pages Map

All authenticated routes are rendered within `<RequireAuth>` inside the master `<AppLayout>`.

| Route | Page Component | Allowed Roles | Purpose & Core Responsibility |
| :--- | :--- | :--- | :--- |
| `/login` | `LoginPage.tsx` | Public | Staff authentication with email/password, credential rate limiting, session restoration. |
| `/` | `NotebookPage.tsx` | All Roles | Employee checklist & notebook workbench: quick-add daily notes, manage active tasks, view completion history, with admin multi-user filtering and author visibility. |
| `/order-sheets` | `OrderSheetsPage.tsx` | All Roles | Create and submit draft orders in atomic batches; browse pending queue, move orders to shortages, or delete. |
| `/procurement` | `ProcurementPage.tsx` | Managers (`Admin`, `Pharmacist`) | Unified workbench for managing shortages and supplier procurement: filter and assign pending shortages, draft vendor notes, print order sheets, generate formal Purchase Orders (PO), and review PO history. |
| `/suppliers` | `SuppliersPage.tsx` | Managers (`Admin`, `Pharmacist`) | Supplier/warehouse directory: search, create, edit, soft-delete, and bulk import from Excel. |
| `/special-orders`| `SpecialOrdersPage.tsx` | All Roles | Rare Items & Sourcing Tracker: simplified single-list sourcing tracker for hard-to-find materials across `PENDING`, `SOURCING`, `ORDERED`, and `RESOLVED` with direct status badges, one-click resolve, and quick item tracking. |
| `/products` | `ProductsPage.tsx` | All Roles (Managers create/import) | Master product catalog: filter by generic name, trade name, barcode; pagination; modal creation; Excel import; inline stock views. |
| `/reports` | `ReportsPage.tsx` | Admin / `VIEW_REPORTS` | Executive analytics dashboard: real-time KPI metrics, top ordered medicines, PO status distribution, and supplier volume rankings. |
| `/users` | `UsersPage.tsx` | Admin only | Staff account management: create, edit role, reset password, and deactivate accounts. |
| `/backups` | `BackupManagementPage.tsx` | Admin only | Database Backup Management: automated 2:00 AM daily cron exports, on-demand manual SQL dumps, download streaming, and snapshot management. |
| `*` | `Navigate to="/"` | Any | Fallback wildcard redirecting unknown routes to root. |

---

## 4. UI Components & Interactive Actions

### 1. Header & Navigation Structure
- **`AppLayout.tsx`**: Host shell. Conditionally switches between desktop side navigation (`Sidebar.tsx`) and mobile layout (`MobileHeader.tsx` + `BottomNav.tsx`).
- **`Sidebar.tsx`**: Collapsible desktop sidebar using `useUiStore` (`sidebarCollapsed`). Displays branding with the official pharmacy logo (`/logo.png`), navigation links filtered by user role, online/offline status pill, and user profile with logout.
- **`MobileHeader.tsx`**: Mobile header banner featuring the pharmacy logo (`/logo.png`), organization title, user role, and quick logout button.
- **`BottomNav.tsx`**: Mobile floating navigation bar with animated sliding pill active indicator, frosted glassmorphism, and overflow drawer. Limited to 5 primary items for ergonomic mobile one-handed access.
- **`PageHeader.tsx`**: Reusable header component rendering title, description, and an actions slot for buttons (e.g., "Add Product", "Import Excel").

### 2. Login Page Experience (`LoginPage.tsx`)
- **Aesthetic & Theme**: Clean, minimalist light-themed medical design seamlessly matching the application canvas (`bg-slate-50`).
- **Minimalist White Card**: Pure white card (`bg-white rounded-2xl border border-slate-200/80 shadow-xl max-w-md p-6 sm:p-8`) with crisp typography (`text-slate-900` heading, `text-slate-500` subtitle).
- **Pure Brand Logo**: Unboxed, transparent logo (`<img src="/logo.png" alt="Hang Pharma" className="h-20 w-auto mx-auto mb-4" />`) free of any background containers or glowing borders.
- **Form Controls & Focus States**: Visible, high-clarity inputs (`bg-white text-slate-900 border-slate-200 placeholder-slate-400`) with smooth emerald focus rings (`focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20`) and interactive password toggle (`Eye` / `EyeOff`).
- **Call-to-Action**: Solid, professional green button (`bg-emerald-600 hover:bg-emerald-700 font-semibold text-white rounded-xl h-11 w-full shadow-sm`) with loading feedback.
- **Security & Resilience**: Built-in rate limiting handling (429), offline network resilience (`NetworkError`), root alert badge, and Argon2 session authentication.

### 2. Common & Shared Components
- **`Modal.tsx`**: Standardized dialog component with accessible ARIA tags, backdrop blur, Escape key listener, body scroll lock, and fully responsive relative widths (`w-full max-w-full sm:w-[95vw] sm:max-w-lg overflow-hidden`).
- **`TextField.tsx`**: Standardized input wrapping label, error message, hint text, and focus states.
- **`Toast.tsx` / `toast.store.ts`**: Global toast alert container rendering animated success, error, and info toasts with viewport-safe responsive constraints (`fixed top-4 right-4 left-4 sm:left-auto sm:max-w-sm`).
- **`StockBadge.tsx`**: 
  - Reactive pill reflecting current stock in real time via `useStockStore`.
  - Turns amber (`bg-amber-50 text-amber-800`) if stock is zero.
  - **Inline Stock Editing**: When clicked, transforms into a minimalist inline numeric input. On pressing `Enter` or clicking outside (`blur`), sends a update to the database and reactively syncs across all open tabs via `hp_stock_sync`.

### 3. Notebook Page Components (`NotebookPage.tsx`)
- **Quick-Add Card**: Ergonomic input bar (`rounded-2xl border border-slate-200/80 bg-white p-3.5 sm:p-4 shadow-sm`) with keyboard Enter submit for fast employee task and reminder entry.
- **Active Checklist Section**:
  - Rendered as minimalist native white cards (`rounded-2xl border border-slate-100 bg-white p-3.5 sm:p-4 shadow-sm`).
  - Interactive status button with toggle completion, inline text editing with Save/Cancel, and deletion action.
  - Timestamp formatting and staff author badges for Admin users.
- **Completed Notes History**:
  - Collapsible accordion with counter badge (`X completed`).
  - Strikethrough completed task cards with instant restore button and permanent delete button.
- **Admin Employee Filter**:
  - Subtle employee selector dropdown in the header allowing Admin users to view tasks across all staff or filter by a specific employee.

### 4. Orders Page Components (`OrderSheetsPage.tsx`)
- **`OrderQuickSearch.tsx`**: Debounced instant search bar allowing barcode scanning or typing product names to append lines with quantity defaults. Housed in a clean white card (`rounded-2xl border border-slate-200/80 bg-white p-3.5 sm:p-4 shadow-sm`). Automatically resets the search input string to empty and retains input focus immediately upon adding a product for continuous scanning and entry. Includes the global issue warning button (`AlertTriangle`) adjacent to the search input.
- **Global Issue/Flag Filter**: Located directly next to the search bar at the top of the Orders page, a prominent `AlertTriangle` button shows a badge count of all flagged items in the current list. Clicking it toggles a filter to display ONLY order lines where `hasIssue === true`.
- **`ProductSelector.tsx`**: Catalog modal dialog for browsing all products with infinite scroll, keyword search, and live stock indicators.
- **Draft Order Lines (`lines`)**:
  - Rendered in a clean card (`rounded-2xl border border-slate-200/80 bg-white shadow-sm`) strictly when lines exist, completely omitting instructional dashed boxes when empty to keep the workspace ultra-clean.
  - Displays item name, trade name, barcode, unit price in IQD, `StockBadge` with live stock.
  - **Issue/Flag Toggle**: In the top right corner of each item card (aligned with the item title), a dedicated warning/flag icon button (`AlertTriangle`) immediately calls `PATCH /api/v1/products/:id/issue` with optimistic state update and error rollback. When `hasIssue === true`, the item card is visually distinct with a red border (`border-l-4 border-l-red-500 bg-red-50/40`), bold title, and red "Flagged" badge.
  - Interactive decimal quantity input with soft styling and validation.
  - **Order Line Notes**: Minimal "Note" icon button (`StickyNote`) next to quantity/delete actions. Clicking toggles an inline text input to attach remarks (e.g. brand preference, dosage, urgency) to that specific order line; attached notes display as subtle tags under the item and persist to backend order sheets upon submission.
  - Delete line button.
  - Full-width prominent "Submit order" button on mobile (`w-full sm:w-auto h-11 sm:h-10 rounded-xl font-semibold`).
- **`OrderHistory` (Submitted / Pending Orders)**:
  - Collapsible accordion card (`rounded-2xl border border-slate-200/80 bg-white shadow-sm`) showing current pending orders awaiting invoice.
  - "Created by" filter dropdown with soft styling (managers only).
  - Keyset pagination (`Prev` / `Next`).
  - **Dual-Mode Presentation**:
    - **Mobile View (`block sm:hidden`)**: Native white cards (`bg-white rounded-2xl border border-slate-100 p-3.5 shadow-sm`) displaying product name, notes, creator email, quantity, timestamp, and actions.
    - **Desktop View (`hidden sm:block`)**: Crisp white card table with progressive column hiding.
  - Line Actions: "Move to Shortage" button (triggers atomic transfer) and "Delete" button.

### 5. Procurement Page Components (`ProcurementPage.tsx`)
- **Toast Notifications (Zero DOM Clutter)**: Successful PO creations strictly use the global Toast notification system (`toast.success(`${po.poNumber} created...`)`) instead of occupying DOM space with large inline success banners. Errors also route cleanly through `toast.error`.
- **Section 1: Supplier Orders (Active Supplier Cards)**:
  - Displays cards for all suppliers that have allocated items.
  - **Empty State Behavior**: Completely hides the entire "Supplier Orders" section when there are no active allocations.
  - **`SupplierCard.tsx`**:
    - Header with supplier name, contact info, and item count badge.
    - Editable Remarks / Notes textarea with soft styling (saved into `useProcurementStore`).
    - Allocated item list with quantity, stock, and individual unassign (`X`) buttons.
    - Full-width mobile footer actions (`w-full sm:w-auto h-9 sm:h-8 rounded-xl font-semibold`) for "Print Order Sheet", "Remarks Note", and "Create PO".
- **Section 2: Pending Shortages**:
  - Sole workbench section for tracking and allocating pending shortages needing supplier acquisition.
  - **Collapsible / Accordion Container**: Closed (minimized) by default to prevent UI clutter.
  - **Filter Controls**:
    - Filter toggle pills between "Unassigned" and "All Pending".
    - Date range filter toolbar with quick-preset pills ("Today", "7 days", "30 days"), manual `From Date` & `To Date` pickers, and clear button.
  - **Dual-Mode Presentation**: Vertically stacked native cards on mobile (`block sm:hidden`) rendering Needed Qty, live `StockBadge`, and active product `bonus` badge with full-width "Assign Supplier" / "Reject" actions; structured responsive table on desktop (`hidden sm:block`) with dedicated Bonus column.
- **Section 3: Purchase Orders History & Goods Receipt**:
  - Collapsible accordion with counter badge.
  - **Strict Default Date Filtering (Performance Optimization)**: Initial query strictly defaults to "Today" (`toYmd(new Date())`) to eliminate unbounded historical database scans on initial page load.
  - **Tabbed Lifecycle Interface**: Segmented control tabs toggle between **"Pending"** (`PENDING` or `PARTIAL` status) and **"Completed"** (`COMPLETED` status), displaying live count chips for each category.
  - **Compact Preset Dropdown & Integrated Filtering**: Single compact `<select>` list ("Today", "Last 7 Days", "Last 30 Days", "All Dates") replaces horizontal button rows, seamlessly combining with manual date pickers.
  - **Dual-Mode Presentation**: Native cards on mobile and clean table on desktop featuring live status badges (`Pending`, `Partial`, `Completed`), read-only "View" details modal, "Receive" modal, and "PDF" export.
  - **Physical Receipt Image Upload**: `PurchaseOrderDetailsModal` allows uploading and replacing physical supplier vouchers/invoices (stored in `/uploads/receipts/` via `multer`), with inline thumbnail preview and full-size image modal.

### 6. Products Page Components (`ProductsPage.tsx`)
- **Modern Search & Filter Card**: Clean card (`rounded-2xl border border-slate-200/80 bg-white p-3.5 sm:p-4 shadow-sm`) housing the keyword search input and category/action controls.
- **Dual-Mode Catalog Presentation**:
  - **Mobile View (`block sm:hidden`)**: Vertically stacked native cards (`bg-white rounded-2xl border border-slate-100 p-4 shadow-sm`) rendering item name, trade name, barcode, live `StockBadge`, inline-editable bonus badge (`InlineBonusEdit`), and minimalist Pencil "Edit" button for managers.
  - **Desktop View (`hidden sm:block`)**: Crisp white card table container (`rounded-xl border border-slate-200 bg-white shadow-sm`) with inline-editable bonus cells and manager edit action buttons.
  - **Inline Bonus Editing (`InlineBonusEdit`)**: Clickable bonus badges that seamlessly transform into inline inputs, updating product bonus deals on `blur` or `Enter` with instant optimistic reactivity and automatic search cache invalidation.
- **Standardized Responsive Offset Pagination**:
  - Full offset-based pagination powered by backend `page` (1-based), responsive `limit` (`usePaginationLimit`: 5 on mobile, 10 on desktop), `skip = (page - 1) * limit`, and `take = limit`.
  - API returns standardized shape: `{ data, meta: { total, page, limit, totalPages } }` alongside backwards-compatible `{ items, total, page, limit, totalPages, nextCursor }`.
  - Uses shared `<Pagination />` component with active page windowing and Prev/Next navigation.
  - Automatically resets `page` to 1 upon changing search inputs, filters, or responsive screen size breakpoint.
- **Resilient Empty State Handling**:
  - Empty catalog state ("No products yet. Import an Excel catalog...") is strictly conditioned on `total === 0 && status === 'success' && !stale`.
  - Navigating to page 2+ or fetching intermediate pages preserves the table structure with opacity dimming and never flickers into false empty states.
  - If a page out of bounds is requested, an in-table notice provides a direct "Return to page 1" action rather than hiding the catalog interface.

### 7. Modal Dialogs
- **`AssignSupplierModal.tsx`**: Modal for selecting or changing the supplier allocated to a shortage request, with quick supplier search and option to create a new supplier inline.
- **`ProductFormModal.tsx` & `NewProductForm.tsx`**: Streamlined product creation and editing forms. Supports both Add mode and Edit mode (pre-filling product details and performing `PATCH /api/v1/products/:id` with optimistic version locking). ONLY item name and stock are strictly required, while trade name, barcode, and bonus are optional. Features an integrated live camera barcode scanner modal (`BarcodeScannerModal.tsx`) using `html5-qrcode` to auto-detect and fill barcodes with a single tap.
- **`BarcodeScannerModal.tsx`**: Mobile-optimized camera scanner with automatic camera permission handling, continuous video viewfinder, haptic vibration on detection, and automatic closure upon barcode recognition.
- **`ReceivePOModal.tsx`**: Goods receipt dialog for purchase orders. Features an optional "Source Receipt Number" input to log driver delivery paper vouchers/invoices, check-in toggles per line item that atomically increment product stock in real time, and automatic PO lifecycle status calculation (`PENDING` -> `PARTIAL` -> `COMPLETED`).
- **`PurchaseOrderDetailsModal.tsx`**: Full read-only detail inspection modal for submitted purchase orders. Displays PO number, order date, status, supplier details, driver source receipt number (`sourceReceiptNo`), prepared-by creator, optional notes, and a clean card/table breakdown of all line items (with quantities, bonuses, and consolidated request counts). Includes physical receipt photo inspection and direct PDF download action.
- **`ProductImportModal.tsx`**: Excel workbook file uploader with drag-and-drop and import progress summary.
- **`SupplierForm.tsx` & `SupplierImportForm.tsx`**: Modals for single supplier creation/editing and bulk Excel import.

### 8. Rare Items / Sourcing Tracker (`SpecialOrdersPage.tsx`)
- **Full-Team Collaborative Sourcing**: Allows all employees to report, find leads for, and track hard-to-find medicines and rare pharmaceutical materials.
- **Quick Tracking Header**: Minimalist quick-entry input at top to immediately append new rare items with optional sourcing hints.
- **Unified Single List UI**: Replaces legacy multi-column Kanban board with a sleek, responsive vertical list.
  - **Item Name**: Bold, prominent typography for fast visual scanning.
  - **Hints & Notes**: Directly accessible beneath the item title, clickable to edit sourcing leads.
  - **Interactive Status Badge**: Color-coded pill (`Pending`, `Sourcing`, `Ordered`, `Resolved`) with one-click status transition dropdown.
  - **Quick Action Bar**: One-click checkmark to toggle/mark resolved, notes edit modal trigger, and role-guarded trash delete.
- **Sourcing Notes Modal**: Inline interactive editing of supplier leads, contacts, and notes per item.

### 9. Staff Users & Access Control Management (`UsersPage.tsx`)
- **Staff Accounts Administration**: Manage employee accounts, roles (`Admin`, `Pharmacist`, `DataEntry`), and assigned capabilities.
- **Dual-Mode Presentation**:
  - **Desktop View**: Clean white table featuring columns for Email, Role, Granular Permissions (rendered as emerald badges, or purple "All Permissions (Admin)" pill), Created date, and Actions.
  - **Mobile View**: Vertically stacked cards with inline role and permission badge clusters.
- **Granular Permissions Grid (`UserForm`)**:
  - Checkbox toggle cards with labels and clear capability descriptions for all available permissions (`DELETE_RECORDS`, `ACCESS_PROCUREMENT`, `ACCESS_INVOICES`, `ACCESS_SPECIAL_ORDERS`, `MANAGE_USERS`, `VIEW_REPORTS`).
  - Active toggle styling with emerald border and tinted background.
  - Informational notice alerting that `Admin` role automatically inherits all permissions system-wide.
- **Conditional Action Gates**:
  - Deactivate user action is strictly conditioned on `hasPermission('DELETE_RECORDS')`.
  - Self-deactivation and self-role changes remain strictly blocked for account safety.

### 10. Reports & Analytics Dashboard (`ReportsPage.tsx`)
- **Executive Business Intelligence**: High-level operational overview across inventory, procurement, and supplier pipelines.
- **Top Metric Stat Cards**: 4 responsive summary cards with distinct accent colors and icons:
  - Catalog size (`Pill`, Emerald)
  - Total and completed Purchase Orders (`Truck`, Sky)
  - Active suppliers & warehouses (`Warehouse`, Indigo)
  - Open shortage requests awaiting sourcing (`Clock`, Amber)
- **Top 10 Ordered Medicines**: Rank-ordered list displaying total volume and order occurrences with relative volume bar charts rendered purely via native Tailwind CSS widths.
- **2-Column Analytics Workbench**:
  - **PO Status Distribution**: Stacked horizontal distribution bar with proportional percentages and detailed breakdown cards for `Completed`, `Partial`, and `Pending` lifecycle states.
  - **Top Suppliers Ranking**: Supplier order volume leaderboard with order counts, volume percentages, and visual bars.
- **Dependency-Free Visualizations**: Zero external chart library dependencies, built entirely using responsive Tailwind CSS layouts, flexboxes, and proportional progress fills.

### 11. Database Backup & Restore Management (`BackupManagementPage.tsx`)
- **Automated & Manual Backups**: Combines a daily automated 2:00 AM background cron job (`node-cron`) with an on-demand "Run Manual Backup" capability for administrators.
- **Configurable Storage Destination**: Configurable via the `BACKUP_DIR_PATH` environment variable (e.g. `/var/backups/hangpharma`), with automatic fallback to `./backups`. Directories are created dynamically if not already present.
- **Child Process pg_dump Streaming**: Executes native `pg_dump` via `child_process.spawn` with cross-platform binary resolution, streaming clean SQL snapshots into the designated backup directory.
- **Database Restore via UI & Local Upload**: Administrators can restore the live database either from an existing server snapshot or by uploading a `.sql` file directly from their personal device.
  - **Local Upload & Restore**: Via `POST /api/v1/backups/restore-upload`, uses `multer` diskStorage to receive the `.sql` dump into a temporary directory (`/backups/tmp/`), restores it into PostgreSQL via `psql`, and automatically guarantees unlinking/deletion of the temporary file in a `try...finally` block.
  - **Connection Termination**: Before executing `psql`, the backend executes `SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = current_database() AND pid <> pg_backend_pid();` to drop idle or locked client sessions and prevent lock contention.
  - **psql Child Process**: Spawns `psql` to cleanly restore the plaintext SQL dump into the live PostgreSQL database.
  - **Safety Confirmations**: Strict danger warning via `ConfirmModal` (`"DANGER: This will wipe current live data and replace it entirely. You will be logged out. Are you absolutely sure?"`), coupled with a non-closable full-screen backdrop loading overlay during the operation, followed by automatic page reload (`window.location.reload()`).
- **Admin-Restricted Access**: All backup endpoints and views are strictly restricted to users with the `Admin` role.
- **Dual-Mode Snapshot Browser**: Responsive table on desktop and native cards on mobile detailing filename, formatted file size (KB/MB), and ISO creation timestamp.
- **Direct Stream Download**: Authenticated streaming download endpoint (`/api/v1/backups/download/:filename`) with path-traversal prevention.
- **Snapshot Lifecycle Management**: Integrated `ConfirmModal` for safely purging obsolete backup files from server storage.

---

## 5. State Management & Global Stores

```mermaid
graph LR
    subgraph Browser Storage & APIs
        LocalStorage[localStorage]
        WebLocks[navigator.locks]
        BC_Auth[BroadcastChannel 'hp-auth']
        BC_Stock[BroadcastChannel 'hp_stock_sync']
    end

    subgraph Zustand Stores
        AuthStore[auth.store.ts]
        ProcurementStore[procurement.store.ts]
        StockStore[stock.store.ts]
        UiStore[ui.store.ts]
        SyncStore[sync.store.ts]
        ToastStore[toast.store.ts]
    end

    AuthStore <--> WebLocks
    AuthStore <--> BC_Auth
    ProcurementStore <-->|hp-procurement-allocations| LocalStorage
    StockStore <--> BC_Stock
    UiStore <-->|hp-ui| LocalStorage
```

### Store Breakdown
1. **`auth.store.ts` (`useAuthStore`)**:
   - Holds `user`, `token` (access token in memory), `expiresAt`, `status` (`initializing`, `authenticated`, `unauthenticated`, `offline`).
   - Uses `navigator.locks.request('hp-auth-refresh')` to prevent multiple tabs or the service worker from racing refresh token rotation (which triggers token reuse revocation).
   - Listens to `BroadcastChannel('hp-auth')` to sync login/logout state across browser tabs.
   - Sets a preemptive refresh timer 60 seconds before token expiration.
2. **`stock.store.ts` (`useStockStore`)**:
   - Holds `stocks: Record<productId, string>` representing real-time database stock values.
   - `setStock(productId, stock)`: Updates local memory state and posts a message to `BroadcastChannel('hp_stock_sync')` so all tabs re-render reactively.
   - `refreshStock(productId)`: Fetches current stock from `/api/v1/products/:id` and broadcasts update.
3. **`procurement.store.ts` (`useProcurementStore`)**:
   - Persisted in `localStorage` under `hp-procurement-allocations`.
   - `assignments: Record<requestId, supplierId>`: Tracks which pending shortages are allocated to which vendor card.
   - `supplierNotes: Record<supplierId, string>`: Holds in-progress remarks/notes for each vendor card before the PO is officially placed.
   - `pruneMissing(validRequestIds)`: Automatically cleans up stale allocations when shortage requests are deleted or completed.
4. **`ui.store.ts` (`useUiStore`)**:
   - Persisted in `localStorage` under `hp-ui`.
   - Manages `sidebarCollapsed: boolean` state.
5. **`sync.store.ts` (`useSyncStore`)**:
   - Interacts with Workbox service worker to monitor offline status, queue size, and retry failed idempotent requests.
6. **`toast.store.ts` (`useToastStore` / `toast`)**:
   - Ephemeral array of notifications with auto-dismiss timeouts (default: 3500ms).

---

## 6. Backend API & Core Business Logic

### Granular RBAC & Permissions Architecture

The application enforces a dual-layer security model combining high-level user roles with granular, capability-based permissions:

```
AVAILABLE_PERMISSIONS:
  ├── DELETE_RECORDS         (Allows permanent deletion or deactivation across all modules)
  ├── ACCESS_PROCUREMENT     (Access to purchase orders, shortages, and goods receipts)
  ├── ACCESS_INVOICES        (Access to invoice generation, sequences, and history)
  ├── ACCESS_SPECIAL_ORDERS  (Access to hard-to-find materials and rare items sourcing tracker)
  ├── MANAGE_USERS           (Access to employee accounts, role assignments, and permissions)
  └── VIEW_REPORTS           (Access to business intelligence analytics and dashboard)
```

- **Super Admin Bypass**: Any user with `role === 'Admin'` inherently bypasses all permission checks and possesses full operational access across the entire system.
- **Middleware Enforcement (`requirePermission(permission)`)**: Evaluates `req.user.permissions.includes(requiredPermission)`. Every authenticated request queries the user's current database state (`prisma.user.findFirst({ select: { role: true, permissions: true } })`), ensuring permission revocations take effect in real time without stale JWT token delays.
- **Session Invalidation on Permission Changes**: When an administrator updates a user's permissions, active refresh tokens for non-self accounts are immediately revoked, requiring re-authentication.

### API Endpoints Overview (`/api/v1`)

```
/api/v1
  ├── /auth
  │     POST   /login                 (Rate-limited login, sets HttpOnly refresh cookie)
  │     POST   /refresh               (Rotates refresh token family with reuse detection)
  │     POST   /logout                (Revokes refresh token, clears cookie)
  ├── /products
  │     GET    /                      (Standardized pagination: page, limit, skip/take; returns { data, meta }; search by name, trade name, barcode)
  │     GET    /by-barcode            (Exact barcode lookup)
  │     GET    /:id                   (Single product details)
  │     POST   /                      (Create product; Manager only; Idempotency required)
  │     PATCH  /:id                   (Update product / stock; Manager only; Optimistic versioning)
  │     PATCH  /:id/issue             (Toggle or set product hasIssue boolean status)
  │     DELETE /:id                   (Soft delete product; requires 'DELETE_RECORDS')
  │     POST   /import                (Bulk Excel catalog import with chunked locks)
  ├── /order-sheets
  │     GET    /                      (Standardized pagination: page, limit; filtered by status/creator; returns { data, meta })
  │     GET    /creators              (List creators with active pending orders)
  │     GET    /:id                   (Get single order sheet)
  │     POST   /                      (Single line creation; Idempotent)
  │     POST   /batch                 (Atomic batch submit up to 200 items; Idempotent)
  │     PATCH  /:id                   (Update quantity/notes; FOR UPDATE NOWAIT lock)
  │     DELETE /:id                   (Soft-delete order sheet; requires 'DELETE_RECORDS')
  │     POST   /:id/shortage          (Move order sheet to shortages workflow; Idempotent)
  ├── /purchase-requests (Shortages)
  │     GET    /                      (Standardized pagination: page, limit; filtered by status, from/to dates, mine; returns { data, meta })
  │     POST   /                      (Create shortage request; upserts & merges open pending)
  │     DELETE /:id                   (Cancel purchase request; requires 'DELETE_RECORDS')
  ├── /purchase-orders                (Module protected by 'ACCESS_PROCUREMENT')
  │     GET    /                      (Standardized pagination: page, limit, tab; date range filtering from/to; returns { data, meta })
  │     GET    /:id                   (Get PO with aggregated lines and supplier snapshot)
  │     POST   /                      (Aggregate shortage requests into PO; Idempotent)
  │     POST   /:id/receipt           (Upload physical receipt image via multer)
  │     DELETE /:id/receipt           (Delete attached receipt; requires 'DELETE_RECORDS')
  │     PATCH  /:id/receive-line      (Goods receipt: marks PO line received, increments stock atomically, updates optional sourceReceiptNo)
  │     PATCH  /:id/source-receipt    (Update supplier driver physical receipt number metadata)
  ├── /suppliers
  │     GET    /                      (List suppliers with text search)
  │     GET    /options               (Lightweight id/name options list)
  │     POST   /                      (Create supplier; Manager only; Idempotent)
  │     PATCH  /:id                   (Update supplier; Manager only)
  │     DELETE /:id                   (Soft-delete supplier; requires 'DELETE_RECORDS')
  │     POST   /import                (Bulk Excel supplier import)
  ├── /special-orders                 (Module protected by 'ACCESS_SPECIAL_ORDERS')
  │     GET    /                      (List rare items with optional status/search filters)
  │     POST   /                      (Create rare item to track in PENDING)
  │     PATCH  /:id                   (Update item name, notes, or status)
  │     PATCH  /:id/status            (Transition status: PENDING -> SOURCING -> ORDERED -> RESOLVED)
  │     DELETE /:id                   (Remove tracked item; requires 'DELETE_RECORDS')
  ├── /invoices                       (Module protected by 'ACCESS_INVOICES')
  │     GET    /                      (Standardized pagination: page, limit; returns { data, meta })
  │     GET    /:id                   (Get invoice and linked order sheets)
  │     POST   /                      (Generate invoice; locks sequence & pending orders)
  ├── /notes
  │     GET    /                      (List notes; non-admins get own notes, Admin gets all notes with optional userId filter)
  │     POST   /                      (Create personal note assigned to req.user.id)
  │     PATCH  /:id                   (Toggle isCompleted or edit note text; owner or Admin)
  │     DELETE /:id                   (Delete note; requires 'DELETE_RECORDS')
  ├── /reports                        (Module protected by 'VIEW_REPORTS')
  │     GET    /kpis                  (High-level metrics: total products, suppliers, orders, shortages)
  │     GET    /top-products          (Top 10 most ordered products by quantity using Prisma groupBy)
  │     GET    /po-status             (Purchase orders count and percentage breakdown by status)
  │     GET    /supplier-stats        (Top suppliers ranked by total assigned purchase orders)
  ├── /users                          (Module protected by 'MANAGE_USERS')
  │     GET    /                      (List staff accounts with assigned permissions)
  │     GET    /:id                   (Get user details)
  │     POST   /                      (Create user with role, permissions, and Argon2 hash)
  │     PATCH  /:id                   (Update email, role, password, or permissions)
  │     DELETE /:id                   (Deactivate user; requires 'DELETE_RECORDS')
  └── /backups                        (Module protected by 'Admin' role)
        GET    /                      (List local database backups and configured directory, sorted newest first)
        POST   /manual                (Trigger on-demand pg_dump backup execution)
        POST   /restore               (Terminate active sessions and restore database from selected snapshot via psql)
        POST   /restore-upload        (Upload .sql file via multer, terminate sessions, restore with psql, and cleanup temp file)
        GET    /download/:filename    (Stream requested .sql backup file for download)
        DELETE /:filename             (Delete backup file from server disk)

---

## 7. Critical Workflows & Data Integrity Mechanisms

### 1. Shortage Separation Workflow (`moveOrderSheetToShortage`)
When an order item cannot be fulfilled from stock, a manager transfers it from the order sheet into the shortages queue:
1. Begins a database transaction (`withTx`).
2. Locks the order sheet row using `SELECT ... FOR UPDATE NOWAIT`. If locked by an active invoicing job, it fails fast with a `409 Conflict`.
3. Verifies `status === 'pending'` and checks the optimistic lock version.
4. Updates `order_sheets.status` to `'shortage'` and increments its `version`.
5. Calls `createPurchaseRequest`:
   - Checks if an open `Pending` request for this `(product_id, requested_by)` already exists using the partial unique index `purchase_requests_open_uq`.
   - Uses an upsert query:
     ```sql
     INSERT INTO purchase_requests (product_id, quantity, notes, requested_by)
     VALUES ($1, $2, $3, $4)
     ON CONFLICT (product_id, requested_by) WHERE status = 'Pending'
     DO UPDATE SET
       quantity = purchase_requests.quantity + EXCLUDED.quantity,
       notes = coalesce(EXCLUDED.notes, purchase_requests.notes),
       version = purchase_requests.version + 1,
       updated_at = now()
     RETURNING id;
     ```
6. Both actions commit atomically in the same transaction.

### 2. Purchase Order Generation & Aggregation (`createPurchaseOrder`)
1. Locks the chosen supplier record using `SELECT ... FOR SHARE`.
2. Locks all specified `purchase_requests` in sorted ID order using `FOR UPDATE` to prevent deadlocks:
   ```sql
   SELECT id FROM purchase_requests
   WHERE id = ANY($1::uuid[]) AND status = 'Pending'
   ORDER BY id ASC FOR UPDATE;
   ```
3. Fails with `409 Conflict` if any requested item has already been ordered or cancelled.
4. Aggregates multiple requests for identical products into consolidated purchase order lines using `GROUP BY`:
   ```sql
   SELECT p.id AS "itemId", COALESCE(p.barcode, '') AS sku, p.barcode, p.item_name AS "itemName", p.trade_name AS "tradeName",
          sum(pr.quantity)::numeric(15,2) AS quantity, count(*)::int AS "requestCount"
   FROM purchase_requests pr
   JOIN products p ON p.id = pr.product_id
   WHERE pr.id = ANY($1::uuid[])
   GROUP BY p.id, p.barcode, p.item_name, p.trade_name
   ORDER BY p.item_name ASC;
   ```
5. Allocates a gapless PO sequence number via `allocatePoSequence` on `invoice_sequences`.
6. Creates the `PurchaseOrder` and `PurchaseOrderLine` records, snapshots supplier details, links all `PurchaseRequest` IDs, and marks them `Ordered`.

### 3. Invoice Generation Workflow (`generateInvoice`)
1. Locks selected pending order sheets with `FOR UPDATE SKIP LOCKED`.
2. Sums order line monetary totals strictly within PostgreSQL `numeric(15,2)` arithmetic (never in JavaScript floating-point numbers).
3. Locks the `invoice_sequences` row for the series with `FOR UPDATE` and increments the counter, guaranteeing gapless legal numbers.
4. Creates the `Invoice` record and links all included `OrderSheet` rows, updating their status to `'invoiced'`.

### 4. Idempotency Key Engine (`runIdempotent`)
- All mutating POST endpoints enforce the `Idempotency-Key` header.
- The backend computes a SHA-256 fingerprint of the request payload and checks the `idempotency_keys` table.
- If a matching completed request is found, the cached response is returned without re-executing logic.
- If a concurrent request is already running, the request waits or fails cleanly, preventing duplicate submissions during network retries.

### 5. Goods Receipt & Stock Increment Workflow (`receivePurchaseOrderLine`)
- Managed via `PATCH /api/v1/purchase-orders/:id/receive-line` taking `{ lineId, isReceived }`.
- Executed inside a strict database transaction (`withTx`):
  1. Finds and validates the target `PurchaseOrderLine` belonging to `:id`.
  2. If `isReceived` status is changing:
     - Locks the underlying `Product` row using `SELECT id FROM products WHERE id = $1 FOR UPDATE`.
     - When received (`false -> true`): Atomically increments inventory stock via `tx.product.update({ where: { id }, data: { stock: { increment: line.quantity }, version: { increment: 1 } } })`.
     - When unreceived (`true -> false` undo): Atomically decrements inventory stock via `tx.product.update({ where: { id }, data: { stock: { decrement: line.quantity }, version: { increment: 1 } } })`.
     - Updates `purchase_order_lines.is_received = $isReceived`.
  3. Evaluates all line items in the purchase order to determine overall order status:
     - If all lines have `isReceived = true` -> sets `purchase_orders.status` to `COMPLETED`.
     - If at least one line is received -> sets `purchase_orders.status` to `PARTIAL`.
     - If zero lines are received -> sets `purchase_orders.status` to `PENDING`.
  4. Returns the updated order with full line details.
  5. The frontend optimistically updates line and order status, and calls `useStockStore.getState().refreshStock(productId)` to update real-time stock counters across all views and open browser tabs.

---

## 8. Prisma Database Schema Reference

The core models defined in `prisma/schema.prisma` are:

- **`User`**: Staff accounts (`id`, `email`, `passwordHash`, `role: Admin | Pharmacist | DataEntry`, `permissions: String[] [default []]`, `version`, relations to notes, orders, invoices, and purchase requests).
- **`Note`**: Employee task/notebook items (`id: Uuid`, `text: Text`, `isCompleted: Boolean`, `userId: Uuid` [relation to `User`], `createdAt`, `updatedAt`).
- **`Product`**: Catalog medicines (`id`, `barcode?`, `itemName` [required], `tradeName?`, `bonus?` [VarChar(64)], `stock: Decimal(15,2)` [required], `version`, indexes on trigram search and barcode). The `sku` and `unitPrice` fields have been permanently removed in favor of pharmaceutical `bonus` tracking and high-speed data entry.
- **`OrderSheet`**: Individual order lines (`id`, `productId`, `quantity`, `unitPrice`, `stockSnapshot`, `lineTotal`, `status: pending | invoiced | shortage`, `invoiceId`, `createdBy`, `version`).
- **`Invoice`**: Sales invoices (`id`, `series`, `invoiceNumber: BigInt`, `total: Decimal(15,2)`, `lineCount`, `createdBy`).
- **`InvoiceSequence`**: Gapless counter table (`series: VarChar(16)`, `counter: BigInt`).
- **`PurchaseRequest`**: Shortage acquisition items (`id`, `productId`, `quantity`, `status: Pending | Ordered | Cancelled`, `requestedBy`, `purchaseOrderId`, `version`).
- **`Supplier`**: Drug vendors/warehouses (`id`, `name`, `contactInfo`, `address`, `version`).
- **`PurchaseOrder`**: Official vendor order (`id`, `series`, `sequence: BigInt`, `poNumber`, `status: PENDING | PARTIAL | COMPLETED`, `receiptImageUrl: VarChar(500)?`, `sourceReceiptNo: VarChar(100)?`, `supplierId`, `supplierName`, `supplierContact`, `supplierAddress`, `notes`, `lineCount`, `createdBy`).
- **`PurchaseOrderLine`**: Aggregated line items per PO (`id`, `purchaseOrderId`, `itemId`, `sku`, `barcode`, `itemName`, `tradeName`, `quantity: Decimal(15,2)`, `requestCount: Int`, `isReceived: Boolean [default false]`).
- **`SpecialOrder`**: Rare item sourcing tracker (`id`, `itemName`, `notes: Text?`, `status: PENDING | SOURCING | ORDERED | RESOLVED`, `createdBy: Uuid?`, `createdAt`, `updatedAt`).
- **`RefreshToken`**: Refresh token rotation records (`tokenHash`, `familyId`, `sessionExpiresAt`, `revokedAt`, `replacedById`).
- **`IdempotencyKey`**: Request fingerprint cache (`userId`, `key`, `scope`, `requestHash`, `responseStatus`, `responseBody`).

---

## 9. Developer Guidelines & Checklist for Future Tasks

When implementing future updates or bug fixes:
1. **Never mutate monetary or stock values with JavaScript floats**: Keep calculations in database queries or format with `formatDecimal` from `web/src/lib/decimal.ts`.
2. **Preserve Optimistic Locking**: When modifying `OrderSheet`, `Product`, `PurchaseRequest`, `Supplier`, or `User`, always supply and check the `version` field.
3. **Keep Real-Time Stock Reactive**: Whenever stock is modified or displayed, use `StockBadge` and call `useStockStore.getState().setStock(...)` or `refreshStock(...)` so all views and open browser tabs immediately update without full page reloads.
4. **Follow Minimalist Tailwind CSS Patterns**:
   - Use `rounded-2xl border border-slate-200 bg-white shadow-xs` for cards and tables.
   - Use `bg-emerald-600 hover:bg-emerald-700 text-white` for primary actions.
   - Use `border border-slate-300 bg-white text-slate-700 hover:bg-slate-50` for secondary buttons.
   - Retain `tabular-nums` on all figures, quantities, and dates.
5. **Always Test Offline/PWA Implications**: Ensure mutations work seamlessly with idempotency keys and don't break background sync mechanisms.
6. **Mobile Keyboard & Viewport Stability (Web/PWA)**: Screens with interactive typing workflows (such as `OrderSheetsPage`) enforce `height: 100dvh`, lock body overscroll (`overflow: hidden`, `overscroll-behavior: none`), and guarantee all `<input>` elements have a minimum font-size of `16px` (`text-[16px]` or `text-base`) to eliminate iOS Safari viewport auto-zooming and virtual keyboard layout jumps.
7. **Smart Catalog Autocomplete in Notebook**: The notebook input supports live search autocomplete filtered strictly by `Item Name`. Selecting an item autofills its name without barcode or bonus attributes, while still permitting arbitrary freeform text entry.
8. **Draft Line Bonus Configuration**: In `OrderSheetsPage`, order draft lines allow direct inline editing of pharmaceutical bonus quantities next to `StockBadge` (initialized from `product.bonus`), which is submitted alongside quantity in the batch order payload.
9. **Mandatory Documentation Sync (CRITICAL RULE)**: Every time you add a new feature, modify existing logic, or change the UI, you MUST update `SYSTEM_ARCHITECTURE.md` at the end of your task to accurately reflect the new changes. Never finish a task leaving the documentation out of sync with the codebase.

---

## 10. Production Deployment & Concurrency Control

### 1. High-Concurrency Stock & Order Processing Mechanics
When deployed in a multi-user environment where dozens of staff members concurrently search, add, or finalize orders:
- **Atomic In-Database Stock Mutations**:
  - The application strictly avoids in-memory read-and-replace patterns (e.g. `product.stock = product.stock - qty; await save(product)`). Such patterns result in classic lost-update race conditions and negative inventory under concurrent operations.
  - All stock deductions are executed atomically directly on PostgreSQL via Prisma's atomic decrement:
    ```typescript
    await tx.product.update({
      where: { id: productId },
      data: {
        stock: { decrement: quantity },
        version: { increment: 1 },
      },
    });
    ```
- **Negative Stock & Backorder Support for Internal Requisitions**:
  - Because this is an internal employee-to-employee requisition system, tracking negative stock represents backorders and inventory deficits without interrupting daily pharmacy operations.
  - The PostgreSQL check constraint `products_stock_nonneg` has been dropped (`prisma/migrations/20261111111500_allow_negative_stock/migration.sql`), allowing `products.stock` (type `DECIMAL(15,2)`) to transition into negative values.
  - Internal orders (`createOrderSheet`, `createOrderSheetBatch`, and `updateOrderSheet`) proceed unimpeded regardless of current inventory levels, atomically decrementing stock at the database level.
- **Deterministic Row Lock Ordering (Deadlock Elimination)**:
  - When batch orders are placed (`createOrderSheetBatch`), multiple products are locked and decremented in a single transaction.
  - If Transaction A locks Product 1 then Product 2, while concurrent Transaction B locks Product 2 then Product 1, PostgreSQL triggers a deadlock (`SQLSTATE 40P01`).
  - To eliminate lock acquisition cycles, all product IDs are deduplicated and sorted deterministically before row locks are acquired:
    ```typescript
    const uniqueProductIds = Array.from(new Set(items.map((i) => i.productId))).sort();
    await tx.$queryRaw`
      SELECT id FROM products
      WHERE id = ANY(${uniqueProductIds}::uuid[]) AND deleted_at IS NULL
      ORDER BY id ASC
      FOR UPDATE;
    `;
    ```
  - Batch quantities per product are aggregated, and each product's stock is decremented once per transaction.
- **Stock Restoration Lifecycle**:
  - **Order Deletion (`softDeleteOrderSheet`)**: When a pending order line is cancelled, stock is immediately restored via atomic increment: `{ stock: { increment: quantity } }`.
  - **Quantity Adjustments (`updateOrderSheet`)**: When an order quantity changes from `oldQty` to `newQty`, the exact delta (`newQty - oldQty`) is decremented or incremented atomically against the product.
  - **Shortage Transfer (`moveOrderSheetToShortage`)**: When an order item cannot be fulfilled and is moved to procurement/shortage, its held stock is restored via atomic increment so other orders or inventory counts reflect actual shelf quantities.
- **Invoicing Concurrency (`generateInvoice`)**:
  - Pending orders being invoiced are locked with `FOR UPDATE SKIP LOCKED`. If another cashier or invoicing task is processing overlapping lines, neither transaction blocks; each cleanly grabs available unlocked lines.

### 2. High-Performance Product Search & Database Indexes
To maintain sub-10ms response times under heavy concurrent searching:
- **Index Architecture (`prisma/schema.prisma`)**:
  - **B-Tree Partial Indexes**: `products_item_name_idx` and `products_trade_name_idx` index active (non-deleted) products (`WHERE deleted_at IS NULL`), accelerating exact matches and prefix searches.
  - **Barcode Index**: B-Tree index on `barcode` ensures instantaneous barcode scanner lookups.
  - **Trigram GIN Indexes**: `products_item_name_trgm_idx` and `products_trade_name_trgm_idx` power ultra-fast fuzzy substring searching.
- **Bounded Query Execution**:
  - Product queries across `listProducts`, `searchProducts`, and `findProductsByBarcode` strictly enforce upper-bound `take` limits (e.g. `take: 50` or capped pagination `Math.min(limit, 100)`).
  - Unbounded queries (`SELECT *`) are banned to eliminate Node.js event-loop blocking and memory bloat on high-traffic instances.

### 3. Production Deployment Architecture (Linux, PM2, PostgreSQL)
- **Process Management**:
  - Backend runs as a managed service via **PM2** (e.g. `pm2 start dist/server.js -i max --name pharma-api`).
  - Native graceful shutdown hooks (`SIGTERM`, `SIGINT`) close Prisma connections and ongoing HTTP requests cleanly without abrupt socket termination.
- **Database Connection Pooling**:
  - PostgreSQL `max_connections` should be configured based on PM2 worker counts.
  - Prisma connection limits can be configured in the database URL connection string:
    `DATABASE_URL="postgresql://user:pass@host:5432/dbname?connection_limit=10&pool_timeout=20"`
  - When scaling horizontally across multiple server nodes, PgBouncer in transaction-pooling mode should front PostgreSQL.
- **HTTPS Enforcement for Hardware APIs**:
  - Browser camera access (WebRTC `navigator.mediaDevices.getUserMedia`) for the barcode scanner requires a secure context (`https://` or `localhost`).
  - Production deployments must terminate TLS via a reverse proxy (Nginx / Caddy / Cloudflare) with HTTP/2 and WebSocket upgrade support.

---

## 11. Security Architecture & Hardening

The Hang Pharma application incorporates defense-in-depth security measures spanning HTTP transport, authentication, payload validation, database isolation, and file handling:

### 1. HTTP Security Headers (`helmet`)
- **Helmet Middleware**: Integrated in `src/app.ts` to set standard OWASP-recommended security headers (Strict-Transport-Security, X-Content-Type-Options, X-Frame-Options, DNS prefetch control, etc.).
- **Cross-Origin Resource Policy (CORP)**: Configured with `crossOriginResourcePolicy: { policy: 'cross-origin' }` to permit authenticated frontend clients and PWA service workers to fetch uploaded static resources (e.g. receipt photos in `/uploads/receipts/`) without cross-origin asset blocking.
- **Header Obfuscation**: Disabled Express fingerprinting via `app.disable('x-powered-by')`.

### 2. CORS Policy & Origin Verification
- **Express CORS Configuration**:
  - In production, cross-origin requests are strictly restricted to the exact configured PWA origin (`env.APP_ORIGIN`).
  - In development and test environments, loopback origins (`localhost` and `127.0.0.1` on any port) are permitted to facilitate local testing.
  - Whitelists only necessary HTTP methods (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`, `OPTIONS`) and headers (`Content-Type`, `Authorization`, `Idempotency-Key`).
- **Defense-in-Depth Origin Guard (`requireAppOrigin`)**:
  - State-modifying authentication routes (`/api/v1/auth/*`) execute an additional strict middleware check verifying `req.get('Origin')` against `env.APP_ORIGIN` (with localhost permitted in non-production), preventing CSRF and origin spoofing attacks.

### 3. Multi-Tier Rate Limiting (`express-rate-limit`)
- **Global API Limiter**: Enforces a ceiling of 1,000 requests per 15 minutes per IP address on all `/api/*` routes to safeguard against distributed denial-of-service (DDoS) and aggressive crawling.
- **Brute-Force Login Limiter (`loginLimiter`)**: Strictly limits sign-in attempts on `POST /api/v1/auth/login` to 10 requests per 15 minutes per composite key (`IP + email`). Exceeding this quota returns HTTP 429 (`TOO_MANY_ATTEMPTS`).
- **Token Refresh Limiter (`refreshLimiter`)**: Caps session refresh calls on `POST /api/v1/auth/refresh` at 30 requests per minute per IP to mitigate token cycling abuse.

### 4. Input Validation & Strict Sanitization
- **Strict Zod Schemas**: Every route parameter, query string, and payload is parsed and validated using Zod.
  - Strings are automatically trimmed (`.trim()`) to eliminate leading/trailing whitespace.
  - String lengths are strictly capped (e.g., search terms `max(100)`, notes `max(2000-5000)`, barcodes `max(64)`, emails `max(254)`) to eliminate denial-of-service via memory exhaustion or oversized request bodies.
  - Arrays are constrained by minimum and maximum element limits (e.g., `MAX_BATCH_ITEMS = 200`, `MAX_PO_REQUESTS = 500`, permissions `max(100)`).
  - Unrecognized request fields are rejected using `z.strictObject()`.
- **SQL Injection Prevention**: Prisma ORM is utilized for all database operations. When raw queries are required for advisory locks or complex aggregation (`$queryRaw`, `$executeRaw`), parameterized tagged template literals are strictly used (e.g. `${id}::uuid`), guaranteeing that user-controlled values are never concatenated into raw SQL strings.

### 5. Password & Session Security
- **Argon2id Password Hashing**: Implemented via `@node-rs/argon2` conforming to OWASP guidelines:
  - Memory cost: 19,456 KiB (~19 MiB).
  - Time cost (iterations): 3.
  - Parallelism (lanes): 1.
  - Includes a constant-work timing equalizer (`hp-timing-equalizer`) for non-existent users to eliminate user enumeration via response timing discrepancies.
- **Short-Lived Access Tokens**: Signed with HS256 (`jose`) with an expiration period of 15 minutes (`ACCESS_TOKEN_TTL_SECONDS = 900`), minimizing the window of vulnerability in the event of client-side token exposure.
- **Secure Refresh Cookie Lifecycle**:
  - Refresh tokens are stored in an `HttpOnly`, `SameSite=Strict` cookie (`hp_rt`) scoped exclusively to the authentication path (`/api/v1/auth`).
  - Cookies strictly mandate `secure: true` in production environments.
  - Logout operations (`POST /api/v1/auth/logout`) explicitly invalidate the token family in the database (`auth_refresh_tokens.revoked_at = now()`) and immediately clear the client cookie via `clearCookie()`.

### 6. File Upload Security (`/uploads/receipts`)
- **Strict MIME Type Whitelisting**: The `multer` upload handler strictly allows only `image/jpeg`, `image/png`, and `image/webp`. Executable files, scripts (`.sh`, `.js`, `.php`), and arbitrary binaries are rejected at the filter boundary with HTTP 422 (`INVALID_IMAGE`).
- **File Extension Verification**: Enforces that uploaded filenames possess matching safe extensions (`.jpg`, `.jpeg`, `.png`, `.webp`).
- **Size Capping**: Enforces a strict server-side file size limit of 10 MB per file, preventing disk exhaustion.
- **Cryptographic Filename Generation**: Stored files are renamed using `Date.now()` combined with high-entropy random bytes (`crypto.randomBytes(8).toString('hex')`), completely preventing path traversal (`../`) and file overwrite attacks.

---

## 12. Automated Performance & Load-Testing Suite

To ensure sub-50ms database query response times and sustain high concurrent pharmacy operations without degradation, an automated performance suite is integrated in [`scripts/load-test.ts`](file:///c:/Users/a/Documents/MEGA/myProject/hang%20pharma/scripts/load-test.ts).

### 1. Test Harness Architecture (`autocannon`)
- **Runner**: Powered by `autocannon` with pipelined HTTP connection pooling and automated result aggregation.
- **CLI Command**: `npm run test:load` (supports `-c <connections>`, `-d <duration>`, `--port <port>`, and `--quick`).
- **In-Process Server Lifecycle**: Detects if an active backend instance is already listening on the target port; if absent, it spins up an in-process Express server instance via `createApp()` and shuts it down cleanly upon benchmark completion.
- **Dynamic Authentication**: Mints an in-memory HS256 Admin access token with all granular permissions (`ACCESS_PROCUREMENT`, `VIEW_REPORTS`, `DELETE_RECORDS`) and internal rate-limit bypass credentials (`X-Internal-Secret: JWT_ACCESS_SECRET`) to test authenticated workloads realistically without hitting rate-limiting floors.

### 2. High-Frequency Targeted Endpoints
1. **`GET /api/v1/products?page=1&limit=10`**: High-traffic catalog browse and pagination with `deleted_at IS NULL` filtering and keyset ordering.
2. **`GET /api/v1/purchase-orders?tab=PENDING&page=1&limit=10`**: Procurement history with multi-status filtering (`PENDING`, `PARTIAL`) and chronological sorting.
3. **`GET /api/v1/reports/kpis`**: Multi-table aggregation dashboard querying active products, suppliers, purchase requests, and purchase orders.

### 3. Database Indexes for Query Optimization (`20261109205500_performance_indexes`)
To guarantee sub-50ms execution times under concurrent workloads, specific B-tree composite indexes were created:
- **`products_deleted_at_idx` & `products_deleted_created_idx`**: `("deleted_at", "created_at" DESC, "id" DESC)` prevents full table scans on soft-deleted filter queries.
- **`purchase_orders_status_created_idx`**: `("status", "created_at" DESC, "id" DESC)` accelerates tabbed procurement queries (`PENDING` / `PARTIAL`).
- **`purchase_orders_supplier_created_idx`**: `("supplier_id", "created_at" DESC, "id" DESC)` accelerates vendor order lookups.
- **`purchase_order_lines_po_idx`**: `("purchase_order_id")` accelerates line-item lookups during PO detail inspection.
- **`suppliers_deleted_at_idx` & `suppliers_keyset_idx`**: `("deleted_at")` and `("created_at" DESC, "id" DESC)` optimize vendor KPI counts.

### 4. Verified Benchmark Results (Production Readiness SLA)
Under concurrent load testing against live PostgreSQL:
- **Raw Database Query Latencies**:
  - `Product Catalog Query`: **~9.9ms - 29.1ms** avg (SLA < 50ms)
  - `Procurement History Query`: **~2.8ms - 9.8ms** avg (SLA < 50ms)
  - `Dashboard KPI Aggregation (5 concurrent counts)`: **~15.5ms - 23.3ms** avg (SLA < 50ms)
- **HTTP Throughput & Latency at 50 Concurrent Connections**:
  - `Products Catalog`: **510 RPS**, p50: **93ms**, p99: **228ms**, **3.15 MB/s**, **100% 2xx (0 errors)**
  - `Procurement History`: **660 RPS**, p50: **74ms**, p99: **124ms**, **3.59 MB/s**, **100% 2xx (0 errors)**
  - `Reports & Analytics KPIs`: **508 RPS**, p50: **97ms**, p99: **126ms**, **0.53 MB/s**, **100% 2xx (0 errors)**
- **HTTP Throughput & Latency at 100 Concurrent Connections**:
  - `Products Catalog`: **759 RPS**, p50: **124ms**, p99: **273ms**, **4.68 MB/s**, **100% 2xx (0 errors)**
  - `Procurement History`: **819 RPS**, p50: **119ms**, p99: **252ms**, **4.46 MB/s**, **100% 2xx (0 errors)**
  - `Reports & Analytics KPIs`: **659 RPS**, p50: **149ms**, p99: **188ms**, **0.69 MB/s**, **100% 2xx (0 errors)**

---

## 13. Production Deployment & Process Management (Linux VPS)

The complete application is structured for turnkey deployment on a Linux VPS behind Cloudflare Tunnel, detailed step-by-step in [`DEPLOYMENT.md`](file:///c:/Users/a/Documents/MEGA/myProject/hang%20pharma/DEPLOYMENT.md).

### 1. Unified Single-Origin Static Serving (`src/app.ts`)
- **Compiled Frontend Assets**: The Express 5 backend automatically checks for the compiled React 19 PWA at `web/dist`. When present, it mounts `express.static(clientDist)` to serve all bundled scripts, stylesheets, service workers, and icons.
- **Client-Side Routing Fallback**: Uses an Express 5 wildcard route (`app.get('{*splat}', ...)`) that sends `web/dist/index.html` for any client-side page reload (e.g. `/products`, `/procurement`, `/reports`).
- **API Boundary Protection**: The fallback explicitly excludes `/api` and `/uploads` paths, ensuring invalid API requests cleanly hit the standard 404 JSON error handler (`AppError(404, 'NOT_FOUND')`).

### 2. PM2 Process Daemonization (`ecosystem.config.js` & `ecosystem.config.cjs`)
- **Process Name**: `hang-pharma-api`
- **Entry Point**: `dist/server.js` (compiled from `src/server.ts`)
- **Environment**: Injects `NODE_ENV: "production"` and `PORT: 3005`.
- **Fault Tolerance**: `autorestart: true`, `max_memory_restart: '1G'`. Both ESM (`ecosystem.config.js`) and CJS (`ecosystem.config.cjs`) manifests are provided for universal PM2 version compatibility across Linux distributions.

### 3. Cloudflare Tunnel & CORS Hardening
- **Domain**: `https://hang.gmc-kalar.com` maps directly to `http://localhost:3005` via `cloudflared`.
- **Environment Template (`.env.example`)**: Explicitly sets `APP_ORIGIN=https://hang.gmc-kalar.com`, `PORT=3005`, and `TRUST_PROXY_HOPS=1` so reverse-proxy client IP detection and strict CORS headers align seamlessly.





