import { Loader2, ShieldCheck } from 'lucide-react'
import { useEffect, useState } from 'react'
import { Modal } from '../../../components/Modal'
import { toast } from '../../../components/toast.store'
import { ApiError, NetworkError } from '../../../lib/api'
import { cn } from '../../../lib/cn'
import { AVAILABLE_PERMISSIONS, PERMISSION_DETAILS, type Permission } from '../../auth/permissions'
import { updateUserPermissions, type StaffUser } from '../users.api'

interface UserPermissionsModalProps {
  user: StaffUser | null
  open: boolean
  onClose: () => void
  onSaved: (updatedUser: StaffUser, message: string) => void
}

const errorText = (err: unknown, fallback: string): string =>
  err instanceof NetworkError
    ? 'Offline: this action needs a connection.'
    : err instanceof ApiError
      ? err.message
      : fallback

export function UserPermissionsModal({ user, open, onClose, onSaved }: UserPermissionsModalProps) {
  const [selectedPermissions, setSelectedPermissions] = useState<string[]>([])
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const isAdmin = user?.role === 'Admin'

  useEffect(() => {
    if (user) {
      setSelectedPermissions(user.permissions ?? [])
      setError(null)
    }
  }, [user, open])

  if (!user) return null

  const togglePermission = (perm: string) => {
    if (isAdmin) return
    setSelectedPermissions((prev) =>
      prev.includes(perm) ? prev.filter((p) => p !== perm) : [...prev, perm],
    )
  }

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!user || saving) return

    setSaving(true)
    setError(null)

    try {
      const updated = await updateUserPermissions(user.id, user.version, selectedPermissions)
      toast.success(`Permissions updated for ${user.email}`)
      onSaved(updated, `Permissions updated for ${user.email}`)
      onClose()
    } catch (err) {
      const msg = errorText(err, 'Failed to update permissions.')
      setError(msg)
      toast.error(msg)
    } finally {
      setSaving(false)
    }
  }

  const categories = [
    {
      title: 'Page Access',
      subtitle: 'Control which main pages and features this user can view and use',
      permissions: AVAILABLE_PERMISSIONS.filter(
        (p) => PERMISSION_DETAILS[p]?.category === 'Page Access',
      ),
    },
    {
      title: 'Action Privileges',
      subtitle: 'Control sensitive administrative and data modification permissions',
      permissions: AVAILABLE_PERMISSIONS.filter(
        (p) => PERMISSION_DETAILS[p]?.category === 'Action Privileges',
      ),
    },
  ]

  return (
    <Modal
      open={open}
      title={`Permissions — ${user.email}`}
      onClose={onClose}
      size="md"
    >
      <form onSubmit={handleSave} className="flex flex-1 flex-col overflow-hidden">
        <div className="flex-1 overflow-y-auto p-4 sm:p-6 space-y-4">
          {/* Header context card */}
          <div className="rounded-xl border border-slate-200/80 bg-slate-50/70 p-3.5 flex items-center justify-between gap-3">
            <div className="min-w-0">
              <p className="text-xs font-semibold uppercase tracking-wider text-slate-500">Employee Role</p>
              <p className="text-sm font-semibold text-slate-900">{user.role}</p>
            </div>
            <span className="inline-flex items-center gap-1 rounded-full bg-indigo-50 px-2.5 py-1 text-xs font-semibold text-indigo-700">
              <ShieldCheck className="size-3.5" aria-hidden />
              {isAdmin ? 'All Permissions' : `${selectedPermissions.length} Active`}
            </span>
          </div>

          {isAdmin && (
            <div className="rounded-xl border border-purple-200 bg-purple-50/70 p-3.5 text-xs text-purple-900 leading-relaxed">
              <strong>Super Administrator:</strong> This account inherently possesses all permissions across the entire system.
              Granular toggles are disabled because Admin access cannot be restricted.
            </div>
          )}

          {error && (
            <div role="alert" className="rounded-xl border border-red-200 bg-red-50 p-3 text-xs text-red-700">
              {error}
            </div>
          )}

          {/* Permissions toggles grouped by category */}
          {categories.map((group) => (
            <div key={group.title} className="space-y-2">
              <div className="px-0.5">
                <p className="text-xs font-semibold uppercase tracking-wider text-slate-700">
                  {group.title}
                </p>
                <p className="text-[11px] text-slate-400">
                  {group.subtitle}
                </p>
              </div>
              <div className="divide-y divide-slate-100 rounded-2xl border border-slate-200/80 bg-white shadow-2xs overflow-hidden">
                {group.permissions.map((perm) => {
                  const details = PERMISSION_DETAILS[perm as Permission]
                  const isSelected = isAdmin || selectedPermissions.includes(perm)

                  return (
                    <div
                      key={perm}
                      onClick={() => !isAdmin && togglePermission(perm)}
                      className={cn(
                        'flex items-center justify-between gap-4 p-3.5 transition select-none',
                        isAdmin ? 'opacity-80 cursor-default' : 'cursor-pointer hover:bg-slate-50/70',
                      )}
                    >
                      <div className="min-w-0 flex-1">
                        <p className="text-sm font-semibold text-slate-900 leading-tight">
                          {details?.label ?? perm}
                        </p>
                        <p className="text-xs text-slate-500 mt-0.5 leading-normal">
                          {details?.description ?? 'Control access to this feature'}
                        </p>
                      </div>

                      {/* Modern iOS-style toggle switch */}
                      <button
                        type="button"
                        role="switch"
                        aria-checked={isSelected}
                        disabled={isAdmin}
                        onClick={(e) => {
                          e.stopPropagation()
                          togglePermission(perm)
                        }}
                        className={cn(
                          'relative inline-flex h-6 w-11 shrink-0 rounded-full border-2 border-transparent transition-colors duration-200 ease-in-out focus:outline-none focus:ring-2 focus:ring-emerald-500/20 focus:ring-offset-2',
                          isSelected ? 'bg-emerald-600' : 'bg-slate-200',
                          isAdmin && 'cursor-not-allowed opacity-80',
                        )}
                      >
                        <span className="sr-only">Toggle {details?.label ?? perm}</span>
                        <span
                          aria-hidden="true"
                          className={cn(
                            'pointer-events-none inline-block size-5 transform rounded-full bg-white shadow ring-0 transition duration-200 ease-in-out',
                            isSelected ? 'translate-x-5' : 'translate-x-0',
                          )}
                        />
                      </button>
                    </div>
                  )
                })}
              </div>
            </div>
          ))}
        </div>

        {/* Modal actions footer */}
        <div className="flex items-center justify-end gap-2.5 border-t border-slate-200 bg-slate-50/50 px-4 py-3 sm:px-6 shrink-0">
          <button
            type="button"
            onClick={onClose}
            disabled={saving}
            className="inline-flex h-9 items-center justify-center rounded-xl border border-slate-300 bg-white px-4 text-xs font-semibold text-slate-700 hover:bg-slate-50 transition shadow-2xs disabled:opacity-50"
          >
            Cancel
          </button>
          {!isAdmin && (
            <button
              type="submit"
              disabled={saving}
              className="inline-flex h-9 items-center justify-center gap-1.5 rounded-xl bg-emerald-600 px-4 text-xs font-semibold text-white hover:bg-emerald-700 transition shadow-xs disabled:opacity-50"
            >
              {saving && <Loader2 className="size-3.5 animate-spin" aria-hidden />}
              Save Changes
            </button>
          )}
        </div>
      </form>
    </Modal>
  )
}

