import { Anchor, Text } from '@mantine/core';
import { createContext, useCallback, useContext, useEffect, useState, type ReactNode } from 'react';
import { Link, useLocation } from 'react-router-dom';
import type { MenuModule } from '@/api/menu';
import { humanize } from '@/lib/format';
import { useScheme } from '@/applications/schemes/api';
import { forgetScheme, useSchemeScope, withScheme } from './schemeScope';
import { findApplication, homeApplication, slugOf } from './menuModel';
import classes from './Shell.module.css';

/**
 * The trail above every page: Home › application › view › record › tab, each a link back.
 * A record page names itself through useRecordCrumb (RecordHeader does it), so the trail shows the record's name, not its id.
 */
const Ctx = createContext<{ titles: Record<string, string>; set: (path: string, title: string) => void }>({ titles: {}, set: () => {} });

export function BreadcrumbProvider({ children }: { children: ReactNode }) {
  const [titles, setTitles] = useState<Record<string, string>>({});
  const set = useCallback((path: string, title: string) => setTitles((t) => (t[path] === title ? t : { ...t, [path]: title })), []);
  return <Ctx.Provider value={{ titles, set }}>{children}</Ctx.Provider>;
}

/** Names the record at `path` (its address up to the id) in the trail. */
export function useRecordCrumb(path: string | undefined, title: string | undefined) {
  const { set } = useContext(Ctx);
  useEffect(() => {
    if (path && title && title !== 'Loading…') set(path, title);
  }, [path, title, set]);
}

const VIEW_LABELS: Record<string, string> = { list: 'List', farmers: 'Beneficiaries', 'loading-orders': 'Loading orders', 'in-transit': 'In transit', 'sign-ins': 'Sign-ins' };

export function Breadcrumbs({ module }: { module: MenuModule }) {
  const { pathname } = useLocation();
  const { titles } = useContext(Ctx);
  const parts = pathname.replace(/^\/+|\/+$/g, '').split('/'); // [module, app, ...rest]
  const app = findApplication(module, parts[1]);
  const home = homeApplication(module);
  const homePath = `/${module.code}/${slugOf(home.name)}`;
  // Scheme Operations: Home (the schemes) › the scheme › application › …
  const scope = useSchemeScope(module.code);
  const onSchemeList = scope.scoped && !scope.inUrl && (!app || app.id === home.id);
  const schemeId = onSchemeList ? undefined : scope.schemeId;
  const scheme = useScheme(schemeId);
  const crumbs: { label: string; to: string; leave?: boolean }[] = [{ label: 'Home', to: homePath, leave: scope.scoped }];
  if (schemeId) crumbs.push({ label: scheme.data?.name ?? 'Scheme', to: withScheme(homePath, schemeId) });
  if (app && app.id !== home.id) {
    let path = `/${module.code}/${parts[1]}`;
    crumbs.push({ label: app.name, to: withScheme(path, schemeId) });
    for (const seg of parts.slice(2)) {
      path += `/${seg}`;
      const label = /^\d+$/.test(seg) ? titles[path] ?? `#${seg}` : VIEW_LABELS[seg] ?? humanize(seg.replace(/-/g, '_'));
      crumbs.push({ label, to: withScheme(path, schemeId) });
    }
  }
  return (
    <nav aria-label="Breadcrumb" className={classes.crumbs}>
      {crumbs.map((c, i) => (
        <span key={c.to} className={classes.crumb}>
          {i > 0 && <Text span c="dimmed" mx={6}>›</Text>}
          {i === crumbs.length - 1
            ? <Text span fw={600} c="dark.8">{c.label}</Text>
            : <Anchor component={Link} to={c.to} c="dimmed" underline="hover" onClick={c.leave ? () => forgetScheme(module.code) : undefined}>{c.label}</Anchor>}
        </span>
      ))}
    </nav>
  );
}
