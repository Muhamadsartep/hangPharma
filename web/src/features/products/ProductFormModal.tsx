import { zodResolver } from '@hookform/resolvers/zod'
import { Camera, Check, Loader2, Plus } from 'lucide-react'
import { useEffect, useState } from 'react'
import { useForm } from 'react-hook-form'
import { z } from 'zod'
import { Modal } from '../../components/Modal'
import { TextField } from '../../components/TextField'
import { ApiError, NetworkError, newIdempotencyKey } from '../../lib/api'
import { DECIMAL_15_2 } from '../../lib/decimal'
import { BarcodeScannerModal } from './BarcodeScannerModal'
import { createProduct, updateProduct, type Product } from './products.api'
import { useStockStore } from './stock.store'

const productFormSchema = z.object({
  itemName: z.string().trim().min(1, 'Item name is required').max(255, 'Max 255 characters'),
  stock: z.string().trim().min(1, 'Stock is required').regex(DECIMAL_15_2, 'Enter a valid quantity (e.g., 0 or 100)'),
  tradeName: z.string().trim().max(255, 'Max 255 characters').optional(),
  barcode: z.string().trim().max(64, 'Max 64 characters').optional(),
  bonus: z.string().trim().max(64, 'Max 64 characters').optional(),
})

type ProductFormValues = z.infer<typeof productFormSchema>

interface ProductFormModalProps {
  open: boolean
  product?: Product | null
  onClose: () => void
  onSaved?: (product: Product) => void
  onCreated?: (product: Product) => void
}

export function ProductFormModal({ open, product, onClose, onSaved, onCreated }: ProductFormModalProps) {
  const handleSaved = onSaved ?? onCreated ?? (() => {})
  const isEdit = Boolean(product)

  return (
    <Modal open={open} title={isEdit ? 'Edit Product' : 'Add New Product'} onClose={onClose}>
      <ProductFormInner product={product} onSaved={handleSaved} onCancel={onClose} />
    </Modal>
  )
}

