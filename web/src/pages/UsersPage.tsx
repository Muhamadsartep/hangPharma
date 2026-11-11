import { zodResolver } from '@hookform/resolvers/zod'
import { Loader2, Pencil, RotateCw, Search, Shield, UserMinus, UserPlus } from 'lucide-react'
import { useEffect, useId, useState } from 'react'
import { useForm } from 'react-hook-form'
import { z } from 'zod'
import { Modal } from '../components/Modal'
import { PageHeader } from '../components/PageHeader'
import { TextField } from '../components/TextField'
import { useAuthStore, USER_ROLES } from '../features/auth/auth.store'
import { HasPermission } from '../features/auth/HasPermission'
import { ADMIN_ROLES, AVAILABLE_PERMISSIONS, PERMISSION_DETAILS, type Permission } from '../features/auth/permissions'
import { usePermissions } from '../features/auth/usePermissions'
import { UserPermissionsModal } from '../features/users/components/UserPermissionsModal'
import { createUser, deleteUser, listUsers, updateUser, type StaffUser } from '../features/users/users.api'
import { useDebouncedValue } from '../hooks/useDebouncedValue'
import { ApiError, NetworkError, newIdempotencyKey } from '../lib/api'
import { cn } from '../lib/cn'

const ROLE_BADGE: Record<StaffUser['role'], string> = {
  Admin: 'bg-violet-50 text-violet-800',
  Pharmacist: 'bg-sky-50 text-sky-800',
  DataEntry: 'bg-slate-100 text-slate-700',
}

const errorText = (err: unknown, fallback: string): string =>
  err instanceof NetworkError ? 'Offline: this action needs a connection.' : err instanceof ApiError ? err.message : fallback

const formatDate = (iso: string): string => {
  const d = new Date(iso)
  return Number.isNaN(d.getTime()) ? iso : new Intl.DateTimeFormat(undefined, { dateStyle: 'medium' }).format(d)
}

type Editing = { mode: 'create' } | { mode: 'edit'; user: StaffUser } | null

