import { useForm } from '@inertiajs/react';
import { useLanguage } from '../../i18n/LanguageContext';

export default function AddQarzModal({ isOpen, onClose, editingItem }) {
    const { t } = useLanguage();

    const itemForm = useForm({
        type: editingItem?.type || 'qist',
        title: editingItem?.title || '',
        total_amount: editingItem?.total_amount || '',
        monthly_payment: editingItem?.monthly_payment || '',
        due_date: editingItem?.due_date || new Date().toISOString().split('T')[0],
    });

    if (!isOpen) return null;

    const handleSaveItem = (e) => {
        e.preventDefault();
        if (editingItem) {
            itemForm.patch(`/qarz/${editingItem.id}`, {
                onSuccess: onClose,
            });
        } else {
            itemForm.post('/qarz', {
                onSuccess: onClose,
            });
        }
    };

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-4 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <h2 className="text-xl font-bold text-white">
                    {editingItem ? 'Edit Debt / Qist' : 'Add New Debt / Qist'}
                </h2>
                <form onSubmit={handleSaveItem} className="mt-5 space-y-4">
                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">Type</label>
                        <div className="mt-2 grid grid-cols-2 gap-2">
                            <button
                                type="button"
                                onClick={() => itemForm.setData('type', 'qist')}
                                className={`rounded-xl border py-2.5 text-xs font-bold transition-all ${
                                    itemForm.data.type === 'qist'
                                        ? 'border-mint bg-mint/15 text-mint'
                                        : 'border-slate-800 bg-slate-900 text-slate-400 hover:text-slate-200'
                                }`}
                            >
                                {t('qistInstallments')}
                            </button>
                            <button
                                type="button"
                                onClick={() => itemForm.setData('type', 'qarz')}
                                className={`rounded-xl border py-2.5 text-xs font-bold transition-all ${
                                    itemForm.data.type === 'qarz'
                                        ? 'border-mint bg-mint/15 text-mint'
                                        : 'border-slate-800 bg-slate-900 text-slate-400 hover:text-slate-200'
                                }`}
                            >
                                {t('qarzDebt')}
                            </button>
                        </div>
                    </div>

                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('itemName')}</label>
                        <input
                            type="text"
                            required
                            value={itemForm.data.title}
                            onChange={e => itemForm.setData('title', e.target.value)}
                            className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white placeholder-slate-500 outline-none focus:border-mint"
                        />
                    </div>

                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('amountIqd')}</label>
                        <input
                            type="number"
                            step="0.01"
                            required
                            value={itemForm.data.total_amount}
                            onChange={e => itemForm.setData('total_amount', e.target.value)}
                            className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white placeholder-slate-500 outline-none focus:border-mint"
                        />
                    </div>

                    {itemForm.data.type === 'qist' && (
                        <div>
                            <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('monthly')} (IQD)</label>
                            <input
                                type="number"
                                step="0.01"
                                required
                                value={itemForm.data.monthly_payment}
                                onChange={e => itemForm.setData('monthly_payment', e.target.value)}
                                className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white placeholder-slate-500 outline-none focus:border-mint"
                            />
                        </div>
                    )}

                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('due')}</label>
                        <input
                            type="date"
                            required
                            value={itemForm.data.due_date}
                            onChange={e => itemForm.setData('due_date', e.target.value)}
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
                            disabled={itemForm.processing}
                            className="rounded-lg bg-mint px-4 py-2.5 font-semibold text-ink hover:opacity-90 disabled:opacity-50"
                        >
                            {editingItem ? t('saveChanges') : t('addDebtQist')}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
