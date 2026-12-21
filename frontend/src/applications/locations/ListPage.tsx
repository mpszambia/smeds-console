import { Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { Figure, mono } from '@/components/Record';
import { formatDate, formatMoneyShort } from '@/lib/format';
import { typeLabel, useLocation, useLocationList, useOptions, type LocationRow } from './api';
import { AppViews, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<LocationRow>();

/** Locations › List. Search, filters, page and the selected location are in the address. */
export function ListPage() {
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
  const type = params.get('type') ?? '';
  const district = params.get('district') ?? '';
  const organization = params.get('organization') ?? '';
  const status = params.get('status') ?? 'all';
  const page = Math.max(0, Number(params.get('page') ?? 0));
  const selected = params.get('selected') ? Number(params.get('selected')) : undefined;

  const [typed, setTyped] = useState(search);
  const [debounced] = useDebouncedValue(typed, 300);
  useEffect(() => {
    if (debounced !== search) update({ q: debounced || null, page: null });
  }, [debounced]); // eslint-disable-line react-hooks/exhaustive-deps

  function update(changes: Record<string, string | null>) {
    const next = new URLSearchParams(params);
    for (const [k, v] of Object.entries(changes)) {
      if (v === null || v === '') next.delete(k);
      else next.set(k, v);
    }
    setParams(next, { replace: true });
  }

  const list = useLocationList({
    search: search || undefined, type: type || undefined, district: district || undefined, organization: organization || undefined,
    status: status === 'all' ? undefined : status, offset: page * PAGE_SIZE, limit: PAGE_SIZE,
  });
  const options = useOptions();

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Location', meta: { width: '28%' },
      cell: (c) => <div><b>{c.getValue()}</b><div style={{ ...mono, fontSize: 11.5, color: '#5B6770' }}>{c.row.original.code ?? ''}</div></div>,
    }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '15%' } }),
    col.accessor((r) => r.organization ?? '–', { id: 'org', header: 'Organisation', meta: { width: '25%' } }),
    col.accessor((r) => r.town ?? '–', { id: 'town', header: 'Town', meta: { width: '12%' } }),
    col.accessor((r) => r.district ?? '–', { id: 'district', header: 'District', meta: { width: '12%' } }),
    col.accessor('mapped', { header: 'On map', meta: { width: '8%' }, cell: (c) => (c.getValue() ? 'Yes' : '–') }),
  ], []);
  const narrowColumns = useMemo(() => columns.filter((c) => c.id !== 'town' && c.id !== 'mapped'), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);
  const filtered = !!(search || type || district || organization || status !== 'all');

  return (
    <Page>
      <PageHeader title="Locations" description="Offices, outlets, stores and depots of every organisation" beside={<AppViews />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, code, organisation or town"
                   leftSection={<IconSearch size={15} />} w={270} aria-label="Search locations"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any type" value={type || null} clearable w={170} aria-label="Location type"
                data={(options.data?.types ?? []).map((t) => ({ value: t, label: typeLabel(t) }))} onChange={(v) => update({ type: v, page: null })} />
        <Select placeholder="All districts" value={district || null} clearable searchable w={170} aria-label="District"
                data={options.data?.districts ?? []} onChange={(v) => update({ district: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
        {organization && <Button size="compact-xs" variant="light" rightSection={<IconX size={12} />} onClick={() => update({ organization: null, page: null })}>One organisation</Button>}
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Locations" data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns} getRowId={(r) => String(r.id)}
                   isActive={(r) => r.active} loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={filtered ? 'No locations match these filters.' : 'No locations yet.'}
                   footer={list.isError ? `Could not load: ${(list.error as Error).message}` : `Rows ${from}–${to} of ${total.toLocaleString('en-GB')}`}
                   footerRight={
                     <Group gap={4}>
                       <Button size="compact-xs" variant="subtle" disabled={page === 0} onClick={() => update({ page: page > 1 ? String(page - 1) : null })}>‹ Previous</Button>
                       <Button size="compact-xs" variant="subtle" disabled={to >= total} onClick={() => update({ page: String(page + 1) })}>Next ›</Button>
                     </Group>
                   } />
        {selected !== undefined && <QuickView id={selected} onClose={() => update({ selected: null })} />}
      </div>
    </Page>
  );
}

function QuickView({ id, onClose }: { id: number; onClose: () => void }) {
  const base = useBase();
  const r = useLocation(id);
  const d = r.data;
  return (
    <Paper withBorder p="md" w={320} style={{ flex: '0 0 320px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isLoading && <Text c="dimmed">Loading…</Text>}
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {d && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div style={{ minWidth: 0 }}>
              <Text fw={700} fz={16}>{d.name}</Text>
              <Text fz={12} c="dimmed">{[typeLabel(d.type), d.organization].filter(Boolean).join(' · ')}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Sales" value={formatMoneyShort(d.figures.salesValue)} mono />
            <Figure label="Produce bought" value={formatMoneyShort(d.figures.purchasesValue)} mono />
            <Figure label="Users" value={String(d.figures.users)} />
            <Figure label="Beneficiaries registered" value={d.figures.farmersRegistered.toLocaleString('en-GB')} />
          </div>
          <Text fz={13}><Text span c="dimmed">Place </Text>{[d.street, d.town, d.district].filter(Boolean).join(', ') || '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Last sale </Text>{formatDate(d.figures.lastSale)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}
