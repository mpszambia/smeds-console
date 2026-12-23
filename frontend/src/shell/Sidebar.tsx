import { Link, NavLink, useLocation } from 'react-router-dom';
import { useScheme } from '@/applications/schemes/api';
import { forgetScheme, useSchemeScope, withScheme } from './schemeScope';
import type { MenuModule } from '@/api/menu';
import { sidebarSections, slugOf } from './menuModel';
import classes from './Shell.module.css';

/**
 * Pages inside an application that get their own entry under it, with the application's access.
 * Users › Roles: roles are managed in the Users application (no module_applications row of their own).
 */
const CHILDREN: Record<string, { label: string; path: string; title: string }[]> = {
  users: [{ label: 'Roles', path: 'roles', title: 'What each role can open, where it signs in, its level and scope' }],
};

export function Sidebar({ module }: { module: MenuModule }) {
  const { pathname } = useLocation();
  const link = (active: boolean) => (active ? `${classes.sidebarLink} ${classes.sidebarLinkActive}` : classes.sidebarLink);
  // Scheme Operations: everything below Home belongs to the current scheme, so it shows only once a scheme is chosen.
  const scope = useSchemeScope(module.code);
  const scheme = useScheme(scope.schemeId);
  const onSchemeList = scope.scoped && !scope.inUrl && pathname.replace(/\/+$/, '') === `/${module.code}/home`;
  const schemeId = onSchemeList ? undefined : scope.schemeId;
  const sections = scope.scoped && !schemeId
    ? [{ applications: module.applications.filter((a) => slugOf(a.name) === 'home') }]
    : sidebarSections(module);
  return (
    <aside className={classes.sidebar}>
      <nav aria-label={`${module.shortName} applications`}>
        {scope.scoped && (
          <div className={classes.schemeBox}>
            <div className={classes.schemeLabel}>Scheme</div>
            {schemeId
              ? <>
                  <Link to={withScheme(`/${module.code}/home`, schemeId)} className={classes.schemeName} title="This scheme's home">
                    {scheme.data?.name ?? 'Loading…'}
                  </Link>
                  <Link to={`/${module.code}/home`} onClick={() => forgetScheme(module.code)} className={classes.schemeChange}>Change scheme</Link>
                </>
              : <div className={classes.schemeNone}>Pick a scheme on Home</div>}
          </div>
        )}
        {sections.map((section, i) => (
          <div key={section.heading ?? `top-${i}`}>
            {section.heading && <div className={classes.sidebarHeading}>{section.heading}</div>}
            {section.applications.map((app) => {
              const base = `/${module.code}/${slugOf(app.name)}`;
              const to = scope.scoped ? withScheme(base, schemeId) : base;
              const children = CHILDREN[slugOf(app.name)] ?? [];
              const inChild = children.some((c) => pathname === `${base}/${c.path}` || pathname.startsWith(`${base}/${c.path}/`));
              return (
                <div key={app.code}>
                  <NavLink to={to} title={app.description} className={({ isActive }) => link(isActive && !inChild)}>
                    {app.name}
                  </NavLink>
                  {children.map((c) => (
                    <NavLink key={c.path} to={`${base}/${c.path}`} title={c.title}
                             className={({ isActive }) => `${link(isActive)} ${classes.sidebarChild}`}>
                      {c.label}
                    </NavLink>
                  ))}
                </div>
              );
            })}
          </div>
        ))}
      </nav>
    </aside>
  );
}
