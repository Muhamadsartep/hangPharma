import { createBrowserRouter, Navigate } from 'react-router'
import { RequireAuth } from './features/auth/RequireAuth'
import { AppLayout } from './layout/AppLayout'

export const router = createBrowserRouter([
  { path: '/login', lazy: async () => ({ Component: (await import('./pages/LoginPage')).default }) },
  {
    element: <RequireAuth />,
    children: [
      {
        element: <AppLayout />,
        children: [
          { index: true, lazy: async () => ({ Component: (await import('./pages/IndexRoute')).default }) },
          {
            element: <RequireAuth permission="ACCESS_ORDERS" />,
            children: [
              {
                path: 'order-sheets',
                lazy: async () => ({ Component: (await import('./pages/OrderSheetsPage')).default }),
              },
            ],
          },
          {
            element: <RequireAuth permission="ACCESS_PRODUCTS" />,
            children: [
              { path: 'products', lazy: async () => ({ Component: (await import('./pages/ProductsPage')).default }) },
            ],
          },
          {
            element: <RequireAuth permission="ACCESS_SUPPLIERS" />,
            children: [
              {
                path: 'suppliers',
                lazy: async () => ({ Component: (await import('./pages/SuppliersPage')).default }),
              },
            ],
          },
          {
            element: <RequireAuth permission="ACCESS_SPECIAL_ORDERS" />,
            children: [
              {
                path: 'special-orders',
                lazy: async () => ({ Component: (await import('./pages/SpecialOrdersPage')).default }),
              },
            ],
          },
          {
            element: <RequireAuth permission="ACCESS_PROCUREMENT" />,
            children: [
              {
                path: 'procurement',
                lazy: async () => ({ Component: (await import('./pages/ProcurementPage')).default }),
              },
            ],
          },
          {
            element: <RequireAuth permission="VIEW_REPORTS" />,
            children: [
              { path: 'reports', lazy: async () => ({ Component: (await import('./pages/ReportsPage')).default }) },
            ],
          },
          {
            element: <RequireAuth permission="MANAGE_USERS" />,
            children: [
              { path: 'users', lazy: async () => ({ Component: (await import('./pages/UsersPage')).default }) },
            ],
          },
          {
            element: <RequireAuth roles={['Admin']} />,
            children: [
              { path: 'backups', lazy: async () => ({ Component: (await import('./pages/BackupManagementPage')).default }) },
            ],
          },
        ],
      },
    ],
  },
  { path: '*', element: <Navigate to="/" replace /> },
])
