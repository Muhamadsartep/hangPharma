import { formatDecimal } from '../../lib/decimal'
import type { PurchaseOrderDetail } from './procurement.api'

/**
 * jsPDF's built-in fonts are Latin-only; Arabic-script names render as garbage unless a Unicode TTF
 * is embedded via `doc.addFileToVFS` + `doc.addFont`.
 */
export async function downloadPurchaseOrderPdf(po: PurchaseOrderDetail): Promise<void> {
  const [{ jsPDF }, { autoTable }] = await Promise.all([import('jspdf'), import('jspdf-autotable')])

  const doc = new jsPDF({ unit: 'pt', format: 'a4' })
  const pageWidth = doc.internal.pageSize.getWidth()
  const margin = 40
  const number = po.poNumber
  const issued = new Intl.DateTimeFormat('en-GB', { dateStyle: 'long', timeStyle: 'short' }).format(
    new Date(po.createdAt),
  )

  doc.setFont('helvetica', 'bold')
  doc.setFontSize(18)
  doc.text('Hang Pharma', margin, 56)
  doc.setFontSize(13)
  doc.text('PURCHASE ORDER', pageWidth - margin, 56, { align: 'right' })

  doc.setFont('helvetica', 'normal')
  doc.setFontSize(10)
  doc.text(`No: ${number}`, pageWidth - margin, 74, { align: 'right' })
  doc.text(`Date: ${issued}`, pageWidth - margin, 88, { align: 'right' })

  doc.setFont('helvetica', 'bold')
  doc.text('Supplier', margin, 110)
  doc.setFont('helvetica', 'normal')
  doc.text(po.supplierName, margin, 124)
  const supplierLines = [po.supplierContact, po.supplierAddress]
    .filter((v): v is string => Boolean(v))
    .flatMap((v) => doc.splitTextToSize(v, pageWidth / 2 - margin) as string[])
    .slice(0, 2)
  supplierLines.forEach((line, i) => doc.text(line, margin, 138 + i * 12))

  doc.text(`Prepared by: ${po.createdBy.email}`, pageWidth - margin, 124, { align: 'right' })

  let tableEndY = 160
  autoTable(doc, {
    startY: 160,
    margin: { left: margin, right: margin },
    head: [['#', 'Item name', 'Trade name', 'Barcode', 'Quantity']],
    body: po.lines.map((line, i) => [
      String(i + 1),
      line.itemName,
      line.tradeName ?? '',
      line.barcode ?? '',
      formatDecimal(line.quantity),
    ]),
    styles: { font: 'helvetica', fontSize: 9, cellPadding: 5, overflow: 'linebreak' },
    headStyles: { fillColor: [5, 150, 105], textColor: 255, fontStyle: 'bold' },
    alternateRowStyles: { fillColor: [241, 245, 249] },
    columnStyles: {
      0: { cellWidth: 28, halign: 'right' },
      3: { cellWidth: 100 },
      4: { cellWidth: 70, halign: 'right' },
    },
    didDrawPage: (data) => {
      tableEndY = data.cursor?.y ?? tableEndY
      const pageHeight = doc.internal.pageSize.getHeight()
      doc.setFontSize(8)
      doc.setTextColor(100)
      doc.text(`${number} · Page ${doc.getCurrentPageInfo().pageNumber}`, pageWidth - margin, pageHeight - 20, {
        align: 'right',
      })
      doc.setTextColor(0)
    },
  })

  let y = tableEndY + 24
  const noteLines: string[] = po.notes ? doc.splitTextToSize(po.notes, pageWidth - margin * 2) : []
  if (y + 32 + noteLines.length * 12 > doc.internal.pageSize.getHeight() - 40) {
    doc.addPage()
    y = 56
  }
  doc.setFontSize(10)
  doc.text(`Total lines: ${po.lines.length}`, margin, y)
  if (noteLines.length > 0) {
    y += 18
    doc.setFont('helvetica', 'bold')
    doc.text('Notes', margin, y)
    doc.setFont('helvetica', 'normal')
    doc.text(noteLines, margin, y + 14)
  }

  doc.save(`${number}.pdf`)
}
