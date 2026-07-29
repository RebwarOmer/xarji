import { Check, Globe, X } from 'lucide-react';
import { useLanguage } from '../../i18n/LanguageContext';

export default function LanguageModal({ isOpen, onClose }) {
    const { lang, setLang, t } = useLanguage();

    if (!isOpen) return null;

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <div className="flex items-center justify-between border-b border-slate-800 pb-4">
                    <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-mint/10 text-mint border border-mint/20">
                            <Globe className="h-5 w-5" />
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{t('selectLanguage')}</h2>
                            <p className="text-xs text-slate-400">{t('kurdishEnglishPref')}</p>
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

                <div className="mt-5 space-y-3">
                    <button
                        type="button"
                        onClick={() => {
                            setLang('eng');
                            onClose();
                        }}
                        className={`w-full flex items-center justify-between rounded-xl border p-4 text-left transition-all ${
                            lang === 'eng'
                                ? 'border-mint bg-mint/10 text-mint font-bold'
                                : 'border-slate-800 bg-slate-900/60 text-slate-300 hover:border-slate-700'
                        }`}
                    >
                        <div>
                            <p className="font-semibold text-white">English</p>
                            <span className="text-xs text-slate-400">English (US)</span>
                        </div>
                        {lang === 'eng' && <Check className="h-5 w-5 text-mint" />}
                    </button>

                    <button
                        type="button"
                        onClick={() => {
                            setLang('ku');
                            onClose();
                        }}
                        className={`w-full flex items-center justify-between rounded-xl border p-4 text-left transition-all ${
                            lang === 'ku'
                                ? 'border-mint bg-mint/10 text-mint font-bold'
                                : 'border-slate-800 bg-slate-900/60 text-slate-300 hover:border-slate-700'
                        }`}
                    >
                        <div>
                            <p className="font-semibold text-white">Kurdî (کوردی)</p>
                            <span className="text-xs text-slate-400">Kurdish</span>
                        </div>
                        {lang === 'ku' && <Check className="h-5 w-5 text-mint" />}
                    </button>
                </div>
            </div>
        </div>
    );
}
