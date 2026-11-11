import { formatDecimal } from '../../lib/decimal'
import type { PurchaseRequest } from './procurement.api'

function escapeHtml(str: string): string {
  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;')
}

export interface PrintSupplierParams {
  supplier: {
    name: string
    contactInfo?: string | null
    address?: string | null
  }
  items: PurchaseRequest[]
  notes?: string
}

export function printSupplierOrderSheet(params: {
  supplier: {
    name: string
    contactInfo?: string | null
    address?: string | null
  }
  items: PurchaseRequest[]
  notes?: string
}): void {
  const now = new Intl.DateTimeFormat(undefined, { dateStyle: 'long', timeStyle: 'short' }).format(new Date())

  const rowsHtml = params.items
    .map(
      (item, idx) => `
    <tr>
      <td class="text-center idx-cell">${idx + 1}</td>
      <td>
        <div class="item-name">${escapeHtml(item.productItemName)}</div>
        <div class="item-sub">${escapeHtml(item.productTradeName || '')} ${item.productBarcode ? `· ${escapeHtml(item.productBarcode)}` : ''}</div>
      </td>
      <td class="text-right qty-cell">${escapeHtml(formatDecimal(item.quantity))}</td>
      <td class="text-right stock-cell">${escapeHtml(formatDecimal(item.productStock))}</td>
    </tr>
  `,
    )
    .join('')

  const notesHtml = params.notes?.trim()
    ? `
    <div class="notes-box">
      <div class="notes-label">Remarks / Special Instructions</div>
      <div class="notes-text">${escapeHtml(params.notes.trim())}</div>
    </div>
  `
    : ''

  const html = `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <title>Order List - ${escapeHtml(params.supplier.name)}</title>
  <style>
    @page { size: A4 portrait; margin: 15mm; }
    * { box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      color: #0f172a;
      margin: 0;
      padding: 24px;
      background: #ffffff;
      font-size: 13px;
      line-height: 1.5;
    }
    .header {
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      border-bottom: 2px solid #0f172a;
      padding-bottom: 14px;
      margin-bottom: 20px;
    }
    .company-title {
      font-size: 22px;
      font-weight: 800;
      letter-spacing: -0.02em;
      color: #059669;
      margin: 0 0 2px 0;
    }
    .doc-title {
      font-size: 11px;
      text-transform: uppercase;
      letter-spacing: 0.1em;
      color: #475569;
      margin: 0;
      font-weight: 600;
    }
    .header-meta {
      text-align: right;
      font-size: 12px;
      color: #475569;
      line-height: 1.4;
    }
    .supplier-card {
      background: #f8fafc;
      border: 1px solid #e2e8f0;
      border-radius: 8px;
      padding: 12px 16px;
      margin-bottom: 20px;
    }
    .supplier-name {
      font-size: 16px;
      font-weight: 700;
      color: #0f172a;
      margin-bottom: 2px;
    }
    .supplier-details {
      font-size: 12px;
      color: #64748b;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-bottom: 20px;
    }
    th {
      background: #f1f5f9;
      text-align: left;
      padding: 8px 10px;
      font-size: 11px;
      text-transform: uppercase;
      letter-spacing: 0.05em;
      color: #475569;
      font-weight: 700;
      border-bottom: 2px solid #cbd5e1;
    }
    td {
      padding: 8px 10px;
      border-bottom: 1px solid #e2e8f0;
    }
    .idx-cell { width: 36px; color: #64748b; font-size: 12px; }
    .item-name { font-weight: 600; color: #0f172a; }
    .item-sub { font-size: 11px; color: #64748b; }
    .qty-cell { width: 90px; font-weight: 700; color: #0f172a; font-size: 13px; }
    .stock-cell { width: 90px; color: #64748b; font-size: 12px; }
    .text-right { text-align: right; }
    .text-center { text-align: center; }
    .notes-box {
      margin-top: 16px;
      padding: 10px 14px;
      background: #f0fdf4;
      border: 1px solid #bbf7d0;
      border-left: 4px solid #059669;
      border-radius: 6px;
    }
    .notes-label {
      font-weight: 700;
      font-size: 11px;
      color: #065f46;
      margin-bottom: 3px;
      text-transform: uppercase;
      letter-spacing: 0.05em;
    }
    .notes-text {
      font-size: 12.5px;
      color: #1e293b;
      white-space: pre-wrap;
    }
    .footer {
      margin-top: 36px;
      padding-top: 14px;
      border-top: 1px solid #e2e8f0;
      font-size: 11px;
      color: #94a3b8;
      display: flex;
      justify-content: space-between;
    }
  </style>
</head>
<body>
  <div class="header">
    <div>
      <h1 class="company-title">Hang Pharma</h1>
      <p class="doc-title">Supplier Order List</p>
    </div>
    <div class="header-meta">
      <div><strong>Date:</strong> ${now}</div>
      <div><strong>Items:</strong> ${params.items.length}</div>
    </div>
  </div>

  <div class="supplier-card">
    <div class="supplier-name">${escapeHtml(params.supplier.name)}</div>
    ${params.supplier.contactInfo ? `<div class="supplier-details">Contact: ${escapeHtml(params.supplier.contactInfo)}</div>` : ''}
    ${params.supplier.address ? `<div class="supplier-details">Address: ${escapeHtml(params.supplier.address)}</div>` : ''}
  </div>

  <table>
    <thead>
      <tr>
        <th class="text-center">#</th>
        <th>Product Description</th>
        <th class="text-right">Order Qty</th>
        <th class="text-right">Current Stock</th>
      </tr>
    </thead>
    <tbody>
      ${rowsHtml}
    </tbody>
  </table>

  ${notesHtml}

  <div class="footer">
    <div>Hang Pharma Pharmacy Management</div>
    <div>Printed: ${now}</div>
  </div>

  <script>
    window.addEventListener('load', () => {
      window.print();
    });
  </script>
</body>
</html>
`

  const printWindow = window.open('', '_blank', 'width=800,height=900')
  if (printWindow) {
    printWindow.document.open()
    printWindow.document.write(html)
    printWindow.document.close()
  } else {
    const iframe = document.createElement('iframe')
    iframe.style.position = 'fixed'
    iframe.style.right = '0'
    iframe.style.bottom = '0'
    iframe.style.width = '0'
    iframe.style.height = '0'
    iframe.style.border = '0'
    document.body.appendChild(iframe)
    iframe.contentDocument?.open()
    iframe.contentDocument?.write(html)
    iframe.contentDocument?.close()
    setTimeout(() => {
      iframe.contentWindow?.focus()
      iframe.contentWindow?.print()
      setTimeout(() => {
        if (iframe.parentNode) document.body.removeChild(iframe)
      }, 2000)
    }, 300)
  }
}

