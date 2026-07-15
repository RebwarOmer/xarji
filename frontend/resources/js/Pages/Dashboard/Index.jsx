import { Head, Link } from '@inertiajs/react';
import { BookOpen, BriefcaseBusiness, Car, CircleHelp, Gift, HeartPulse, Home, Music4, Plane, Receipt, ShoppingBag, Utensils } from 'lucide-react';
import AppLayout from '../../Layouts/AppLayout';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

const categoryIcons = {
    food_drinks: Utensils,
    transportation: Car,
    housing: Home,
    bills_utilities: Receipt,
    entertainment: Music4,
    shopping: ShoppingBag,
    health: HeartPulse,
    education: BookOpen,
    travel: Plane,
    work: BriefcaseBusiness,
    gifts: Gift,
    other: CircleHelp,
};

const CategoryBadge = ({ value }) => {
    const Icon = categoryIcons[value] ?? CircleHelp;
    return <span className="inline-flex items-center gap-2 rounded-full bg-slate-800 px-2.5 py-1 text-sm text-slate-200"><Icon className="size-4" />{value}</span>;
};

function SpendingBars({ bars }) {
    return <svg viewBox="0 0 300 190" className="mt-5 w-full" role="img" aria-label="Daily spending bar chart">
        <line x1="12" y1="160" x2="288" y2="160" stroke="#334155" />
        {bars.map(bar => <g key={bar.label}><rect x={bar.x} y={160 - bar.height} width={bar.width} height={bar.height} rx="3" fill="#b8f4d2"><title>{`${bar.label}: ${money(bar.amount)}`}</title></rect><text x={bar.x + bar.width / 2} y="178" textAnchor="middle" fontSize="7" fill="#64748b">{bar.label}</text></g>)}
    </svg>;
}

function SpendingDonut({ slices, total }) {
    if (!slices.length) return <p className="py-16 text-center text-sm text-slate-500">No spending in this range.</p>;
    return <div className="mt-5 grid items-center gap-5 sm:grid-cols-[150px_1fr]"><svg viewBox="0 0 120 120" className="mx-auto w-36" role="img" aria-label="Spending by item donut chart">
        {slices.map(slice => <path key={slice.label} d={slice.path} fill={slice.color}><title>{`${slice.label}: ${money(slice.total)} (${slice.percent}%)`}</title></path>)}
        <circle cx="60" cy="60" r="27" fill="#111a2b" /><text x="60" y="56" textAnchor="middle" fontSize="9" fill="#94a3b8">Total</text><text x="60" y="69" textAnchor="middle" fontSize="10" fontWeight="700" fill="#ffffff">{money(total)}</text>
    </svg><div className="space-y-3">{slices.map(slice => <div key={slice.label} className="flex items-center justify-between gap-3 text-sm"><span className="flex items-center gap-2"><i className="size-3 rounded-full" style={{ background: slice.color }} />{slice.label}</span><span className="font-semibold">{slice.percent}%</span></div>)}</div></div>;
}

export default function Dashboard({ range, start, end, summary, bars, topItems, donutSlices, categoryBreakdown, insights }) {
    const periodLink = (next) => next === 'custom' ? `/dashboard?range=custom&start=${start}&end=${end}` : `/dashboard?range=${next}`;
    return <AppLayout title="Dashboard"><Head title="Dashboard" />
        <section className="flex flex-wrap gap-2">{[['week', 'This week'], ['month', 'This month'], ['custom', 'Custom range']].map(([key, label]) => <Link key={key} href={periodLink(key)} className={`rounded-full px-4 py-2 text-sm font-medium ${range === key ? 'bg-mint text-ink' : 'bg-[#111a2b] text-slate-300 ring-1 ring-slate-800'}`}>{label}</Link>)}</section>
        {range === 'custom' && <form className="mt-4 flex flex-wrap items-end gap-3 text-slate-300" action="/dashboard"><input type="hidden" name="range" value="custom" /><label className="text-sm">From<input className="ml-2 rounded-lg border border-slate-700 bg-slate-900 px-2 py-1" type="date" name="start" defaultValue={start} /></label><label className="text-sm">To<input className="ml-2 rounded-lg border border-slate-700 bg-slate-900 px-2 py-1" type="date" name="end" defaultValue={end} /></label><button className="rounded-lg bg-mint px-3 py-1.5 text-sm font-semibold text-ink">Apply</button></form>}
        <div className="mt-7 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">{[['Spent', money(summary.total)], ['Purchases', summary.count], ['Daily average', money(summary.daily_average)], ['Active days', summary.active_days]].map(([label, value]) => <article key={label} className="rounded-2xl bg-[#111a2b] p-5 ring-1 ring-slate-800"><p className="text-sm text-slate-400">{label}</p><p className="mt-2 text-2xl font-bold text-white">{value}</p></article>)}</div>
        <div className="mt-7 grid gap-7 lg:grid-cols-[1.6fr_1fr]"><section className="rounded-2xl bg-[#111a2b] p-6 ring-1 ring-slate-800"><h2 className="font-semibold text-white">Daily spending</h2><p className="mt-1 text-sm text-slate-400">{start} to {end}</p><SpendingBars bars={bars} /></section><section className="rounded-2xl bg-[#111a2b] p-6 ring-1 ring-slate-800"><h2 className="font-semibold text-white">Where your IQD went</h2><p className="mt-1 text-sm text-slate-400">Breakdown by item</p><SpendingDonut slices={donutSlices} total={summary.total} /></section></div>
        <div className="mt-7 grid gap-7 lg:grid-cols-2"><section className="rounded-2xl bg-[#111a2b] p-6 ring-1 ring-slate-800"><h2 className="font-semibold text-white">Top items</h2><div className="mt-4 space-y-4">{topItems.length ? topItems.map(item => <div key={item.name} className="flex justify-between gap-4"><div><p className="font-medium text-slate-100">{item.name}</p><p className="text-sm text-slate-400">{item.count} purchases</p></div><p className="font-semibold text-white">{money(item.total)}</p></div>) : <p className="text-sm text-slate-400">No spending in this range.</p>}</div></section><section className="rounded-2xl bg-[#17233a] p-6 text-white ring-1 ring-slate-700"><h2 className="font-semibold">Spending insights</h2><div className="mt-5 space-y-5">{insights.largest_purchase && <div><p className="text-sm text-slate-300">Largest purchase</p><p className="mt-1 text-lg font-semibold">{insights.largest_purchase.item} · {money(insights.largest_purchase.amount)}</p><p className="text-sm text-slate-300">{insights.largest_purchase.date}</p></div>}{insights.most_frequent && <div><p className="text-sm text-slate-300">Most frequent item</p><p className="mt-1 text-lg font-semibold">{insights.most_frequent.item}</p><p className="text-sm text-slate-300">Bought {insights.most_frequent.count} times</p></div>}{!insights.largest_purchase && <p className="text-sm text-slate-300">Add expenses to unlock insights for this range.</p>}</div></section></div>
        <section className="mt-7 rounded-2xl bg-[#111a2b] p-6 ring-1 ring-slate-800"><h2 className="font-semibold text-white">Category breakdown</h2><div className="mt-4 flex flex-wrap gap-3">{categoryBreakdown.length ? categoryBreakdown.map((item) => <div key={item.name} className="flex items-center gap-2 rounded-full border border-slate-700 bg-slate-900 px-3 py-2"><CategoryBadge value={item.name} /><span className="text-sm text-slate-300">{money(item.total)}</span></div>) : <p className="text-sm text-slate-400">No category data in this range.</p>}</div></section>
    </AppLayout>;
}
