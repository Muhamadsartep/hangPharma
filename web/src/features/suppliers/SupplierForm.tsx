import { zodResolver } from '@hookform/resolvers/zod'
import { Loader2 } from 'lucide-react'
import { useState } from 'react'
import { useForm } from 'react-hook-form'
import { z } from 'zod'
import { TextField } from '../../components/TextField'
import { ApiError, NetworkError, newIdempotencyKey } from '../../lib/api'
import { createSupplier, updateSupplier, type Supplier } from './suppliers.api'

const normalize = (v: string): string => v.trim().replace(/\s+/g, ' ')

const supplierFormSchema = z.object({
  name: z.string().refine((v) => normalize(v).length > 0, 'Name is required').refine((v) => normalize(v).length <= 255, 'Max 255 characters'),
  contactInfo: z.string().refine((v) => normalize(v).length <= 255, 'Max 255 characters'),
  address: z.string().refine((v) => normalize(v).length <= 500, 'Max 500 characters'),
})

type SupplierFormValues = z.infer<typeof supplierFormSchema>

interface SupplierFormProps {
  /** Omitted => create mode. */
  supplier?: Supplier
  onSaved: (supplier: Supplier) => void
  onCancel: () => void
}

export function SupplierForm({ supplier, onSaved, onCancel }: SupplierFormProps) {
  /** Same payload => same key, so a retry after a lost response replays instead of duplicating. */
  const [attempt, setAttempt] = useState<{ payload: string; key: string } | null>(null)

  const {
    register,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting },
  } = useForm<SupplierFormValues>({
    resolver: zodResolver(supplierFormSchema),
    defaultValues: {
      name: supplier?.name ?? '',
      contactInfo: supplier?.contactInfo ?? '',
      address: supplier?.address ?? '',
    },
  })

  const onSubmit = handleSubmit(async (values) => {
    const name = normalize(values.name)
    const contactInfo = normalize(values.contactInfo) || null
    const address = normalize(values.address) || null

    try {
      if (!supplier) {
        const body = { name, contactInfo, address }
        const payload = JSON.stringify(body)
        const current = attempt?.payload === payload ? attempt : { payload, key: newIdempotencyKey() }
        setAttempt(current)
        onSaved(await createSupplier(body, current.key))
        return
      }

      const changes = {
        ...(name !== supplier.name ? { name } : {}),
        ...(contactInfo !== supplier.contactInfo ? { contactInfo } : {}),
        ...(address !== supplier.address ? { address } : {}),
      }
      if (Object.keys(changes).length === 0) {
        onCancel()
        return
      }
      onSaved(await updateSupplier(supplier.id, { version: supplier.version, ...changes }))
    } catch (err) {
      if (err instanceof ApiError && err.code === 'UNIQUE_VIOLATION') {
        setError('name', { message: 'A supplier with this name already exists' }, { shouldFocus: true })
      } else if (err instanceof ApiError && err.code === 'VERSION_CONFLICT') {
        setError('root', { message: 'This supplier was changed by someone else. Close and reopen to edit.' })
      } else if (err instanceof NetworkError) {
        setError('root', { message: 'Offline: saving a supplier requires a connection.' })
      } else {
        setError('root', { message: err instanceof ApiError ? err.message : 'Could not save the supplier.' })
      }
    }
  })

  return (
    <form noValidate onSubmit={onSubmit} className="flex min-h-0 flex-1 flex-col">
      <div className="flex-1 space-y-4 overflow-y-auto px-4 py-4">
        {errors.root?.message && (
          <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700">
            {errors.root.message}
          </div>
        )}
        <TextField
          label="Name"
          autoFocus
          autoComplete="off"
          error={errors.name?.message}
          disabled={isSubmitting}
          {...register('name')}
        />
        <TextField
          label="Contact info"
          autoComplete="off"
          error={errors.contactInfo?.message}
          disabled={isSubmitting}
          {...register('contactInfo')}
        />
        <TextField
          label="Address"
          autoComplete="off"
          error={errors.address?.message}
          disabled={isSubmitting}
          {...register('address')}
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
          {supplier ? 'Save changes' : 'Add supplier'}
        </button>
      </div>
    </form>
  )
}
