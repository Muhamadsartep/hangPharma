import { Loader2 } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'
import { toast } from '../../components/toast.store'
import { ApiError } from '../../lib/api'
import { cn } from '../../lib/cn'
import { formatDecimal } from '../../lib/decimal'
import { useStockStore } from './stock.store'

interface StockBadgeProps {
  stock: string
  productId?: string
  className?: string
  editable?: boolean
}

/** Reference stock — reflects real-time database value reactively and allows inline click-to-edit. */
export function StockBadge({ stock, productId, className, editable = true }: StockBadgeProps) {
  const liveStock = useStockStore((s) => (productId ? s.stocks[productId] : undefined))
  const displayStock = liveStock !== undefined ? liveStock : stock
  const zero = /^0+(\.0+)?$/.test(displayStock)

  const [isEditing, setIsEditing] = useState(false)
  const [editVal, setEditVal] = useState('')
  const [saving, setSaving] = useState(false)
  const inputRef = useRef<HTMLInputElement>(null)
  const savingRef = useRef(false)

  const canEdit = Boolean(productId && editable)

  useEffect(() => {
    if (isEditing) {
      inputRef.current?.focus()
      inputRef.current?.select()
    }
  }, [isEditing])

  const startEditing = (e: React.MouseEvent) => {
    if (!canEdit) return
    e.stopPropagation()
    e.preventDefault()
    setEditVal(displayStock)
    setIsEditing(true)
  }

  const commitSave = async () => {
    if (savingRef.current || !productId) return
    savingRef.current = true

    const trimmed = editVal.trim().replace(',', '.')
    const isValid = /^(0|[1-9]\d*)(\.\d{1,2})?$/.test(trimmed)

    if (!isValid) {
      toast.error('Enter a valid non-negative quantity (e.g. 10 or 10.5)')
      setIsEditing(false)
      savingRef.current = false
      return
    }

    // If unchanged, simply close
    if (trimmed === displayStock || Number(trimmed) === Number(displayStock)) {
      setIsEditing(false)
      savingRef.current = false
      return
    }

    setSaving(true)
    try {
      await useStockStore.getState().updateStock(productId, trimmed)
      toast.success(`Stock updated to ${formatDecimal(trimmed)}`)
      setIsEditing(false)
    } catch (err) {
      toast.error(err instanceof ApiError ? err.message : 'Failed to update stock')
      setIsEditing(false)
    } finally {
      setSaving(false)
      savingRef.current = false
    }
  }

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === 'Enter') {
      e.preventDefault()
      e.stopPropagation()
      void commitSave()
    } else if (e.key === 'Escape') {
      e.preventDefault()
      e.stopPropagation()
      setIsEditing(false)
    }
  }

  const handleBlur = () => {
    void commitSave()
  }

  if (isEditing) {
    return (
      <span className="inline-flex items-center" onClick={(e) => e.stopPropagation()}>
        <input
          ref={inputRef}
          type="text"
          inputMode="decimal"
          value={editVal}
          disabled={saving}
          onChange={(e) => setEditVal(e.target.value)}
          onKeyDown={handleKeyDown}
          onBlur={handleBlur}
          aria-label="Edit stock quantity"
          className="h-6 w-18 rounded-md border border-emerald-500 bg-white px-1.5 py-0.5 text-center text-xs font-semibold tabular-nums text-slate-900 shadow-2xs outline-none ring-2 ring-emerald-500/20"
        />
        {saving && <Loader2 className="ms-1 size-3 animate-spin text-emerald-600" />}
      </span>
    )
  }

  return (
    <button
      type="button"
      onClick={startEditing}
      disabled={!canEdit}
      title={canEdit ? 'Click to edit stock' : undefined}
      className={cn(
        'inline-flex items-center rounded-md px-2 py-0.5 text-xs font-semibold tabular-nums transition',
        zero ? 'bg-amber-50 text-amber-800' : 'bg-slate-100 text-slate-700',
        canEdit && 'cursor-pointer hover:bg-slate-200/80 hover:ring-1 hover:ring-slate-300 active:scale-95',
        !canEdit && 'cursor-default',
        className,
      )}
    >
      Stock {formatDecimal(displayStock)}
    </button>
  )
}
