import { Link, usePage } from '@inertiajs/react';
import { HandCoins, History, LayoutDashboard, Receipt, Settings, TrendingUp } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext';

import logo from '../../images/logo.png';

export default function AppLayout({ title, children }) {
    const { auth, flash } = usePage().props;
    const currentPath = usePage().url;
    const { t } = useLanguage();

    const navItems = [
        { key: 'dashboard', label: t('dashboard'), href: '/dashboard', icon: LayoutDashboard },
        { key: 'expenses', label: t('expenses'), href: '/expenses', icon: Receipt },
        { key: 'log', label: t('log'), href: '/log', icon: History },
        { key: 'income', label: t('income'), href: '/income', icon: TrendingUp },
        { key: 'qarz', label: t('qarz'), href: '/qarz', icon: HandCoins },
        { key: 'settings', label: t('settings'), href: '/settings', icon: Settings },
    ];

    return (
        <div className="min-h-screen bg-[#0d1321] text-slate-100 pb-20 lg:pb-24">
            {/* Minimal Header with App Logo, Name and User Name */}
            <header className="sticky top-0 z-40 border-b border-slate-800/80 bg-[#111a2b]/90 backdrop-blur-md px-6 py-4">
                <div className="mx-auto flex max-w-6xl items-center justify-between">
                    <Link href="/dashboard" className="flex items-center gap-2.5 group">
                        <img src={logo} alt="Xarji Logo" className="h-8 w-8 object-contain drop-shadow-[0_0_15px_rgba(184,244,210,0.3)] transition-transform group-hover:scale-105" />
                        <span className="text-xl font-extrabold tracking-wider text-white uppercase">Xarji</span>
                    </Link>
                    <div className="flex items-center gap-3">
                        <span className="text-xs font-semibold text-slate-300 bg-slate-800/80 px-3 py-1.5 rounded-full border border-slate-700/50">
                            {auth.user?.name}
                        </span>
                    </div>
                </div>
            </header>

            {/* Main Content Area */}
            <main className="mx-auto max-w-6xl px-4 py-6 sm:px-6 lg:px-12">
                <div className="mb-6 flex items-end justify-between">
                    <div>
                        <p className="text-xs font-bold uppercase tracking-widest text-slate-400">{t('personalSpending')}</p>
                        <h1 className="mt-1 text-2xl sm:text-3xl font-extrabold tracking-tight text-white">{title}</h1>
                    </div>
                </div>
                {flash?.success && (
                    <div className="mb-5 rounded-2xl bg-emerald-500/15 border border-emerald-500/30 px-4 py-3 text-sm font-medium text-emerald-300 backdrop-blur-sm">
                        {flash.success}
                    </div>
                )}
                {flash?.error && (
                    <div className="mb-5 rounded-2xl bg-rose-500/15 border border-rose-500/30 px-4 py-3 text-sm font-medium text-rose-300 backdrop-blur-sm">
                        {flash.error}
                    </div>
                )}
                {children}
            </main>

            {/* Fixed Bottom Tab Bar Navigation */}
            <nav className="fixed bottom-0 left-0 right-0 z-50 border-t border-slate-800/90 bg-[#111a2b]/95 backdrop-blur-xl px-2 py-1.5 shadow-2xl pb-[max(0.375rem,env(safe-area-inset-bottom))]">
                <div className="mx-auto flex max-w-lg items-center justify-around">
                    {navItems.map((item) => {
                        const Icon = item.icon;
                        const isActive = currentPath === item.href || (item.href !== '/dashboard' && currentPath.startsWith(item.href));

                        return (
                            <Link
                                key={item.href}
                                href={item.href}
                                className={`flex flex-col items-center justify-center py-1 px-2 rounded-xl transition-all duration-200 min-w-[54px] ${
                                    isActive
                                        ? 'text-mint bg-mint/10 font-bold scale-[1.03]'
                                        : 'text-slate-400 hover:text-slate-200 hover:bg-slate-800/40'
                                }`}
                            >
                                <Icon className={`h-5 w-5 ${isActive ? 'stroke-[2.5px]' : 'stroke-[1.75px]'}`} />
                                <span className="mt-1 text-[10px] leading-none tracking-tight">
                                    {item.label}
                                </span>
                            </Link>
                        );
                    })}
                </div>
            </nav>
        </div>
    );
}

