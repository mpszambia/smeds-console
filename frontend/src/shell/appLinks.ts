import { useMenu } from '@/api/menu';
import { sameApplication, slugOf } from './menuModel';

/**
 * Address of another application, for links across applications (a farmer's purchase → the retailer).
 * Prefers the current module; otherwise the first module where the user has the application.
 * Undefined when the user's role doesn't include it, so the caller can show plain text instead of a link.
 */
export function useAppPath(appSlug: string, currentModule?: string): string | undefined {
  const menu = useMenu().data;
  if (!menu) return undefined;
  const find = (code: string) => menu.find((m) => m.code === code)?.applications.find((a) => sameApplication(slugOf(a.name), appSlug));
  const module = currentModule && find(currentModule) ? currentModule : menu.find((m) => find(m.code))?.code;
  return module ? `/${module}/${slugOf(find(module)!.name)}` : undefined;
}
