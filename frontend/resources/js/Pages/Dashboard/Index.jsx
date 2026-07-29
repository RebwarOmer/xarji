import { Head, Link } from '@inertiajs/react';
import {
    BookOpen, BriefcaseBusiness, Car, CircleHelp, Gift, HeartPulse, Home,
    Music4, Plane, Receipt, ShoppingBag, Utensils
} from 'lucide-react';
import AppLayout from '../../Layouts/AppLayout';
import { useLanguage } from '../../i18n/LanguageContext';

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
    return (
        <span className="inline-flex items-center gap-1.5 rounded-full bg-slate-800/90 border border-slate-700/60 px-2.5 py-1 text-xs font-medium text-slate-200">
            <Icon className="h-3.5 w-3.5 text-mint" />
            <span>{value}</span>
        </span>
    );
};

function SpendingBars({ bars }) {
    const total = bars.length;
    // Step size to prevent overlapping dates on month/custom views
    const step = total > 14 ? Math.ceil(total / 6) : (total > 8 ? 2 : 1);

    return (
        <svg viewBox="0 0 300 190" className="mt-5 w-full overflow-visible" role="img" aria-label="Daily spending bar chart">
            <line x1="12" y1="160" x2="288" y2="160" stroke="#334155" />
            {bars.map((bar, index) => {
                const showLabel = index === 0 || index === total - 1 || index % step === 0;

                return (
                    <g key={`${bar.label}-${index}`}>
                        <rect
                            x={bar.x}
                            y={160 - bar.height}
                            width={bar.width}
                            height={bar.height}
                            rx="3"
                            fill="#b8f4d2"
                            className="hover:opacity-80 transition-opacity cursor-pointer"
                        >
                            <title>{`${bar.label}: ${money(bar.amount)}`}</title>
                        </rect>
                        {showLabel && (
                            <text
                                x={bar.x + bar.width / 2}
                                y="178"
                                textAnchor="middle"
                                fontSize="7"
                                fontWeight="600"
                                fill="#94a3b8"
                            >
                                {bar.label}
                            </text>
                        )}
                    </g>
                );
            })}
        </svg>
    );
}

function SpendingDonut({ slices, total }) {
    if (!slices.length) return <p className="py-16 text-center text-sm text-slate-500">No spending in this range.</p>;
    return (
        <div className="mt-5 grid items-center gap-5 sm:grid-cols-[150px_1fr]">
            <svg viewBox="0 0 120 120" className="mx-auto w-36" role="img" aria-label="Spending by item donut chart">
                {slices.map(slice => (
                    <path key={slice.label} d={slice.path} fill={slice.color}>
                        <title>{`${slice.label}: ${money(slice.total)} (${slice.percent}%)`}</title>
                    </path>
                ))}
                <circle cx="60" cy="60" r="27" fill="#111a2b" />
                <text x="60" y="56" textAnchor="middle" fontSize="9" fill="#94a3b8">Total</text>
                <text x="60" y="69" textAnchor="middle" fontSize="10" fontWeight="700" fill="#ffffff">{money(total)}</text>
            </svg>
            <div className="space-y-3">
                {slices.map(slice => (
                    <div key={slice.label} className="flex items-center justify-between gap-3 text-sm">
                        <span className="flex items-center gap-2">
                            <i className="h-3 w-3 rounded-full" style={{ background: slice.color }} />
                            <span>{slice.label}</span>
                        </span>
                        <span className="font-semibold text-white">{slice.percent}%</span>
                    </div>
                ))}
            </div>
        </div>
    );
}

