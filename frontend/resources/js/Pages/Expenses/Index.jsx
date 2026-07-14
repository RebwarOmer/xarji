import { Head, useForm } from '@inertiajs/react';
import AppLayout from '../../Layouts/AppLayout';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function ExpensesIndex({ expenses, todayTotal, today }) {
    const form = useForm({ item_name: '', quantity: 1, total_price: '', spent_on: today });
    const submit = (event) => { event.preventDefault(); form.post('/expenses', { onSuccess: () => form.reset('item_name', 'total_price') }); };
    return <AppLayout title="Today’s expenses"><Head title="Expenses" />
        <div className="grid gap-7 lg:grid-cols-[380px_1fr]">
            <form onSubmit={submit} className="rounded-2xl bg-ink p-6 text-white shadow-lg"><h2 className="text-xl font-semibold">Log a purchase</h2>
                {[['item_name', 'Item name', 'text'], ['quantity', 'Quantity', 'number'], ['total_price', 'Total price (IQD)', 'number']].map(([name, label, type]) => <label key={name} className="mt-5 block text-sm font-medium">{label}<input type={type} step={type === 'number' ? '0.01' : undefined} value={form.data[name]} onChange={e => form.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint" />{form.errors[name] && <span className="mt-1 block text-sm text-coral">{form.errors[name]}</span>}</label>)}
                <input type="hidden" value={form.data.spent_on} />
                <button disabled={form.processing} className="mt-6 w-full rounded-lg bg-mint px-4 py-3 font-semibold text-ink disabled:opacity-60">Add expense</button>
            </form>
            <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6"><div className="flex items-baseline justify-between"><h2 className="text-xl font-semibold text-white">Today</h2><p className="text-2xl font-bold text-mint">{money(todayTotal)}</p></div>
                <div className="mt-6 divide-y divide-slate-800">{expenses.length ? expenses.map(expense => <div key={expense.id} className="flex items-center justify-between py-4"><div><p className="font-medium text-slate-100">{expense.item_name}</p><p className="text-sm text-slate-400">Quantity: {expense.quantity}</p></div><p className="font-semibold text-slate-100">{money(expense.total_price)}</p></div>) : <p className="py-12 text-center text-slate-400">No purchases logged today.</p>}</div>
            </section>
        </div>
    </AppLayout>;
}
