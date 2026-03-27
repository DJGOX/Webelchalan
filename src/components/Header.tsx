"use client";

import { useState, useEffect } from "react";
import { createPortal } from "react-dom";
import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { site } from "@/data/site";
import { cn } from "@/lib/utils";
import SocialIcons from "@/components/ui/SocialIcons";
import { AnimatePresence, motion } from "framer-motion";

const nav = [
  { href: "/", label: "Home" },
  { href: "/menu", label: "Menu" },
  { href: "/order", label: "Order" },
  { href: "/catering", label: "Catering" },
  { href: "/gallery", label: "Gallery" },
  { href: "/location-hours", label: "Location & Hours" },
  { href: "/contact", label: "Contact" },
];

export default function Header() {
  const pathname = usePathname();
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);
  const [mounted, setMounted] = useState(false);

  useEffect(() => setMounted(true), []);

  // Close menu when route changes
  useEffect(() => {
    setIsMobileMenuOpen(false);
  }, [pathname]);

  // Lock body scroll when menu is open
  useEffect(() => {
    if (isMobileMenuOpen) {
      document.body.style.overflow = "hidden";
    } else {
      document.body.style.overflow = "unset";
    }
    return () => {
      document.body.style.overflow = "unset";
    };
  }, [isMobileMenuOpen]);

  return (
    <>
    <header className="sticky top-0 z-50 border-b border-white/5 bg-[#1A1A1A]/95 font-sans text-white backdrop-blur-md transition-all shadow-md">
      <div className="mx-auto flex max-w-6xl items-center justify-between px-4 py-3">
        <Link href="/" className="z-50 flex items-center gap-2">
          <Image
            src="/images/logo.png"
            alt={site.name}
            width={160}
            height={48}
            className="h-10 w-auto object-contain md:h-12"
            priority
          />
        </Link>

        {/* Desktop Nav */}
        <nav className="hidden items-center gap-10 md:flex">
          {nav.map((i) => {
            const isActive = pathname === i.href;
            return (
              <Link
                key={i.href}
                href={i.href}
                className={cn(
                  "text-sm font-bold uppercase tracking-wider transition-colors hover:text-[#C4120D]",
                  isActive ? "text-[#C4120D]" : "text-white/80"
                )}
              >
                {i.label}
              </Link>
            );
          })}
        </nav>

        {/* Desktop Actions: redes + Order Now */}
        <div className="hidden items-center gap-4 pl-6 md:flex">
          <SocialIcons
            variant="social"
            className="flex-wrap gap-1.5 [&>a]:p-2 [&>a]:rounded-md"
          />
          <a
            href={`tel:${site.phones[0]}`}
            className="rounded-md bg-[#C4120D] px-6 py-2.5 text-sm font-bold uppercase tracking-wider text-white transition-all hover:bg-white hover:!text-[#C4120D] hover:border-2 hover:border-[#C4120D] shadow-lg"
          >
            Order Now
          </a>
        </div>

        {/* Mobile Hamburger Button */}
        <button
          onClick={() => setIsMobileMenuOpen(!isMobileMenuOpen)}
          className="z-50 flex h-10 w-10 items-center justify-center rounded-lg border border-white/10 md:hidden active:bg-white/10"
          aria-label="Toggle menu"
        >
          <div className="relative h-4 w-5">
            <motion.span
              animate={isMobileMenuOpen ? { rotate: 45, y: 8 } : { rotate: 0, y: 0 }}
              className="absolute top-0 block h-0.5 w-full bg-white transition-transform"
            />
            <motion.span
              animate={isMobileMenuOpen ? { opacity: 0 } : { opacity: 1 }}
              className="absolute top-1/2 block h-0.5 w-full -translate-y-1/2 bg-white transition-opacity"
            />
            <motion.span
              animate={isMobileMenuOpen ? { rotate: -45, y: -8 } : { rotate: 0, y: 0 }}
              className="absolute bottom-0 block h-0.5 w-full bg-white transition-transform"
            />
          </div>
        </button>
      </div>

    </header>
    {/* Menú móvil: Portal a body para que quede siempre encima (z-index alto, fondo opaco) */}
    {mounted && typeof document !== "undefined" && document.body &&
      createPortal(
        <AnimatePresence>
          {isMobileMenuOpen && (
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
              className="fixed inset-0 z-[9999] flex flex-col md:hidden"
              style={{
                isolation: "isolate",
                background: "linear-gradient(180deg, #0a0a0a 0%, #111 40%, #0d0d0d 100%)",
              }}
            >
              <div className="flex items-center justify-between px-4 pt-5 pb-4">
                <Link href="/" onClick={() => setIsMobileMenuOpen(false)} className="shrink-0">
                  <Image
                    src="/images/logo.png"
                    alt={site.name}
                    width={140}
                    height={42}
                    className="h-9 w-auto object-contain"
                  />
                </Link>
                <button
                  type="button"
                  onClick={() => setIsMobileMenuOpen(false)}
                  className="flex h-11 w-11 shrink-0 items-center justify-center rounded-full bg-white/5 text-white/90 ring-1 ring-white/10 transition hover:bg-white/10 hover:text-white hover:ring-white/20 active:scale-95"
                  aria-label="Cerrar menú"
                >
                  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M18 6 6 18M6 6l12 12" />
                  </svg>
                </button>
              </div>

              <nav className="flex flex-1 flex-col items-center justify-center gap-1 px-4 py-6">
                {nav.map((i, idx) => {
                  const isActive = pathname === i.href;
                  const isHome = i.href === "/";
                  return (
                    <motion.div
                      key={i.href}
                      initial={{ opacity: 0, y: 8 }}
                      animate={{ opacity: 1, y: 0 }}
                      transition={{ duration: 0.3, delay: 0.03 * idx, ease: [0.22, 1, 0.36, 1] }}
                      className="w-full max-w-[280px]"
                    >
                      <Link
                        href={i.href}
                        onClick={() => setIsMobileMenuOpen(false)}
                        className={cn(
                          "block rounded-2xl px-5 py-3.5 text-center text-lg font-bold uppercase tracking-wide transition-all duration-200 active:scale-[0.98]",
                          (!isHome || isActive)
                            ? "bg-[#C4120D]/15 text-[#C4120D] ring-1 ring-[#C4120D]/30"
                            : "text-white/90 ring-1 ring-transparent hover:bg-white/5 hover:text-white hover:ring-white/10"
                        )}
                      >
                        {i.label}
                      </Link>
                    </motion.div>
                  );
                })}
              </nav>

              <div className="mt-auto space-y-4 px-4 pb-8 pt-6">
                <div className="rounded-2xl bg-white/[0.04] px-5 py-4 ring-1 ring-white/10">
                  <p className="mb-3 text-center text-xs font-semibold uppercase tracking-[0.2em] text-white/60">
                    Síguenos
                  </p>
                  <SocialIcons
                    variant="social"
                    className="justify-center gap-3 [&>a]:!h-11 [&>a]:!min-w-11 [&>a]:!rounded-xl [&>a]:!bg-white/10 [&>a]:!text-white [&>a:hover]:!bg-[#C4120D]/20 [&>a:hover]:!ring-1 [&>a:hover]:!ring-[#C4120D]/40"
                  />
                </div>
                <div className="flex flex-col gap-3">
                  <a
                    href={site.orderOnlineUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="flex w-full items-center justify-center rounded-2xl bg-[#C4120D] py-4 text-base font-bold uppercase tracking-wider text-white shadow-[0_4px_20px_rgba(196,18,13,0.35)] transition-all active:scale-[0.98] hover:bg-[#d9140f] hover:shadow-[0_6px_24px_rgba(196,18,13,0.4)]"
                  >
                    Order Online
                  </a>
                  <a
                    href={`tel:${site.phones[0]}`}
                    className="flex w-full items-center justify-center rounded-2xl border border-white/20 bg-white/5 py-4 text-base font-bold uppercase tracking-wider !text-white backdrop-blur-sm ring-1 ring-white/10 transition-all active:scale-[0.98] hover:bg-white/10 hover:border-white/30"
                  >
                    Call {site.phones[0]}
                  </a>
                </div>
              </div>
            </motion.div>
          )}
        </AnimatePresence>,
        document.body
      )}
    </>
  );
}