export default function Dashboard({ range, start, end, summary, bars, topItems, donutSlices, categoryBreakdown, insights }) {
    const { t } = useLanguage();
    const periodLink = (next) => next === 'custom' ? `/dashboard?range=custom&start=${start}&end=${end}` : `/dashboard?range=${next}`;

    return (
        <AppLayout title={t('dashboard')}>
            <Head title={t('dashboard')} />
            <section className="flex flex-wrap gap-2">
                {[
                    ['week', 'This week'],
                    ['month', 'This month'],
                    ['custom', 'Custom range']
                ].map(([key, label]) => (
                    <Link
                        key={key}
                        href={periodLink(key)}
                        className={`rounded-full px-4 py-2 text-sm font-semibold transition-all ${
                            range === key
                                ? 'bg-mint text-ink font-bold shadow-md'
                                : 'bg-[#111a2b] text-slate-300 border border-slate-800 hover:border-slate-700'
                        }`}
                    >
                        {label}
                    </Link>
                ))}
            </section>

            {range === 'custom' && (
                <form className="mt-4 flex flex-wrap items-end gap-3 text-slate-300" action="/dashboard">
                    <input type="hidden" name="range" value="custom" />
                    <label className="text-sm font-semibold">
                        From
                        <input className="ml-2 rounded-xl border border-slate-700 bg-slate-900 px-3 py-1.5 text-white outline-none focus:border-mint" type="date" name="start" defaultValue={start} />
                    </label>
                    <label className="text-sm font-semibold">
                        To
                        <input className="ml-2 rounded-xl border border-slate-700 bg-slate-900 px-3 py-1.5 text-white outline-none focus:border-mint" type="date" name="end" defaultValue={end} />
                    </label>
                    <button className="rounded-xl bg-mint px-4 py-1.5 text-sm font-bold text-ink hover:opacity-90 shadow-md transition-all">
                        {t('applyFilters')}
                    </button>
                </form>
            )}

            <div className="mt-7 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
                {[
                    ['Spent', money(summary.total)],
                    ['Purchases', summary.count],
                    ['Daily average', money(summary.daily_average)],
                    ['Active days', summary.active_days]
                ].map(([label, value]) => (
                    <article key={label} className="rounded-2xl bg-[#111a2b] p-5 border border-slate-800 shadow-xl">
                        <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">{label}</p>
                        <p className="mt-2 text-2xl sm:text-3xl font-extrabold text-white">{value}</p>
                    </article>
                ))}
            </div>

            <div className="mt-7 grid gap-7 lg:grid-cols-[1.6fr_1fr]">
                <section className="rounded-2xl bg-[#111a2b] p-6 border border-slate-800 shadow-xl">
                    <h2 className="font-bold text-white text-lg">Daily spending</h2>
                    <p className="mt-1 text-xs text-slate-400">{start} to {end}</p>
                    <SpendingBars bars={bars} />
                </section>
                <section className="rounded-2xl bg-[#111a2b] p-6 border border-slate-800 shadow-xl">
                    <h2 className="font-bold text-white text-lg">Where your IQD went</h2>
                    <p className="mt-1 text-xs text-slate-400">Breakdown by item</p>
                    <SpendingDonut slices={donutSlices} total={summary.total} />
                </section>
            </div>

            <div className="mt-7 grid gap-7 lg:grid-cols-2">
                <section className="rounded-2xl bg-[#111a2b] p-6 border border-slate-800 shadow-xl">
                    <h2 className="font-bold text-white text-lg">Top items</h2>
                    <div className="mt-4 space-y-4">
                        {topItems.length ? topItems.map(item => (
                            <div key={item.name} className="flex justify-between gap-4 border-b border-slate-800/60 pb-3">
                                <div>
                                    <p className="font-bold text-slate-100">{item.name}</p>
                                    <p className="text-xs text-slate-400">{item.count} purchases</p>
                                </div>
                                <p className="font-extrabold text-mint">{money(item.total)}</p>
                            </div>
                        )) : (
                            <p className="text-xs text-slate-400">No spending in this range.</p>
                        )}
                    </div>
                </section>
                <section className="rounded-2xl bg-[#111a2b] p-6 border border-slate-800 shadow-xl">
                    <h2 className="font-bold text-white text-lg">Spending insights</h2>
                    <div className="mt-5 space-y-5">
                        {insights.largest_purchase && (
                            <div>
                                <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Largest purchase</p>
                                <p className="mt-1 text-lg font-bold text-white">{insights.largest_purchase.item} · {money(insights.largest_purchase.amount)}</p>
                                <p className="text-xs text-slate-400">{insights.largest_purchase.date}</p>
                            </div>
                        )}
                        {insights.most_frequent && (
                            <div>
                                <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">Most frequent item</p>
                                <p className="mt-1 text-lg font-bold text-white">{insights.most_frequent.item}</p>
                                <p className="text-xs text-slate-400">Bought {insights.most_frequent.count} times</p>
                            </div>
                        )}
                        {!insights.largest_purchase && (
                            <p className="text-xs text-slate-400">Add expenses to unlock insights for this range.</p>
                        )}
                    </div>
                </section>
            </div>

            <section className="mt-7 rounded-2xl bg-[#111a2b] p-6 border border-slate-800 shadow-xl">
                <h2 className="font-bold text-white text-lg">Category breakdown</h2>
                <div className="mt-4 flex flex-wrap gap-3">
                    {categoryBreakdown.length ? categoryBreakdown.map((item) => (
                        <div key={item.name} className="flex items-center gap-2 rounded-full border border-slate-700 bg-slate-900 px-3 py-2">
                            <CategoryBadge value={item.name} />
                            <span className="text-xs font-bold text-slate-200">{money(item.total)}</span>
                        </div>
                    )) : (
                        <p className="text-xs text-slate-400">No category data in this range.</p>
                    )}
                </div>
            </section>
        </AppLayout>
    );
}
