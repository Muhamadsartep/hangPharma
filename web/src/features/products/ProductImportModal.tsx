import { FileSpreadsheet, Loader2, X } from 'lucide-react'
import { useEffect, useId, useRef, useState } from 'react'
import { ApiError, NetworkError, newIdempotencyKey } from '../../lib/api'
import { cn } from '../../lib/cn'
import { importProductsExcel, type ImportSummary } from './products.api'

interface ProductImportModalProps {
  open: boolean
  onClose: () => void
  onImported: (summary: ImportSummary) => void
}

function rowErrors(details: unknown): { row: number; message: string }[] {
  if (typeof details !== 'object' || details === null || !('errors' in details)) return []
  const raw = details.errors
  if (!Array.isArray(raw)) return []
  return raw.flatMap((item) => {
    if (typeof item !== 'object' || item === null) return []
    const row = 'row' in item ? item.row : undefined
    const message = 'message' in item ? item.message : undefined
    return typeof row === 'number' && typeof message === 'string' ? [{ row, message }] : []
  })
}

export function ProductImportModal({ open, onClose, onImported }: ProductImportModalProps) {
  const dialogRef = useRef<HTMLDialogElement>(null)
  const titleId = useId()

  useEffect(() => {
    const dialog = dialogRef.current
    if (!dialog) return
    if (open && !dialog.open) dialog.showModal()
    if (!open && dialog.open) dialog.close()
  }, [open])

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby={titleId}
      onClose={onClose}
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose()
      }}
      className={cn(
        'm-0 h-dvh max-h-none w-full max-w-full bg-white p-0 text-slate-900 backdrop:bg-slate-900/50 overflow-hidden',
        'sm:m-auto sm:h-auto sm:max-h-[min(36rem,85dvh)] sm:w-[95vw] sm:max-w-lg sm:rounded-2xl sm:shadow-2xl',
      )}
    >
      {open && <ImportBody titleId={titleId} onClose={onClose} onImported={onImported} />}
    </dialog>
  )
}

function ImportBody({
  titleId,
  onClose,
  onImported,
}: {
  titleId: string
  onClose: () => void
  onImported: (summary: ImportSummary) => void
}) {
  const [file, setFile] = useState<File | null>(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [invalidRows, setInvalidRows] = useState<{ row: number; message: string }[]>([])
  const [attemptKey, setAttemptKey] = useState<string | null>(null)

  const submit = async () => {
    if (!file || busy) return
    const key = attemptKey ?? newIdempotencyKey()
    setAttemptKey(key)
    setBusy(true)
    setError(null)
    setInvalidRows([])
    try {
      onImported(await importProductsExcel(file, key))
      onClose()
    } catch (err) {
      if (err instanceof ApiError && err.code === 'EXCEL_ROWS') {
        setInvalidRows(rowErrors(err.details))
        setError(err.message)
      } else if (err instanceof NetworkError) {
        setError('Offline: importing a catalog requires a connection.')
      } else if (err instanceof ApiError) {
        setError(err.message)
      } else {
        setError('Import failed.')
      }
    } finally {
      setBusy(false)
    }
  }

  return (
    <div className="flex h-full flex-col pt-[env(safe-area-inset-top)]">
      <div className="flex items-center justify-between gap-2 px-4 pt-4 pb-3">
        <h2 id={titleId} className="text-lg font-semibold tracking-tight">
          Import Excel
        </h2>
        <button
          type="button"
          onClick={onClose}
          aria-label="Close"
          className="inline-flex size-10 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100"
        >
          <X className="size-5" aria-hidden />
        </button>
      </div>

      <div className="min-h-0 flex-1 space-y-4 overflow-y-auto px-4 pb-4">
        <p className="text-sm text-slate-600">
          Columns required: <span className="font-medium text-slate-900">Barcode</span>,{' '}
          <span className="font-medium text-slate-900">Item Name</span>,{' '}
          <span className="font-medium text-slate-900">Trade Name</span>. Duplicate barcodes are allowed — matching
          item/trade names are updated, new combinations are inserted. Price and stock are not read from the file.
        </p>
        <label className="flex cursor-pointer flex-col items-center gap-2 rounded-xl border border-dashed border-slate-300 bg-slate-50 px-4 py-8 text-center hover:border-emerald-400 hover:bg-emerald-50/50">
          <FileSpreadsheet className="size-8 text-emerald-700" aria-hidden />
          <span className="text-sm font-medium text-slate-800">{file ? file.name : 'Choose .xls or .xlsx file'}</span>
          <span className="text-xs text-slate-500">Max 5MB, 10,000 rows</span>
          <input
            type="file"
            accept=".xls,.xlsx,application/vnd.ms-excel,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            className="sr-only"
            disabled={busy}
            onChange={(e) => {
              setFile(e.target.files?.[0] ?? null)
              setAttemptKey(null)
              setError(null)
              setInvalidRows([])
            }}
          />
        </label>
        {error && (
          <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700">
            {error}
          </div>
        )}
        {invalidRows.length > 0 && (
          <ul className="max-h-40 overflow-y-auto rounded-lg border border-red-100 bg-white px-3 py-2 text-xs text-red-800">
            {invalidRows.map((row) => (
              <li key={`${row.row}-${row.message}`}>
                Row {row.row}: {row.message}
              </li>
            ))}
          </ul>
        )}
      </div>

      <div className="flex gap-2 border-t border-slate-200 px-4 py-3 pb-[max(0.75rem,env(safe-area-inset-bottom))]">
        <button
          type="button"
          onClick={onClose}
          className="h-11 flex-1 rounded-lg border border-slate-300 bg-white text-sm font-medium text-slate-700 hover:bg-slate-50"
        >
          Cancel
        </button>
        <button
          type="button"
          onClick={() => void submit()}
          disabled={!file || busy}
          className="inline-flex h-11 flex-1 items-center justify-center gap-2 rounded-lg bg-emerald-600 text-sm font-semibold text-white hover:bg-emerald-700 disabled:opacity-60"
        >
          {busy && <Loader2 className="size-4 animate-spin" aria-hidden />}
          Import
        </button>
      </div>
    </div>
  )
}
