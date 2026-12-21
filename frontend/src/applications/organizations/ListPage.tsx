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
import { typeLabel, useOptions, useOrg, useOrgList, type OrgRow } from './api';
import { AppViews, useBase } from './shared';
import { FormDialog, type Field } from '@/components/FormDialog';
import { useNavigate } from 'react-router-dom';
import { useOrgPreset } from './preset';

const PAGE_SIZE = 100;
const col = createColumnHelper<OrgRow>();

/** Organizations › List. Search, filters, page and the selected organisation are in the address. */
export function ListPage() {
  const navigate = useNavigate();
  const listBase = useBase();
  const [params, setParams] = useSearchParams();
  const search = params.get('q') ?? '';
  const preset = useOrgPreset();
  const type = preset?.type ?? params.get('type') ?? '';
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

  const list = useOrgList({
    search: search || undefined, type: type || undefined, district: district || undefined,
    status: status === 'all' ? undefined : status, offset: page * PAGE_SIZE, limit: PAGE_SIZE,
  });
  const options = useOptions();

  const columns = useMemo(() => [
    col.accessor('name', {
      header: 'Organisation', meta: { width: '28%' },
      cell: (c) => <div><b>{c.getValue()}</b><div style={{ ...mono, fontSize: 11.5, color: '#5B6770' }}>{c.row.original.code ?? ''}</div></div>,
    }),
    col.accessor((r) => typeLabel(r.type), { id: 'type', header: 'Type', meta: { width: '16%' } }),
    col.accessor((r) => r.district ?? r.town ?? '–', { id: 'district', header: 'District', meta: { width: '13%' } }),
    col.accessor((r) => r.contact ?? '–', { id: 'contact', header: 'Point of contact', meta: { width: '16%' } }),
    col.accessor('locations', { header: 'Locations', meta: { width: '8%', align: 'right' } }),
    col.accessor('farmers', { header: 'Beneficiaries', meta: { width: '8%', align: 'right' }, cell: (c) => c.getValue().toLocaleString('en-GB') }),
    col.accessor('onboarded', { header: 'Onboarded', meta: { width: '11%', nowrap: true }, cell: (c) => formatDate(c.getValue()) }),
  ], []);
  const shownColumns = useMemo(() => (preset ? columns.filter((c) => c.id !== 'type') : columns), [columns, preset]);
  const narrowColumns = useMemo(() => columns.filter((c) => c.id !== 'contact' && c.id !== 'locations' && c.id !== 'onboarded'), [columns]);

  const total = list.data?.total ?? 0;
  const from = total === 0 ? 0 : page * PAGE_SIZE + 1;
  const to = Math.min(total, (page + 1) * PAGE_SIZE);
  const filtered = !!(search || (!preset && type) || district || status !== 'all');

  return (
    <Page>
      <PageHeader title={preset?.title ?? 'Organizations'} description={preset?.description ?? 'Businesses and institutions on SMEDS'} beside={preset ? undefined : <AppViews />} />
      <FilterBar>
        <TextInput value={typed} onChange={(e) => setTyped(e.currentTarget.value)} placeholder="Name, code or contact"
                   leftSection={<IconSearch size={15} />} w={250} aria-label="Search organisations"
                   rightSection={typed ? <IconX size={14} style={{ cursor: 'pointer' }} onClick={() => setTyped('')} aria-label="Clear search" /> : null} />
        {!preset && <Select placeholder="Any type" value={type || null} clearable w={190} aria-label="Organisation type"
                data={(options.data?.types ?? []).map((t) => ({ value: t, label: typeLabel(t) }))}
                onChange={(v) => update({ type: v, page: null })} />}
        <Select placeholder="All districts" value={district || null} clearable searchable w={170} aria-label="District"
                data={options.data?.districts ?? []} onChange={(v) => update({ district: v, page: null })} />
        <SegmentedControl size="xs" value={status} onChange={(v) => update({ status: v === 'all' ? null : v, page: null })}
                          data={[{ label: 'All', value: 'all' }, { label: 'Active', value: 'active' }, { label: 'Inactive', value: 'inactive' }]} />
        <div style={{ marginLeft: 'auto' }}>
          <FormDialog mode="create" title="Register an organisation" path="/organizations" fields={NEW_ORG_FIELDS} submitLabel="Register"
                      initial={preset ? { type: preset.type } : {}} onSaved={(r) => navigate(`${listBase}/${(r as { id: number }).id}`)}
                      trigger={(open) => <Button size="compact-sm" color="navy.8" onClick={open}>Register organisation</Button>} />
        </div>
      </FilterBar>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <DataTable label="Organisations" data={list.data?.rows ?? []} columns={selected !== undefined ? narrowColumns : shownColumns} getRowId={(r) => String(r.id)}
                   isActive={(r) => r.active} loading={list.isLoading} selectedId={selected !== undefined ? String(selected) : undefined}
                   onRowClick={(r) => update({ selected: String(r.id) })}
                   emptyMessage={filtered ? 'No organisations match these filters.' : 'No organisations yet.'}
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
  const r = useOrg(id);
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
              <Text fz={12} c="dimmed">{[typeLabel(d.type), d.district ?? d.town].filter(Boolean).join(' · ')}</Text>
            </div>
            <Button variant="subtle" color="gray" size="compact-sm" onClick={onClose} aria-label="Close quick view"><IconX size={16} /></Button>
          </Group>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            <Figure label="Locations" value={String(d.figures.locations)} />
            <Figure label="Beneficiaries" value={d.figures.farmers.toLocaleString('en-GB')} />
            <Figure label="Sales" value={formatMoneyShort(d.figures.salesValue)} mono />
            <Figure label="Produce bought" value={formatMoneyShort(d.figures.produceBought)} mono />
          </div>
          <Text fz={13}><Text span c="dimmed">Contact </Text>{d.contact ?? '–'}{d.contactPhone ? `, ${d.contactPhone}` : ''}</Text>
          <Text fz={13}><Text span c="dimmed">Onboarded </Text>{formatDate(d.onboarded)}</Text>
          <Button component={Link} to={`${base}/${id}`} color="navy.8" fullWidth>Open record</Button>
        </Stack>
      )}
    </Paper>
  );
}

const NEW_ORG_FIELDS: Field[] = [
  { name: 'name', label: 'Name', required: true },
  { name: 'code', label: 'Code', required: true, description: 'Short unique code, e.g. MPS. The head office is created as <code>-HO.' },
  { name: 'type', label: 'Type', kind: 'select', options: 'organizationTypes', required: true },
  { name: 'shortName', label: 'Short name' },
  { name: 'description', label: 'Description', kind: 'textarea' },
  { name: 'pointOfContact', label: 'Point of contact' },
  { name: 'pocNumber', label: 'Contact phone' },
  { name: 'pocEmail', label: 'Contact email' },
  { name: 'townId', label: 'Head office town', kind: 'select', options: 'towns', required: true },
  { name: 'street', label: 'Head office street' },
];
