import { useForm } from '@inertiajs/react';
import { Download, Upload, X } from 'lucide-react';
import { useLanguage } from '../../i18n/LanguageContext';

export default function BackupModal({ isOpen, onClose }) {
    const { t } = useLanguage();

    const importForm = useForm({
        backup_file: null,
    });

    if (!isOpen) return null;

    const handleImportSubmit = (e) => {
        e.preventDefault();
        if (!importForm.data.backup_file) return;
        importForm.post('/settings/import', {
            onSuccess: () => {
                importForm.reset('backup_file');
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
                            <Download className="h-5 w-5" />
                        </div>
                        <div>
                            <h2 className="text-lg font-bold text-white">{t('exportImportData')}</h2>
                            <p className="text-xs text-slate-400">{t('backupRestoreEntries')}</p>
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

                <div className="mt-5 space-y-6">
                    {/* Export Section */}
                    <div>
                        <h3 className="text-sm font-bold text-white">{t('exportJsonBackup')}</h3>
                        <p className="text-xs text-slate-400 mt-0.5">Download a `.json` backup file of all expenses, income, debt, and categories.</p>
                        <a
                            href="/settings/export"
                            download
                            className="mt-3 inline-flex items-center gap-2 rounded-xl bg-mint px-4 py-2.5 text-xs font-bold text-ink hover:opacity-90 transition-all"
                        >
                            <Download className="h-4 w-4" /> {t('downloadBackupFile')}
                        </a>
                    </div>

                    <hr className="border-slate-800" />

                    {/* Import Section */}
                    <div>
                        <h3 className="text-sm font-bold text-white">{t('importRestoreData')}</h3>
                        <p className="text-xs text-slate-400 mt-0.5">Upload a `.json` backup file to restore records.</p>

                        <form onSubmit={handleImportSubmit} className="mt-3 space-y-3">
                            <div className="rounded-xl border border-dashed border-slate-700 bg-slate-900/60 p-4 text-center">
                                <Upload className="mx-auto h-8 w-8 text-slate-500" />
                                <input
                                    type="file"
                                    accept=".json"
                                    required
                                    onChange={e => importForm.setData('backup_file', e.target.files[0])}
                                    className="mt-2 block w-full text-xs text-slate-400 file:mr-3 file:rounded-lg file:border-0 file:bg-slate-800 file:px-3 file:py-1.5 file:text-xs file:font-semibold file:text-slate-200 hover:file:bg-slate-700"
                                />
                            </div>

                            {importForm.errors.backup_file && (
                                <span className="text-xs text-coral">{importForm.errors.backup_file}</span>
                            )}

                            <button
                                type="submit"
                                disabled={importForm.processing || !importForm.data.backup_file}
                                className="w-full rounded-xl bg-mint px-4 py-2.5 text-xs font-bold text-ink hover:opacity-90 disabled:opacity-50 transition-all"
                            >
                                {t('restoreBackup')}
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    );
}