function ProductFormInner({
  product,
  onSaved,
  onCancel,
}: {
  product?: Product | null
  onSaved: (product: Product) => void
  onCancel: () => void
}) {
  const isEdit = Boolean(product)
  const [attempt, setAttempt] = useState<{ payload: string; key: string } | null>(null)
  const [scannerOpen, setScannerOpen] = useState(false)

  const {
    register,
    handleSubmit,
    setValue,
    reset,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<ProductFormValues>({
    resolver: zodResolver(productFormSchema),
    defaultValues: {
      itemName: product?.itemName ?? '',
      tradeName: product?.tradeName ?? '',
      barcode: product?.barcode ?? '',
      bonus: product?.bonus ?? '',
      stock: product?.stock ?? '0',
    },
  })

  useEffect(() => {
    reset({
      itemName: product?.itemName ?? '',
      tradeName: product?.tradeName ?? '',
      barcode: product?.barcode ?? '',
      bonus: product?.bonus ?? '',
      stock: product?.stock ?? '0',
    })
  }, [product, reset])

  const onSubmit = handleSubmit(async (values) => {
    if (isEdit && product) {
      try {
        const updated = await updateProduct(product.id, {
          itemName: values.itemName,
          stock: values.stock,
          tradeName: values.tradeName || null,
          barcode: values.barcode || null,
          bonus: values.bonus || null,
          version: product.version,
        })
        useStockStore.getState().setStock(updated.id, updated.stock)
        onSaved(updated)
      } catch (err) {
        if (err instanceof ApiError && err.status === 409) {
          setError('root', { message: 'This product was modified concurrently. Please reload and try again.' })
        } else if (err instanceof ApiError && err.status === 403) {
          setError('root', { message: 'Your account does not have permission to edit products.' })
        } else if (err instanceof NetworkError) {
          setError('root', { message: 'Offline: updating a product requires a network connection.' })
        } else if (err instanceof ApiError) {
          setError('root', { message: err.message })
        } else {
          setError('root', { message: 'Could not update the product. Please check your inputs.' })
        }
      }
    } else {
      const payload = JSON.stringify(values)
      const current = attempt?.payload === payload ? attempt : { payload, key: newIdempotencyKey() }
      setAttempt(current)

      try {
        const created = await createProduct(
          {
            itemName: values.itemName,
            stock: values.stock,
            tradeName: values.tradeName || null,
            barcode: values.barcode || null,
            bonus: values.bonus || null,
          },
          current.key,
        )
        useStockStore.getState().setStock(created.id, created.stock)
        onSaved(created)
      } catch (err) {
        if (err instanceof ApiError && err.status === 403) {
          setError('root', { message: 'Your account does not have permission to add products.' })
        } else if (err instanceof NetworkError) {
          setError('root', { message: 'Offline: creating a product requires a network connection.' })
        } else if (err instanceof ApiError) {
          setError('root', { message: err.message })
        } else {
          setError('root', { message: 'Could not create the product. Please check your inputs.' })
        }
      }
    }
  })

  return (
    <>
      <form noValidate onSubmit={onSubmit} className="flex min-h-0 flex-1 flex-col">
        <div className="flex-1 space-y-3.5 overflow-y-auto px-4 py-4 sm:px-5">
          {errors.root?.message && (
            <div role="alert" className="rounded-xl border border-red-200 bg-red-50 p-3 text-xs text-red-700">
              {errors.root.message}
            </div>
          )}

          <TextField
            label="Item name *"
            autoFocus
            autoComplete="off"
            placeholder="Name"
            error={errors.itemName?.message}
            disabled={isSubmitting}
            {...register('itemName')}
          />

          <TextField
            label="Trade name"
            autoComplete="off"
            placeholder="Brand (optional)"
            error={errors.tradeName?.message}
            disabled={isSubmitting}
            {...register('tradeName')}
          />

          <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
            <TextField
              label="Barcode"
              autoComplete="off"
              spellCheck={false}
              placeholder="Barcode (optional)"
              error={errors.barcode?.message}
              disabled={isSubmitting}
              trailing={
                <button
                  type="button"
                  onClick={() => setScannerOpen(true)}
                  title="Scan barcode with camera"
                  aria-label="Scan barcode with camera"
                  className="inline-flex size-9 items-center justify-center rounded-lg text-slate-500 hover:bg-slate-200/70 hover:text-emerald-700 transition"
                >
                  <Camera className="size-4" aria-hidden />
                </button>
              }
              {...register('barcode')}
            />
            <TextField
              label="Bonus"
              autoComplete="off"
              placeholder="Bonus (e.g. 10+1 or 10%)"
              error={errors.bonus?.message}
              disabled={isSubmitting}
              {...register('bonus')}
            />
          </div>

          <TextField
            label="Stock *"
            inputMode="decimal"
            autoComplete="off"
            placeholder="0"
            error={errors.stock?.message}
            disabled={isSubmitting}
            {...register('stock')}
          />
        </div>

        <div className="flex gap-2.5 border-t border-slate-200 px-4 py-3 pb-[max(0.75rem,env(safe-area-inset-bottom))] sm:px-5">
          <button
            type="button"
            onClick={onCancel}
            disabled={isSubmitting}
            className="h-10 flex-1 rounded-lg border border-slate-300 bg-white text-xs font-semibold text-slate-700 hover:bg-slate-50 transition"
          >
            Cancel
          </button>
          <button
            type="submit"
            disabled={isSubmitting}
            className="inline-flex h-10 flex-1 items-center justify-center gap-1.5 rounded-lg bg-emerald-600 text-xs font-semibold text-white hover:bg-emerald-700 disabled:opacity-60 transition shadow-xs"
          >
            {isSubmitting ? (
              <Loader2 className="size-4 animate-spin" />
            ) : isEdit ? (
              <Check className="size-4" />
            ) : (
              <Plus className="size-4" />
            )}
            {isEdit ? 'Save Changes' : 'Add Product'}
          </button>
        </div>
      </form>

      {/* Mobile Barcode Scanner Modal */}
      <BarcodeScannerModal
        open={scannerOpen}
        onClose={() => setScannerOpen(false)}
        onScan={(barcode) => {
          setValue('barcode', barcode, { shouldValidate: true })
        }}
      />
    </>
  )
}
