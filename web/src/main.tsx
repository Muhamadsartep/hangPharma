import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import { RouterProvider } from 'react-router/dom'
import { useAuthStore } from './features/auth/auth.store'
import './index.css'
import { PwaStatus } from './pwa/PwaStatus'
import { startSyncBridge } from './pwa/sync-bridge'
import { router } from './router'

const rootElement = document.getElementById('root')
if (!rootElement) throw new Error('#root element missing from index.html')

startSyncBridge()
void useAuthStore.getState().initialize()

createRoot(rootElement).render(
  <StrictMode>
    <RouterProvider router={router} />
    <PwaStatus />
  </StrictMode>,
)
