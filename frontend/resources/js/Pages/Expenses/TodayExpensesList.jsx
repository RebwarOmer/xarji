
import { Link, useForm } from '@inertiajs/react';
import { Edit3, Trash2 } from 'lucide-react';
import CategoryBadge from '../../Components/CategoryBadge';
import CategorySelect from '../../Components/CategorySelect';
import { useLanguage } from '../../i18n/LanguageContext';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function TodayExpensesList({ expenses = [], todayTotal, categories = [], onAddNewCategory }) {
    const { t } = useLanguage();
    const defaultCat = categories?.[0]?.slug ?? (typeof categories?.[0] === 'string' ? categories[0] : 'other');

    const form = useForm();
    const editForm = useForm({ item_name: '', amount: '', category: defaultCat, note: '', expense_id: null });

    const startEdit = (expense) => {
        editForm.setData({
            item_name: expense.item_name,
            amount: expense.amount,
            category: expense.category ?? defaultCat,
            note: expense.note ?? '',
            expense_id: expense.id,
        });
    };

    const cancelEdit = () => {
        editForm.reset('item_name', 'amount', 'category', 'note', 'expense_id');
    };

    const submitEdit = (event) => {
        event.preventDefault();
        editForm.patch(`/expenses/${editForm.data.expense_id}`, {
            onSuccess: () => cancelEdit(),
        });
    };

    const deleteExpense = (expense) => {
        if (!confirm('Delete this expense? This cannot be undone.')) {
            return;
        }

        form.delete(`/expenses/${expense.id}`, {
            onSuccess: () => {
                if (editForm.data.expense_id === expense.id) {
                    cancelEdit();
                }
            },
        });
    };

    return (
        <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-xl space-y-6">
            <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-5 flex items-baseline justify-between">
                <div>
                    <h2 className="text-xl font-bold text-white">{t('todaysTotal')}</h2>
                    <p className="mt-1 text-xs text-slate-400">{t('spendingLoggedToday')}</p>
                </div>
                <p className="text-2xl sm:text-3xl font-extrabold text-mint">{money(todayTotal)}</p>
            </div>

            {/* Inline Edit Form */}
            {editForm.data.expense_id && (
                <form onSubmit={submitEdit} className="rounded-2xl border border-slate-700 bg-slate-950 p-5">
                    <div className="flex items-center justify-between">
                        <h3 className="text-lg font-bold text-white">Edit expense</h3>
                        <button type="button" onClick={cancelEdit} className="text-sm text-slate-400 hover:text-white">{t('cancel')}</button>
                    </div>
                    <div className="mt-4 space-y-4">
                        <input
                            type="text"
                            required
                            value={editForm.data.item_name}
                            onChange={e => editForm.setData('item_name', e.target.value)}
                            className="w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2 text-sm text-white"
                        />
                        <input
                            type="number"
                            step="0.01"
                            required
                            value={editForm.data.amount}
                            onChange={e => editForm.setData('amount', e.target.value)}
                            className="w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2 text-sm text-white"
                        />
                        <div>
                            <CategorySelect
                                value={editForm.data.category}
                                onChange={(newSlug) => editForm.setData('category', newSlug)}
                                categories={categories}
                                onAddNew={onAddNewCategory}
                            />
                        </div>
                    </div>
                    <div className="mt-4 flex gap-3">
                        <button disabled={editForm.processing} className="rounded-xl bg-mint px-4 py-2 text-xs font-bold text-ink hover:opacity-90">{t('saveChanges')}</button>
                        <button type="button" onClick={cancelEdit} className="rounded-xl border border-slate-600 px-4 py-2 text-xs text-slate-200">{t('cancel')}</button>
                    </div>
                </form>
            )}

            {/* Today Expenses Items List */}
            <div>
                <h3 className="text-sm font-bold text-slate-400 uppercase tracking-wider mb-3">{t('todaysPurchases')}</h3>
                {expenses.length === 0 ? (
                    <div className="rounded-xl border border-dashed border-slate-800 bg-slate-950/40 p-8 text-center text-sm text-slate-500">
                        {t('noPurchasesLogged')}
                    </div>
                ) : (
                    <div className="space-y-2.5">
                        {expenses.map(expense => (
                            <div
                                key={expense.id}
                                className="flex items-center justify-between rounded-xl border border-slate-800 bg-slate-900/60 p-4 transition-all hover:border-slate-700"
                            >
                                <div className="flex items-center gap-3">
                                    <CategoryBadge value={expense.category} categories={categories} />
                                    <div>
                                        <p className="font-bold text-white text-sm">{expense.item_name}</p>
                                        {expense.note && <p className="text-xs text-slate-400">{expense.note}</p>}
                                    </div>
                                </div>

                                <div className="flex items-center gap-4">
                                    <span className="font-extrabold text-white text-base">{money(expense.amount)}</span>
                                    <div className="flex items-center gap-1">
                                        <button
                                            type="button"
                                            onClick={() => startEdit(expense)}
                                            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-800 hover:text-white transition-colors"
                                            title="Edit"
                                        >
                                            <Edit3 className="h-4 w-4" />
                                        </button>
                                        <button
                                            type="button"
                                            onClick={() => deleteExpense(expense)}
                                            className="rounded-lg p-1.5 text-slate-400 hover:bg-coral/20 hover:text-coral transition-colors"
                                            title="Delete"
                                        >
                                            <Trash2 className="h-4 w-4" />
                                        </button>
                                    </div>
                                </div>
                            </div>
                        ))}
                    </div>
                )}
            </div>

            <div className="pt-2 flex justify-end">
                <Link href="/log" className="text-sm font-semibold text-mint hover:text-white transition-colors">
                    {t('viewFullLog')} →
                </Link>
            </div>
        </section>
    );
}
