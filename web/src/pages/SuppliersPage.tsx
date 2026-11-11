import { FileSpreadsheet, Loader2, Pencil, Plus, RotateCw, Search, Trash2 } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Modal } from '../components/Modal'
import { PageHeader } from '../components/PageHeader'
import { HasPermission } from '../features/auth/HasPermission'
import { MANAGER_ROLES } from '../features/auth/permissions'
import { usePermissions } from '../features/auth/usePermissions'
import { SupplierForm } from '../features/suppliers/SupplierForm'
import { SupplierImportForm } from '../features/suppliers/SupplierImportForm'
import { deleteSupplier, listSuppliers, type Supplier } from '../features/suppliers/suppliers.api'
import { useDebouncedValue } from '../hooks/useDebouncedValue'
import { ApiError, NetworkError } from '../lib/api'
import { cn } from '../lib/cn'

const PAGE_SIZE = 50

type Dialog =
  | { kind: 'create' }
  | { kind: 'edit'; supplier: Supplier }
  | { kind: 'delete'; supplier: Supplier }
  | { kind: 'import' }
  | null

const errorText = (err: unknown, fallback: string): string =>
  err instanceof NetworkError ? 'Offline: suppliers need a connection.' : err instanceof ApiError ? err.message : fallback

const formatDate = (iso: string): string => {
  const d = new Date(iso)
  return Number.isNaN(d.getTime()) ? iso : new Intl.DateTimeFormat(undefined, { dateStyle: 'medium' }).format(d)
}

