import { Head, Link, useForm } from '@inertiajs/react';
import { BookOpen, BriefcaseBusiness, Car, CircleHelp, Gift, HeartPulse, Home, Music4, Plane, Receipt, ShoppingBag, Utensils } from 'lucide-react';
import AppLayout from '../../Layouts/AppLayout';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

const categoryOptions = [
    ['food_drinks', 'Food & Drinks', Utensils],
    ['transportation', 'Transportation', Car],
    ['housing', 'Housing', Home],
    ['bills_utilities', 'Bills & Utilities', Receipt],
    ['entertainment', 'Entertainment', Music4],
    ['shopping', 'Shopping', ShoppingBag],
    ['health', 'Health', HeartPulse],
    ['education', 'Education', BookOpen],
    ['travel', 'Travel', Plane],
    ['work', 'Work', BriefcaseBusiness],
    ['gifts', 'Gifts', Gift],
    ['other', 'Other', CircleHelp],
];

const CategoryBadge = ({ value, className = '' }) => {
    const match = categoryOptions.find(([key]) => key === value);
    const Icon = match?.[2] ?? CircleHelp;

    return <span className={`inline-flex items-center gap-2 rounded-full bg-slate-800 px-2.5 py-1 text-slate-200 ${className}`}><Icon className="size-4" />{match?.[1] ?? 'Other'}</span>;
};

export default function ExpensesIndex({ expenses, todayTotal, today, categories }) {
    const form = useForm({ item_name: '', amount: '', category: categories?.[0] ?? 'other', note: '', spent_on: today });
    const editForm = useForm({ item_name: '', amount: '', category: categories?.[0] ?? 'other', note: '', expense_id: null });

    const submit = (event) => {
        event.preventDefault();
        form.post('/expenses', {
            onSuccess: () => form.reset('item_name', 'amount', 'category', 'note', 'spent_on'),
        });
    };

    const startEdit = (expense) => {
        editForm.setData({
            item_name: expense.item_name,
            amount: expense.amount,
            category: expense.category ?? (categories?.[0] ?? 'other'),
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

    return <AppLayout title="Today’s expenses"><Head title="Expenses" />
        <div className="grid gap-7 lg:grid-cols-[380px_1fr]">
            <form onSubmit={submit} className="rounded-2xl bg-ink p-6 text-white shadow-lg"><h2 className="text-xl font-semibold">Log a purchase</h2>
                {[['item_name', 'Item name', 'text'], ['amount', 'Amount (IQD)', 'number'], ['category', 'Category', 'select'], ['note', 'Note', 'text']].map(([name, label, type]) => <label key={name} className="mt-5 block text-sm font-medium">{label}{type === 'select' ? <select value={form.data[name]} onChange={e => form.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint">{(categories ?? []).map((category) => <option key={category} value={category}>{categoryOptions.find(([key]) => key === category)?.[1] ?? category}</option>)}</select> : <input type={type} step={type === 'number' ? '0.01' : undefined} value={form.data[name]} onChange={e => form.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint" />}{form.errors[name] && <span className="mt-1 block text-sm text-coral">{form.errors[name]}</span>}</label>)}
                <input type="hidden" value={form.data.spent_on} />
                <button disabled={form.processing} className="mt-6 w-full rounded-lg bg-mint px-4 py-3 font-semibold text-ink disabled:opacity-60">Add expense</button>
            </form>

            <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6">
                <div className="flex items-baseline justify-between"><h2 className="text-xl font-semibold text-white">Today</h2><p className="text-2xl font-bold text-mint">{money(todayTotal)}</p></div>
                {editForm.data.expense_id && <form onSubmit={submitEdit} className="mt-6 rounded-2xl border border-slate-700 bg-slate-950 p-5">
                    <div className="flex items-center justify-between"><h3 className="text-lg font-semibold text-white">Edit expense</h3><button type="button" onClick={cancelEdit} className="text-sm text-slate-400 hover:text-white">Cancel</button></div>
                    {[['item_name', 'Item name', 'text'], ['amount', 'Amount (IQD)', 'number'], ['category', 'Category', 'select'], ['note', 'Note', 'text']].map(([name, label, type]) => <label key={name} className="mt-5 block text-sm font-medium">{label}{type === 'select' ? <select value={editForm.data[name]} onChange={e => editForm.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint">{(categories ?? []).map((category) => <option key={category} value={category}>{categoryOptions.find(([key]) => key === category)?.[1] ?? category}</option>)}</select> : <input type={type} step={type === 'number' ? '0.01' : undefined} value={editForm.data[name]} onChange={e => editForm.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint" />}{editForm.errors[name] && <span className="mt-1 block text-sm text-coral">{editForm.errors[name]}</span>}</label>) }
                    <div className="mt-6 flex gap-3"><button disabled={editForm.processing} className="rounded-lg bg-mint px-4 py-3 font-semibold text-ink disabled:opacity-60">Save changes</button><button type="button" onClick={cancelEdit} className="rounded-lg border border-slate-600 px-4 py-3 text-sm text-slate-200 hover:border-mint">Cancel</button></div>
                </form>}
                <div className="mt-6 flex justify-end"><Link href="/log" className="text-sm font-medium text-mint hover:text-white">View full log</Link></div>
                <div className="mt-4 divide-y divide-slate-800">{expenses.length ? expenses.map(expense => <div key={expense.id} className="flex flex-col gap-4 py-4 sm:flex-row sm:items-center sm:justify-between"><div><p className="font-medium text-slate-100">{expense.item_name}</p><div className="mt-2 flex flex-wrap items-center gap-2 text-sm text-slate-400"><CategoryBadge value={expense.category} className="text-xs" />{expense.note && <span>{expense.note}</span>}</div></div><div className="flex flex-wrap items-center gap-3 sm:gap-2"><p className="font-semibold text-slate-100">{money(expense.amount)}</p><button type="button" onClick={() => startEdit(expense)} className="rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-sm text-slate-200 hover:border-mint">Edit</button><button type="button" onClick={() => deleteExpense(expense)} className="rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-sm text-coral hover:border-red-400">Delete</button></div></div>) : <p className="py-12 text-center text-slate-400">No purchases logged today.</p>}</div>
            </section>
        </div>
    </AppLayout>;
}
