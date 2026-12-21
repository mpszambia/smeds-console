import { Anchor, Menu, Paper, Text, UnstyledButton } from '@mantine/core';
import { IconChevronDown } from '@tabler/icons-react';
import type { ReactNode } from 'react';
import { Link, NavLink, useLocation, useNavigate } from 'react-router-dom';
import { useRecordCrumb } from '@/shell/Breadcrumbs';
import { PageHeader } from './Page';

/** Equal-width digits in the main font, so amounts and codes line up (the console's figure style). */
export const mono = { fontVariantNumeric: 'tabular-nums' } as const;

/** The summary card at the top of a record: back link, title, status, one line of facts, and figures. */
export function RecordHeader({ backTo, backLabel, title, status, facts, figures, actions }:
  { backTo: string; backLabel: string; title: string; status?: ReactNode; facts?: ReactNode; figures: ReactNode; actions?: ReactNode }) {
  const { pathname } = useLocation();
  const m = pathname.match(/^(.*?\/\d+)(\/|$)/);
  useRecordCrumb(m?.[1], title);
  return (
    <Paper withBorder p="sm" px="md" style={{ flex: '0 0 auto', display: 'flex', flexDirection: 'column', gap: 10 }}>
      <PageHeader back={<Anchor component={Link} to={backTo} fz={13} c="dimmed">‹ {backLabel}</Anchor>} title={title} beside={status} actions={actions} />
      {facts && <Text fz={12.5} c="dimmed" mt={-6}>{facts}</Text>}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(118px, 1fr))', gap: 10 }}>{figures}</div>
    </Paper>
  );
}

/** A figure in a record header or quick view: label above the value. */
export function Figure({ label, value, mono: m }: { label: string; value: string; mono?: boolean }) {
  return (
    <div style={{ background: '#F8FAFB', borderRadius: 8, padding: '5px 10px', minWidth: 0 }}>
      <Text fz={12} c="dimmed" truncate>{label}</Text>
      <Text fz={16} fw={700} lh={1.3} truncate style={m ? mono : undefined}>{value}</Text>
    </div>
  );
}

/**
 * A record's views, each with its own address under `base` (the first one at `base` itself).
 * Less-used views can go in `more`, a menu at the end of the bar.
 */
export function RecordTabs({ base, tabs, more = [] }:
  { base: string; tabs: { path: string; label: string }[]; more?: { path: string; label: string }[] }) {
  const navigate = useNavigate();
  const here = useLocation().pathname;
  const activeMore = more.find((t) => here === `${base}/${t.path}`);
  const style = (active: boolean) => ({
    padding: '7px 14px', textDecoration: 'none', fontSize: 14, whiteSpace: 'nowrap' as const,
    color: active ? '#A3101E' : '#5B6770', fontWeight: active ? 600 : 400,
    borderBottom: `2px solid ${active ? '#D40924' : 'transparent'}`,
  });
  return (
    <nav aria-label="Record views" style={{ flex: '0 0 auto', display: 'flex', gap: 4, borderBottom: '1px solid #DDE2E5', overflowX: 'auto' }}>
      {tabs.map((t) => (
        <NavLink key={t.path} to={t.path ? `${base}/${t.path}` : base} end style={({ isActive }) => style(isActive)}>
          {t.label}
        </NavLink>
      ))}
      {more.length > 0 && (
        <Menu position="bottom-end" withinPortal>
          <Menu.Target>
            <UnstyledButton style={{ ...style(!!activeMore), display: 'flex', alignItems: 'center', gap: 4 }}>
              {activeMore ? activeMore.label : 'More'} <IconChevronDown size={14} />
            </UnstyledButton>
          </Menu.Target>
          <Menu.Dropdown>
            {more.map((t) => (
              <Menu.Item key={t.path} onClick={() => navigate(`${base}/${t.path}`)}>{t.label}</Menu.Item>
            ))}
          </Menu.Dropdown>
        </Menu>
      )}
    </nav>
  );
}

/** Label / value pairs, two pairs per row (one per row with `single`, for narrow spaces). */
export function DetailList({ items, single }: { items: [string, ReactNode, boolean?][]; single?: boolean }) {
  return (
    <Paper withBorder p="sm" px="md" style={{ flex: '0 0 auto' }}>
      <dl style={{ margin: 0, display: 'grid', gridTemplateColumns: single ? 'minmax(120px, auto) 1fr' : 'minmax(120px, auto) 1fr minmax(120px, auto) 1fr', gap: '6px 16px', fontSize: 13.5 }}>
        {items.map(([k, v, m]) => [
          <dt key={`${k}-t`} style={{ color: '#5B6770' }}>{k}</dt>,
          <dd key={`${k}-d`} style={{ margin: 0, ...(m ? mono : {}) }}>{v ?? '–'}</dd>,
        ])}
      </dl>
    </Paper>
  );
}
