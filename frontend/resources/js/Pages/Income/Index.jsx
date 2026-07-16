import { Head, useForm } from '@inertiajs/react';
import AppLayout from '../../Layouts/AppLayout';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function IncomeIndex({ incomes, totalIncome, todayTotal, today }) {
    const form = useForm({ source: '', amount: '', received_on: today, note: '' });

    const submit = (event) => {
        event.preventDefault();
        form.post('/income', {
            onSuccess: () => form.reset('source', 'amount', 'received_on', 'note'),
        });
    };

    return <AppLayout title="Income"><Head title="Income" />
        <div className="grid gap-7 lg:grid-cols-[380px_1fr]">
            <form onSubmit={submit} className="rounded-2xl bg-ink p-6 text-white shadow-lg">
                <h2 className="text-xl font-semibold">Add income</h2>
                {[['source', 'Source', 'text'], ['amount', 'Amount (IQD)', 'number'], ['received_on', 'Date', 'date'], ['note', 'Note', 'text']].map(([name, label, type]) => <label key={name} className="mt-5 block text-sm font-medium">
                    {label}
                    <input type={type} step={type === 'number' ? '0.01' : undefined} value={form.data[name]} onChange={e => form.setData(name, e.target.value)} className="mt-2 w-full rounded-lg border border-slate-600 bg-slate-800 px-3 py-2 text-white outline-none focus:border-mint" />
                    {form.errors[name] && <span className="mt-1 block text-sm text-coral">{form.errors[name]}</span>}
                </label>) }
                <button disabled={form.processing} className="mt-6 w-full rounded-lg bg-mint px-4 py-3 font-semibold text-ink disabled:opacity-60">Add income</button>
            </form>

            <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6">
                <div className="grid gap-4 md:grid-cols-2">
                    <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-5">
                        <p className="text-sm text-slate-400">Total income</p>
                        <p className="mt-2 text-3xl font-semibold text-mint">{money(totalIncome)}</p>
                        <p className="mt-2 text-sm text-slate-400">All recorded income entries.</p>
                    </div>
                    <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-5">
                        <p className="text-sm text-slate-400">Today</p>
                        <p className="mt-2 text-3xl font-semibold text-slate-100">{money(todayTotal)}</p>
                        <p className="mt-2 text-sm text-slate-400">Income received today.</p>
                    </div>
                </div>
                <div className="mt-6 overflow-hidden rounded-2xl border border-slate-800 bg-slate-950/70">
                    <div className="overflow-x-auto">
                        <table className="min-w-full text-left text-sm text-slate-300">
                            <thead className="bg-slate-900/80 text-slate-400">
                                <tr>
                                    <th className="px-4 py-3">Date</th>
                                    <th className="px-4 py-3">Source</th>
                                    <th className="px-4 py-3">Amount</th>
                                    <th className="px-4 py-3">Note</th>
                                </tr>
                            </thead>
                            <tbody>
                                {incomes.length ? incomes.map((income) => <tr key={income.id} className="border-t border-slate-800">
                                    <td className="px-4 py-3 whitespace-nowrap">{income.received_on}</td>
                                    <td className="px-4 py-3 font-medium text-white">{income.source}</td>
                                    <td className="px-4 py-3 whitespace-nowrap font-semibold text-mint">+{money(income.amount)}</td>
                                    <td className="px-4 py-3 text-slate-400">{income.note || '—'}</td>
                                </tr>) : <tr><td colSpan="4" className="px-4 py-12 text-center text-slate-400">No income recorded yet.</td></tr>}
                            </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </div>
    </AppLayout>;
}
