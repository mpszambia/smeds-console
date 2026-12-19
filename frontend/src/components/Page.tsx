import type { ReactNode } from 'react';
import { NavLink } from 'react-router-dom';
import classes from './ui.module.css';

/** A page in the work area: fills the window height; its main table takes the leftover space. */
export function Page({ children }: { children: ReactNode }) {
  return <div className={classes.page}>{children}</div>;
}

interface HeaderProps {
  title: string;
  description?: string;
  /** Left of the title, for records: a back link to the application. */
  back?: ReactNode;
  /** Beside the title: the Dashboard / List switch, or record status. */
  beside?: ReactNode;
  /** Right side: the main actions. */
  actions?: ReactNode;
}

/** One compact header row: title, view switch, actions. */
export function PageHeader({ title, description, back, beside, actions }: HeaderProps) {
  return (
    <div className={classes.header}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 14, flexWrap: 'wrap' }}>
        {back}
        <h1 className={classes.title} title={description}>{title}</h1>
        {beside}
      </div>
      {actions && <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>{actions}</div>}
    </div>
  );
}

/** The application-level Dashboard / List switch (each view has its own address). */
export function ViewSwitch({ views, label }: { views: { label: string; to: string }[]; label: string }) {
  return (
    <nav aria-label={label} className={classes.switch}>
      {views.map((v) => (
        <NavLink key={v.to} to={v.to} end
                 className={({ isActive }) => (isActive ? `${classes.switchItem} ${classes.switchItemActive}` : classes.switchItem)}>
          {v.label}
        </NavLink>
      ))}
    </nav>
  );
}

/** The filter row under the header. */
export function FilterBar({ children }: { children: ReactNode }) {
  return <div className={classes.filters}>{children}</div>;
}
