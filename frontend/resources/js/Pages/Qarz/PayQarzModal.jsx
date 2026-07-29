import { useForm } from '@inertiajs/react';
import { useLanguage } from '../../i18n/LanguageContext';

const money = (val) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(val || 0);

export default function PayQarzModal({ payingItem, onClose }) {
    const { t } = useLanguage();

    if (!payingItem) return null;

    const defaultAmount = payingItem.monthly_payment ? Math.min(Number(payingItem.monthly_payment), Number(payingItem.remaining_balance)) : Number(payingItem.remaining_balance);
    let defaultNextDate = '';
    if (payingItem.due_date) {
        const dateObj = new Date(payingItem.due_date);
        dateObj.setMonth(dateObj.getMonth() + 1);
        defaultNextDate = dateObj.toISOString().split('T')[0];
    }

    const payForm = useForm({
        amount: defaultAmount,
        next_due_date: defaultNextDate,
    });

    const handlePaySubmit = (e) => {
        e.preventDefault();
        payForm.post(`/qarz/${payingItem.id}/pay`, {
            onSuccess: onClose,
        });
    };

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-4 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <div className="flex items-center justify-between border-b border-slate-800 pb-4">
                    <div>
                        <span className="text-xs font-semibold text-mint uppercase tracking-wider">{t('recordPayment')}</span>
                        <h2 className="text-lg font-bold text-white mt-0.5">{payingItem.title}</h2>
                    </div>
                    <span className="rounded-lg bg-slate-800 px-2.5 py-1 text-xs font-bold text-slate-300">
                        {t('remaining')}: {money(payingItem.remaining_balance)}
                    </span>
                </div>

                <form onSubmit={handlePaySubmit} className="mt-5 space-y-4">
                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('amountIqd')}</label>
                        <input
                            type="number"
                            step="0.01"
                            required
                            value={payForm.data.amount}
                            onChange={e => payForm.setData('amount', e.target.value)}
                            className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                        />
                    </div>

                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('nextDueDate')}</label>
                        <input
                            type="date"
                            required
                            value={payForm.data.next_due_date}
                            onChange={e => payForm.setData('next_due_date', e.target.value)}
                            className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                        />
                    </div>

                    <div className="mt-6 flex justify-end gap-3 pt-2">
                        <button
                            type="button"
                            onClick={onClose}
                            className="rounded-lg border border-slate-700 px-4 py-2 text-sm text-slate-300 hover:bg-slate-800"
                        >
                            {t('cancel')}
                        </button>
                        <button
                            type="submit"
                            disabled={payForm.processing}
                            className="rounded-lg bg-mint px-4 py-2.5 font-semibold text-ink hover:opacity-90 disabled:opacity-50"
                        >
                            {t('pay')}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
