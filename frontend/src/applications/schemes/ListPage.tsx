import { Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { FormDialog } from '@/components/FormDialog';
import { KIND_OPTIONS, SCHEME_TYPES, VISIBILITY } from './RecordPage';
import { DataTable } from '@/components/DataTable';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { Figure, mono } from '@/components/Record';
import { formatDate, formatMoney } from '@/lib/format';
import { KIND_LABELS, useOwners, useScheme, useSchemeList, type Kind, type SchemeRow } from './api';
import { ActiveChip, AppViews, KindChips, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<SchemeRow>();

/** Schemes › List. Search, filters, page and the selected scheme are in the address. */
export function ListPage() {
  const navigate = useNavigate();
  const listBase = useBase();
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
  const kind = params.get('kind') ?? '';
  const owner = params.get('owner') ?? '';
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

  const list = useSchemeList({
    search: search || undefined, kind: kind || undefined, owner: owner || undefined,
    status: status === 'all' ? undefined : status, offset: page * PAGE_SIZE, limit: PAGE_SIZE,
  });
  const owners = useOwners();

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Scheme', meta: { width: '26%' },
      cell: (c) => <div><b>{c.getValue()}</b><div style={{ ...mono, fontSize: 11.5, color: '#5B6770' }}>{c.row.original.code ?? ''}</div></div>,
    }),
    col.accessor((r) => r.owner ?? '–', { id: 'owner', header: 'Owner', meta: { width: '22%' } }),
    col.accessor('kinds', { header: 'Kind', meta: { width: '20%' }, cell: (c) => <KindChips kinds={c.getValue()} /> }),
    col.accessor('farmers', { header: 'Beneficiaries', meta: { width: '9%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    col.accessor('created', { header: 'Since', meta: { width: '12%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const narrowColumns = useMemo(() => columns.filter((c) => c.id !== 'owner' && c.id !== 'created'), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);
  const filtered = !!(search || kind || owner || status !== 'all');

  return (
    <Page>
      <PageHeader title="Schemes" description="Programmes that enrol beneficiaries for inputs, credit or produce purchases" beside={<AppViews />}
                  actions={<FormDialog mode="create" title="Create a scheme" path="/schemes" submitLabel="Create"
                                       onSaved={(r) => navigate(`${listBase}/${(r as { id: number }).id}`)}
                                       trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Create scheme</Button>}
                                       fields={[
                                         { name: 'name', label: 'Name', required: true },
                                         { name: 'ownerId', label: 'Owner', kind: 'select', options: 'organizations', description: 'Leave empty for your own organisation' },
                                         { name: 'type', label: 'Main type', kind: 'select', options: SCHEME_TYPES, required: true },
                                         { name: 'kinds', label: 'What the scheme does', kind: 'multiselect', options: KIND_OPTIONS },
                                         { name: 'farmerVisibility', label: 'Beneficiary visibility', kind: 'select', options: VISIBILITY, required: true },
                                         { name: 'capital', label: 'Capital', kind: 'money' },
                                       ]} />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, code or owner"
                   leftSection={<IconSearch size={15} />} w={240} aria-label="Search schemes"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any kind" value={kind || null} clearable w={170} aria-label="Kind of scheme"
                data={(Object.keys(KIND_LABELS) as Kind[]).map((k) => ({ value: k, label: KIND_LABELS[k] }))}
                onChange={(v) => update({ kind: v, page: null })} />
        <Select placeholder="Any owner" value={owner || null} clearable searchable w={210} aria-label="Owner"
                data={(owners.data ?? []).map((o) => ({ value: String(o.id), label: o.name }))}
                onChange={(v) => update({ owner: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Schemes" isActive={(r) => r.active} data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns} getRowId={(r) => String(r.id)}
                   loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={filtered ? 'No schemes match these filters.' : 'No schemes yet.'}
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
  const r = useScheme(id);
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
              <Text fz={12} c="dimmed" style={mono}>{d.code}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <Group gap={6}><ActiveChip active={d.active} /><KindChips kinds={d.kinds} /></Group>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Beneficiaries" value={d.figures.farmers.toLocaleString('en-GB')} />
            <Figure label="Locations" value={String(d.figures.locations)} />
            <Figure label="Inputs" value={String(d.figures.inputs)} />
            <Figure label="Commodities" value={String(d.figures.commodities)} />
          </div>
          <Text fz={13}><Text span c="dimmed">Owner </Text>{d.owner ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Capital </Text>{formatMoney(d.capital)}</Text>
          <Text fz={13}><Text span c="dimmed">Since </Text>{formatDate(d.created)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}
