import { router, useForm } from '@inertiajs/react';
import { LogOut, User, X } from 'lucide-react';
import { useLanguage } from '../../i18n/LanguageContext';

export default function ProfileModal({ isOpen, onClose, user }) {
    const { t } = useLanguage();
    const profileForm = useForm({
        name: user?.name || '',
    });

    if (!isOpen) return null;

    const handleProfileSubmit = (e) => {
        e.preventDefault();
        profileForm.patch('/profile', {
            preserveScroll: true,
            onSuccess: onClose,
        });
    };

    const handleLogout = (e) => {
        e.preventDefault();
        router.post('/logout');
    };

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <div className="flex items-center justify-between border-b border-slate-800 pb-4">
                    <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-mint/10 text-mint border border-mint/20">
                            <User className="h-5 w-5" />
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{t('profileAccount')}</h2>
                            <p className="text-xs text-slate-400">{t('updateInfo')}</p>
                        </div>
                    </div>
                    <button
                        type="button"
                        onClick={onClose}
                        className="rounded-lg p-1 text-slate-400 hover:bg-slate-800 hover:text-white"
                    >
                        <X className="h-5 w-5" />
                    </button>
                </div>

                <form onSubmit={handleProfileSubmit} className="mt-5 space-y-4">
                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('displayName')}</label>
                        <input
                            type="text"
                            required
                            value={profileForm.data.name}
                            onChange={e => profileForm.setData('name', e.target.value)}
                            className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                        />
                        {profileForm.errors.name && <span className="mt-1 text-xs text-coral">{profileForm.errors.name}</span>}
                    </div>
                    <div>
                        <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('emailAddress')}</label>
                        <input
                            type="email"
                            disabled
                            value={user?.email || ''}
                            className="mt-1 w-full rounded-xl border border-slate-800 bg-slate-900/50 px-3.5 py-2.5 text-sm text-slate-500 cursor-not-allowed"
                        />
                    </div>

                    <div className="mt-6 flex items-center justify-between border-t border-slate-800/80 pt-4">
                        <button
                            type="button"
                            onClick={handleLogout}
                            className="inline-flex items-center gap-2 rounded-xl border border-coral/30 bg-coral/10 px-4 py-2.5 text-xs font-bold text-coral hover:bg-coral hover:text-white transition-all cursor-pointer"
                        >
                            <LogOut className="h-3.5 w-3.5" /> {t('logout')}
                        </button>
                        <button
                            type="submit"
                            disabled={profileForm.processing}
                            className="rounded-xl bg-mint px-5 py-2.5 font-bold text-ink text-xs hover:opacity-90 shadow-md transition-all disabled:opacity-50"
                        >
                            {t('saveChanges')}
                        </button>
                    </div>
                </form>
            </div>
        </div>
    );
}
