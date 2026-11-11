import { create } from 'zustand'
import { createJSONStorage, persist } from 'zustand/middleware'

interface ProcurementState {
  /** Map of purchase requestId -> supplierId */
  assignments: Record<string, string>
  /** Map of supplierId -> draft order remarks/notes */
  supplierNotes: Record<string, string>

  assignSupplier: (requestId: string, supplierId: string) => void
  unassignSupplier: (requestId: string) => void
  assignMultiple: (requestIds: string[], supplierId: string) => void
  setSupplierNote: (supplierId: string, note: string) => void
  clearSupplier: (supplierId: string) => void
  pruneMissing: (validRequestIds: Set<string>) => void
  clearAll: () => void
}

export const useProcurementStore = create<ProcurementState>()(
  persist(
    (set) => ({
      assignments: {},
      supplierNotes: {},

      assignSupplier: (requestId, supplierId) =>
        set((state) => ({
          assignments: { ...state.assignments, [requestId]: supplierId },
        })),

      unassignSupplier: (requestId) =>
        set((state) => {
          const next = { ...state.assignments }
          delete next[requestId]
          return { assignments: next }
        }),

      assignMultiple: (requestIds, supplierId) =>
        set((state) => {
          const next = { ...state.assignments }
          for (const id of requestIds) {
            next[id] = supplierId
          }
          return { assignments: next }
        }),

      setSupplierNote: (supplierId, note) =>
        set((state) => ({
          supplierNotes: { ...state.supplierNotes, [supplierId]: note },
        })),

      clearSupplier: (supplierId) =>
        set((state) => {
          const nextAssignments = { ...state.assignments }
          for (const [reqId, supId] of Object.entries(nextAssignments)) {
            if (supId === supplierId) {
              delete nextAssignments[reqId]
            }
          }
          const nextNotes = { ...state.supplierNotes }
          delete nextNotes[supplierId]
          return { assignments: nextAssignments, supplierNotes: nextNotes }
        }),

      pruneMissing: (validRequestIds) =>
        set((state) => {
          let changed = false
          const next = { ...state.assignments }
          for (const reqId of Object.keys(next)) {
            if (!validRequestIds.has(reqId)) {
              delete next[reqId]
              changed = true
            }
          }
          return changed ? { assignments: next } : state
        }),

      clearAll: () => set({ assignments: {}, supplierNotes: {} }),
    }),
    {
      name: 'hp-procurement-allocations',
      version: 1,
      storage: createJSONStorage(() => localStorage),
      partialize: (s) => ({
        assignments: s.assignments,
        supplierNotes: s.supplierNotes,
      }),
    },
  ),
)

