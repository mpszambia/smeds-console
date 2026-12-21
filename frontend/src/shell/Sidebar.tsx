import { NavLink, useLocation } from 'react-router-dom';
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
  return (
    <aside className={classes.sidebar}>
      <nav aria-label={`${module.shortName} applications`}>
        {sidebarSections(module).map((section, i) => (
          <div key={section.heading ?? `top-${i}`}>
            {section.heading && <div className={classes.sidebarHeading}>{section.heading}</div>}
            {section.applications.map((app) => {
              const base = `/${module.code}/${slugOf(app.name)}`;
              const children = CHILDREN[slugOf(app.name)] ?? [];
              const inChild = children.some((c) => pathname === `${base}/${c.path}` || pathname.startsWith(`${base}/${c.path}/`));
              return (
                <div key={app.code}>
                  <NavLink to={base} title={app.description} className={({ isActive }) => link(isActive && !inChild)}>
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
