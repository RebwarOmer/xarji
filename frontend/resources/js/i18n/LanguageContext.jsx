import { createContext, useContext, useEffect, useState } from 'react';
import { translations } from './translations';

const LanguageContext = createContext();

export function LanguageProvider({ children }) {
    const [lang, setLang] = useState(() => {
        return localStorage.getItem('xarji_lang') || 'eng';
    });

    useEffect(() => {
        localStorage.setItem('xarji_lang', lang);
        document.documentElement.lang = lang;
        if (lang === 'ku') {
            document.documentElement.dir = 'rtl';
        } else {
            document.documentElement.dir = 'ltr';
        }
    }, [lang]);

    const t = (key) => {
        return translations[lang]?.[key] || translations['eng']?.[key] || key;
    };

    return (
        <LanguageContext.Provider value={{ lang, setLang, t }}>
            {children}
        </LanguageContext.Provider>
    );
}

export function useLanguage() {
    const context = useContext(LanguageContext);
    if (!context) {
        return { lang: 'eng', setLang: () => {}, t: (k) => translations['eng']?.[k] || k };
    }
    return context;
}
