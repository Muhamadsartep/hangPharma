import { OrderSheetStatus, PurchaseRequestStatus, SpecialOrderStatus, UserRole, } from '@prisma/client';
export { OrderSheetStatus, PurchaseRequestStatus, SpecialOrderStatus, UserRole };
export const USER_ROLES = [UserRole.Admin, UserRole.Pharmacist, UserRole.DataEntry];
export const ORDER_SHEET_STATUSES = [
    OrderSheetStatus.pending,
    OrderSheetStatus.invoiced,
    OrderSheetStatus.shortage,
];
export const SPECIAL_ORDER_STATUSES = [
    SpecialOrderStatus.PENDING,
    SpecialOrderStatus.SOURCING,
    SpecialOrderStatus.ORDERED,
    SpecialOrderStatus.RESOLVED,
];
export const PURCHASE_REQUEST_STATUSES = [
    PurchaseRequestStatus.Pending,
    PurchaseRequestStatus.Ordered,
    PurchaseRequestStatus.Cancelled,
];
export const INVOICE_SERIES = 'INV';
export const PURCHASE_ORDER_SERIES = 'PO';
