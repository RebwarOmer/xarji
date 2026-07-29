import { Head, Link, router } from '@inertiajs/react';
import CategoryBadge from '../../Components/CategoryBadge';
import AppLayout from '../../Layouts/AppLayout';
import { useLanguage } from '../../i18n/LanguageContext';

const money = (value) => new Intl.NumberFormat('en-IQ', { style: 'currency', currency: 'IQD', maximumFractionDigits: 0 }).format(value);

export default function LogIndex({ entries, filters, categories = [], todayTotal }) {
    const { t } = useLanguage();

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

    return (
        <AppLayout title={t('log')}>
            <Head title={t('log')} />
            <section className="rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-xl">
                <form onSubmit={applyFilters} className="grid gap-4 md:grid-cols-4">
                    <label className="text-sm font-semibold text-slate-300">
                        {t('startDate')}
                        <input name="start" type="date" defaultValue={filters.start} className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint" />
                    </label>
                    <label className="text-sm font-semibold text-slate-300">
                        {t('endDate')}
                        <input name="end" type="date" defaultValue={filters.end} className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint" />
                    </label>
                    <label className="text-sm font-semibold text-slate-300">
                        {t('categoryType')}
                        <select name="category" defaultValue={filters.category} className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint">
                            <option value="">{t('allCategories')}</option>
                            {categories.map((category) => {
                                const slug = typeof category === 'string' ? category : category.slug;
                                const label = typeof category === 'string' ? (category === 'income' ? 'Income' : category) : category.name;
                                return <option key={slug} value={slug}>{label}</option>;
                            })}
                        </select>
                    </label>
                    <label className="text-sm font-semibold text-slate-300">
                        {t('search')}
                        <input name="search" type="text" defaultValue={filters.search} placeholder="Description..." className="mt-2 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-white outline-none focus:border-mint" />
                    </label>
                    <div className="md:col-span-4 flex flex-wrap gap-3 pt-1">
                        <button className="rounded-xl bg-mint px-5 py-2.5 font-bold text-ink text-xs hover:opacity-90 shadow-md transition-all">{t('applyFilters')}</button>
                        <Link href="/log" className="rounded-xl border border-slate-700 bg-slate-900 px-4 py-2.5 text-xs font-semibold text-slate-300 hover:bg-slate-800 transition-all">{t('clear')}</Link>
                    </div>
                </form>
            </section>

            <section className="mt-6 rounded-2xl border border-slate-800 bg-slate-950/70 p-6">
                <div className="rounded-2xl bg-[#111a2b] p-6 border border-slate-800 flex items-baseline justify-between">
                    <div>
                        <p className="text-sm font-semibold text-slate-400">{t('todaysTotal')}</p>
                        <p className="mt-1 text-2xl sm:text-3xl font-extrabold text-mint">{money(todayTotal)}</p>
                    </div>
                </div>
            </section>

            <section className="mt-6 overflow-hidden rounded-2xl border border-slate-800 bg-[#111a2b] shadow-xl">
                <div className="overflow-x-auto">
                    <table className="min-w-full text-left text-sm text-slate-300">
                        <thead className="bg-slate-950/70 text-slate-400 border-b border-slate-800">
                            <tr>
                                <th className="px-4 py-3.5 font-semibold">{t('date')}</th>
                                <th className="px-4 py-3.5 font-semibold">{t('entry')}</th>
                                <th className="px-4 py-3.5 font-semibold">{t('amount')}</th>
                                <th className="px-4 py-3.5 font-semibold">{t('category')}</th>
                                <th className="px-4 py-3.5 font-semibold">{t('note')}</th>
                            </tr>
                        </thead>
                        <tbody>
                            {entries.data.length ? entries.data.map((entry) => (
                                <tr key={`${entry.type}-${entry.id}`} className={`border-t border-slate-800/80 ${entry.type === 'income' ? 'bg-emerald-950/10' : 'bg-slate-950/20'}`}>
                                    <td className="px-4 py-3.5 whitespace-nowrap text-xs text-slate-400">{entry.date}</td>
                                    <td className="px-4 py-3.5 font-bold text-white">{entry.label}</td>
                                    <td className={`px-4 py-3.5 whitespace-nowrap font-extrabold ${entry.type === 'income' ? 'text-mint' : 'text-slate-100'}`}>
                                        {entry.type === 'income' ? '+' : '-'}{money(entry.amount)}
                                    </td>
                                    <td className="px-4 py-3.5">
                                        {entry.type === 'income' ? (
                                            <span className="inline-flex items-center rounded-full border border-emerald-500/30 bg-emerald-500/15 px-2.5 py-1 text-xs font-semibold text-emerald-400">
                                                Income
                                            </span>
                                        ) : (
                                            <CategoryBadge value={entry.category} categories={categories} />
                                        )}
                                    </td>
                                    <td className="px-4 py-3.5 text-xs text-slate-400">{entry.note || '—'}</td>
                                </tr>
                            )) : (
                                <tr>
                                    <td colSpan="5" className="px-4 py-12 text-center text-slate-400">{t('noEntriesFound')}</td>
                                </tr>
                            )}
                        </tbody>
                    </table>
                </div>

                {entries.links && entries.links.length > 3 && (
                    <div className="flex flex-wrap items-center justify-between gap-3 border-t border-slate-800 px-4 py-4 text-sm text-slate-400">
                        <div>{entries.from}–{entries.to} of {entries.total}</div>
                        <div className="flex flex-wrap gap-2">
                            {entries.links.map((link, index) => (
                                <Link
                                    key={`${link.label}-${index}`}
                                    href={link.url || '#'}
                                    preserveScroll
                                    className={`rounded-lg px-3 py-1.5 text-xs font-semibold ${link.active ? 'bg-mint text-ink font-bold' : 'bg-slate-900 text-slate-300 hover:bg-slate-800'} ${!link.url ? 'cursor-not-allowed opacity-50' : ''}`}
                                    dangerouslySetInnerHTML={{ __html: link.label }}
                                />
                            ))}
                        </div>
                    </div>
                )}
            </section>
        </AppLayout>
    );
}
