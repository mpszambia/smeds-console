import { Button, Group, Paper, Select, SegmentedControl, Stack, Text, TextInput } from '@mantine/core';
import { useDebouncedValue } from '@mantine/hooks';
import { IconSearch, IconX } from '@tabler/icons-react';
import { createColumnHelper } from '@tanstack/react-table';
import { useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { DataTable } from '@/components/DataTable';
import { FilterBar, Page, PageHeader } from '@/components/Page';
import { RegisterContractButton } from './ContractWrites';
import { Figure, mono } from '@/components/Record';
import { formatDate, formatMoneyShort, humanize } from '@/lib/format';
import { typeLabel, useContract, useContractList, useOptions, type ContractRow } from './api';
import { AppViews, contractValue, ContractStatusChip, useBase } from './shared';

const PAGE_SIZE = 100;
const col = createColumnHelper<ContractRow>();

/** Contracts › List. Current, completed or all; search and filters live in the address. */
export function ListPage() {
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
  const type = params.get('type') ?? '';
  const status = params.get('status') ?? '';
  const view = params.get('view') ?? 'current';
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

  const list = useContractList({ search: search || undefined, type: type || undefined, status: status || undefined, view, offset: page * PAGE_SIZE, limit: PAGE_SIZE });
  const options = useOptions();

  const columns = useMemo(() => [
    col.accessor('number', {
      header: 'Contract', meta: { width: '15%' },
      cell: (c) => <div><b style={mono}>{c.getValue()}</b><div style={{ fontSize: 11.5, color: '#5B6770' }}>{typeLabel(c.row.original.type)}</div></div>,
    }),
    col.accessor((r) => r.client ?? '–', { id: 'client', header: 'Client', meta: { width: '20%' } }),
    col.accessor((r) => r.contractor ?? '–', { id: 'contractor', header: 'Contractor', meta: { width: '20%' } }),
    col.accessor((r) => r.service ?? '–', { id: 'service', header: 'Service', meta: { width: '15%' } }),
    col.accessor('effective', { header: 'Effective', meta: { width: '10%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
    col.accessor('syndicated', { header: 'Syndicated', meta: { width: '8%' }, cell: (c) => (c.getValue() ? 'Yes' : 'No') }),
    col.accessor('status', { header: 'Status', meta: { width: '10%' }, cell: (c) => <ContractStatusChip status={c.getValue()} /> }),
  ], []);
  const narrowColumns = useMemo(() => columns.filter((c) => c.id !== 'service' && c.id !== 'syndicated' && c.id !== 'contractor'), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);

  return (
    <Page>
      <PageHeader title="Contracts" description="Agreements between organisations to supply inputs, buy produce or provide services" beside={<AppViews />} actions={<RegisterContractButton />} />
      <FilterBar>
        <SegmentedControl size="xs" value={view} onChange={(v) => update({ view: v === 'current' ? null : v, page: null })}
                          data={[{ label: 'Current', value: 'current' }, { label: 'Completed', value: 'completed' }, { label: 'All', value: 'all' }]} />
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Number, client, contractor or service"
                   leftSection={<IconSearch size={15} />} w={280} aria-label="Search contracts"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        <Select placeholder="Any type" value={type || null} clearable searchable w={190} aria-label="Contract type"
                data={(options.data?.types ?? []).map((t) => ({ value: t, label: typeLabel(t) }))}
                onChange={(v) => update({ type: v, page: null })} />
        <Select placeholder="Any status" value={status || null} clearable w={140} aria-label="Status"
                data={(options.data?.statuses ?? []).map((t) => ({ value: t, label: humanize(t) }))}
                onChange={(v) => update({ status: v, page: null })} />
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Contracts" data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : columns} getRowId={(r) => String(r.id)}
                   isActive={(r) => r.active} loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={search || type || status ? 'No contracts match these filters.' : view === 'completed' ? 'No completed contracts.' : 'No contracts.'}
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
  const r = useContract(id);
  const d = r.data;
  const c = d?.contract;
  return (
    <Paper withBorder p="md" w={320} style={{ flex: '0 0 320px', overflowY: 'auto' }} aria-label="Quick view">
      {r.isLoading && <Text c="dimmed">Loading…</Text>}
      {r.isError && <Text c="red">{(r.error as Error).message}</Text>}
      {d && c && (
        <Stack gap="sm">
          <Group justify="space-between" align="flex-start" wrap="nowrap">
            <div style={{ minWidth: 0 }}>
              <Text fw={700} fz={16} style={mono}>{c.number}</Text>
              <Text fz={12} c="dimmed">{typeLabel(c.type)}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <div><ContractStatusChip status={c.status} /></div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Contract value" value={contractValue(c) ? formatMoneyShort(contractValue(c)) : '–'} mono />
            <Figure label="Transacted" value={formatMoneyShort(d.figures.value)} mono />
            <Figure label="Transactions" value={d.figures.transactions.toLocaleString('en-GB')} />
            <Figure label="Products" value={String(d.figures.inputs + d.figures.commodities)} />
          </div>
          <Text fz={13}><Text span c="dimmed">Client </Text>{c.client ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Contractor </Text>{c.contractor ?? '–'}</Text>
          <Text fz={13}><Text span c="dimmed">Effective </Text>{formatDate(c.effective)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}
