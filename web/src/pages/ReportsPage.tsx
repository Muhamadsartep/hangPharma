import {
  AlertCircle,
  BarChart3,
  Building2,
  CheckCircle2,
  Clock,
  Loader2,
  PackageCheck,
  Pill,
  RotateCw,
  TrendingUp,
  Truck,
  Warehouse,
} from 'lucide-react'
import { useEffect, useState } from 'react'
import { PageHeader } from '../components/PageHeader'
import {
  getPoStatusDistribution,
  getReportKpis,
  getSupplierStats,
  getTopProducts,
  type PoStatusDistribution,
  type ReportKpis,
  type SupplierStatItem,
  type TopProductItem,
} from '../features/reports/reports.api'
import { ApiError, NetworkError } from '../lib/api'
import { cn } from '../lib/cn'
import { formatDecimal } from '../lib/decimal'

export default function ReportsPage() {
  const [kpis, setKpis] = useState<ReportKpis | null>(null)
  const [topProducts, setTopProducts] = useState<TopProductItem[]>([])
  const [poStatus, setPoStatus] = useState<PoStatusDistribution | null>(null)
  const [supplierStats, setSupplierStats] = useState<SupplierStatItem[]>([])
  const [loading, setLoading] = useState(true)
  const [refreshing, setRefreshing] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [reloadToken, setReloadToken] = useState(0)

  useEffect(() => {
    const controller = new AbortController()
    setLoading(true)
    setError(null)

    Promise.all([
      getReportKpis({ signal: controller.signal }),
      getTopProducts({ signal: controller.signal }),
      getPoStatusDistribution({ signal: controller.signal }),
      getSupplierStats({ signal: controller.signal }),
    ])
      .then(([kpisData, productsData, statusData, suppliersData]) => {
        setKpis(kpisData)
        setTopProducts(productsData)
        setPoStatus(statusData)
        setSupplierStats(suppliersData)
        setLoading(false)
        setRefreshing(false)
      })
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setLoading(false)
        setRefreshing(false)
        if (err instanceof NetworkError) {
          setError('Offline: analytics dashboard requires a network connection.')
        } else if (err instanceof ApiError) {
          setError(err.message)
        } else {
          setError('Could not load reports data.')
        }
      })

    return () => controller.abort()
  }, [reloadToken])

  const handleRefresh = () => {
    setRefreshing(true)
    setReloadToken((n) => n + 1)
  }

  // Maximum quantity for proportional bar width in top products
  const maxProductQty = topProducts.length > 0 ? Math.max(...topProducts.map((p) => p.totalQuantity), 1) : 1
  const maxSupplierPo = supplierStats.length > 0 ? Math.max(...supplierStats.map((s) => s.poCount), 1) : 1

  return (
    <>
      <PageHeader
        title="Reports & Analytics"
        actions={
          <button
            type="button"
            disabled={refreshing || loading}
            onClick={handleRefresh}
            className="inline-flex h-10 items-center gap-2 rounded-xl border border-slate-200/90 bg-white px-3.5 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs disabled:opacity-60"
          >
            <RotateCw className={cn('size-3.5', refreshing && 'animate-spin text-emerald-600')} aria-hidden />
            Refresh
          </button>
        }
      />

      {loading ? (
        <div className="flex flex-col items-center justify-center py-20 text-slate-400">
          <Loader2 className="size-8 animate-spin text-emerald-600" aria-hidden />
          <p className="mt-3 text-xs font-medium">Aggregating real-time analytics...</p>
        </div>
      ) : error ? (
        <div role="alert" className="flex flex-col items-center gap-3 rounded-2xl border border-slate-200 bg-white px-6 py-12 text-sm text-slate-600 shadow-sm text-center">
          <AlertCircle className="size-8 text-red-500" aria-hidden />
          <p className="font-semibold text-slate-900">{error}</p>
          <button
            type="button"
            onClick={handleRefresh}
            className="inline-flex items-center gap-2 rounded-xl border border-slate-300 px-4 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
          >
            <RotateCw className="size-3.5" aria-hidden /> Retry
          </button>
        </div>
      ) : (
        <div className="space-y-6 pb-12">
          {/* ======================================================== */}
          {/* TOP SECTION: KPI STAT CARDS */}
          {/* ======================================================== */}
          <div className="grid grid-cols-2 gap-3 sm:gap-4 lg:grid-cols-4">
            {/* KPI 1: Products */}
            <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm space-y-2">
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Catalog</span>
                <span className="flex size-8 items-center justify-center rounded-xl bg-emerald-50 text-emerald-700 shadow-2xs">
                  <Pill className="size-4" aria-hidden />
                </span>
              </div>
              <div>
                <p className="text-2xl sm:text-3xl font-bold tabular-nums text-slate-900">
                  {kpis?.totalProducts.toLocaleString() ?? '0'}
                </p>
                <p className="text-[11px] font-medium text-slate-400 mt-0.5">Active Products</p>
              </div>
            </div>

            {/* KPI 2: Purchase Orders */}
            <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm space-y-2">
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Procurement</span>
                <span className="flex size-8 items-center justify-center rounded-xl bg-sky-50 text-sky-700 shadow-2xs">
                  <Truck className="size-4" aria-hidden />
                </span>
              </div>
              <div>
                <p className="text-2xl sm:text-3xl font-bold tabular-nums text-slate-900">
                  {kpis?.totalPurchaseOrders.toLocaleString() ?? '0'}
                </p>
                <p className="text-[11px] font-medium text-sky-700 mt-0.5">
                  {kpis?.completedOrders ?? 0} Completed Orders
                </p>
              </div>
            </div>

            {/* KPI 3: Suppliers */}
            <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm space-y-2">
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Vendors</span>
                <span className="flex size-8 items-center justify-center rounded-xl bg-indigo-50 text-indigo-700 shadow-2xs">
                  <Warehouse className="size-4" aria-hidden />
                </span>
              </div>
              <div>
                <p className="text-2xl sm:text-3xl font-bold tabular-nums text-slate-900">
                  {kpis?.totalSuppliers.toLocaleString() ?? '0'}
                </p>
                <p className="text-[11px] font-medium text-slate-400 mt-0.5">Active Suppliers</p>
              </div>
            </div>

            {/* KPI 4: Pending Shortages */}
            <div className="rounded-2xl border border-slate-200/80 bg-white p-4 shadow-sm space-y-2">
              <div className="flex items-center justify-between">
                <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Shortages</span>
                <span className="flex size-8 items-center justify-center rounded-xl bg-amber-50 text-amber-700 shadow-2xs">
                  <Clock className="size-4" aria-hidden />
                </span>
              </div>
              <div>
                <p className="text-2xl sm:text-3xl font-bold tabular-nums text-slate-900">
                  {kpis?.pendingShortages.toLocaleString() ?? '0'}
                </p>
                <p className="text-[11px] font-medium text-amber-700 mt-0.5">Awaiting Sourcing</p>
              </div>
            </div>
          </div>

          {/* ======================================================== */}
          {/* MIDDLE SECTION: TOP ORDERED MEDICINES */}
          {/* ======================================================== */}
          <div className="rounded-2xl border border-slate-200/80 bg-white p-4 sm:p-5 shadow-sm space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-100 pb-3">
              <div className="flex items-center gap-2">
                <span className="flex size-7 items-center justify-center rounded-lg bg-emerald-50 text-emerald-700">
                  <TrendingUp className="size-4" aria-hidden />
                </span>
                <div>
                  <h3 className="text-sm font-bold text-slate-900">Top Ordered Medicines</h3>
                  <p className="text-xs text-slate-500">Highest volume items procured across all purchase orders</p>
                </div>
              </div>
              <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-600">
                Top 10
              </span>
            </div>

            {topProducts.length === 0 ? (
              <div className="py-10 text-center text-xs text-slate-400">
                No purchase order data recorded yet.
              </div>
            ) : (
              <div className="space-y-3">
                {topProducts.map((item, idx) => {
                  const percentOfMax = Math.round((item.totalQuantity / maxProductQty) * 100)
                  const isTopRank = idx === 0

                  return (
                    <div
                      key={item.itemId}
                      className="group rounded-xl border border-slate-100 bg-slate-50/50 p-3 hover:bg-slate-50 transition"
                    >
                      <div className="flex items-start justify-between gap-3 mb-2">
                        <div className="flex items-start gap-2.5 min-w-0 flex-1">
                          <span
                            className={cn(
                              'flex size-5 shrink-0 items-center justify-center rounded-md text-[10px] font-bold mt-0.5',
                              isTopRank
                                ? 'bg-emerald-600 text-white shadow-2xs'
                                : idx < 3
                                  ? 'bg-emerald-100 text-emerald-800'
                                  : 'bg-slate-200 text-slate-600',
                            )}
                          >
                            #{idx + 1}
                          </span>
                          <div className="min-w-0">
                            <h4 className="text-xs font-bold text-slate-900 leading-snug truncate">
                              {item.tradeName || item.itemName}
                            </h4>
                            {item.tradeName && (
                              <p className="text-[11px] text-slate-500 truncate mt-0.5">{item.itemName}</p>
                            )}
                          </div>
                        </div>

                        <div className="text-end shrink-0">
                          <span className="text-xs font-bold tabular-nums text-slate-900">
                            {formatDecimal(item.totalQuantity.toString())}
                          </span>
                          <span className="block text-[10px] text-slate-400">
                            {item.orderCount} {item.orderCount === 1 ? 'order' : 'orders'}
                          </span>
                        </div>
                      </div>

                      {/* Native Tailwind Progress Bar */}
                      <div className="h-1.5 w-full overflow-hidden rounded-full bg-slate-200/70">
                        <div
                          className={cn(
                            'h-full rounded-full transition-all duration-500 ease-out',
                            isTopRank ? 'bg-emerald-600' : 'bg-emerald-500/80',
                          )}
                          style={{ width: `${Math.max(percentOfMax, 3)}%` }}
                        />
                      </div>
                    </div>
                  )
                })}
              </div>
            )}
          </div>

          {/* ======================================================== */}
          {/* BOTTOM SECTION: 2-COLUMN GRID (PO STATUS & TOP SUPPLIERS) */}
          {/* ======================================================== */}
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
            {/* Bottom Left: Purchase Order Status Distribution */}
            <div className="rounded-2xl border border-slate-200/80 bg-white p-4 sm:p-5 shadow-sm space-y-4">
              <div className="flex items-center justify-between border-b border-slate-100 pb-3">
                <div className="flex items-center gap-2">
                  <span className="flex size-7 items-center justify-center rounded-lg bg-sky-50 text-sky-700">
                    <BarChart3 className="size-4" aria-hidden />
                  </span>
                  <div>
                    <h3 className="text-sm font-bold text-slate-900">Purchase Order Statuses</h3>
                    <p className="text-xs text-slate-500">Lifecycle distribution across all procurement orders</p>
                  </div>
                </div>
                <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-xs font-bold tabular-nums text-slate-700">
                  {poStatus?.total ?? 0} Total
                </span>
              </div>

              {/* Stacked Horizontal Distribution Bar */}
              {poStatus && poStatus.total > 0 ? (
                <div className="space-y-3">
                  <div className="flex h-3 w-full overflow-hidden rounded-full bg-slate-100 p-0.5 gap-0.5">
                    {poStatus.counts.COMPLETED > 0 && (
                      <div
                        className="h-full rounded-full bg-emerald-500 transition-all duration-500"
                        style={{
                          width: `${(poStatus.counts.COMPLETED / poStatus.total) * 100}%`,
                        }}
                        title={`Completed: ${poStatus.counts.COMPLETED}`}
                      />
                    )}
                    {poStatus.counts.PARTIAL > 0 && (
                      <div
                        className="h-full rounded-full bg-sky-500 transition-all duration-500"
                        style={{
                          width: `${(poStatus.counts.PARTIAL / poStatus.total) * 100}%`,
                        }}
                        title={`Partial: ${poStatus.counts.PARTIAL}`}
                      />
                    )}
                    {poStatus.counts.PENDING > 0 && (
                      <div
                        className="h-full rounded-full bg-amber-400 transition-all duration-500"
                        style={{
                          width: `${(poStatus.counts.PENDING / poStatus.total) * 100}%`,
                        }}
                        title={`Pending: ${poStatus.counts.PENDING}`}
                      />
                    )}
                  </div>

                  {/* Status List Cards */}
                  <div className="space-y-2 pt-1">
                    {poStatus.breakdown.map((b) => {
                      const colorMap = {
                        COMPLETED: {
                          dot: 'bg-emerald-500',
                          badge: 'bg-emerald-50 text-emerald-800 border-emerald-200/60',
                          icon: CheckCircle2,
                        },
                        PARTIAL: {
                          dot: 'bg-sky-500',
                          badge: 'bg-sky-50 text-sky-800 border-sky-200/60',
                          icon: PackageCheck,
                        },
                        PENDING: {
                          dot: 'bg-amber-400',
                          badge: 'bg-amber-50 text-amber-800 border-amber-200/60',
                          icon: Clock,
                        },
                      }[b.status]

                      const StatusIcon = colorMap.icon

                      return (
                        <div
                          key={b.status}
                          className="flex items-center justify-between rounded-xl border border-slate-100 bg-slate-50/50 px-3.5 py-2.5"
                        >
                          <div className="flex items-center gap-2.5">
                            <span className={cn('size-2 rounded-full', colorMap.dot)} />
                            <div className="flex items-center gap-1.5">
                              <StatusIcon className="size-3.5 text-slate-400" aria-hidden />
                              <span className="text-xs font-semibold text-slate-800">{b.label}</span>
                            </div>
                          </div>

                          <div className="flex items-center gap-2">
                            <span className="text-xs font-bold tabular-nums text-slate-900">{b.count}</span>
                            <span
                              className={cn(
                                'rounded-md border px-2 py-0.5 text-[10px] font-bold tabular-nums',
                                colorMap.badge,
                              )}
                            >
                              {b.percentage}%
                            </span>
                          </div>
                        </div>
                      )
                    })}
                  </div>
                </div>
              ) : (
                <div className="py-10 text-center text-xs text-slate-400">
                  No purchase orders recorded yet.
                </div>
              )}
            </div>

            {/* Bottom Right: Top Suppliers by Order Volume */}
            <div className="rounded-2xl border border-slate-200/80 bg-white p-4 sm:p-5 shadow-sm space-y-4">
              <div className="flex items-center justify-between border-b border-slate-100 pb-3">
                <div className="flex items-center gap-2">
                  <span className="flex size-7 items-center justify-center rounded-lg bg-indigo-50 text-indigo-700">
                    <Building2 className="size-4" aria-hidden />
                  </span>
                  <div>
                    <h3 className="text-sm font-bold text-slate-900">Top Suppliers</h3>
                    <p className="text-xs text-slate-500">Suppliers with the highest number of assigned orders</p>
                  </div>
                </div>
                <span className="rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-600">
                  Top {supplierStats.length}
                </span>
              </div>

              {supplierStats.length === 0 ? (
                <div className="py-10 text-center text-xs text-slate-400">
                  No supplier orders created yet.
                </div>
              ) : (
                <div className="space-y-2.5">
                  {supplierStats.map((supplier, idx) => {
                    const percentOfMax = Math.round((supplier.poCount / maxSupplierPo) * 100)

                    return (
                      <div
                        key={supplier.supplierId}
                        className="rounded-xl border border-slate-100 bg-slate-50/50 p-3 space-y-1.5"
                      >
                        <div className="flex items-center justify-between text-xs">
                          <div className="flex items-center gap-2 min-w-0">
                            <span className="font-mono text-[10px] font-bold text-slate-400">#{idx + 1}</span>
                            <span className="font-semibold text-slate-900 truncate">{supplier.supplierName}</span>
                          </div>
                          <div className="flex items-center gap-2 shrink-0">
                            <span className="font-bold tabular-nums text-slate-900">
                              {supplier.poCount} {supplier.poCount === 1 ? 'PO' : 'POs'}
                            </span>
                            <span className="text-[11px] tabular-nums text-slate-400">({supplier.percentage}%)</span>
                          </div>
                        </div>

                        {/* Progress Bar */}
                        <div className="h-1.5 w-full overflow-hidden rounded-full bg-slate-200/70">
                          <div
                            className="h-full rounded-full bg-indigo-500 transition-all duration-500 ease-out"
                            style={{ width: `${Math.max(percentOfMax, 3)}%` }}
                          />
                        </div>
                      </div>
                    )
                  })}
                </div>
              )}
            </div>
          </div>
        </div>
      )}
    </>
  )
}

