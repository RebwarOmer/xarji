import { Head } from '@inertiajs/react';

// Reusable SVG Logo Component - Zero external assets, perfectly transparent, fully vector.
function XarjiLogo({ className = "h-24 w-24" }) {
    return (
        <svg 
            viewBox="0 0 100 100" 
            fill="none" 
            xmlns="http://www.w3.org/2000/svg" 
            className={className}
        >
            <defs>
                {/* Clean, premium gradient matching your financial app concept */}
                <linearGradient id="xarji-gradient" x1="0%" y1="0%" x2="100%" y2="100%">
                    <stop offset="0%" stopColor="#22d3ee" /> {/* Vibrant Cyan */}
                    <stop offset="60%" stopColor="#0ea5e9" /> {/* Sky Blue */}
                    <stop offset="100%" stopColor="#2563eb" /> {/* Deep Blue */}
                </linearGradient>
            </defs>
            
            {/* 1. Main arrow diagonal line (going up-left) */}
            <path 
                d="M 25 25 L 75 75" 
                stroke="url(#xarji-gradient)" 
                strokeWidth="9" 
                strokeLinecap="round" 
            />
            
            {/* 2. Arrow head pointing up-left */}
            <path 
                d="M 45 25 L 25 25 L 25 45" 
                stroke="url(#xarji-gradient)" 
                strokeWidth="9" 
                strokeLinecap="round" 
                strokeLinejoin="round" 
            />
            
            {/* 3. Opposing diagonal with a premium break in the middle for depth */}
            <path 
                d="M 75 25 L 58 42" 
                stroke="url(#xarji-gradient)" 
                strokeWidth="9" 
                strokeLinecap="round" 
            />
            <path 
                d="M 42 58 L 25 75" 
                stroke="url(#xarji-gradient)" 
                strokeWidth="9" 
                strokeLinecap="round" 
            />
        </svg>
    );
}

export default function Login() {
    return (
        <main className="relative flex min-h-screen items-center justify-center bg-[#0b1020] px-6 py-12 text-slate-100 overflow-hidden">
            <Head title="Sign in" />
            
            {/* Subtle radial background glow to anchor the login card */}
            <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[400px] h-[400px] bg-blue-500/5 rounded-full blur-[100px] pointer-events-none" />

            <div className="relative z-10 w-full max-w-sm rounded-[2rem] border border-slate-800/60 bg-[#121b30]/80 backdrop-blur-md p-10 text-center shadow-2xl shadow-black/40">
                
                {/* Centered Code-Based Logo & Brand Title */}
                <div className="flex flex-col items-center justify-center mb-10">
                    <XarjiLogo className="h-20 w-20 drop-shadow-[0_0_25px_rgba(34,211,238,0.25)]" />
                    <h1 className="mt-4 text-3xl font-extrabold uppercase tracking-[0.25em] text-white">
                        Xarji
                    </h1>
                </div>

                {/* Continue with Google Button */}
                <div className="mb-6">
                    <a 
                        href="/auth/google" 
                        className="inline-flex w-full items-center justify-center gap-3 rounded-2xl bg-white px-5 py-4 text-sm font-semibold text-slate-900 shadow-sm transition-all duration-200 hover:bg-slate-50 hover:scale-[1.01] active:scale-[0.99]"
                    >
                        {/* Official Google SVG Icon */}
                        <svg className="h-5 w-5" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                            <path d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z" fill="#4285F4"/>
                            <path d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z" fill="#34A853"/>
                            <path d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.06H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.94l3.66-2.85z" fill="#FBBC05"/>
                            <path d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.06l3.66 2.85c.87-2.6 3.3-4.53 6.16-4.53z" fill="#EA4335"/>
                        </svg>
                        Continue with Google
                    </a>
                </div>

                {/* Privacy disclaimer */}
                <p className="text-[11px] leading-5 text-slate-500 max-w-[240px] mx-auto tracking-wide">
                    Xarji never sees or stores your Google password.
                </p>
            </div>
        </main>
    );
}