import { NavLink } from 'react-router-dom';
import type { MenuModule } from '@/api/menu';
import { sidebarSections, slugOf } from './menuModel';
import classes from './Shell.module.css';

export function Sidebar({ module }: { module: MenuModule }) {
  return (
    <aside className={classes.sidebar}>
      <nav aria-label={`${module.shortName} applications`}>
        {sidebarSections(module).map((section, i) => (
          <div key={section.heading ?? `top-${i}`}>
            {section.heading && <div className={classes.sidebarHeading}>{section.heading}</div>}
            {section.applications.map((app) => (
              <NavLink key={app.code} to={`/${module.code}/${slugOf(app.name)}`} title={app.description}
                       className={({ isActive }) => (isActive ? `${classes.sidebarLink} ${classes.sidebarLinkActive}` : classes.sidebarLink)}>
                {app.name}
              </NavLink>
            ))}
          </div>
        ))}
      </nav>
    </aside>
  );
}
