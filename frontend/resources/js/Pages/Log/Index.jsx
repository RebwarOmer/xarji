import { Head, Link, router } from '@inertiajs/react';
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

const categoryLabel = (value) => categoryOptions.find(([key]) => key === value)?.[1] ?? value ?? 'Other';

const CategoryBadge = ({ value }) => {
    const match = categoryOptions.find(([key]) => key === value);
    const Icon = match?.[2] ?? CircleHelp;

    return <span className="inline-flex items-center gap-2 rounded-full bg-slate-800 px-2.5 py-1 text-slate-200"><Icon className="size-4" />{categoryLabel(value)}</span>;
};

export default function LogIndex({ expenses, filters, categories, currentBalance, todayTotal }) {
    const applyFilters = (event) => {
        event.preventDefault();
        const formData = new FormData(event.currentTarget);
        const params = new URLSearchParams();
        for (const [key, value] of formData.entries()) {
            if (value) {
                params.set(key, value.toString());
            }
        }
        router.get(`/log?${params.toString()}`);
    };

    return <AppLayout title="Money log"><Head title="Money log" />
        <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6">
            <form onSubmit={applyFilters} className="grid gap-4 md:grid-cols-4">
                <label className="text-sm text-slate-300">Start<input name="start" type="date" defaultValue={filters.start} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                <label className="text-sm text-slate-300">End<input name="end" type="date" defaultValue={filters.end} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                <label className="text-sm text-slate-300">Type<select name="category" defaultValue={filters.category} className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white"><option value="">All</option>{categories.map((category) => <option key={category} value={category}>{category === 'income' ? 'Income' : categoryLabel(category)}</option>)}</select></label>
                <label className="text-sm text-slate-300">Search<input name="search" type="text" defaultValue={filters.search} placeholder="Description" className="mt-2 w-full rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-white" /></label>
                <div className="md:col-span-4 flex flex-wrap gap-3">
                    <button className="rounded-lg bg-mint px-4 py-2 font-semibold text-ink">Apply filters</button>
                    <Link href="/log" className="rounded-lg border border-slate-700 px-4 py-2 text-sm text-slate-300">Clear</Link>
                </div>
            </form>
        </section>

        <section className="mt-6 grid gap-4 md:grid-cols-2">
            <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-6">
                <p className="text-sm text-slate-400">Current balance</p>
                <p className="mt-2 text-3xl font-semibold text-mint">{money(currentBalance)}</p>
                <p className="mt-2 text-sm text-slate-400">Income minus expenses across your entries.</p>
            </div>
            <div className="rounded-2xl border border-slate-800 bg-slate-950/70 p-6">
                <p className="text-sm text-slate-400">Today</p>
                <p className="mt-2 text-3xl font-semibold text-slate-100">{money(todayTotal)}</p>
                <p className="mt-2 text-sm text-slate-400">Spending logged today.</p>
            </div>
        </section>

        <section className="mt-6 overflow-hidden rounded-2xl border border-slate-800 bg-[#111a2b]">
            <div className="overflow-x-auto">
                <table className="min-w-full text-left text-sm text-slate-300">
                    <thead className="bg-slate-950/70 text-slate-400">
                        <tr>
                            <th className="px-4 py-3">Date</th>
                            <th className="px-4 py-3">Entry</th>
                            <th className="px-4 py-3">Amount</th>
                            <th className="px-4 py-3">Type</th>
                            <th className="px-4 py-3">Note</th>
                        </tr>
                    </thead>
                    <tbody>
                        {expenses.data.length ? expenses.data.map((entry) => <tr key={`${entry.type}-${entry.id}`} className={`border-t border-slate-800 ${entry.type === 'income' ? 'bg-emerald-950/20' : 'bg-slate-950/20'}`}>
                            <td className="px-4 py-3 whitespace-nowrap">{entry.date}</td>
                            <td className="px-4 py-3 font-medium text-white">{entry.label}</td>
                            <td className={`px-4 py-3 whitespace-nowrap font-semibold ${entry.type === 'income' ? 'text-mint' : 'text-slate-100'}`}>{entry.type === 'income' ? '+' : '-'}{money(entry.amount)}</td>
                            <td className="px-4 py-3">{entry.type === 'income' ? <span className="inline-flex items-center rounded-full border border-emerald-700 px-2.5 py-1 text-xs font-medium text-emerald-400">Income</span> : <CategoryBadge value={entry.category} />}</td>
                            <td className="px-4 py-3 text-slate-400">{entry.note || '—'}</td>
                        </tr>) : <tr><td colSpan="5" className="px-4 py-12 text-center text-slate-400">No matching entries.</td></tr>}
                    </tbody>
                </table>
            </div>
            {expenses.links && expenses.links.length > 3 && <div className="flex flex-wrap items-center justify-between gap-3 border-t border-slate-800 px-4 py-4 text-sm text-slate-400">
                <div>{expenses.from}–{expenses.to} of {expenses.total}</div>
                <div className="flex flex-wrap gap-2">
                    {expenses.links.map((link, index) => <Link key={`${link.label}-${index}`} href={link.url || '#'} preserveScroll className={`rounded-lg px-3 py-2 ${link.active ? 'bg-mint text-ink' : 'bg-slate-900 text-slate-300'} ${!link.url ? 'cursor-not-allowed opacity-50' : ''}`} dangerouslySetInnerHTML={{ __html: link.label }} />)}
                </div>
            </div>}
        </section>
    </AppLayout>;
}
