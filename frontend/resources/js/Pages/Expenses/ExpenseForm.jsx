import { useForm } from '@inertiajs/react';
import CategorySelect from '../../Components/CategorySelect';
import { useLanguage } from '../../i18n/LanguageContext';

export default function ExpenseForm({ categories = [], today, onAddNewCategory }) {
    const { t } = useLanguage();
    const defaultCat = categories?.[0]?.slug ?? (typeof categories?.[0] === 'string' ? categories[0] : 'other');

    const form = useForm({
        item_name: '',
        amount: '',
        category: defaultCat,
        note: '',
        spent_on: today,
        subtract_from_income: true,
    });

    const submit = (event) => {
        event.preventDefault();
        form.post('/expenses', {
            onSuccess: () => form.reset('item_name', 'amount', 'category', 'note', 'spent_on', 'subtract_from_income'),
        });
    };

    return (
        <form onSubmit={submit} className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6 text-white shadow-xl">
            <h2 className="text-xl font-bold">{t('logPurchase')}</h2>

            {/* Item Name */}
            <div className="mt-5">
                <label className="block text-sm font-semibold text-slate-300">{t('itemName')}</label>
                <input
                    type="text"
                    required
                    value={form.data.item_name}
                    onChange={e => form.setData('item_name', e.target.value)}
                    className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint"
                    placeholder="e.g. Groceries or Coffee"
                />
                {form.errors.item_name && <span className="mt-1 block text-sm text-coral">{form.errors.item_name}</span>}
            </div>

            {/* Amount */}
            <div className="mt-5">
                <label className="block text-sm font-semibold text-slate-300">{t('amountIqd')}</label>
                <input
                    type="number"
                    step="0.01"
                    required
                    value={form.data.amount}
                    onChange={e => form.setData('amount', e.target.value)}
                    className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint"
                    placeholder="0"
                />
                {form.errors.amount && <span className="mt-1 block text-sm text-coral">{form.errors.amount}</span>}
            </div>

            {/* Category */}
            <div className="mt-5">
                <label className="block text-sm font-semibold text-slate-300">{t('category')}</label>
                <CategorySelect
                    value={form.data.category}
                    onChange={(newSlug) => form.setData('category', newSlug)}
                    categories={categories}
                    onAddNew={onAddNewCategory}
                />
                {form.errors.category && <span className="mt-1 block text-sm text-coral">{form.errors.category}</span>}
            </div>

            {/* Note */}
            <div className="mt-5">
                <label className="block text-sm font-semibold text-slate-300">{t('noteOptional')}</label>
                <input
                    type="text"
                    value={form.data.note}
                    onChange={e => form.setData('note', e.target.value)}
                    className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint"
                    placeholder="Details..."
                />
                {form.errors.note && <span className="mt-1 block text-sm text-coral">{form.errors.note}</span>}
            </div>

            {/* Subtract from Income Option */}
            <label className="mt-5 flex items-center gap-3 cursor-pointer select-none">
                <input
                    type="checkbox"
                    checked={form.data.subtract_from_income}
                    onChange={e => form.setData('subtract_from_income', e.target.checked)}
                    className="h-4 w-4 rounded border-slate-700 bg-slate-900 text-mint accent-mint focus:ring-mint"
                />
                <span className="text-sm font-semibold text-slate-300">
                    {t('subtractFromIncome')}
                </span>
            </label>

            <input type="hidden" value={form.data.spent_on} />
            <button disabled={form.processing} className="mt-6 w-full rounded-xl bg-mint px-4 py-3 font-semibold text-ink hover:opacity-90 disabled:opacity-60 transition-all shadow-md">
                {t('addExpense')}
            </button>
        </form>
    );
}
