import { zodResolver } from '@hookform/resolvers/zod'
import { ArrowLeft, Camera, Loader2 } from 'lucide-react'
import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { z } from 'zod'
import { TextField } from '../../components/TextField'
import { ApiError, NetworkError, newIdempotencyKey } from '../../lib/api'
import { DECIMAL_15_2 } from '../../lib/decimal'
import { BarcodeScannerModal } from './BarcodeScannerModal'
import { createProduct, type Product } from './products.api'

const newProductSchema = z.object({
  itemName: z.string().trim().min(1, 'Item name is required').max(255, 'Max 255 characters'),
  tradeName: z.string().trim().max(255, 'Max 255 characters').optional().or(z.literal('')),
  barcode: z
    .string()
    .trim()
    .max(64, 'Max 64 characters')
    .regex(/^[A-Za-z0-9._-]*$/, 'Letters, digits, dot, underscore and hyphen only')
    .optional()
    .or(z.literal('')),
  bonus: z.string().trim().max(64, 'Max 64 characters').optional().or(z.literal('')),
  stock: z.string().trim().regex(DECIMAL_15_2, 'Enter a quantity such as 10 or 10.5'),
})

type NewProductValues = z.infer<typeof newProductSchema>

interface NewProductFormProps {
  initialName: string
  onCreated: (product: Product) => void
  onCancel: () => void
}

export function NewProductForm({ initialName, onCreated, onCancel }: NewProductFormProps) {
  /** Same payload => same key, so a retry after a lost response replays instead of duplicating. */
  const [attempt, setAttempt] = useState<{ payload: string; key: string } | null>(null)
  const [isScannerOpen, setIsScannerOpen] = useState(false)

  const {
    register,
    handleSubmit,
    setValue,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<NewProductValues>({
    resolver: zodResolver(newProductSchema),
    defaultValues: { itemName: initialName, tradeName: '', barcode: '', bonus: '', stock: '0' },
  })

  const onSubmit = handleSubmit(async (values) => {
    const payload = JSON.stringify(values)
    const current = attempt?.payload === payload ? attempt : { payload, key: newIdempotencyKey() }
    setAttempt(current)

    try {
      onCreated(await createProduct(values, current.key))
    } catch (err) {
      if (err instanceof ApiError && err.code === 'UNIQUE_VIOLATION') {
        setError('barcode', { message: 'A product with this barcode already exists' }, { shouldFocus: true })
      } else if (err instanceof ApiError && err.status === 403) {
        setError('root', { message: 'Your role cannot create products.' })
      } else if (err instanceof NetworkError) {
        setError('root', { message: 'Offline: creating a product requires a connection.' })
      } else if (err instanceof ApiError) {
        setError('root', { message: err.message })
      } else {
        setError('root', { message: 'Could not create the product.' })
      }
    }
  })

  return (
    <>
      <form noValidate onSubmit={onSubmit} className="flex min-h-0 flex-1 flex-col">
        <div className="flex items-center gap-2 border-b border-slate-200 px-3 py-3">
          <button
            type="button"
            onClick={onCancel}
            aria-label="Back to search"
            className="inline-flex size-10 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-100 hover:text-slate-900 focus-visible:outline-2 focus-visible:outline-emerald-600"
          >
            <ArrowLeft className="size-5 rtl:-scale-x-100" aria-hidden />
          </button>
          <h3 className="text-base font-semibold text-slate-900">New product</h3>
        </div>

        <div className="flex-1 space-y-4 overflow-y-auto px-4 py-4">
          {errors.root?.message && (
            <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700">
              {errors.root.message}
            </div>
          )}
          <TextField
            label="Item name"
            autoFocus
            autoComplete="off"
            placeholder="e.g. Paracetamol 500mg"
            error={errors.itemName?.message}
            disabled={isSubmitting}
            {...register('itemName')}
          />
          <TextField
            label="Trade name"
            autoComplete="off"
            placeholder="e.g. Panadol"
            error={errors.tradeName?.message}
            disabled={isSubmitting}
            {...register('tradeName')}
          />
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <TextField
              label="Barcode"
              autoComplete="off"
              spellCheck={false}
              placeholder="Scan or type barcode"
              error={errors.barcode?.message}
              disabled={isSubmitting}
              trailing={
                <button
                  type="button"
                  onClick={() => setIsScannerOpen(true)}
                  aria-label="Scan barcode with camera"
                  className="inline-flex size-8 items-center justify-center rounded-md text-slate-500 hover:bg-slate-100 hover:text-emerald-700 active:bg-slate-200 transition-colors focus-visible:outline-2 focus-visible:outline-emerald-600"
                >
                  <Camera className="size-4" aria-hidden />
                </button>
              }
              {...register('barcode')}
            />
            <TextField
              label="Bonus"
              autoComplete="off"
              placeholder="e.g. 10+1, 5%, or notes"
              error={errors.bonus?.message}
              disabled={isSubmitting}
              {...register('bonus')}
            />
          </div>
          <TextField
            label="Stock"
            inputMode="decimal"
            autoComplete="off"
            hint="Reference only"
            error={errors.stock?.message}
            disabled={isSubmitting}
            {...register('stock')}
          />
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
            type="submit"
            disabled={isSubmitting}
            className="inline-flex h-11 flex-1 items-center justify-center gap-2 rounded-lg bg-emerald-600 text-sm font-semibold text-white hover:bg-emerald-700 disabled:opacity-60"
          >
            {isSubmitting && <Loader2 className="size-4 animate-spin" aria-hidden />}
            Create &amp; select
          </button>
        </div>
      </form>

      <BarcodeScannerModal
        open={isScannerOpen}
        onClose={() => setIsScannerOpen(false)}
        onScan={(scanned) => {
          setValue('barcode', scanned, { shouldValidate: true, shouldDirty: true })
        }}
      />
    </>
  )
}
