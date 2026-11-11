import { FileSpreadsheet, Loader2 } from 'lucide-react'
import { useState } from 'react'
import { ApiError, NetworkError, newIdempotencyKey } from '../../lib/api'
import { importSuppliersExcel, type SupplierImportSummary } from './suppliers.api'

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

interface SupplierImportFormProps {
  onImported: (summary: SupplierImportSummary) => void
  onCancel: () => void
}

export function SupplierImportForm({ onImported, onCancel }: SupplierImportFormProps) {
  const [file, setFile] = useState<File | null>(null)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [invalidRows, setInvalidRows] = useState<{ row: number; message: string }[]>([])
  /** One key per chosen file, so a retry after a lost response replays the same import. */
  const [attemptKey, setAttemptKey] = useState<string | null>(null)

  const submit = async () => {
    if (!file || busy) return
    const key = attemptKey ?? newIdempotencyKey()
    setAttemptKey(key)
    setBusy(true)
    setError(null)
    setInvalidRows([])
    try {
      onImported(await importSuppliersExcel(file, key))
    } catch (err) {
      if (err instanceof ApiError && err.code === 'EXCEL_ROWS') {
        setInvalidRows(rowErrors(err.details))
        setError(err.message)
      } else if (err instanceof NetworkError) {
        setError('Offline: importing suppliers requires a connection.')
      } else {
        setError(err instanceof ApiError ? err.message : 'Import failed.')
      }
    } finally {
      setBusy(false)
    }
  }

  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <div className="min-h-0 flex-1 space-y-4 overflow-y-auto px-4 py-4">
        <p className="text-sm text-slate-600">
          The first sheet needs a <span className="font-medium text-slate-900">Supplier Name</span> (or{' '}
          <span className="font-medium text-slate-900">Name</span>) column. Optional columns:{' '}
          <span className="font-medium text-slate-900">Contact</span>,{' '}
          <span className="font-medium text-slate-900">Address</span>. A plain one-column list without a header also
          works. Names that already exist (ignoring case and extra spaces) are skipped, not overwritten.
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
          onClick={onCancel}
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
