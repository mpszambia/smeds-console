import { Anchor, Button, Group } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { useEffect, useState, type ReactNode } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { api } from '@/api/client';
import { StatusChip } from '@/components/StatusChip';
import { ViewSwitch } from '@/components/Page';
import { useAppPath } from '@/shell/appLinks';

/** Shared pieces for the Administration applications (Services, Assets, Terminals, Mobiles, Users). */

export interface Page<T> {
  total: number;
  offset: number;
  limit: number;
  rows: T[];
}

export interface Count {
  label: string;
  count: number;
  key?: string;
}

export interface MonthCount {
  month: string;
  count: number;
}

export function useBase() {
  const { module, app } = useParams();
  return `/${module}/${app}`;
}

export function AppViews({ name }: { name: string }) {
  const base = useBase();
  return <ViewSwitch label={`${name} views`} views={[{ label: 'Dashboard', to: base }, { label: 'List', to: `${base}/list` }]} />;
}

export function ActiveChip({ active, on = 'Active', off = 'Inactive' }: { active: boolean; on?: string; off?: string }) {
  return active ? <StatusChip label={on} tone="good" /> : <StatusChip label={off} tone="neutral" />;
}

/** A link into another application, or plain text when the user doesn't have that application. */
export function AppLink({ base, id, children, strong }: { base?: string; id?: number | null; children: ReactNode; strong?: boolean }) {
  if (!base || id === undefined || id === null) return strong ? <b>{children}</b> : <>{children}</>;
  return <Anchor component={Link} to={`${base}/${id}`} c="dark.8" fw={strong ? 600 : undefined} underline="hover">{children}</Anchor>;
}

export function useLinks() {
  const module = useParams().module;
  return {
    organizations: useAppPath('organizations', module),
    locations: useAppPath('locations', module),
    farmers: useAppPath('farmers', module),
    contracts: useAppPath('contracts', module),
    schemes: useAppPath('schemes', module),
    commodities: useAppPath('commodities', module),
    inputs: useAppPath('inputs', module),
    mobiles: useAppPath('mobiles', module),
  };
}

export const fmtCount = (v: number | undefined) => (v === undefined ? '…' : v.toLocaleString('en-GB'));

export function fmtNumber(v: number | undefined | null) {
  if (v === undefined || v === null) return '–';
  return Number(v).toLocaleString('en-GB', { maximumFractionDigits: 2 });
}

/** List state kept in the address: filters, page and the selected row. Search is debounced. */
export function useListState(keys: string[]) {
  const [params, setParams] = useSearchParams();
  const values = Object.fromEntries(keys.map((k) => [k, params.get(k) ?? ''])) as Record<string, string>;
  const search = params.get('q') ?? '';
  const page = Math.max(0, Number(params.get('page') ?? 0));
  const selected = params.get('selected') ? Number(params.get('selected')) : undefined;
  const [typed, setTyped] = useState(search);
  const [debounced] = useDebouncedValue(typed, 300);

  function update(changes: Record<string, string | null>) {
    const next = new URLSearchParams(params);
    for (const [k, v] of Object.entries(changes)) {
      if (v === null || v === '') next.delete(k);
      else next.set(k, v);
    }
    setParams(next, { replace: true });
  }
  useEffect(() => {
    if (debounced !== search) update({ q: debounced || null, page: null });
  }, [debounced]); // eslint-disable-line react-hooks/exhaustive-deps

  return { values, search, page, selected, typed, setTyped, update };
}

/** "Rows 1–100 of 1,234" plus Previous / Next. */
export function pager(total: number, page: number, size: number, setPage: (p: number) => void) {
  const to = Math.min(total, (page + 1) * size);
  return {
    footer: `Rows ${total ? page * size + 1 : 0}–${to} of ${total.toLocaleString('en-GB')}`,
    footerRight: (
      <Group gap={4}>
        <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => setPage(page - 1)}>‹ Previous</Button>
        <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => setPage(page + 1)}>Next ›</Button>
      </Group>
    ),
  };
}

export function query(params: Record<string, string | number | undefined>) {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== '') q.set(k, String(v));
  return q.toString();
}

/** GET with TanStack Query, keyed by path; keeps the previous page while the next loads. */
export function useGet<T>(path: string | undefined) {
  return useQuery({ queryKey: [path], queryFn: () => api.get<T>(path!), enabled: !!path, placeholderData: keepPreviousData });
}

/** A paged sub-list kept in component state (record tabs). */
export function usePaged<T>(path: string, size = 100) {
  const [page, setPage] = useState(0);
  const q = useGet<Page<T>>(`${path}${path.includes('?') ? '&' : '?'}offset=${page * size}&limit=${size}`);
  return { q, ...pager(q.data?.total ?? 0, page, size, setPage) };
}

export const subText = { fontSize: 11.5, color: '#5B6770', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' } as const;
