import { useEffect } from 'react';
import { useParams, useSearchParams } from 'react-router-dom';

/**
 * Modules whose applications all speak to one scheme (Dec 2026): Scheme Operations. Its Home lists the schemes; picking one
 * makes it the current scheme, and Beneficiaries, Inputs, SME Retailers, Commodities, Contracts, Financials and Transactions
 * then show that scheme only. The current scheme travels in the address (?scheme=<id>), and is remembered for the browser
 * tab so a link inside an application that drops the parameter keeps it.
 */
export const SCHEME_MODULES = new Set(['som']);

const key = (module: string) => `smeds.scheme.${module}`;

function stored(module: string): number | undefined {
  try {
    const v = Number(sessionStorage.getItem(key(module)));
    return Number.isFinite(v) && v > 0 ? v : undefined;
  } catch {
    return undefined;
  }
}

export function forgetScheme(module: string) {
  try {
    sessionStorage.removeItem(key(module));
  } catch {
    /* storage unavailable */
  }
}

/** Whether this module is scheme-scoped, the scheme chosen (address first, then the tab's memory), and whether the address names it. */
export function useSchemeScope(moduleCode?: string) {
  const params = useParams();
  const module = moduleCode ?? params.module ?? '';
  const [search] = useSearchParams();
  const scoped = SCHEME_MODULES.has(module);
  const fromUrl = Number(search.get('scheme'));
  const urlId = Number.isFinite(fromUrl) && fromUrl > 0 ? fromUrl : undefined;
  useEffect(() => {
    if (scoped && urlId) {
      try {
        sessionStorage.setItem(key(module), String(urlId));
      } catch {
        /* storage unavailable */
      }
    }
  }, [scoped, urlId, module]);
  return { scoped, module, schemeId: scoped ? urlId ?? stored(module) : undefined, inUrl: !!urlId };
}

/** `to` with the current scheme added, for links inside a scheme-scoped module. */
export function withScheme(to: string, schemeId: number | undefined) {
  if (!schemeId) return to;
  return `${to}${to.includes('?') ? '&' : '?'}scheme=${schemeId}`;
}
