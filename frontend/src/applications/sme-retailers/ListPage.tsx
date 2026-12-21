import { Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { formatDate, formatMoneyShort } from '@/lib/format';
import { useDistricts, useRetailer, useRetailers, type RetailerRow } from './api';
import { ActiveChip, AppViews, mono, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<RetailerRow>();

/** SME Retailers › List: search, filters and paging live in the address, so a filtered list can be shared. */
export function ListPage() {
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
  const district = params.get('district') ?? '';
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

  const list = useRetailers({
    search: search || undefined,
    district: district || undefined,
    status: status === 'all' ? undefined : status,
    offset: page * PAGE_SIZE,
    limit: PAGE_SIZE,
  });
  const districts = useDistricts();

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'SME retailer', meta: { width: '30%' },
      cell: (c) => <div><div style={{ fontWeight: 600 }}>{c.getValue()}</div>{c.row.original.code && <div style={{ ...mono, fontSize: 12, color: '#5B6770' }}>{c.row.original.code}</div>}</div>,
    }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '14%' } }),
    col.accessor((r) => r.outlet ?? '–', { id: 'outlet', header: 'Main outlet', meta: { width: '20%' } }),
    col.accessor((r) => r.contact ?? '–', { id: 'contact', header: 'Point of contact', meta: { width: '16%' } }),
    col.accessor('onboarded', { header: 'Onboarded', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  // With the quick view open, drop the columns it repeats so the table keeps room to breathe.
  const narrowColumns = useMemo(() => columns.filter((c) => c.id !== 'outlet' && c.id !== 'contact'), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);

  return (
    <Page>
      <PageHeader title="SME Retailers" description="Small businesses that sell inputs to beneficiaries and buy their produce" beside={<AppViews />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, code, contact or outlet"
                   leftSection={<IconSearch size={15} />} w={300} aria-label="Search SME retailers"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="All districts" data={districts.data ?? []} value={district || null} searchable clearable w={200}
                onChange={(v) => update({ district: v, page: null })} aria-label="District" />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="SME retailers" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns} getRowId={(r) => String(r.id)}
                   loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={search || district || status !== 'all' ? 'No SME retailers match these filters.' : 'No SME retailers registered yet.'}
                   footer={list.isError ? `Could not load: ${(list.error as Error).message}` : `Rows ${from}–${to} of ${total}`}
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
  const r = useRetailer(id);
  const d = r.data;
  return (
    <Paper withBorder p="md" w={320} style={{ flex: '0 0 320px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isLoading && <Text c="dimmed">Loading…</Text>}
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {d && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div>
              <Text fw={700} fz={16}>{d.name}</Text>
              <Text fz={12} c="dimmed" style={mono}>{[d.code, d.outlets[0]?.district ?? d.outlets[0]?.town].filter(Boolean).join(' · ')}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <div><ActiveChip active={d.active} /></div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Mini label="Beneficiaries served" value={String(d.figures.farmersServed)} />
            <Mini label="Products sold" value={String(d.figures.productsSold)} />
            <div style={{ gridColumn: 'span 2' }}><Mini label="Sales, all time" value={formatMoneyShort(d.figures.salesValue)} mono /></div>
          </div>
          <Text fz={13}><Text span c="dimmed">Contact </Text>{d.contact ?? '–'}{d.contactPhone ? `, ${d.contactPhone}` : ''}</Text>
          <Text fz={13}><Text span c="dimmed">Outlets </Text>{d.outlets.length}</Text>
          <Text fz={13}><Text span c="dimmed">Last sale </Text>{formatDate(d.figures.lastSale)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

function Mini({ label, value, mono: m }: { label: string; value: string; mono?: boolean }) {
  return (
    <div style={{ background: '#F8FAFB', borderRadius: 8, padding: '8px 10px' }}>
      <Text fz={11.5} c="dimmed">{label}</Text>
      <Text fz={16} fw={700} style={m ? mono : undefined}>{value}</Text>
    </div>
  );
}