export default function UsersPage() {
  const selfId = useAuthStore((s) => s.user?.id)
  const { hasPermission } = usePermissions()
  const [query, setQuery] = useState('')
  const q = useDebouncedValue(query.trim(), 250)
  const [reloadToken, setReloadToken] = useState(0)
  const requestKey = `${reloadToken}:${q}`
  const [settled, setSettled] = useState<{
    key: string
    items: StaffUser[]
    cursor: string | null
    error: string | null
  } | null>(null)
  const [loadingMore, setLoadingMore] = useState(false)
  const [editing, setEditing] = useState<Editing>(null)
  const [managingPermissions, setManagingPermissions] = useState<StaffUser | null>(null)
  const [removing, setRemoving] = useState<StaffUser | null>(null)
  const [notice, setNotice] = useState<string | null>(null)

  const current = settled?.key === requestKey ? settled : null
  const items = current?.items ?? settled?.items ?? []
  const status: 'loading' | 'success' | 'error' = current == null ? 'loading' : current.error ? 'error' : 'success'

  useEffect(() => {
    const controller = new AbortController()
    const key = requestKey
    listUsers({ q: q || undefined, signal: controller.signal })
      .then((page) => setSettled({ key, items: page.items, cursor: page.nextCursor, error: null }))
      .catch((err: unknown) => {
        if (controller.signal.aborted) return
        setSettled({ key, items: [], cursor: null, error: errorText(err, 'Could not load users.') })
      })
    return () => controller.abort()
  }, [requestKey, q])

  const reload = (message: string) => {
    setNotice(message)
    setReloadToken((n) => n + 1)
  }

  const loadMore = async () => {
    if (!current?.cursor || loadingMore) return
    setLoadingMore(true)
    try {
      const page = await listUsers({ q: q || undefined, cursor: current.cursor })
      setSettled((prev) =>
        prev?.key === requestKey
          ? { key: requestKey, items: [...prev.items, ...page.items], cursor: page.nextCursor, error: null }
          : prev,
      )
    } finally {
      setLoadingMore(false)
    }
  }

  return (
    <>
      <PageHeader
        title="Users"
        actions={
          <HasPermission roles={ADMIN_ROLES}>
            <button
              type="button"
              onClick={() => setEditing({ mode: 'create' })}
              className="inline-flex h-10 items-center gap-2 rounded-lg bg-emerald-600 px-4 text-sm font-semibold text-white hover:bg-emerald-700"
            >
              <UserPlus className="size-4" aria-hidden /> Add user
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
        <span className="sr-only">Search by email</span>
        <Search className="pointer-events-none absolute start-3.5 top-1/2 size-4 -translate-y-1/2 text-slate-400" aria-hidden />
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search..."
          autoComplete="off"
          className="block h-11 w-full rounded-2xl border border-slate-200/80 bg-white sm:bg-slate-50/80 ps-10 pe-4 text-sm outline-none transition focus:bg-white focus:border-emerald-500 focus:ring-2 focus:ring-emerald-500/20 shadow-2xs"
        />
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
          No users
        </div>
      ) : (
        <div className="space-y-4">
          {/* Mobile View: Vertically stacked native cards */}
          <div className="space-y-3 sm:hidden">
            {items.map((user) => (
              <div
                key={user.id}
                className="rounded-2xl border border-slate-100 bg-white p-4 shadow-sm space-y-3"
              >
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <p className="font-semibold text-slate-900">
                      {user.email}
                      {user.id === selfId && <span className="ms-1.5 text-xs font-normal text-slate-500">(you)</span>}
                    </p>
                    <p className="mt-0.5 text-[11px] text-slate-400">{formatDate(user.createdAt)}</p>
                  </div>
                  <span className={cn('inline-flex rounded-full px-2.5 py-0.5 text-xs font-semibold', ROLE_BADGE[user.role])}>
                    {user.role}
                  </span>
                </div>

                <div className="flex flex-wrap gap-1.5 pt-0.5">
                  {user.role === 'Admin' ? (
                    <span className="inline-flex items-center rounded-md bg-purple-50 px-2 py-0.5 text-[11px] font-medium text-purple-700 ring-1 ring-inset ring-purple-600/20">
                      All Permissions (Admin)
                    </span>
                  ) : user.permissions && user.permissions.length > 0 ? (
                    user.permissions.map((perm) => (
                      <span
                        key={perm}
                        className="inline-flex items-center rounded-md bg-emerald-50 px-2 py-0.5 text-[11px] font-medium text-emerald-700 ring-1 ring-inset ring-emerald-600/20"
                      >
                        {PERMISSION_DETAILS[perm as Permission]?.label ?? perm}
                      </span>
                    ))
                  ) : (
                    <span className="text-[11px] text-slate-400 italic">No extra permissions</span>
                  )}
                </div>

                <HasPermission roles={ADMIN_ROLES}>
                  <div className="flex items-center gap-2 pt-1 border-t border-slate-100">
                    <button
                      type="button"
                      onClick={() => setManagingPermissions(user)}
                      title="Manage permissions"
                      aria-label={`Manage permissions for ${user.email}`}
                      className="p-2 rounded-full hover:bg-indigo-50 text-indigo-600 transition-colors inline-flex items-center justify-center shrink-0"
                    >
                      <Shield className="size-4" aria-hidden />
                    </button>
                    <button
                      type="button"
                      onClick={() => setEditing({ mode: 'edit', user })}
                      className="flex-1 inline-flex h-9 items-center justify-center gap-1.5 rounded-xl border border-slate-200 px-3 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs"
                    >
                      <Pencil className="size-3.5 text-slate-400" aria-hidden /> Edit
                    </button>
                    {user.id !== selfId && hasPermission('DELETE_RECORDS') && (
                      <button
                        type="button"
                        onClick={() => setRemoving(user)}
                        className="flex-1 inline-flex h-9 items-center justify-center gap-1.5 rounded-xl border border-red-200 bg-red-50/50 px-3 text-xs font-semibold text-red-700 hover:bg-red-50 transition shadow-2xs"
                      >
                        <UserMinus className="size-3.5 text-red-500" aria-hidden /> Deactivate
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
                    <th className="px-3 sm:px-4 py-3 text-start font-semibold">Email</th>
                    <th className="px-3 sm:px-4 py-3 text-start font-semibold">Role</th>
                    <th className="px-3 sm:px-4 py-3 text-start font-semibold">Permissions</th>
                    <th className="hidden lg:table-cell px-3 sm:px-4 py-3 text-start font-semibold">Created</th>
                    <th className="px-3 sm:px-4 py-3 text-end font-semibold">Actions</th>
                  </tr>
                </thead>
                <tbody className={cn(status === 'loading' && 'opacity-60')}>
                  {items.map((user) => (
                    <tr key={user.id} className="border-t border-slate-100 hover:bg-slate-50/50 transition">
                      <td className="px-3 sm:px-4 py-3 font-medium text-slate-900">
                        <div>
                          {user.email}
                          {user.id === selfId && <span className="ms-2 text-xs font-normal text-slate-500">(you)</span>}
                        </div>
                        <span className="block text-[11px] text-slate-400 font-normal sm:hidden">{formatDate(user.createdAt)}</span>
                      </td>
                      <td className="px-3 sm:px-4 py-3">
                        <span className={cn('inline-flex rounded-full px-2 py-0.5 text-xs font-medium', ROLE_BADGE[user.role])}>
                          {user.role}
                        </span>
                      </td>
                      <td className="px-3 sm:px-4 py-3">
                        <div className="flex flex-wrap gap-1 max-w-xs">
                          {user.role === 'Admin' ? (
                            <span className="inline-flex items-center rounded-md bg-purple-50 px-2 py-0.5 text-[11px] font-medium text-purple-700 ring-1 ring-inset ring-purple-600/20">
                              All Permissions (Admin)
                            </span>
                          ) : user.permissions && user.permissions.length > 0 ? (
                            user.permissions.map((perm) => (
                              <span
                                key={perm}
                                className="inline-flex items-center rounded-md bg-emerald-50 px-2 py-0.5 text-[11px] font-medium text-emerald-700 ring-1 ring-inset ring-emerald-600/20"
                              >
                                {PERMISSION_DETAILS[perm as Permission]?.label ?? perm}
                              </span>
                            ))
                          ) : (
                            <span className="text-xs text-slate-400 italic">None</span>
                          )}
                        </div>
                      </td>
                      <td className="hidden lg:table-cell whitespace-nowrap px-3 sm:px-4 py-3 text-slate-700">{formatDate(user.createdAt)}</td>
                      <td className="px-3 sm:px-4 py-3">
                        <HasPermission roles={ADMIN_ROLES}>
                          <div className="flex justify-end items-center gap-1.5">
                            <button
                              type="button"
                              onClick={() => setManagingPermissions(user)}
                              title="Manage permissions"
                              aria-label={`Manage permissions for ${user.email}`}
                              className="p-2 rounded-full hover:bg-indigo-50 text-indigo-600 transition-colors inline-flex items-center justify-center"
                            >
                              <Shield className="size-4" aria-hidden />
                            </button>
                            <button
                              type="button"
                              onClick={() => setEditing({ mode: 'edit', user })}
                              className="inline-flex h-8 items-center gap-1 rounded-lg border border-slate-300 px-2.5 text-xs font-medium text-slate-700 hover:bg-slate-50 transition"
                            >
                              <Pencil className="size-3.5" aria-hidden /> Edit
                            </button>
                            {user.id !== selfId && hasPermission('DELETE_RECORDS') && (
                              <button
                                type="button"
                                onClick={() => setRemoving(user)}
                                className="inline-flex h-8 items-center gap-1 rounded-lg border border-red-200 px-2.5 text-xs font-medium text-red-700 hover:bg-red-50 transition"
                              >
                                <UserMinus className="size-3.5" aria-hidden /> Deactivate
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
                {loadingMore && <Loader2 className="size-4 animate-spin" aria-hidden />}
                Load more
              </button>
            </div>
          )}
        </div>
      )}

      <Modal
        open={editing !== null}
        title={editing?.mode === 'edit' ? 'Edit user' : 'Add user'}
        onClose={() => setEditing(null)}
      >
        {editing && (
          <UserForm
            editing={editing}
            isSelf={editing.mode === 'edit' && editing.user.id === selfId}
            onCancel={() => setEditing(null)}
            onSaved={(message) => {
              setEditing(null)
              reload(message)
            }}
          />
        )}
      </Modal>

      <Modal open={removing !== null} title="Deactivate user" onClose={() => setRemoving(null)}>
        {removing && (
          <DeactivateConfirm
            user={removing}
            onCancel={() => setRemoving(null)}
            onDone={() => {
              setRemoving(null)
              reload(`${removing.email} was deactivated and signed out.`)
            }}
          />
        )}
      </Modal>

      <UserPermissionsModal
        user={managingPermissions}
        open={managingPermissions !== null}
        onClose={() => setManagingPermissions(null)}
        onSaved={(updatedUser, message) => {
          setManagingPermissions(null)
          setSettled((prev) =>
            prev
              ? {
                  ...prev,
                  items: prev.items.map((u) => (u.id === updatedUser.id ? updatedUser : u)),
                }
              : prev,
          )
          reload(message)
        }}
      />
    </>
  )
}

const userFormSchema = (mode: 'create' | 'edit') =>
  z.object({
    email: z.email('Enter a valid email').max(254),
    role: z.enum(USER_ROLES),
    password:
      mode === 'create'
        ? z.string().min(12, 'At least 12 characters').max(128, 'Max 128 characters')
        : z.union([z.literal(''), z.string().min(12, 'At least 12 characters').max(128, 'Max 128 characters')]),
  })

type UserFormValues = z.infer<ReturnType<typeof userFormSchema>>

function UserForm({
  editing,
  isSelf,
  onCancel,
  onSaved,
}: {
  editing: Exclude<Editing, null>
  isSelf: boolean
  onCancel: () => void
  onSaved: (message: string) => void
}) {
  const roleId = useId()
  const [attempt, setAttempt] = useState<{ payload: string; key: string } | null>(null)
  const original = editing.mode === 'edit' ? editing.user : null
  const [selectedPermissions, setSelectedPermissions] = useState<string[]>(original?.permissions ?? [])

  const {
    register,
    handleSubmit,
    setError,
    watch,
    formState: { errors, isSubmitting },
  } = useForm<UserFormValues>({
    resolver: zodResolver(userFormSchema(editing.mode)),
    defaultValues: { email: original?.email ?? '', role: original?.role ?? 'DataEntry', password: '' },
  })

  const currentRole = watch('role')

  const togglePermission = (perm: string) => {
    setSelectedPermissions((prev) =>
      prev.includes(perm) ? prev.filter((p) => p !== perm) : [...prev, perm],
    )
  }

  const onSubmit = handleSubmit(async (values) => {
    try {
      if (!original) {
        const body = {
          email: values.email.trim().toLowerCase(),
          role: values.role,
          password: values.password,
          permissions: selectedPermissions,
        }
        const payload = JSON.stringify({ email: body.email, role: body.role, permissions: selectedPermissions })
        const current = attempt?.payload === payload ? attempt : { payload, key: newIdempotencyKey() }
        setAttempt(current)
        const created = await createUser(body, current.key)
        onSaved(`${created.email} was created.`)
        return
      }
      const email = values.email.trim().toLowerCase()
      const updated = await updateUser(original.id, {
        version: original.version,
        ...(email !== original.email ? { email } : {}),
        ...(values.role !== original.role ? { role: values.role } : {}),
        ...(values.password ? { password: values.password } : {}),
        permissions: selectedPermissions,
      })
      onSaved(`${updated.email} was updated.`)
    } catch (err) {
      if (err instanceof ApiError && err.code === 'UNIQUE_VIOLATION') {
        setError('email', { message: 'An active user already has this email' }, { shouldFocus: true })
      } else if (err instanceof ApiError && err.code === 'VERSION_CONFLICT') {
        setError('root', { message: 'This user was changed by someone else. Close and reopen to edit.' })
      } else if (err instanceof ApiError && err.code === 'VALIDATION_FAILED') {
        setError('root', { message: 'Nothing to update, or a field is invalid.' })
      } else {
        setError('root', { message: errorText(err, 'Could not save the user.') })
      }
    }
  })

  return (
    <form noValidate onSubmit={onSubmit} className="flex min-h-0 flex-1 flex-col">
      <div className="flex-1 space-y-4 overflow-y-auto px-4 py-4 max-h-[75vh]">
        {errors.root?.message && (
          <div role="alert" className="rounded-lg border border-red-200 bg-red-50 px-3 py-2.5 text-sm text-red-700">
            {errors.root.message}
          </div>
        )}
        <TextField
          label="Email"
          type="email"
          autoComplete="off"
          autoFocus
          error={errors.email?.message}
          disabled={isSubmitting}
          {...register('email')}
        />
        <div>
          <label htmlFor={roleId} className="mb-1.5 block text-sm font-medium text-slate-700">
            Role
          </label>
          <select
            id={roleId}
            disabled={isSubmitting || isSelf}
            className="block h-11 w-full rounded-lg border border-slate-300 bg-white px-3 text-base outline-none focus:border-emerald-600 focus:ring-2 focus:ring-emerald-600/20 disabled:bg-slate-50 sm:text-sm"
            {...register('role')}
          >
            {USER_ROLES.map((role) => (
              <option key={role} value={role}>
                {role}
              </option>
            ))}
          </select>
          {isSelf && <p className="mt-1.5 text-xs text-slate-500">You cannot change your own role.</p>}
        </div>
        <TextField
          label={original ? 'New password' : 'Password'}
          type="password"
          autoComplete="new-password"
          hint={original ? 'Leave blank to keep current' : 'Min 12 characters'}
          error={errors.password?.message}
          disabled={isSubmitting}
          {...register('password')}
        />

        <div className="space-y-2 pt-2 border-t border-slate-100">
          <div>
            <label className="block text-sm font-medium text-slate-700">
              Granular Permissions
            </label>
            {currentRole === 'Admin' ? (
              <p className="mt-1 rounded-lg border border-purple-200 bg-purple-50 p-2 text-xs text-purple-700">
                Users with the <strong>Admin</strong> role inherently possess all permissions system-wide.
              </p>
            ) : (
              <p className="mt-0.5 text-xs text-slate-500">
                Enable or revoke specific permissions for this user.
              </p>
            )}
          </div>

          <div className="grid grid-cols-1 gap-2 sm:grid-cols-2 pt-1">
            {AVAILABLE_PERMISSIONS.map((perm) => {
              const info = PERMISSION_DETAILS[perm]
              const isChecked = selectedPermissions.includes(perm)
              return (
                <label
                  key={perm}
                  className={cn(
                    'flex items-start gap-2.5 rounded-xl border p-2.5 cursor-pointer transition select-none',
                    isChecked
                      ? 'border-emerald-500 bg-emerald-50/50 ring-1 ring-emerald-500/20'
                      : 'border-slate-200 bg-white hover:bg-slate-50/80',
                  )}
                >
                  <input
                    type="checkbox"
                    checked={isChecked}
                    disabled={isSubmitting}
                    onChange={() => togglePermission(perm)}
                    className="mt-0.5 size-4 rounded border-slate-300 text-emerald-600 focus:ring-emerald-500"
                  />
                  <div className="min-w-0 flex-1">
                    <p className="text-xs font-semibold text-slate-900">{info.label}</p>
                    <p className="text-[11px] leading-tight text-slate-500 mt-0.5">{info.description}</p>
                  </div>
                </label>
              )
            })}
          </div>
        </div>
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
          {original ? 'Save changes' : 'Create user'}
        </button>
      </div>
    </form>
  )
}

function DeactivateConfirm({ user, onCancel, onDone }: { user: StaffUser; onCancel: () => void; onDone: () => void }) {
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const confirm = async () => {
    setBusy(true)
    setError(null)
    try {
      await deleteUser(user.id, user.version)
      onDone()
    } catch (err) {
      setError(
        err instanceof ApiError && err.code === 'LAST_ADMIN'
          ? 'This is the last active Admin and cannot be deactivated.'
          : errorText(err, 'Could not deactivate the user.'),
      )
      setBusy(false)
    }
  }

  return (
    <div className="space-y-4 px-4 py-4">
      <p className="text-sm text-slate-700">
        Deactivate <span className="font-semibold">{user.email}</span>? They are signed out immediately. Their orders and
        requests stay in the history.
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
          Deactivate
        </button>
      </div>
    </div>
  )
}
