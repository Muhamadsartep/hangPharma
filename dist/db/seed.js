import 'dotenv/config';
import { env } from '../config/env.js';
import { hashPassword } from '../modules/auth/password.js';
import { pool, prisma, withTx } from './client.js';
import { INVOICE_SERIES, PURCHASE_ORDER_SERIES } from './types.js';
const ADMIN_EMAIL = 'admin@admin.com';
const ADMIN_PASSWORD = 'password123';
async function seed() {
    if (env.NODE_ENV === 'production') {
        throw new Error('Refusing to insert default credentials while NODE_ENV=production');
    }
    const passwordHash = await hashPassword(ADMIN_PASSWORD);
    await withTx(async (tx) => {
        await tx.invoiceSequence.createMany({
            data: [
                { series: INVOICE_SERIES, counter: 0n },
                { series: PURCHASE_ORDER_SERIES, counter: 0n },
            ],
            skipDuplicates: true,
        });
        const existing = await tx.user.findFirst({
            where: { email: { equals: ADMIN_EMAIL, mode: 'insensitive' }, deletedAt: null },
            select: { id: true },
        });
        if (existing) {
            console.log(`Admin already exists (${ADMIN_EMAIL}); skipped insert`);
            return;
        }
        await tx.user.create({
            data: {
                email: ADMIN_EMAIL,
                passwordHash,
                role: 'Admin',
            },
        });
        console.log(`Seeded Admin ${ADMIN_EMAIL}`);
    });
}
try {
    await seed();
}
catch (err) {
    console.error(err);
    process.exitCode = 1;
}
finally {
    await prisma.$disconnect();
    await pool.end();
}
