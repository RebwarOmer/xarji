import { Moon, X } from 'lucide-react';
import { useLanguage } from '../../i18n/LanguageContext';

export default function ThemeModal({ isOpen, onClose }) {
    const { t } = useLanguage();

    if (!isOpen) return null;

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm">
            <div className="w-full max-w-md rounded-2xl border border-slate-800 bg-[#111a2b] p-6 shadow-2xl">
                <div className="flex items-center justify-between border-b border-slate-800 pb-4">
                    <div className="flex items-center gap-3">
                        <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-mint/10 text-mint border border-mint/20">
                            <Moon className="h-5 w-5" />
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{t('appTheme')}</h2>
                            <p className="text-xs text-slate-400">{t('visualLayoutDarkMode')}</p>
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

                <div className="mt-5 rounded-2xl border border-mint/30 bg-mint/10 p-5">
                    <div className="flex items-center gap-3 text-mint">
                        <Moon className="h-6 w-6" />
                        <div>
                            <h3 className="font-bold text-white">{t('darkModeActive')}</h3>
                            <p className="text-xs text-slate-300 mt-0.5">Optimized dark mode enabled for low-light tracking.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
}
