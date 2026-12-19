import { useMenu } from '@/api/menu';
import { slugOf } from './menuModel';

/**
 * Address of another application, for links across applications (a farmer's purchase → the retailer).
 * Prefers the current module; otherwise the first module where the user has the application.
 * Undefined when the user's role doesn't include it, so the caller can show plain text instead of a link.
 */
export function useAppPath(appSlug: string, currentModule?: string): string | undefined {
  const menu = useMenu().data;
  if (!menu) return undefined;
  const has = (code: string) => menu.find((m) => m.code === code)?.applications.some((a) => slugOf(a.name) === appSlug);
  const module = currentModule && has(currentModule) ? currentModule : menu.find((m) => has(m.code))?.code;
  return module ? `/${module}/${appSlug}` : undefined;
}
