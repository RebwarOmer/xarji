import { useForm } from '@inertiajs/react';
import { ChevronRight, Lock, ShieldCheck, X } from 'lucide-react';
import { useState } from 'react';
import { useLanguage } from '../../i18n/LanguageContext';

export default function PasscodeLockModal({ isOpen, onClose, lockEnabled }) {
    const { t } = useLanguage();
    const [subMode, setSubMode] = useState(null); // null, 'set', 'change', 'disable'

    const lockForm = useForm({
        action: 'set',
        current_passcode: '',
        passcode: '',
        passcode_confirmation: '',
        redirect_route: 'settings.index',
    });

    if (!isOpen) return null;

    const handleLockSubmit = (actionType) => (e) => {
        e.preventDefault();
        lockForm.setData('action', actionType);
        lockForm.post('/income/lock', {
            preserveScroll: true,
            onSuccess: () => {
                lockForm.reset();
                setSubMode(null);
                onClose();
            },
        });
    };

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <div className="flex items-center justify-between border-b border-slate-800 pb-4">
                    <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-mint/10 text-mint border border-mint/20">
                            <ShieldCheck className="h-5 w-5" />
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{t('passcodeLockSecurity')}</h2>
                            <p className="text-xs text-slate-400">
                                {lockEnabled ? t('lockActive') : t('lockDisabled')}
                            </p>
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

                <div className="mt-5 space-y-4">
                    {lockEnabled && !subMode && (
                        <div className="space-y-3">
                            <div className="rounded-xl border border-mint/20 bg-mint/10 p-4 text-xs text-slate-300 flex items-center gap-2.5">
                                <Lock className="h-4 w-4 text-mint flex-shrink-0" />
                                <span>{t('lockDescription')}</span>
                            </div>

                            <button
                                type="button"
                                onClick={() => setSubMode('change')}
                                className="w-full rounded-xl border border-slate-700 bg-slate-900 p-4 text-left font-semibold text-white hover:border-mint hover:bg-slate-800/80 transition-all flex items-center justify-between"
                            >
                                <div>
                                    <p className="text-sm">{t('changePasscode')}</p>
                                    <p className="text-xs text-slate-400">Update your 6-digit PIN</p>
                                </div>
                                <ChevronRight className="h-5 w-5 text-slate-500" />
                            </button>

                            <button
                                type="button"
                                onClick={() => setSubMode('disable')}
                                className="w-full rounded-xl border border-coral/30 bg-coral/10 p-4 text-left font-semibold text-coral hover:bg-coral/20 transition-all flex items-center justify-between"
                            >
                                <div>
                                    <p className="text-sm">{t('disablePasscodeLock')}</p>
                                    <p className="text-xs text-coral/80">Remove lock protection</p>
                                </div>
                                <ChevronRight className="h-5 w-5 text-coral/60" />
                            </button>
                        </div>
                    )}

                    {(!lockEnabled || subMode === 'set') && (
                        <form onSubmit={handleLockSubmit('set')} className="space-y-4">
                            <p className="text-xs text-slate-400">{t('lockDescription')}</p>

                            <div>
                                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('setPasscode')}</label>
                                <input
                                    type="password"
                                    inputMode="numeric"
                                    pattern="\d{6}"
                                    required
                                    value={lockForm.data.passcode}
                                    onChange={e => lockForm.setData('passcode', e.target.value)}
                                    className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('confirmNewPasscode')}</label>
                                <input
                                    type="password"
                                    inputMode="numeric"
                                    pattern="\d{6}"
                                    required
                                    value={lockForm.data.passcode_confirmation}
                                    onChange={e => lockForm.setData('passcode_confirmation', e.target.value)}
                                    className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                                />
                            </div>

                            <div className="mt-6 flex justify-end gap-3 pt-2">
                                <button
                                    type="submit"
                                    disabled={lockForm.processing}
                                    className="w-full rounded-xl bg-mint py-2.5 font-bold text-ink text-xs hover:opacity-90 shadow-md transition-all"
                                >
                                    {t('setLock')}
                                </button>
                            </div>
                        </form>
                    )}

                    {subMode === 'change' && (
                        <form onSubmit={handleLockSubmit('change')} className="space-y-4">
                            <div>
                                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('currentPasscode')}</label>
                                <input
                                    type="password"
                                    inputMode="numeric"
                                    pattern="\d{6}"
                                    required
                                    value={lockForm.data.current_passcode}
                                    onChange={e => lockForm.setData('current_passcode', e.target.value)}
                                    className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('newPasscode')}</label>
                                <input
                                    type="password"
                                    inputMode="numeric"
                                    pattern="\d{6}"
                                    required
                                    value={lockForm.data.passcode}
                                    onChange={e => lockForm.setData('passcode', e.target.value)}
                                    className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                                />
                            </div>

                            <div>
                                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('confirmNewPasscode')}</label>
                                <input
                                    type="password"
                                    inputMode="numeric"
                                    pattern="\d{6}"
                                    required
                                    value={lockForm.data.passcode_confirmation}
                                    onChange={e => lockForm.setData('passcode_confirmation', e.target.value)}
                                    className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                                />
                            </div>

                            <div className="mt-6 flex justify-end gap-3 pt-2">
                                <button
                                    type="button"
                                    onClick={() => setSubMode(null)}
                                    className="rounded-xl border border-slate-700 bg-slate-900 px-4 py-2.5 text-xs font-semibold text-slate-300 hover:bg-slate-800"
                                >
                                    {t('cancel')}
                                </button>
                                <button
                                    type="submit"
                                    disabled={lockForm.processing}
                                    className="rounded-xl bg-mint px-5 py-2.5 font-bold text-ink text-xs hover:opacity-90 shadow-md transition-all"
                                >
                                    {t('changePasscode')}
                                </button>
                            </div>
                        </form>
                    )}

                    {subMode === 'disable' && (
                        <form onSubmit={handleLockSubmit('disable')} className="space-y-4">
                            <div>
                                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400">{t('currentPasscode')}</label>
                                <input
                                    type="password"
                                    inputMode="numeric"
                                    pattern="\d{6}"
                                    required
                                    value={lockForm.data.current_passcode}
                                    onChange={e => lockForm.setData('current_passcode', e.target.value)}
                                    className="mt-1 w-full rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2.5 text-sm text-white outline-none focus:border-mint"
                                />
                            </div>

                            <div className="mt-6 flex justify-end gap-3 pt-2">
                                <button
                                    type="button"
                                    onClick={() => setSubMode(null)}
                                    className="rounded-xl border border-slate-700 bg-slate-900 px-4 py-2.5 text-xs font-semibold text-slate-300 hover:bg-slate-800"
                                >
                                    {t('cancel')}
                                </button>
                                <button
                                    type="submit"
                                    disabled={lockForm.processing}
                                    className="rounded-xl bg-coral px-5 py-2.5 font-bold text-white text-xs hover:opacity-90 shadow-md transition-all"
                                >
                                    {t('disableLock')}
                                </button>
                            </div>
                        </form>
                    )}
                </div>
            </div>
        </div>
    );
}