export default function SuppliersPage() {
  const { hasPermission } = usePermissions()
  const canDelete = hasPermission('DELETE_RECORDS')
  const [query, setQuery] = useState('')
  const q = useDebouncedValue(query.trim(), 250)
  const [reloadToken, setReloadToken] = useState(0)
  const requestKey = `${reloadToken}:${q}`
  const [settled, setSettled] = useState<{
    key: string
    items: Supplier[]
    cursor: string | null
    error: string | null
  } | null>(null)
  const [loadingMore, setLoadingMore] = useState(false)
  const [dialog, setDialog] = useState<Dialog>(null)
  const [notice, setNotice] = useState<string | null>(null)

  const current = settled?.key === requestKey ? settled : null
  const items = current?.items ?? settled?.items ?? []
  const status: 'loading' | 'success' | 'error' = current == null ? 'loading' : current.error ? 'error' : 'success'
  const stale = query.trim() !== q || status === 'loading'

  useEffect(() => {
    const controller = new AbortController()
    const key = requestKey
    listSuppliers({ q: q || undefined, limit: PAGE_SIZE, signal: controller.signal })
      .then((page) => setSettled({ key, items: page.items, cursor: page.nextCursor, error: null }))
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setSettled({ key, items: [], cursor: null, error: errorText(err, 'Could not load suppliers.') })
      })
    return () => controller.abort()
  }, [requestKey, q])

  const done = (message: string) => {
    setDialog(null)
    setNotice(message)
    setReloadToken((n) => n + 1)
  }

  const loadMore = async () => {
    if (!current?.cursor || loadingMore) return
    setLoadingMore(true)
    try {
      const page = await listSuppliers({ q: q || undefined, limit: PAGE_SIZE, cursor: current.cursor })
      setSettled((prev) =>
        prev?.key === requestKey
          ? { key: requestKey, items: [...prev.items, ...page.items], cursor: page.nextCursor, error: null }
          : prev,
      )
    } catch (err) {
      setNotice(errorText(err, 'Could not load more suppliers.'))
    } finally {
      setLoadingMore(false)
    }
  }

  return (
    <>
      <PageHeader
        title="Suppliers"
        actions={
          <HasPermission roles={MANAGER_ROLES}>
            <button
              type="button"
              onClick={() => setDialog({ kind: 'import' })}
              aria-label="Import Excel"
              className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-2.5 py-2 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
            >
              <FileSpreadsheet className="size-4 shrink-0" aria-hidden />
              <span className="hidden sm:inline">Import Excel</span>
            </button>
            <button
              type="button"
              onClick={() => setDialog({ kind: 'create' })}
              aria-label="Add Supplier"
              className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-600 px-2.5 py-2 text-xs font-semibold text-white hover:bg-emerald-700 transition"
            >
              <Plus className="size-4 shrink-0" aria-hidden />
              <span className="hidden sm:inline">Add Supplier</span>
            </button>
          </HasPermission>
        }
      />

      {notice && (
        <div role="status" className="mb-4 rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-2.5 text-sm text-emerald-800">
          {notice}
        </div>
      )}

      <label className="relative mb-4 block max-w-md">
        <span className="sr-only">Search suppliers</span>
        <Search className="pointer-events-none absolute start-3.5 top-1/2 size-4 -translate-y-1/2 text-slate-400" aria-hidden />
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search..."
          autoComplete="off"
          className="block h-11 w-full rounded-2xl border border-slate-200/80 bg-white sm:bg-slate-50/80 ps-10 pe-10 text-sm outline-none transition focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 shadow-2xs"
        />
        {stale && (
          <Loader2 className="absolute end-3.5 top-1/2 size-4 -translate-y-1/2 animate-spin text-slate-400" aria-hidden />
        )}
      </label>

      {status === 'error' ? (
        <div role="alert" className="flex flex-col items-center gap-3 rounded-2xl border border-slate-200 bg-white px-6 py-10 text-sm text-slate-600">
          <p>{current?.error}</p>
          <button
            type="button"
            onClick={() => setReloadToken((n) => n + 1)}
            className="inline-flex items-center gap-2 rounded-xl border border-slate-300 px-3 py-2 font-medium text-slate-700 hover:bg-slate-50 transition"
          >
            <RotateCw className="size-4" aria-hidden /> Retry
          </button>
        </div>
      ) : status === 'success' && items.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-slate-300 bg-white px-6 py-10 text-center text-sm text-slate-500">
          {q ? 'No suppliers match' : 'No suppliers'}
        </div>
      ) : (
        <div className="space-y-4">
          {/* Mobile View: Vertically stacked native cards */}
          <div className="space-y-3 sm:hidden">
            {items.map((supplier) => (
              <div
                key={supplier.id}
                className="rounded-2xl border border-slate-100 bg-white p-4 shadow-sm space-y-3"
              >
                <div>
                  <h3 className="font-semibold text-slate-900">{supplier.name}</h3>
                  {(supplier.contactInfo || supplier.address) && (
                    <p className="mt-1 text-xs text-slate-500">
                      {[supplier.contactInfo, supplier.address].filter(Boolean).join(' · ')}
                    </p>
                  )}
                </div>

                <div className="text-[11px] text-slate-400 pt-1 border-t border-slate-50">
                  Updated: {formatDate(supplier.updatedAt)}
                </div>

                <HasPermission roles={MANAGER_ROLES}>
                  <div className={cn('gap-2 pt-1 border-t border-slate-100', canDelete ? 'grid grid-cols-2' : 'flex')}>
                    <button
                      type="button"
                      onClick={() => setDialog({ kind: 'edit', supplier })}
                      className="inline-flex h-9 flex-1 items-center justify-center gap-1.5 rounded-xl border border-slate-200 px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
                    >
                      <Pencil className="size-3.5 text-slate-400" aria-hidden />
                      Edit
                    </button>
                    {canDelete && (
                      <button
                        type="button"
                        onClick={() => setDialog({ kind: 'delete', supplier })}
                        className="inline-flex h-9 items-center justify-center gap-1.5 rounded-xl border border-red-200 bg-red-50/50 px-3 text-xs font-semibold text-red-700 hover:bg-red-50 transition shadow-2xs"
                      >
                        <Trash2 className="size-3.5 text-red-500" aria-hidden />
                        Delete
                      </button>
                    )}
                  </div>
                </HasPermission>
              </div>
            ))}
          </div>

          {/* Desktop View: Crisp white card table */}
          <div className="hidden sm:block overflow-hidden rounded-xl border border-slate-200 bg-white shadow-sm">
            <div className="w-full overflow-x-auto">
              <table className="min-w-full text-sm">
                <thead className="bg-slate-50 text-xs font-semibold uppercase tracking-wide text-slate-500 border-b border-slate-200">
                  <tr>
                    <th className="px-3 sm:px-4 py-3 text-start font-semibold">Name</th>
                    <th className="hidden px-3 sm:px-4 py-3 text-start font-semibold sm:table-cell">Contact</th>
                    <th className="hidden px-3 sm:px-4 py-3 text-start font-semibold md:table-cell">Address</th>
                    <th className="hidden px-3 sm:px-4 py-3 text-start font-semibold lg:table-cell">Updated</th>
                    <th className="px-3 sm:px-4 py-3 text-end font-semibold">
                      <span className="sr-only">Actions</span>
                    </th>
                  </tr>
                </thead>
                <tbody className={cn(stale && 'opacity-60')}>
                  {items.map((supplier) => (
                    <tr key={supplier.id} className="border-t border-slate-100 align-top hover:bg-slate-50/50 transition">
                      <td className="px-3 sm:px-4 py-3">
                        <p className="font-medium text-slate-900">{supplier.name}</p>
                        <p className="mt-0.5 text-xs text-slate-500 sm:hidden">
                          {[supplier.contactInfo, supplier.address].filter(Boolean).join(' · ')}
                        </p>
                      </td>
                      <td className="hidden px-3 sm:px-4 py-3 text-slate-700 sm:table-cell">{supplier.contactInfo ?? '—'}</td>
                      <td className="hidden px-3 sm:px-4 py-3 text-slate-700 md:table-cell">{supplier.address ?? '—'}</td>
                      <td className="hidden whitespace-nowrap px-3 sm:px-4 py-3 text-slate-700 lg:table-cell">
                        {formatDate(supplier.updatedAt)}
                      </td>
                      <td className="px-3 sm:px-4 py-3">
                        <HasPermission roles={MANAGER_ROLES}>
                          <div className="flex justify-end gap-1.5">
                            <button
                              type="button"
                              onClick={() => setDialog({ kind: 'edit', supplier })}
                              aria-label={`Edit ${supplier.name}`}
                              className="inline-flex h-8 items-center gap-1 rounded-lg border border-slate-300 px-2.5 text-xs font-medium text-slate-700 hover:bg-slate-50 transition"
                            >
                              <Pencil className="size-3.5" aria-hidden />
                              <span className="hidden sm:inline">Edit</span>
                            </button>
                            {canDelete && (
                              <button
                                type="button"
                                onClick={() => setDialog({ kind: 'delete', supplier })}
                                aria-label={`Delete ${supplier.name}`}
                                className="inline-flex h-8 items-center gap-1 rounded-lg border border-red-200 px-2.5 text-xs font-medium text-red-700 hover:bg-red-50 transition"
                              >
                                <Trash2 className="size-3.5" aria-hidden />
                                <span className="hidden sm:inline">Delete</span>
                              </button>
                            )}
                          </div>
                        </HasPermission>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {current?.cursor && (
            <div className="flex justify-center sm:justify-start pt-2">
              <button
                type="button"
                disabled={loadingMore}
                onClick={() => void loadMore()}
                className="w-full sm:w-auto inline-flex h-9 items-center justify-center gap-2 rounded-xl border border-slate-300 bg-white px-4 text-xs font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-60 transition shadow-2xs"
              >
                {loadingMore && <Loader2 className="size-3.5 animate-spin" aria-hidden />}
                Load more
              </button>
            </div>
          )}
        </div>
      )}

      <Modal
        open={dialog?.kind === 'create' || dialog?.kind === 'edit'}
        title={dialog?.kind === 'edit' ? 'Edit supplier' : 'Add supplier'}
        onClose={() => setDialog(null)}
      >
        {(dialog?.kind === 'create' || dialog?.kind === 'edit') && (
          <SupplierForm
            supplier={dialog.kind === 'edit' ? dialog.supplier : undefined}
            onCancel={() => setDialog(null)}
            onSaved={(saved) => done(dialog.kind === 'edit' ? `${saved.name} was updated.` : `${saved.name} was added.`)}
          />
        )}
      </Modal>

      <Modal open={dialog?.kind === 'import'} title="Import suppliers from Excel" onClose={() => setDialog(null)}>
        <SupplierImportForm
          onCancel={() => setDialog(null)}
          onImported={(s) =>
            done(
              `Imported ${s.inserted} new ${s.inserted === 1 ? 'supplier' : 'suppliers'} from ${s.totalRows} rows. ` +
                `Skipped ${s.skippedExisting} already existing and ${s.skippedInFile} duplicated in the file.`,
            )
          }
        />
      </Modal>

      <Modal open={dialog?.kind === 'delete'} title="Delete supplier" onClose={() => setDialog(null)}>
        {dialog?.kind === 'delete' && (
          <DeleteConfirm
            supplier={dialog.supplier}
            onCancel={() => setDialog(null)}
            onDeleted={() => done(`${dialog.supplier.name} was deleted.`)}
          />
        )}
      </Modal>
    </>
  )
}

function DeleteConfirm({
  supplier,
  onCancel,
  onDeleted,
}: {
  supplier: Supplier
  onCancel: () => void
  onDeleted: () => void
}) {
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const confirm = async () => {
    setBusy(true)
    setError(null)
    try {
      await deleteSupplier(supplier.id, supplier.version)
      onDeleted()
    } catch (err) {
      setError(
        err instanceof ApiError && err.code === 'VERSION_CONFLICT'
          ? 'This supplier was changed by someone else. Close and try again.'
          : errorText(err, 'Could not delete the supplier.'),
      )
      setBusy(false)
    }
  }

  return (
    <div className="space-y-4 px-4 py-4">
      <p className="text-sm text-slate-700">
        Delete <span className="font-semibold">{supplier.name}</span>? It disappears from the supplier list and
        dropdowns. Existing purchase orders and their PDFs are not affected.
      </p>
      {error && (
        <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700">
          {error}
        </div>
      )}
      <div className="flex gap-2">
        <button
          type="button"
          onClick={onCancel}
          className="h-11 flex-1 rounded-lg border border-slate-300 bg-white text-sm font-medium text-slate-700 hover:bg-slate-50"
        >
          Cancel
        </button>
        <button
          type="button"
          disabled={busy}
          onClick={() => void confirm()}
          className="inline-flex h-11 flex-1 items-center justify-center gap-2 rounded-lg bg-red-600 text-sm font-semibold text-white hover:bg-red-700 disabled:opacity-60"
        >
          {busy && <Loader2 className="size-4 animate-spin" aria-hidden />}
          Delete
        </button>
      </div>
    </div>
  )
}
